SUMMARY = "VLC, the video and music player"
DESCRIPTION = "The best video and music player. Fast and just works, plays any file. \
The APK of f-droid.org, as built and signed there: the \
F-Droid client updates it from the same repository."
HOMEPAGE = "https://www.videolan.org/vlc/download-android.html"
LICENSE = "GPL-3.0-only"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/GPL-3.0-only;md5=c79ff39f19dfec6d293b95dea7b07891"

PV = "3.7.2"

FDROID_APK:aarch64 = "org.videolan.vlc_13070206.apk"
FDROID_APK:x86-64 = "org.videolan.vlc_13070208.apk"
SRC_URI[aarch64.sha256sum] = "e748c3e0bb9ec447f3e49f71d5c73e0b48c2c0309faa7fb79806d3afb5601b66"
SRC_URI[x86-64.sha256sum] = "727693d59c4d678c046386812a103209a25423460c9d22e38e12460f12402ab6"
FDROID_ICON = "org.videolan.vlc/en-US/icon_yAfSvPRJukZzMMfUzvbYqwaD1XmHXNtiPBtuPVHW-6s=.png"
SRC_URI[icon.sha256sum] = "c807d2bcf449ba467330c7d4cef6d8ab0683d579875cdb623c1b6e3d51d6fbab"

APK_PACKAGE = "org.videolan.vlc"
APK_NAME = "VLC"
APK_CATEGORIES = "AudioVideo;Player;"

require fdroid-app.inc
