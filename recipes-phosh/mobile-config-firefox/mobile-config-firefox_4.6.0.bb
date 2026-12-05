SUMMARY = "Firefox configuration tuned for mobile (Phosh): touch UI, scaling"
HOMEPAGE = "https://gitlab.com/postmarketOS/mobile-config-firefox"
LICENSE = "MPL-2.0"
# Standard verbatim MPL-2.0 md5. If fetch reports a mismatch, bitbake prints the
# correct value — paste it here. (Upstream file may be named LICENSE or COPYING.)
LIC_FILES_CHKSUM = "file://LICENSE;md5=815ca599c9df247a0c7f619bab123dad"

SRC_URI = "git://gitlab.com/postmarketOS/mobile-config-firefox.git;protocol=https;branch=master"
# PIN: replace AUTOREV with the git revision of tag ${PV}
SRCREV = "${AUTOREV}"
PV = "4.6.0"
S = "${WORKDIR}/git"

# No compilation: this installs an autoconfig (autoconfig.js + mobile-config
# .cfg) plus a userchrome into the Firefox install tree. The upstream Makefile
# target names change occasionally.
# PIN: confirm the install target/vars against the shipped Makefile.
do_install() {
    oe_runmake install DESTDIR=${D} PREFIX=${prefix} FIREFOX_DIR=${libdir}/firefox
}

FILES:${PN} += "${libdir}/firefox ${datadir}"

# It patches the system Firefox; recommend rather than require a browser build.
RDEPENDS:${PN} += "firefox"
