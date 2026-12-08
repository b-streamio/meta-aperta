SUMMARY = "Librera Reader, a reader of e-books and PDF"
DESCRIPTION = "Book and PDF reader. \
The APK of f-droid.org, as built and signed there: the \
F-Droid client updates it from the same repository."
HOMEPAGE = "https://librera.mobi/"
LICENSE = "GPL-3.0-or-later"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/GPL-3.0-or-later;md5=1c76c4cc354acaac30ed4d5eefea7245"

PV = "10.2.31"

FDROID_APK = "com.foobnix.pro.pdf.reader_7827.apk"
SRC_URI[aarch64.sha256sum] = "e85d07cc87a3a8991f4c805746fc4a064957eb5727c6ad20be82fe1258d8acb9"
SRC_URI[x86-64.sha256sum] = "e85d07cc87a3a8991f4c805746fc4a064957eb5727c6ad20be82fe1258d8acb9"
FDROID_ICON = "com.foobnix.pro.pdf.reader/en-US/icon_y15Jxhzp6YrmjLC-wtc27B6XLTcArf7yK-2WlpNaoe0=.png"
SRC_URI[icon.sha256sum] = "cb5e49c61ce9e98ae68cb0bec2d736ec1e972d3700adfef22bed9696935aa1ed"

APK_PACKAGE = "com.foobnix.pro.pdf.reader"
APK_NAME = "Librera"
APK_CATEGORIES = "Office;Viewer;"

require fdroid-app.inc
