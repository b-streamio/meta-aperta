SUMMARY = "Manager daemon for the Quectel EG25 modem (power, GPS, audio)"
HOMEPAGE = "https://gitlab.com/mobian1/devices/eg25-manager"
LICENSE = "GPL-3.0-or-later"
# Standard verbatim GPLv3 md5. If fetch reports a mismatch, bitbake prints the
# correct value — paste it here.
LIC_FILES_CHKSUM = "file://COPYING;md5=d32239bcb673463ab874e80d47fae504"

DEPENDS = " \
    glib-2.0 \
    libgudev \
    libgpiod \
    curl \
    modemmanager \
"

inherit meson pkgconfig

SRC_URI = "git://gitlab.com/mobian1/devices/eg25-manager.git;protocol=https;branch=master"
# PIN: replace AUTOREV with the git revision of tag ${PV}
SRCREV = "${AUTOREV}"
PV = "0.5.0"
S = "${WORKDIR}/git"

# Device-specific: only install on boards that actually carry an EG25 modem
# (most PinePhone-class devices). Pulled in via RRECOMMENDS, not RDEPENDS.
FILES:${PN} += "${systemd_system_unitdir} ${nonarch_libdir}/udev"
