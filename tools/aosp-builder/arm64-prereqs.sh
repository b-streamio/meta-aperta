#!/bin/sh
# What a4l's glibc arm64 host ART build needs beside the AOSP tree
# (a4l tools/aosp/glibc-arm64/README.md), unpacked into the work directory
# from what a4l-aosp-runtime-build fetched:
#   arm64-sysroot   from the .deb packages in <debs>: glibc, the crt objects
#                   and libgcc, in the Debian layout soong's glibc arm64 host
#                   target expects
#   llvm-project    from <llvm tarball>, for compiler-rt
# Each is unpacked again when what it comes from changes. Run by
# build-runtime.sh on the build host, not in the udocker container, whose
# proot cannot unpack the packages into a bound directory.
#
# Usage: arm64-prereqs.sh <work> <debs> <llvm tarball>
set -eu

WORK=${1:?work directory}
DEBS=$(cd "${2:?directory of .deb packages}" && pwd)
LLVM=${3:?llvm-project source tarball}

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

# What a directory was unpacked from: the names and sizes of its inputs
stamp() { (cd "$(dirname "$1")" && ls -l "$(basename "$1")" | awk '{print $5, $9}') }
inputs=$(for f in "$DEBS"/*.deb; do stamp "$f"; done)
if [ "$(cat "$WORK/arm64-sysroot/.inputs" 2>/dev/null)" != "$inputs" ]; then
    echo "aosp-builder: arm64 sysroot from $(ls "$DEBS" | wc -l) packages"
    rm -rf "$WORK/arm64-sysroot.new" && mkdir -p "$WORK/arm64-sysroot.new"
    for deb in "$DEBS"/*.deb; do
        (cd "$TMP" && rm -f data.tar.* && ar x "$deb" && tar -xf data.tar.* -C "$WORK/arm64-sysroot.new")
    done
    # the packages link to absolute paths: point them into the sysroot
    find "$WORK/arm64-sysroot.new" -type l -lname '/*' | while read -r link; do
        ln -snf "$(realpath -m --relative-to="$(dirname "$link")" \
            "$WORK/arm64-sysroot.new$(readlink "$link")")" "$link"
    done
    echo "$inputs" > "$WORK/arm64-sysroot.new/.inputs"
    rm -rf "$WORK/arm64-sysroot" && mv "$WORK/arm64-sysroot.new" "$WORK/arm64-sysroot"
fi

inputs=$(stamp "$LLVM")
if [ "$(cat "$WORK/llvm-project/.inputs" 2>/dev/null)" != "$inputs" ]; then
    echo "aosp-builder: llvm-project from $(basename "$LLVM")"
    rm -rf "$WORK/llvm-project.new" && mkdir -p "$WORK/llvm-project.new"
    tar -xJf "$LLVM" -C "$WORK/llvm-project.new" --strip-components=1
    echo "$inputs" > "$WORK/llvm-project.new/.inputs"
    rm -rf "$WORK/llvm-project" && mv "$WORK/llvm-project.new" "$WORK/llvm-project"
fi
