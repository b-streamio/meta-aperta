# phoc aborts at start without the org.gnome.mutter.keybindings schema
# (mutter-gsettings, the schemas only) and without the XKB data to build
# its keymap (xkeyboard-config); meta-wayland's recipe lists neither
RDEPENDS:${PN} += "mutter-gsettings xkeyboard-config"
