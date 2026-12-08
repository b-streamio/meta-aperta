SUMMARY = "F-Droid, the app store of free and open source Android apps"
DESCRIPTION = "The app store that respects freedom and privacy. \
The APK of f-droid.org, as built and signed there: the \
F-Droid client updates it from the same repository."
HOMEPAGE = "https://f-droid.org"
LICENSE = "GPL-3.0-or-later"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/GPL-3.0-or-later;md5=1c76c4cc354acaac30ed4d5eefea7245"

PV = "2.0.3"

FDROID_APK = "org.fdroid.fdroid_2000053.apk"
SRC_URI[aarch64.sha256sum] = "dac55a0d17b1edf7e7286b48cfbd70c7c52fbb32a00af062c68830a437c47959"
SRC_URI[x86-64.sha256sum] = "dac55a0d17b1edf7e7286b48cfbd70c7c52fbb32a00af062c68830a437c47959"
FDROID_ICON = "org.fdroid.fdroid/en-US/icon_0slNR8J9edqDZDoyWABFZrqQONU9EyiNVwM6B3Jui_Q=.png"
SRC_URI[icon.sha256sum] = "d2c94d47c27d79da83643a3258004566ba9038d53d13288d57033a07726e8bf4"

APK_PACKAGE = "org.fdroid.fdroid"
APK_NAME = "F-Droid"
APK_CATEGORIES = "System;PackageManager;"

require fdroid-app.inc
