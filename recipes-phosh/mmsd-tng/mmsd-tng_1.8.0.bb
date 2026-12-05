SUMMARY = "Multimedia Messaging Service daemon (modern fork, mmsd-tng)"
HOMEPAGE = "https://gitlab.com/kop316/mmsd"
LICENSE = "GPL-2.0-or-later"
# Standard verbatim GPLv2 md5. If fetch reports a mismatch, bitbake prints the
# correct value — paste it here.
LIC_FILES_CHKSUM = "file://COPYING;md5=b234ee4d69f5fce4486a80fdaf4a4263"

DEPENDS = " \
    glib-2.0 \
    libsoup-3.0 \
"

inherit meson pkgconfig

SRC_URI = "git://gitlab.com/kop316/mmsd.git;protocol=https;branch=master"
# PIN: replace AUTOREV with the git revision of tag ${PV}
SRCREV = "${AUTOREV}"
PV = "1.8.0"
S = "${WORKDIR}/git"

# D-Bus activated service
FILES:${PN} += "${datadir}/dbus-1 ${systemd_user_unitdir}"
