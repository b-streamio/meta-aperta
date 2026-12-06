#!/bin/sh
# Build the a4l AOSP runtime for A4L_AOSP_RUNTIME_DIR in a udocker container
# (no root, no daemon). udocker comes from HOSTTOOLS (conf/layer.conf), and
# everything lives in the Yocto build directory:
#   ${BUILDDIR}/udocker      udocker's metadata: images, containers (UDOCKER_DIR)
#   ${BUILDDIR}/a4l-runtime  the AOSP tree, a4l checkout and the staged output
#
# After oe-init-build-env and one bitbake run (which links HOSTTOOLS):
#   meta-aperta/tools/aosp-builder/build-runtime.sh [aarch64|x86_64]
# Then, in conf/local.conf:  A4L_AOSP_RUNTIME_DIR = "${TOPDIR}/a4l-runtime/out"
#
# Needs ~250 GB free and 32 GB RAM (16 GB + swap at least); it takes hours and
# resumes where it stopped. With less RAM, cap the soong analysis (about 21 GB
# by default) through the Go garbage collector, e.g.:
#   GOGC=50 GOMEMLIMIT=14GiB build-runtime.sh aarch64
set -eu

ARCH=${1:-aarch64}
HERE=$(cd "$(dirname "$0")" && pwd)
BUILDDIR=${BUILDDIR:?run after oe-init-build-env}
WORK=$BUILDDIR/a4l-runtime
CONTAINER=aperta-aosp13
A4L_SRCREV=${A4L_SRCREV:-a8c1230a83a8d3e0ca2746a789b7d7bb9e05bd3d}  # = meta-android-4-linux A4L_SRCREV
JOBS=${JOBS:-4}
# the a4l patches, the ones the a4l bbappend applies to the executable too
A4L_PATCHES=$HERE/../../dynamic-layers/android-4-linux-layer/recipes-android/a4l/a4l

export UDOCKER_DIR=$BUILDDIR/udocker
UDOCKER=${HOSTTOOLS_DIR:-$BUILDDIR/tmp/hosttools}/udocker
[ -x "$UDOCKER" ] || UDOCKER=$(command -v udocker) ||
    { echo "aosp-builder: no udocker in HOSTTOOLS or PATH" >&2; exit 1; }

mkdir -p "$WORK"
cp "$HERE/inside.sh" "$WORK/inside.sh"
# the arm64 sysroot and llvm-project of a4l's glibc arm64 host ART
[ "$ARCH" != aarch64 ] || "$HERE/arm64-prereqs.sh" "$WORK"
echo "aosp-builder: $ARCH, udocker $UDOCKER_DIR, work $WORK"

if ! "$UDOCKER" inspect $CONTAINER >/dev/null 2>&1; then
    "$UDOCKER" pull ubuntu:22.04
    "$UDOCKER" create --name=$CONTAINER ubuntu:22.04
    "$UDOCKER" setup --execmode="${UDOCKER_MODE:-P1}" $CONTAINER
    "$UDOCKER" run --user=root -v "$HERE:/tools" $CONTAINER /bin/sh /tools/provision.sh
fi

# inside.sh writes git config --global: a home in the work directory
mkdir -p "$WORK/home"
exec "$UDOCKER" run --user="$(id -u)" -v "$WORK:/work" --workdir=/work -e HOME=/work/home \
    -v "$HERE:/tools-aosp" -v "$A4L_PATCHES:/a4l-patches" -e GOGC="${GOGC:-}" -e GOMEMLIMIT="${GOMEMLIMIT:-}" \
    -e ARCH="$ARCH" -e A4L_SRCREV="$A4L_SRCREV" -e JOBS="$JOBS" \
    -e AOSP_EXTRA_MODULES="${AOSP_EXTRA_MODULES:-}" \
    $CONTAINER /bin/bash /work/inside.sh
