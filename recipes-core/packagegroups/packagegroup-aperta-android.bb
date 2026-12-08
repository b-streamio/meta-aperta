SUMMARY = "Native Android apps through the a4l compatibility layer"
DESCRIPTION = "Pulls in packagegroup-a4l from meta-android-4-linux \
(https://github.com/android-4-linux/a4l). Empty until that layer is in \
bblayers.conf and A4L_AOSP_RUNTIME_DIR names the staged runtime; see \
APERTA_ANDROID in conf/layer.conf."
LICENSE = "MIT"

inherit packagegroup

# packagegroup-a4l and its runtime are architecture-specific.
PACKAGE_ARCH = "${TUNE_PKGARCH}"

RDEPENDS:${PN} = "${APERTA_ANDROID}"

# With a4l, the compiler of apps ahead of time and the app store: F-Droid
# installs free apps, some of which come with it. More apps: IMAGE_INSTALL.
RDEPENDS:${PN} += "${@'a4l-aot packagegroup-aperta-fdroid-apps' if d.getVar('APERTA_ANDROID') else ''}"
