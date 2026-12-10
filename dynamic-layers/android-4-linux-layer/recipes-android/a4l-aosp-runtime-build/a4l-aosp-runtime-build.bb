SUMMARY = "Builds the a4l AOSP runtime that a4l-aosp-runtime packages"
DESCRIPTION = "Runs tools/aosp-builder/build-runtime.sh: ART, the framework and \
bionic built under udocker in the AOSP tree that a4l pins, from the a4l \
checkout fetched and patched here (the patches of the a4l bbappend), deployed \
with sstate into A4L_AOSP_RUNTIME_DIR (meta-android-4-linux staging script). a4l and \
a4l-aosp-runtime take the tarball and its bionic layout from there. The AOSP \
tree stays in the build directory (a4l-runtime/), so a run after the first \
rebuilds only what changed."
HOMEPAGE = "https://codeberg.org/anis/meta-aperta"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

# The a4l it builds the runtime for
PV = "0.1.0+git"

inherit nopackages deploy

INHIBIT_DEFAULT_DEPS = "1"
EXCLUDE_FROM_WORLD = "1"
COMPATIBLE_HOST = "(x86_64|aarch64).*-linux"
COMPATIBLE_HOST:libc-musl = "null"

# a4l, and the patches the a4l bbappend applies to the executable: the jars
# and JNI libraries of the runtime have to come from the same source
FILESEXTRAPATHS:prepend := "${THISDIR}/../a4l/a4l:"
SRC_URI = " \
    git://github.com/android-4-linux/a4l.git;protocol=https;branch=main;name=a4l;destsuffix=a4l \
    file://0001-pkg-PackageInstaller-sessions-install-apps.patch \
    file://0002-net-WorkManager-jobs-that-need-the-network-run.patch \
    file://0003-storage-IStorageManager-answers-getVolumes-and-getAllocatableBytes.patch \
    file://0004-pkg-getSharedLibraries-gives-no-libraries.patch \
    file://0005-ndk-libnativewindow.so.patch \
    file://0006-ndk-libvulkan.so-without-a-driver.patch \
    file://0007-ndk-libandroid.so-has-the-system-font-and-trace-counter-calls.patch \
    file://0008-ndk-glEGLImageTargetRenderbufferStorageOES-is-forwarded.patch \
    file://0009-runtime-org.apache.http.legacy-is-on-the-app-s-class-path.patch \
    file://0010-ndk-bind-the-natives-a-loaded-library-s-own-dependencies-export.patch \
    file://0011-ime-the-focused-text-view-is-the-input-method-s-and-shown-again-on-request.patch \
    file://0012-services-a-service-in-an-isolated-process-is-not-started.patch \
    file://0013-runtime-libaudioeffect-jni.so-and-JNI-OnLoad-once-a-library.patch \
    file://0014-fonts-Android-s-symbols-as-fallbacks.patch \
    file://0015-ndk-libstdc-.so-from-the-tree-s-bionic-when-there-is-no-NDK.patch \
    file://0016-ndk-an-app-thread-that-ends-attached-to-the-VM-is-detached.patch \
    file://0017-framework-StatsEvent.Builder-has-the-array-writers-of-API-34.patch \
    file://0018-ndk-JNI_GetCreatedJavaVMs-gives-an-app-thread-the-wrapped-VM.patch \
    file://0019-ndk-a-CriticalNative-s-stub-passes-its-arguments-as-they-are.patch \
    file://0020-wm-a-window-is-raised-when-its-app-is-launched-again.patch \
    file://0021-pkg-the-platform-package-android-is-there.patch \
    file://0022-providers-a-provider-of-the-app-s-package-has-the-Application.patch \
    file://0023-ndk-natives-by-name-are-bound-when-a-method-s-types-are-not-there.patch \
    file://0024-location-the-GeoClue-proxy-is-freed-before-its-connection.patch \
    file://0025-ime-a-burst-of-show-requests-shows-the-keyboard-once.patch \
    file://0026-graphics-Bitmap.sameAs-compares-the-size-config-and-pixels.patch \
    file://0027-role-RoleManager-the-sandbox-s-app-holds-every-role.patch \
    file://0028-broadcast-an-install-result-waits-for-its-installer-s-receiver.patch \
    file://0029-props-the-ABI-list-is-the-one-of-the-machine-a4l-is-built-for.patch \
    file://0030-art-host-ACL_ART_OPTS-as-in-the-in-process-VM.patch \
    file://soong-go-memory.patch;apply=no;subdir=aosp-patches/build/soong \
"
SRCREV_a4l = "${A4L_SRCREV}"
SRCREV_FORMAT = "a4l"
S = "${UNPACKDIR}/a4l"

# The patches of the AOSP tree that a4l carries itself, "<project>:<file in
# the a4l checkout>": staged beside the ones above (aosp-patches/<project>/)
APERTA_AOSP_A4L_PATCHES = "external/skia:tools/aosp/patches/external-skia-host-vulkan.patch"

