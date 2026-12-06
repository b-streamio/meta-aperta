SUMMARY = "GSettings schemas of GNOME Shell, without the shell"
DESCRIPTION = "org.gnome.shell.gschema.xml of GNOME Shell, what Debian ships \
as gnome-shell-common: phosh reads its keybindings (org.gnome.shell.keybindings) \
and aborts without them. The gnome-shell of meta-gnome is older than the 49 \
phosh needs, and would build gjs and mozjs for one file."
HOMEPAGE = "https://gitlab.gnome.org/GNOME/gnome-shell"
LICENSE = "GPL-2.0-or-later"
LIC_FILES_CHKSUM = "file://COPYING;md5=b234ee4d69f5fce4486a80fdaf4a4263"

PV = "49.10"

SRC_URI = "https://download.gnome.org/sources/gnome-shell/${@oe.utils.trim_version('${PV}', 1)}/gnome-shell-${PV}.tar.xz"
SRC_URI[sha256sum] = "bf75c2d07063b14c08489ddf98b425436af555b93244a7dbc4941b6e7843fc1e"

S = "${UNPACKDIR}/gnome-shell-${PV}"

inherit gsettings allarch

# The same file as gnome-shell-gsettings
RCONFLICTS:${PN} = "gnome-shell-gsettings"

# What meson fills in: the gettext domain, and empty dash and app grid
# defaults (phosh keeps its favorites in its own schema)
do_install() {
    install -D -m 0644 ${S}/data/org.gnome.shell.gschema.xml.in \
        ${D}${datadir}/glib-2.0/schemas/org.gnome.shell.gschema.xml
    sed -i -e 's|@GETTEXT_PACKAGE@|gnome-shell|g' -e 's|@DASH_APPS@|[]|' \
        -e 's|@APP_GRID_APPS@|[]|' ${D}${datadir}/glib-2.0/schemas/org.gnome.shell.gschema.xml
}

FILES:${PN} = "${datadir}/glib-2.0/schemas"
