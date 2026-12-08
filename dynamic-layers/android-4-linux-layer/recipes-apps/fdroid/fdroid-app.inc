# An app of f-droid.org, as F-Droid built and signed it: the F-Droid client
# then updates it from there. The recipe sets, from the repository's
# index-v2.json (https://f-droid.org/repo/index-v2.json):
#   FDROID_APK      the APK, or FDROID_APK:aarch64 and FDROID_APK:x86-64
#                   where the repository has one per architecture
#   SRC_URI[aarch64.sha256sum], SRC_URI[x86-64.sha256sum]
#                   the APK of each architecture: the same one for both
#                   where the APK has them all
#   FDROID_ICON     the app's icon in the repository, SRC_URI[icon.sha256sum]
# and APK_PACKAGE, APK_NAME and APK_CATEGORIES of apk-package.

FDROID_REPO = "https://f-droid.org/repo"
FDROID_ARCH = "${@d.getVar('TARGET_ARCH').replace('_', '-')}"

SRC_URI = " \
    ${FDROID_REPO}/${FDROID_APK};name=${FDROID_ARCH} \
    ${FDROID_REPO}/${FDROID_ICON};name=icon;downloadfilename=${APK_PACKAGE}-icon-${PV}.png \
"
COMPATIBLE_HOST = "(aarch64|x86_64).*-linux"

inherit apk-package

# The icon in the APK is often an adaptive (XML) one: the repository's PNG
# goes into the theme, in the directory of hicolor (index.theme) for its size:
# NxN, or (N/2)x(N/2)@2 (144 is 72x72@2)
FDROID_ICON_SIZES = "16 22 24 32 36 48 64 72 96 128 192 256 512"
do_install[postfuncs] += "fdroid_app_icon"
python fdroid_app_icon() {
    import os, shutil, struct
    pkg = d.getVar('APK_PACKAGE')
    src = os.path.join(d.getVar('UNPACKDIR'), '%s-icon-%s.png' % (pkg, d.getVar('PV')))
    with open(src, 'rb') as f:
        head = f.read(24)
    if head[:8] != b'\x89PNG\r\n\x1a\n':
        bb.fatal('%s: %s is not a PNG' % (d.getVar('PN'), d.getVar('FDROID_ICON')))
    size = struct.unpack('>I', head[16:20])[0]
    sizes = [int(s) for s in d.getVar('FDROID_ICON_SIZES').split()]
    if size in sizes:
        subdir = '%dx%d' % (size, size)
    elif size % 2 == 0 and size // 2 in sizes:
        subdir = '%dx%d@2' % (size // 2, size // 2)
    else:
        bb.fatal('%s: icon of %dx%d, not a size of hicolor' % (d.getVar('PN'), size, size))
    dest = d.getVar('D') + d.getVar('datadir') + '/icons/hicolor/%s/apps' % subdir
    os.makedirs(dest, exist_ok=True)
    shutil.copyfile(src, os.path.join(dest, pkg + '.png'))
}
