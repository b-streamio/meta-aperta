SUMMARY = "F-Droid and a set of free and open source Android apps"
DESCRIPTION = "The F-Droid client, with apps for video, the web, maps, books, \
files, media and messaging, all without Google Play services. An image with \
Android apps adds it with IMAGE_INSTALL:append = \" packagegroup-aperta-fdroid-apps\"."
LICENSE = "MIT"

# The apps' APKs are per architecture, and for aarch64 and x86_64 only
PACKAGE_ARCH = "${TUNE_PKGARCH}"
COMPATIBLE_HOST = "(aarch64|x86_64).*-linux"

inherit packagegroup

RDEPENDS:${PN} = " \
    apk-fdroid \
    apk-newpipe \
    apk-privacy-browser \
    apk-organic-maps \
    apk-librera \
    apk-material-files \
    apk-vlc \
    apk-element \
"
