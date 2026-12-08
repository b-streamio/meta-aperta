SUMMARY = "NewPipe, a YouTube client without Google Play services"
DESCRIPTION = "Lightweight YouTube frontend. \
The APK of f-droid.org, as built and signed there: the \
F-Droid client updates it from the same repository."
HOMEPAGE = "https://newpipe.net"
LICENSE = "GPL-3.0-or-later"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/GPL-3.0-or-later;md5=1c76c4cc354acaac30ed4d5eefea7245"

PV = "0.29.3"

FDROID_APK = "org.schabi.newpipe_1017.apk"
SRC_URI[aarch64.sha256sum] = "576228432fd261ab3d34b30ea9d5a23b3d53022e18c98f5b5e2e18b885988f05"
SRC_URI[x86-64.sha256sum] = "576228432fd261ab3d34b30ea9d5a23b3d53022e18c98f5b5e2e18b885988f05"
FDROID_ICON = "org.schabi.newpipe/en-US/icon_OHy4y1W-fJCNhHHOBCM9V_cxZNJJgbcNkB-x7UDTY9Q=.png"
SRC_URI[icon.sha256sum] = "387cb8cb55be7c908d8471ce04233d57f73164d24981b70d901fb1ed40d363d4"

APK_PACKAGE = "org.schabi.newpipe"
APK_NAME = "NewPipe"
APK_CATEGORIES = "AudioVideo;Video;Network;"

require fdroid-app.inc