# An aarch64 runtime: a4l's glibc arm64 host ART (a4l
# tools/aosp/glibc-arm64/README.md) builds against glibc 2.31 with the crt
# objects and libgcc of GCC 10 (Debian bullseye) and compiler-rt of
# llvm-project 14.0.6. Unpacked here: the packages into arm64-sysroot, in the
# Debian layout soong's glibc arm64 host target expects.
APERTA_ARM64_DEBS = " \
    g/glibc/libc6_2.31-13+deb11u11_arm64.deb;sha256sum=baaa9aa184e2f21738c5819055e6740cc5b22f198e3f416e33f82b40ff6933d8 \
    g/glibc/libc6-dev_2.31-13+deb11u11_arm64.deb;sha256sum=28d478134722dcd4b0bd2045a199301d18713bf95947b9fce66634e7aeacab2e \
    l/linux/linux-libc-dev_5.10.223-1_arm64.deb;sha256sum=8b6374a64412d33eac61d74f77b8f932da4b8a707ea8a614791e2a35b8917618 \
    libx/libxcrypt/libcrypt1_4.4.18-4_arm64.deb;sha256sum=22b586b29e840dabebf0bf227d233376628b87954915d064bc142ae85d1b7979 \
    libx/libxcrypt/libcrypt-dev_4.4.18-4_arm64.deb;sha256sum=5309fdf445acc72794b9d134e9625746ffad2b865c6432abcd08ef097587bde1 \
    g/gcc-10/libgcc-s1_10.2.1-6_arm64.deb;sha256sum=e2fcdb378d3c1ad1bcb64d4fb6b37aab44011152beca12a4944f435a2582df1f \
    g/gcc-10/libgcc-10-dev_10.2.1-6_arm64.deb;sha256sum=80fc73d339ada2e194175afe83cd89014565242153b6e3c2128849d8817da367 \
    g/gcc-10/libatomic1_10.2.1-6_arm64.deb;sha256sum=d0b8a02896479a6eac49019d71142da9561482759f40eb7aeb15cfdc7d3e39ec \
"
APERTA_LLVM_PV = "14.0.6"
SRC_URI:append:aarch64 = " \
    ${@' '.join('${DEBIAN_MIRROR}/main/%s;subdir=arm64-sysroot' % e for e in d.getVar('APERTA_ARM64_DEBS').split())} \
    https://github.com/llvm/llvm-project/releases/download/llvmorg-${APERTA_LLVM_PV}/llvm-project-${APERTA_LLVM_PV}.src.tar.xz;name=llvm \
"
SRC_URI[llvm.sha256sum] = "8b3cfd7bc695bd6cea0f37f53f0981f34f87496e79e2529874fd03a2f9dd3a8a"

APERTA_AOSP_BUILDER := "${@os.path.normpath('${THISDIR}/../../../../tools/aosp-builder')}"
# meta-android-4-linux, for scripts/a4l-stage-aosp-runtime.sh
APERTA_A4L_LAYERDIR = "${@d.getVar('BBFILE_PATTERN_android-4-linux-layer').lstrip('^').rstrip('/')}"

# The Ubuntu the AOSP build runs on (source.android.com, "Establishing a
# build environment")
APERTA_AOSP_IMAGE ?= "ubuntu:22.04"

