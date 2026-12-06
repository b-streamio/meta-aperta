FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# phoc 0.54 builds against this wlroots (meta-wayland disables its embedded
# one) and needs the patch it applies there: without it the phosh home bar
# (height 0, not anchored top and bottom) is a protocol error and phosh exits
SRC_URI += "file://0001-Revert-layer-shell-error-on-0-dimension-without-anch.patch"
