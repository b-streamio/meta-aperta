SUMMARY = "Aurora Store, an open source client of Google Play"
DESCRIPTION = "Installs apps from Google Play through a4l's PackageInstaller, \
which lists them in the shell. Google Play offers an app only for a device \
it supports: pick a device profile in Aurora's Spoof manager."
HOMEPAGE = "https://auroraoss.com/aurora-store"
LICENSE = "GPL-3.0-only"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/GPL-3.0-only;md5=c79ff39f19dfec6d293b95dea7b07891"

PV = "4.8.5"

# The project's own release (auroraoss.com, signed by AuroraOSS)
SRC_URI = "https://auroraoss.com/downloads/AuroraStore/Release/AuroraStore-${PV}.apk"
SRC_URI[sha256sum] = "8de3fee45516ceff15564606adc63e1032c9460c49521aa0c2fee9065d0424a1"

APK_PACKAGE = "com.aurora.store"
APK_NAME = "Aurora Store"
APK_ICON = "res/Gc.png"
APK_CATEGORIES = "System;PackageManager;"

inherit apk-package
