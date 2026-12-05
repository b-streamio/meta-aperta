SUMMARY = "Messaging application for mobile: SMS, MMS, XMPP and Matrix"
HOMEPAGE = "https://gitlab.gnome.org/World/Chatty"
LICENSE = "GPL-3.0-or-later"
# Standard verbatim GPLv3 md5. If fetch reports a mismatch, bitbake prints the
# correct value — paste it here.
LIC_FILES_CHKSUM = "file://COPYING;md5=d32239bcb673463ab874e80d47fae504"

DEPENDS = " \
    glib-2.0 \
    gtk4 \
    libadwaita \
    libgcrypt \
    feedbackd \
    evolution-data-server \
    folks \
    libphonenumber \
    modemmanager \
"

# libcmatrix and other submodules are pulled in via gitsm
inherit meson pkgconfig gettext gsettings gobject-introspection

SRC_URI = "gitsm://gitlab.gnome.org/World/Chatty.git;protocol=https;branch=main"
# PIN: replace AUTOREV with the git revision of tag v${PV} for reproducible builds
SRCREV = "${AUTOREV}"
PV = "0.8.6"
S = "${WORKDIR}/git"

FILES:${PN} += "${datadir}"

RDEPENDS:${PN} += "mmsd-tng"
