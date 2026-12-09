#!/bin/bash
# Runs inside the container (build-runtime.sh): sync the AOSP tree a4l pins,
# build what a4l needs, stage it with meta-android-4-linux's script into
# /work/out. The AOSP tree is under /work (the host's build directory), so a
# run resumes the last one.
#   /a4l           the a4l checkout, patched by bitbake (a4l-aosp-runtime-build)
#   /meta-a4l      meta-android-4-linux
#   /aosp-patches  patches of the AOSP tree, <project>/<name>.patch
#   /arm64-sysroot, /llvm-project  for aarch64, unpacked by bitbake
set -euo pipefail

: "${ARCH:?x86_64 or aarch64}" "${JOBS:=4}"
# not OUT: lunch sets it to the product directory
AOSP=/work/aosp RUNTIME_OUT=/work/out A4L=/a4l
# a4l's Java sources are UTF-8: javac reads them as US-ASCII without a locale
export LANG=C.UTF-8 LC_ALL=C.UTF-8
# the framework's API lint (metalava) checks the API's shape, nothing the
# runtime needs: about 25 minutes of each build
export WITHOUT_CHECK_API=true

# Each git config is set only in the container's own home directory.
git config --global user.name aperta-builder
git config --global user.email aperta-builder@localhost
git config --global color.ui false

# The AOSP tag a4l pins: tools/aosp/manifests/<tag>-pinned.xml
manifests=("$A4L"/tools/aosp/manifests/*-pinned.xml)
[ ${#manifests[@]} -eq 1 ] && [ -f "${manifests[0]}" ] ||
    { echo "aosp-builder: not one pinned manifest in $A4L/tools/aosp/manifests" >&2; exit 1; }
TAG=$(basename "${manifests[0]}" -pinned.xml)

# Sync: shallow, current branch only, every project at the pinned sha. A tree
# of another tag is initialised again.
mkdir -p $AOSP && cd $AOSP
if [ ! -d .repo ] || [ "$(cat .repo/aperta-tag 2>/dev/null)" != "$TAG" ]; then
    repo init -q --depth=1 -u https://android.googlesource.com/platform/manifest -b "$TAG"
    cp "${manifests[0]}" .repo/manifests/pinned.xml
    repo init -q -m pinned.xml
    echo "$TAG" > .repo/aperta-tag
fi
repo sync -c -j"$JOBS" --no-tags --optimized-fetch

# The patches of the AOSP tree, each once: a patch already in is left alone
for dir in $(cd /aosp-patches && find . -name '*.patch' -printf '%h\n' | sort -u); do
    project=${dir#./}
    for p in /aosp-patches/"$project"/*.patch; do
        git -C "$project" apply --reverse --check "$p" 2>/dev/null ||
            git -C "$project" apply "$p"
    done
done

# a4l's JNI libraries are built in the tree, from the checkout's sources.
ACL_AOSP_ROOT=$AOSP $A4L/tools/sync-aosp-jni.sh

# envsetup.sh, lunch and m read unset variables (TOP...): no nounset from here
set +u; source build/envsetup.sh && lunch aosp_x86_64-eng
# the x86 build needs the tree without the glibc arm64 host target of an
# earlier aarch64 run (a4l tools/aosp/glibc-arm64/README.md); no-op otherwise
$A4L/tools/aosp/glibc-arm64/apply.sh --revert $AOSP
# the changed files get back their times in this state, or ninja rebuilds most of the tree
/tools/mtimes.sh $A4L $AOSP plain
BOOT_JARS="framework-minus-apex framework-graphics ext telephony-common voip-common ims-common"
# the fonts of a4l's tools/aosp/fonts-min.xml, which staging takes from the
# product's system/fonts
FONTS="DroidSansMono.ttf NotoSerif-Regular.ttf Roboto-Regular.ttf RobotoStatic-Regular.ttf
    NotoSansSymbols-Regular-Subsetted.ttf NotoSansSymbols-Regular-Subsetted2.ttf"
# the shared libraries an app may name (<uses-library>), which staging puts in fw/
SHARED_JARS="org.apache.http.legacy"
m -j"$JOBS" build-art-host framework-res fonts.xml $FONTS $BOOT_JARS $SHARED_JARS ${AOSP_EXTRA_MODULES:-}

if [ "$ARCH" = x86_64 ]; then
    m -j"$JOBS" libandroid_runtime libacl_graphics_jni libacl_gles_jni
else
    # glibc arm64 host ART: a4l tools/aosp/glibc-arm64/README.md
    export ACL_AOSP_ROOT=$AOSP ACL_ARM64_SYSROOT=/arm64-sysroot LLVM_SRC=/llvm-project
    $A4L/tools/aosp/glibc-arm64/build-runtimes.sh
    # leave the tree as an x86 build expects it, a failed run too
    trap '$A4L/tools/aosp/glibc-arm64/apply.sh --revert $AOSP' EXIT
    $A4L/tools/aosp/glibc-arm64/apply.sh
    # as for the plain tree: the times of the files in the arm64 state
    /tools/mtimes.sh $A4L $AOSP arm64
    I=out/soong/.intermediates G=linux_glibc_arm64
    HOST_CROSS_OS=linux_glibc HOST_CROSS_ARCH=arm64 ALLOW_MISSING_DEPENDENCIES=true \
    m -j"$JOBS" --skip-soong-tests --soong-only \
        $I/art/runtime/libart/${G}_shared/libart.so \
        $I/art/dalvikvm/dalvikvm/$G/dalvikvm64 \
        $I/art/dex2oat/dex2oat/$G/dex2oat64 \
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
        $I/bionic/libc/libstdc++/${B}_static/libstdc++.a \
        $I/bionic/libc/async_safe/libasync_safe/${B}_static/libasync_safe.a \
        out/soong/ndk_headers.timestamp
fi

mkdir -p $RUNTIME_OUT
/meta-a4l/scripts/a4l-stage-aosp-runtime.sh --arch "$ARCH" \
    --a4l $A4L --aosp $AOSP --webview --boot-image \
    --out $RUNTIME_OUT/a4l-aosp-runtime-"$ARCH".tar.zst

# dex2oat for the target, beside the tarball: compiles apps ahead of time on
# the device (a4l-aosp-runtime-dex2oat). Linked statically but for glibc, so
# it needs nothing from the runtime.
if [ "$ARCH" = x86_64 ]; then
    DEX2OAT=$AOSP/out/host/linux-x86/bin/dex2oat64
else
    DEX2OAT=$AOSP/out/soong/.intermediates/art/dex2oat/dex2oat/linux_glibc_arm64/dex2oat64
fi
# without its symbols: about 20 MB, not 200
$AOSP/prebuilts/clang/host/linux-x86/llvm-binutils-stable/llvm-strip \
    -o $RUNTIME_OUT/a4l-aosp-runtime-"$ARCH".dex2oat64 "$DEX2OAT"
chmod 0755 $RUNTIME_OUT/a4l-aosp-runtime-"$ARCH".dex2oat64
# and the build machine's (x86_64), which compiles the image's apps ahead of
# time when the image is built (a4l-aot-image), so that the code is signed
# with the image
if [ "$ARCH" != x86_64 ]; then
    $AOSP/prebuilts/clang/host/linux-x86/llvm-binutils-stable/llvm-strip \
        -o $RUNTIME_OUT/a4l-aosp-runtime-x86_64.dex2oat64 $AOSP/out/host/linux-x86/bin/dex2oat64
    chmod 0755 $RUNTIME_OUT/a4l-aosp-runtime-x86_64.dex2oat64
fi
