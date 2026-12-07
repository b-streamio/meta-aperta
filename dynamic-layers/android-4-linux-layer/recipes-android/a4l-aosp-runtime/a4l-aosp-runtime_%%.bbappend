require ../a4l-compat.inc

# The tarball, its bionic layout header and dex2oat, from the runtime builder
APERTA_A4L_RUNTIME_UNPACK = "tarball offsets dex2oat"
require ../a4l-runtime-built.inc

# dex2oat compiles an app ahead of time on the device (a4l-aot), against the
# boot image of this runtime. A package of its own: without it apps run as
# before, interpreted and JIT-compiled.
do_install:append() {
    if [ -f ${UNPACKDIR}/dex2oat64 ]; then
        install -D -m 0755 ${UNPACKDIR}/dex2oat64 ${D}${A4L_RUNTIME_DIR}/art/bin/dex2oat64
    fi
}
PACKAGES =+ "${PN}-dex2oat"
FILES:${PN}-dex2oat = "${A4L_RUNTIME_DIR}/art/bin/dex2oat64"
# A glibc program (AOSP's linux_glibc target), unlike the bionic rest of the
# runtime. EXCLUDE_FROM_SHLIBS turns the recipe's automatic library
# dependencies off, so they are named here.
RDEPENDS:${PN}-dex2oat = "${PN} glibc libgcc"
ALLOW_EMPTY:${PN}-dex2oat = "1"