# Parallel jobs, and the Go garbage collector of the soong analysis, which
# takes about 21 GB with Go's defaults: from the memory bitbake has, unless
# set. That is the build host's, or less in a container with a memory limit
# (cgroup memory.max), which /proc/meminfo does not show. About 4 GB a job;
# under 32 GB, a soft limit of 40 % of it for soong, and a garbage
# collection more often the less there is (GOGC 50, 25 under 24 GB).
def aperta_aosp_mem_gib():
    gib = 0
    try:
        with open('/proc/meminfo') as f:
            for line in f:
                if line.startswith('MemTotal:'):
                    gib = int(line.split()[1]) // (1024 * 1024)
    except OSError:
        pass
    try:
        with open('/sys/fs/cgroup/memory.max') as f:
            limit = f.read().strip()
        if limit.isdigit():
            gib = min(gib, int(limit) // (1024 ** 3)) if gib else int(limit) // (1024 ** 3)
    except OSError:
        pass
    return gib

APERTA_AOSP_JOBS ?= "${@max(1, min(oe.utils.cpu_count(), aperta_aosp_mem_gib() // 4))}"
APERTA_AOSP_GOGC ?= "${@'' if aperta_aosp_mem_gib() >= 32 else '50' if aperta_aosp_mem_gib() >= 24 else '25'}"
APERTA_AOSP_GOMEMLIMIT ?= "${@'' if aperta_aosp_mem_gib() >= 32 else '%dGiB' % max(6, aperta_aosp_mem_gib() * 2 // 5)}"

# The builder and the container set-up: the task runs again when they change.
# The a4l source, its patches and the fetched files are in SRC_URI.
def aperta_aosp_builder_files(d):
    import glob, os
    files = sorted(glob.glob(os.path.join(d.getVar('APERTA_AOSP_BUILDER'), '*')))
    return ' '.join('%s:True' % f for f in files if os.path.isfile(f))

# The git fetcher's checkout borrows its objects from DL_DIR (alternates),
# which the container does not see: git status there fails, and the staged
# runtime reads as a clean checkout. Copy them in.
do_unpack[postfuncs] += "aperta_aosp_dissociate"
aperta_aosp_dissociate() {
    git -C ${S} repack -a -d -q
    rm -f ${S}/.git/objects/info/alternates
}

# The packages' symbolic links name absolute paths: point them into the sysroot
do_unpack[postfuncs] += "aperta_aosp_sysroot_links"
aperta_aosp_sysroot_links() {
    root=${UNPACKDIR}/arm64-sysroot
    [ -d $root ] || return 0
    find $root -type l -lname '/*' | while read -r link; do
        ln -snf "$(realpath -m --relative-to="$(dirname "$link")" "$root$(readlink "$link")")" "$link"
    done
}

do_patch[postfuncs] += "aperta_aosp_stage_a4l_patches"
python aperta_aosp_stage_a4l_patches() {
    import os, shutil
    for spec in d.getVar('APERTA_AOSP_A4L_PATCHES').split():
        project, path = spec.split(':', 1)
        dest = os.path.join(d.getVar('UNPACKDIR'), 'aosp-patches', project)
        os.makedirs(dest, exist_ok=True)
        shutil.copy(os.path.join(d.getVar('S'), path), dest)
}

do_configure[noexec] = "1"
do_install[noexec] = "1"
do_populate_sysroot[noexec] = "1"

# The AOSP sync (repo) and the container image are fetched by the builder.
# The paths of the builder and of meta-android-4-linux differ between
# checkouts: their files are in the signature, not where they are.
do_compile[network] = "1"
do_compile[lockfiles] = "${TOPDIR}/a4l-runtime.lock"
do_compile[file-checksums] += "${@aperta_aosp_builder_files(d)} ${APERTA_A4L_LAYERDIR}/scripts/a4l-stage-aosp-runtime.sh:True"
do_compile[vardeps] += "APERTA_AOSP_IMAGE"
do_compile[vardepsexclude] += "APERTA_AOSP_JOBS APERTA_AOSP_GOGC APERTA_AOSP_GOMEMLIMIT \
    APERTA_AOSP_BUILDER APERTA_A4L_LAYERDIR"
do_compile() {
    BUILDDIR="${TOPDIR}" HOSTTOOLS_DIR="${HOSTTOOLS_DIR}" \
    A4L_SRC="${S}" A4L_META="${APERTA_A4L_LAYERDIR}" AOSP_PATCHES="${UNPACKDIR}/aosp-patches" \
    ARM64_SYSROOT="${UNPACKDIR}/arm64-sysroot" \
    LLVM_SRC="${UNPACKDIR}/llvm-project-${APERTA_LLVM_PV}.src" \
    AOSP_IMAGE="${APERTA_AOSP_IMAGE}" JOBS="${APERTA_AOSP_JOBS}" \
    GOGC="${APERTA_AOSP_GOGC}" GOMEMLIMIT="${APERTA_AOSP_GOMEMLIMIT}" \
        ${APERTA_AOSP_BUILDER}/build-runtime.sh ${TARGET_ARCH}
}

# What a4l and a4l-aosp-runtime take (A4L_AOSP_RUNTIME_DIR), deployed with
# sstate: a build directory with this signature in its sstate cache or
# mirror gets the runtime without building AOSP (do_compile is skipped).
APERTA_A4L_RUNTIME_FILES = " \
    a4l-aosp-runtime-${TARGET_ARCH}.tar.zst \
    ${A4L_BIONIC_OFFSETS} \
    a4l-aosp-runtime-${TARGET_ARCH}.dex2oat64 \
    ${@'' if d.getVar('TARGET_ARCH') == 'x86_64' else 'a4l-aosp-runtime-x86_64.dex2oat64'} \
"
do_deploy() {
    install -d ${DEPLOYDIR}/a4l-runtime
    for f in ${APERTA_A4L_RUNTIME_FILES}; do
        [ -f ${TOPDIR}/a4l-runtime/out/$f ] || bbfatal "the builder wrote no ${TOPDIR}/a4l-runtime/out/$f"
        install -m 0644 ${TOPDIR}/a4l-runtime/out/$f ${DEPLOYDIR}/a4l-runtime/
    done
}
addtask deploy after do_compile before do_build
