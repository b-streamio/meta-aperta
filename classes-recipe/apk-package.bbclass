# An Android app (APK) as a package of the image, run by a4l: what an app
# store would install, here at build time. The recipe fetches the APK with
# its checksum, the class installs it under APERTA_APK_DIR/<package>/ with a
# desktop entry (the shell lists the app) and its icon. a4l-aot compiles it
# on the device at the first login. An image adds one like any package:
# IMAGE_INSTALL:append = " apk-<app>".
#
# The recipe sets:
#   SRC_URI         the APK, with ;downloadfilename=<name>.apk if the URL
#                   does not end in one, and SRC_URI[sha256sum]
#   APK_PACKAGE     the app's Android package name, e.g. com.aurora.store
#   APK_NAME        the name the shell shows
#   APK_ICON        the launcher icon, a PNG in the APK (e.g. res/Gc.png:
#                   resource names are obfuscated, so the recipe names it),
#                   APK_ICON_SIZE its size (default 192)
#   APK_CATEGORIES  freedesktop categories of the desktop entry

APK_PACKAGE ?= ""
APK_NAME ?= "${PN}"
APK_ICON ?= ""
APK_ICON_SIZE ?= "192"
APK_CATEGORIES ?= "Utility;"

# The template of the desktop entry, beside this class
APK_PACKAGE_FILES = "${@os.path.join(os.path.dirname(bb.utils.which(d.getVar('BBPATH'), 'classes-recipe/apk-package.bbclass')), 'apk-package')}"
FILESEXTRAPATHS:prepend = "${APK_PACKAGE_FILES}:"
SRC_URI:append = " file://apk.desktop.in"

S = "${UNPACKDIR}"
INHIBIT_DEFAULT_DEPS = "1"
# the icon cache of the theme the icon goes to
inherit gtk-icon-cache
# An APK may carry native code for some architectures only
PACKAGE_ARCH = "${TUNE_PKGARCH}"

do_configure[noexec] = "1"
do_compile[noexec] = "1"

# its native libraries, extracted beside it (apk-libs)
inherit apk-libs

python () {
    if not d.getVar('APK_PACKAGE'):
        bb.fatal('%s: set APK_PACKAGE, the app\'s Android package name' % d.getVar('PN'))
}

def apk_package_file(d):
    import os
    apks = [f for f in os.listdir(d.getVar('UNPACKDIR')) if f.endswith('.apk')]
    if len(apks) != 1:
        bb.fatal('%s: expected one .apk in SRC_URI, found %s' % (d.getVar('PN'), apks or 'none'))
    return os.path.join(d.getVar('UNPACKDIR'), apks[0])

python do_install() {
    import os, shutil, zipfile
    D = d.getVar('D')
    pkg = d.getVar('APK_PACKAGE')
    apkdir = d.getVar('APERTA_APK_DIR') + '/' + pkg
    apk = apk_package_file(d)

    os.makedirs(D + apkdir, exist_ok=True)
    shutil.copyfile(apk, D + apkdir + '/base.apk')
    os.chmod(D + apkdir + '/base.apk', 0o644)
    # its native libraries beside it (lib/<abi>/): a4l loads them from here,
    # signed with the image, where IMA refuses copies in its cache
    apk_extract_libs(apk, D + apkdir, d.getVar('APERTA_A4L_ABI'))

    with open(os.path.join(d.getVar('UNPACKDIR'), 'apk.desktop.in')) as f:
        entry = f.read()
    for key, value in (('@NAME@', d.getVar('APK_NAME')), ('@APK@', apkdir + '/base.apk'),
                       ('@PACKAGE@', pkg), ('@CATEGORIES@', d.getVar('APK_CATEGORIES'))):
        entry = entry.replace(key, value)
    appdir = D + d.getVar('datadir') + '/applications'
    os.makedirs(appdir, exist_ok=True)
    with open(os.path.join(appdir, pkg + '.desktop'), 'w') as f:
        f.write(entry)

    icon = d.getVar('APK_ICON')
    if icon:
        size = d.getVar('APK_ICON_SIZE')
        icondir = D + d.getVar('datadir') + '/icons/hicolor/%sx%s/apps' % (size, size)
        os.makedirs(icondir, exist_ok=True)
        with zipfile.ZipFile(apk) as z, open(os.path.join(icondir, pkg + '.png'), 'wb') as f:
            f.write(z.read(icon))
}

FILES:${PN} = "${APERTA_APK_DIR} ${datadir}/applications ${datadir}/icons"
RDEPENDS:${PN} = "a4l-aosp-runtime"
RRECOMMENDS:${PN} = "a4l-aot"
