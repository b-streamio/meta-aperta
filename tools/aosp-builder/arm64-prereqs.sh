#!/bin/sh
# What a4l's glibc arm64 host ART build needs beside the AOSP tree
# (a4l tools/aosp/glibc-arm64/README.md), in the work directory $1:
#   arm64-sysroot   glibc 2.31, the crt objects and libgcc of GCC 10 in the
#                   Debian layout (arm64_linux_glibc_host.go: GccVersion 10,
#                   aarch64-linux-glibc2.31): Debian bullseye's arm64 packages
#   llvm-project    at llvmorg-14.0.6, for compiler-rt
# Run by build-runtime.sh on the build host, not in the udocker container,
# whose proot cannot unpack the packages into a bound directory.
set -eu

WORK=${1:?work directory}
DEBIAN=${DEBIAN_MIRROR:-http://deb.debian.org/debian}
PACKAGES="libc6 libc6-dev linux-libc-dev libcrypt1 libcrypt-dev libgcc-s1 libgcc-10-dev libatomic1"
LLVM_URL=https://github.com/llvm/llvm-project/releases/download/llvmorg-14.0.6/llvm-project-14.0.6.src.tar.xz

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

if [ ! -e "$WORK/arm64-sysroot/lib/aarch64-linux-gnu/libc-2.31.so" ]; then
    echo "aosp-builder: arm64 sysroot from Debian bullseye"
    curl -fsSL "$DEBIAN/dists/bullseye/main/binary-arm64/Packages.xz" | xz -d > "$TMP/Packages"
    # "<Filename> <SHA256>" of each package, from the index
    for pkg in $PACKAGES; do
        awk -v p="$pkg" '
            /^Package: / { name = $2 }
            /^Filename: / && name == p { file = $2 }
            /^SHA256: / && name == p { print file, $2; exit }
        ' "$TMP/Packages"
    done > "$TMP/list"
    [ "$(wc -l < "$TMP/list")" -eq "$(echo $PACKAGES | wc -w)" ] ||
        { echo "aosp-builder: missing arm64 packages in bullseye" >&2; exit 1; }

    rm -rf "$WORK/arm64-sysroot.new" && mkdir -p "$WORK/arm64-sysroot.new"
    while read -r file sum; do
        curl -fsSL -o "$TMP/pkg.deb" "$DEBIAN/$file"
        echo "$sum  $TMP/pkg.deb" | sha256sum -c --quiet
        (cd "$TMP" && rm -f data.tar.* && ar x pkg.deb && tar -xf data.tar.* -C "$WORK/arm64-sysroot.new")
    done < "$TMP/list"
    # the packages link to absolute paths: point them into the sysroot
    find "$WORK/arm64-sysroot.new" -type l -lname '/*' | while read -r link; do
        ln -snf "$(realpath -m --relative-to="$(dirname "$link")" \
            "$WORK/arm64-sysroot.new$(readlink "$link")")" "$link"
    done
    rm -rf "$WORK/arm64-sysroot" && mv "$WORK/arm64-sysroot.new" "$WORK/arm64-sysroot"
fi

if [ ! -d "$WORK/llvm-project/compiler-rt" ]; then
    echo "aosp-builder: llvm-project 14.0.6"
    curl -fsSL -o "$TMP/llvm.tar.xz" "$LLVM_URL"
    rm -rf "$WORK/llvm-project" && mkdir -p "$WORK/llvm-project"
    tar -xJf "$TMP/llvm.tar.xz" -C "$WORK/llvm-project" --strip-components=1
fi
