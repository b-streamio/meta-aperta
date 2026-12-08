#!/bin/bash
# Gives the files a4l's glibc arm64 step changes (tools/aosp/glibc-arm64/
# apply.sh) back the time they had when the tree was last in this state.
# ninja rebuilds what is older than one of its inputs: applying the step and
# reverting it on each run left libcutils, ART and Soong newer than the whole
# x86 build, which ran again (~45 minutes). A file gets its time back only
# with the same content, so what was built from it still is.
#
# Usage: mtimes.sh <a4l> <aosp> <state>, after the tree changes state:
#   plain   the step reverted, for the x86 build
#   arm64   the step applied, for the glibc arm64 host target
set -eu

A4L=${1:?a4l checkout} AOSP=${2:?AOSP tree} STATE=${3:?plain or arm64}
G=$A4L/tools/aosp/glibc-arm64
DB=$AOSP/.repo/aperta-mtimes.$STATE

# The repository of each patch, as apply.sh's repo_of
repo_of() {
    case "$1" in
        prebuilts-clang-host-linux-x86) echo prebuilts/clang/host/linux-x86 ;;
        system-core) echo system/core ;;
        build-*) echo "build/${1#build-}" ;;
        *) echo "$1" ;;
    esac
}

# The files the step patches, and those it copies into the tree
files() {
    local pf repo
    for pf in "$G"/patches/*.patch; do
        repo=$(repo_of "$(basename "$pf" .patch)")
        sed -n "s|^diff --git a/\([^ ]*\) .*|$AOSP/$repo/\1|p" "$pf"
    done
    echo "$AOSP/build/soong/cc/config/arm64_linux_glibc_host.go"
    echo "$AOSP/prebuilts/gcc/linux-x86/host/aarch64-linux-glibc2.31-overlay/include/sys/capability.h"
    ls "$AOSP"/prebuilts/clang/host/linux-x86/clang-*/lib64/clang/*/lib/linux/libclang_rt.*-aarch64.a \
        2>/dev/null || true
}

# <path> <sha1> <mtime> of the files as they are, after the times of the last
# record put back where the content is the same
new=$DB.new
[ -f "$DB" ] || : > "$DB"
: > "$new"
files | sort -u | while read -r f; do
    [ -f "$f" ] || continue
    sum=$(sha1sum < "$f" | cut -d' ' -f1)
    old=$(awk -v f="$f" -v s="$sum" '$1 == f && $2 == s { print $3 }' "$DB")
    [ -z "$old" ] || touch -d "@$old" "$f"
    echo "$f $sum $(stat -c %Y "$f")" >> "$new"
done
mv "$new" "$DB"
echo "aosp-builder: the times of the $STATE tree, $(wc -l < "$DB") files"
