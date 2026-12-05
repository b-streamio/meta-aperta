# Shared body of every Aperta image. An image recipe only declares its form
# factor (and, optionally, its free space), then requires this file:
#
#     APERTA_FORM_FACTOR = "smart-tv"
#     require aperta-image.inc

SUMMARY = "Aperta reference image: ${APERTA_FORM_FACTOR}"
LICENSE = "MIT"

inherit core-image features_check

IMAGE_FEATURES += "ssh-server-openssh splash"

IMAGE_INSTALL += " \
    packagegroup-aperta-${APERTA_FORM_FACTOR} \
    packagegroup-base-wifi \
"

# Wayland sessions (X11 libraries only, no X server). a4l additionally needs
# Vulkan for its zero-copy present path.
# See conf/distro/include/aperta-features.inc for a drop-in.
REQUIRED_DISTRO_FEATURES = " \
    wayland opengl pam polkit \
    ${@'vulkan' if d.getVar('APERTA_ANDROID') else ''} \
"

# Room for apps: APKs, their data and ART's compiled code live in /home.
IMAGE_ROOTFS_EXTRA_SPACE ?= "1048576"
