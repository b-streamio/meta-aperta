SUMMARY = "Organic Maps, offline maps and navigation from OpenStreetMap"
DESCRIPTION = "Get reliable offline maps with GPS navigation for hiking, cycling, and travel. \
The APK of f-droid.org, as built and signed there: the \
F-Droid client updates it from the same repository."
HOMEPAGE = "https://organicmaps.app/"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/Apache-2.0;md5=89aea4e17d99a7cacdbeed46a0096b10"

PV = "2026.12.02.5"

FDROID_APK = "app.organicmaps_26120205.apk"
SRC_URI[aarch64.sha256sum] = "87c274574c7428bd7e6c8b9fe5d47645f9b877a00621570146e0f692b1ec20e1"
SRC_URI[x86-64.sha256sum] = "87c274574c7428bd7e6c8b9fe5d47645f9b877a00621570146e0f692b1ec20e1"
FDROID_ICON = "app.organicmaps/en-US/icon_dE7f4P95-uKZwu7cI89Q0xSi_-gvU4DD-XnLoDG9RLg=.png"
SRC_URI[icon.sha256sum] = "744edfe0ff79fae299c2eedc23cf50d314a2ffe82f5380c3f979cba031bd44b8"

APK_PACKAGE = "app.organicmaps"
APK_NAME = "Organic Maps"
APK_CATEGORIES = "Utility;Maps;"

require fdroid-app.inc
