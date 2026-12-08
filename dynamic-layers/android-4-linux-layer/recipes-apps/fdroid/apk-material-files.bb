SUMMARY = "Material Files, a file manager"
DESCRIPTION = "Open source Material Design file manager. \
The APK of f-droid.org, as built and signed there: the \
F-Droid client updates it from the same repository."
HOMEPAGE = "https://github.com/zhanghai/MaterialFiles"
LICENSE = "GPL-3.0-or-later"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/GPL-3.0-or-later;md5=1c76c4cc354acaac30ed4d5eefea7245"

PV = "1.7.5"

FDROID_APK = "me.zhanghai.android.files_40.apk"
SRC_URI[aarch64.sha256sum] = "2fe900bf43d725b655008d438f5ca46d0da0f301e3784403b5b96c3fc2df6e8a"
SRC_URI[x86-64.sha256sum] = "2fe900bf43d725b655008d438f5ca46d0da0f301e3784403b5b96c3fc2df6e8a"
FDROID_ICON = "me.zhanghai.android.files/en-US/icon_BFY8kIAZkrB0kKwXt1uVDgghMociormUlcOIedEh2mA=.png"
SRC_URI[icon.sha256sum] = "04563c90801992b07490ac17b75b950e0821328722a2b99495c38879d121da60"

APK_PACKAGE = "me.zhanghai.android.files"
APK_NAME = "Files"
APK_CATEGORIES = "System;FileManager;"

require fdroid-app.inc
