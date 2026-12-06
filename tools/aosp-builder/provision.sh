#!/bin/sh
# Packages of the AOSP build environment (source.android.com, "Establishing
# a build environment"), plus what the a4l staging scripts use. Run as root
# in the udocker container by build-runtime.sh, once.
set -eu
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends \
    git-core gnupg flex bison build-essential zip unzip curl zlib1g-dev \
    libc6-dev-i386 lib32z1-dev libgl1-mesa-dev libx11-dev x11proto-core-dev \
    libxml2-utils xsltproc fontconfig python3 python-is-python3 rsync \
    ca-certificates openjdk-17-jdk-headless zstd file libncurses5 cmake
curl -fsSo /usr/local/bin/repo https://storage.googleapis.com/git-repo-downloads/repo
chmod 0755 /usr/local/bin/repo
rm -rf /var/lib/apt/lists/*
# build-runtime.sh provisions until this is here
touch /etc/aperta-provisioned
