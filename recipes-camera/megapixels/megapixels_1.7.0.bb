SUMMARY = "GTK camera application for mobile Linux (libcamera/V4L2)"
HOMEPAGE = "https://gitlab.com/megapixels-org/Megapixels"
LICENSE = "GPL-3.0-or-later"
# Standard verbatim GPLv3 md5. If fetch reports a mismatch, bitbake prints the
# correct value — paste it here.
LIC_FILES_CHKSUM = "file://COPYING;md5=d32239bcb673463ab874e80d47fae504"

# This is the GTK3 1.x line. For the 2.x rewrite (libcamera, GTK4) bump PV and
# swap gtk+3/libhandy for gtk4/libadwaita + libcamera.
DEPENDS = " \
    gtk+3 \
    libhandy \
    tiff \
    zbar \
    v4l-utils \
"

inherit meson pkgconfig

SRC_URI = "git://gitlab.com/megapixels-org/Megapixels.git;protocol=https;branch=master"
# PIN: replace AUTOREV with the git revision of tag ${PV}
SRCREV = "${AUTOREV}"
PV = "1.7.0"
S = "${WORKDIR}/git"

# Camera tuning is per-sensor: ships config under /usr/share/megapixels; the
# per-device .ini must match the board's sensor (device enablement, not here).
FILES:${PN} += "${datadir}"
