SUMMARY = "Privacy Browser, a web browser on the system WebView"
DESCRIPTION = "A web browser that respects your privacy. \
The APK of f-droid.org, as built and signed there: the \
F-Droid client updates it from the same repository."
HOMEPAGE = "https://www.stoutner.com/privacy-browser-android/"
LICENSE = "GPL-3.0-or-later"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/GPL-3.0-or-later;md5=1c76c4cc354acaac30ed4d5eefea7245"

PV = "3.20.1"

FDROID_APK = "com.stoutner.privacybrowser.standard_81.apk"
SRC_URI[aarch64.sha256sum] = "209e0670cb44a959dd628737eaa5b8df05bfb605e4706de49ea2b72684cf72e3"
SRC_URI[x86-64.sha256sum] = "209e0670cb44a959dd628737eaa5b8df05bfb605e4706de49ea2b72684cf72e3"
FDROID_ICON = "com.stoutner.privacybrowser.standard/en-US/icon_TcuCM76vKQN0yOL--Q5nb5tVhvCxqsomSWiIn8jfgm0=.png"
SRC_URI[icon.sha256sum] = "4dcb8233beaf290374c8e2fef90e676f9b5586f0b1aaca264968889fc8df826d"

APK_PACKAGE = "com.stoutner.privacybrowser.standard"
APK_NAME = "Privacy Browser"
APK_CATEGORIES = "Network;WebBrowser;"

require fdroid-app.inc
