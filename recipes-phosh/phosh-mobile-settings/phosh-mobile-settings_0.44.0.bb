SUMMARY = "Settings application for the Phosh mobile shell"
HOMEPAGE = "https://gitlab.gnome.org/guidog/phosh-mobile-settings"
LICENSE = "GPL-3.0-or-later"
# Standard verbatim GPLv3 md5. If fetch reports a mismatch, bitbake prints the
# correct value — paste it here.
LIC_FILES_CHKSUM = "file://COPYING;md5=d32239bcb673463ab874e80d47fae504"

DEPENDS = " \
    glib-2.0 \
    gtk4 \
    libadwaita \
    feedbackd \
    gsettings-desktop-schemas \
    libgudev \
"

inherit meson pkgconfig gettext gsettings gobject-introspection

SRC_URI = "gitsm://gitlab.gnome.org/guidog/phosh-mobile-settings.git;protocol=https;branch=main"
# PIN: replace AUTOREV with the git revision of tag v${PV}
SRCREV = "${AUTOREV}"
PV = "0.44.0"
S = "${WORKDIR}/git"

FILES:${PN} += "${datadir}"
