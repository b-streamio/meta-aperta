SUMMARY = "Element Classic, a Matrix client"
DESCRIPTION = "Previous generation Element. \
The APK of f-droid.org, as built and signed there: the \
F-Droid client updates it from the same repository."
HOMEPAGE = "https://element.io/"
LICENSE = "AGPL-3.0-or-later"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/AGPL-3.0-or-later;md5=a4af3f9f0c0fc9de318e4df46665906e"

PV = "1.6.62"

FDROID_APK:aarch64 = "im.vector.app_40106622.apk"
FDROID_APK:x86-64 = "im.vector.app_40106624.apk"
SRC_URI[aarch64.sha256sum] = "ff73751599211c709c1e691d1a2b7412df0bab979ffbe8ff0d4b7f31c6a444c9"
SRC_URI[x86-64.sha256sum] = "6ce8ee6c3a5a76ab2928f3f3b6e3934c352a3fd6bf76b7ff3dc291c6cbd928de"
FDROID_ICON = "im.vector.app/en-US/icon_3Lck8RKnv8uMRsiOs3GqWqo65YjijRzVA8EchS_gDoo=.png"
SRC_URI[icon.sha256sum] = "dcb724f112a7bfcb8c46c88eb371aa5aaa3ae588e28d1cd503c11c852fe00e8a"

APK_PACKAGE = "im.vector.app"
APK_NAME = "Element"
APK_CATEGORIES = "Network;Chat;InstantMessaging;"

require fdroid-app.inc
