SUMMARY = "Google's library for parsing, formatting and validating phone numbers"
DESCRIPTION = "C++ libphonenumber, needed by chatty. No scarthgap-era layer \
ships it (only meta-kde/dunfell and meta-luneos), so Aperta carries it."
HOMEPAGE = "https://github.com/google/libphonenumber"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://LICENSE;md5=e23fadd6ceef8c618fc1c65191d846fa"

SRC_URI = "git://github.com/google/libphonenumber.git;protocol=https;nobranch=1"
SRCREV = "d83a966ea2ce860babec9da1693a0aa822f9f441"

S = "${WORKDIR}/git"
OECMAKE_SOURCEPATH = "${S}/cpp"

inherit cmake pkgconfig

DEPENDS = "protobuf protobuf-native icu abseil-cpp boost"

# Use the metadata shipped in the tree (regenerating it needs a JDK), and skip
# the gtest suite and static archives.
EXTRA_OECMAKE = " \
    -DREGENERATE_METADATA=OFF \
    -DBUILD_TESTING=OFF \
    -DBUILD_STATIC_LIB=OFF \
    -DPROTOC_BIN=${STAGING_BINDIR_NATIVE}/protoc \
"
