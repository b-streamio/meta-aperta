#!/bin/bash
# Runs inside the container: sync AOSP at a4l's pinned manifest, build what
# a4l needs, stage it with meta-android-4-linux's script into /work/out.
# Everything is under /work (the host's build directory), so it resumes.
set -euo pipefail

: "${ARCH:?x86_64 or aarch64}" "${A4L_SRCREV:?}" "${JOBS:=4}"
# not OUT: lunch sets it to the product directory
W=/work AOSP=/work/aosp RUNTIME_OUT=/work/out
# a4l's Java sources are UTF-8: javac reads them as US-ASCII without a locale
export LANG=C.UTF-8 LC_ALL=C.UTF-8
A4L_URL=https://github.com/android-4-linux/a4l.git
META_URL=https://github.com/android-4-linux/meta-android-4-linux.git

# Each git config is set only in the container's own home directory.
git config --global user.name aperta-builder
git config --global user.email aperta-builder@localhost
git config --global color.ui false

[ -d $W/a4l/.git ] || git clone -q $A4L_URL $W/a4l
git -C $W/a4l fetch -q origin && git -C $W/a4l checkout -q -f "$A4L_SRCREV"
# a4l changes Aperta carries until a4l has them (the patches of the a4l bbappend, mounted at /a4l-patches): an app store
# installs apps through PackageInstaller and phosh lists them. Applied to a
# clean checkout each run; the staged runtime then reads as a4l_dirty=yes
git -C $W/a4l clean -q -f -d
for p in /a4l-patches/*.patch; do
    git -C $W/a4l apply "$p"
done
[ -d $W/meta-android-4-linux/.git ] || git clone -q --depth 1 $META_URL $W/meta-android-4-linux

# Sync: shallow, current branch only, every project at the pinned sha.
mkdir -p $AOSP && cd $AOSP
if [ ! -d .repo ]; then
    repo init -q --depth=1 -u https://android.googlesource.com/platform/manifest \
        -b android-13.0.0_r84
    cp $W/a4l/tools/aosp/manifests/android-13.0.0_r84-pinned.xml .repo/manifests/pinned.xml
    repo init -q -m pinned.xml
fi
repo sync -c -j"$JOBS" --no-tags --optimized-fetch

# soong_build runs with env -i: let GOGC/GOMEMLIMIT reach it, to lower the
# peak memory of the analysis (about 21 GB) on smaller hosts
git -C build/soong apply --reverse --check /tools-aosp/soong-go-memory.patch 2>/dev/null ||
    git -C build/soong apply /tools-aosp/soong-go-memory.patch

# The Vulkan Ganesh backend in the host libskia (CPU-only in AOSP), which
# libacl_graphics_jni links: a4l tools/aosp/patches/README.md
SKIA_PATCH=$W/a4l/tools/aosp/patches/external-skia-host-vulkan.patch
git -C external/skia apply --reverse --check "$SKIA_PATCH" 2>/dev/null ||
    git -C external/skia apply "$SKIA_PATCH"

# a4l's JNI libraries are built in the tree, from the checkout's sources.
ACL_AOSP_ROOT=$AOSP $W/a4l/tools/sync-aosp-jni.sh

# envsetup.sh, lunch and m read unset variables (TOP...): no nounset from here
set +u; source build/envsetup.sh && lunch aosp_x86_64-eng
# the x86 build needs the tree without the glibc arm64 host target of an
# earlier aarch64 run (a4l tools/aosp/glibc-arm64/README.md); no-op otherwise
$W/a4l/tools/aosp/glibc-arm64/apply.sh --revert $AOSP
BOOT_JARS="framework-minus-apex framework-graphics ext telephony-common voip-common ims-common"
# the fonts of a4l's tools/aosp/fonts-min.xml, which staging takes from the
# product's system/fonts
FONTS="DroidSansMono.ttf NotoSerif-Regular.ttf Roboto-Regular.ttf RobotoStatic-Regular.ttf"
m -j"$JOBS" build-art-host framework-res fonts.xml $FONTS $BOOT_JARS ${AOSP_EXTRA_MODULES:-}

if [ "$ARCH" = x86_64 ]; then
    m -j"$JOBS" libandroid_runtime libacl_graphics_jni libacl_gles_jni
else
    # glibc arm64 host ART: a4l tools/aosp/glibc-arm64/README.md. Needs an
    # arm64 sysroot and llvm-project at llvmorg-14.0.6 under /work.
    export ACL_AOSP_ROOT=$AOSP ACL_ARM64_SYSROOT=$W/arm64-sysroot LLVM_SRC=$W/llvm-project
    $W/a4l/tools/aosp/glibc-arm64/build-runtimes.sh
    $W/a4l/tools/aosp/glibc-arm64/apply.sh
    I=out/soong/.intermediates G=linux_glibc_arm64
    HOST_CROSS_OS=linux_glibc HOST_CROSS_ARCH=arm64 ALLOW_MISSING_DEPENDENCIES=true \
    m -j"$JOBS" --skip-soong-tests --soong-only \
        $I/art/runtime/libart/${G}_shared/libart.so \
        $I/art/dalvikvm/dalvikvm/$G/dalvikvm64 \
        $I/art/openjdkjvm/libopenjdkjvm/${G}_shared/libopenjdkjvm.so \
        $I/art/compiler/libart-compiler/${G}_shared/libart-compiler.so \
        $I/libcore/libjavacore/${G}_shared/libjavacore.so \
        $I/libcore/libopenjdk/${G}_shared/libopenjdk.so \
        $I/libcore/libandroidio/${G}_shared/libandroidio.so \
        $I/libnativehelper/libnativehelper/${G}_shared/libnativehelper.so \
        $I/external/conscrypt/libjavacrypto/${G}_shared/libjavacrypto.so \
        $I/external/icu/android_icu4j/libcore_bridge/src/native/libicu_jni/${G}_shared/libicu_jni.so \
        $I/frameworks/base/core/jni/libandroid_runtime/${G}_shared/libandroid_runtime.so \
        $I/vendor/acl/graphics_jni/libacl_graphics_jni/${G}_shared/libacl_graphics_jni.so \
        $I/vendor/acl/gles_jni/libacl_gles_jni/${G}_shared/libacl_gles_jni.so

    # bionic for a Linux arm64 host, which runs the apps' own native code: what
    # a4l's tools/stage-bionic-runtime.sh stages for ACL_BIONIC_ARCH=arm64
    B=linux_bionic_arm64
    HOST_CROSS_OS=linux_bionic HOST_CROSS_ARCH=arm64 ALLOW_MISSING_DEPENDENCIES=true \
    m -j"$JOBS" --skip-soong-tests --soong-only \
        $I/bionic/linker/linker/$B/linker64 \
        $I/bionic/libc/crtbegin_dynamic/$B/crtbegin_dynamic.o \
        $I/bionic/libc/crtend_android/$B/obj/bionic/libc/arch-common/bionic/crtend.o \
        $I/bionic/libc/crtbegin_so/$B/crtbegin_so.o \
        $I/bionic/libc/crtend_so/$B/obj/bionic/libc/arch-common/bionic/crtend_so.o \
        $I/bionic/libc/libc/${B}_shared/libc.so \
        $I/bionic/libm/libm/${B}_shared/libm.so \
        $I/bionic/libdl/libdl/${B}_shared/libdl.so \
        $I/system/logging/liblog/liblog/${B}_shared/liblog.so \
        $I/bionic/linker/ld-android/${B}_shared/ld-android.so \
        $I/external/libcxx/libc++/${B}_shared/libc++.so \
        $I/external/zlib/libz/${B}_shared/libz-host.so \
        out/soong/ndk_headers.timestamp
fi

mkdir -p $RUNTIME_OUT
$W/meta-android-4-linux/scripts/a4l-stage-aosp-runtime.sh --arch "$ARCH" \
    --a4l $W/a4l --aosp $AOSP --webview --boot-image \
    --out $RUNTIME_OUT/a4l-aosp-runtime-"$ARCH".tar.zst
