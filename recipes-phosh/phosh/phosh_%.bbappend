# phosh needs mm-glib (ModemManager >= 1.24) since 0.54, meta-wayland's
# recipe does not list it
DEPENDS += "modemmanager"

# phosh aborts at start without the gnome-settings-daemon schemas, and its
# gnome-session wants the gsd daemons
RDEPENDS:${PN} += "gnome-settings-daemon"

# phosh aborts at start without org.gnome.shell.keybindings, of GNOME Shell 49
RDEPENDS:${PN} += "gnome-shell-schemas"

# phosh and its keyboard draw SVG icons: the gdk-pixbuf loader of librsvg
RDEPENDS:${PN} += "librsvg-gtk"
