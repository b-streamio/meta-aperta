#!/bin/sh
# Build the a4l AOSP runtime into ${BUILDDIR}/a4l-runtime/out in a udocker
# container (no root, no daemon). Run by bitbake: a4l-aosp-runtime-build
# fetches and patches what it builds from and passes it here. Everything
# else lives in the Yocto build directory, so a run resumes the last one:
#   ${BUILDDIR}/udocker      udocker's metadata: images, containers (UDOCKER_DIR)
#   ${BUILDDIR}/a4l-runtime  the AOSP tree and the staged output
#
# Usage: build-runtime.sh <aarch64|x86_64>, with in the environment:
#   BUILDDIR       the Yocto build directory
#   A4L_SRC        the a4l checkout to build from, patched
#   A4L_META       meta-android-4-linux, for its staging script
#   AOSP_PATCHES   patches of the AOSP tree: <project>/<name>.patch
#   AOSP_IMAGE     the container image the AOSP build runs on
#   ARM64_SYSROOT, LLVM_SRC  for aarch64: the arm64 glibc sysroot and
#                  llvm-project of a4l's glibc arm64 host ART
#   JOBS, GOGC, GOMEMLIMIT    parallel jobs, the soong analysis' Go collector
#   HOSTTOOLS_DIR  where bitbake linked udocker (else udocker from PATH)
set -eu

ARCH=${1:?usage: build-runtime.sh <aarch64|x86_64>}
HERE=$(cd "$(dirname "$0")" && pwd)
: "${BUILDDIR:?}" "${A4L_SRC:?}" "${A4L_META:?}" "${AOSP_PATCHES:?}" "${AOSP_IMAGE:?}"
WORK=$BUILDDIR/a4l-runtime
CONTAINER=aperta-aosp-builder

export UDOCKER_DIR=$BUILDDIR/udocker
UDOCKER=${HOSTTOOLS_DIR:-$BUILDDIR/tmp/hosttools}/udocker
[ -x "$UDOCKER" ] || UDOCKER=$(command -v udocker) ||
    { echo "aosp-builder: no udocker in HOSTTOOLS or PATH" >&2; exit 1; }

mkdir -p "$WORK"
# aarch64: the arm64 sysroot and llvm-project bitbake unpacked, in the container
set --
[ "$ARCH" != aarch64 ] ||
    set -- -v "${ARM64_SYSROOT:?}:/arm64-sysroot" -v "${LLVM_SRC:?}:/llvm-project"
echo "aosp-builder: $ARCH, udocker $UDOCKER_DIR, work $WORK"

if ! "$UDOCKER" inspect $CONTAINER >/dev/null 2>&1; then
    "$UDOCKER" pull "$AOSP_IMAGE"
    "$UDOCKER" create --name=$CONTAINER "$AOSP_IMAGE"
    "$UDOCKER" setup --execmode="${UDOCKER_MODE:-P1}" $CONTAINER
fi
# provision.sh marks the container once it has run to its end: an
# interrupted one runs again
if ! "$UDOCKER" run --user=root $CONTAINER /bin/test -f /etc/aperta-provisioned >/dev/null 2>&1; then
    "$UDOCKER" run --user=root -v "$HERE:/tools" $CONTAINER /bin/sh /tools/provision.sh
fi

# inside.sh writes git config --global: a home in the work directory
mkdir -p "$WORK/home"
exec "$UDOCKER" run --user="$(id -u)" --workdir=/work -e HOME=/work/home \
    -v "$WORK:/work" -v "$HERE:/tools" -v "$A4L_SRC:/a4l" -v "$A4L_META:/meta-a4l" \
    -v "$AOSP_PATCHES:/aosp-patches" "$@" \
    -e ARCH="$ARCH" -e JOBS="${JOBS:-4}" -e GOGC="${GOGC:-}" -e GOMEMLIMIT="${GOMEMLIMIT:-}" \
    -e AOSP_EXTRA_MODULES="${AOSP_EXTRA_MODULES:-}" \
    $CONTAINER /bin/bash /tools/inside.sh
