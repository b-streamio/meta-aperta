# phosh needs mm-glib (ModemManager >= 1.24) since 0.54, meta-wayland's
# recipe does not list it
DEPENDS += "modemmanager"
