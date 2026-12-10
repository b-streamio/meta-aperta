require ../a4l-compat.inc

# a4l-run starts one instance of an app (the shell starts it again at each
# tap), each in a sandbox of its own. a4l-run is beside the runtime (S), in
# UNPACKDIR.
FILESEXTRAPATHS:prepend := "${THISDIR}/a4l-aosp-runtime:"
SRC_URI += " \
    file://0001-a4l-run-one-instance-of-an-app.patch;patchdir=.. \
    file://0002-a4l-run-each-installed-app-in-a-sandbox-of-its-own.patch;patchdir=.. \
    file://0003-a4l-run-a-second-launch-raises-the-running-app.patch;patchdir=.. \
    file://a4l-sandbox \
"
RDEPENDS:${PN} += "util-linux-flock bubblewrap coreutils"

# The app stores, which write the apps (F-Droid), by package name: each app
# runs in a sandbox of its own (a4l-sandbox), and only these write the others.
# With apk-aurora-store, add com.aurora.store.
APERTA_A4L_INSTALLERS ?= "org.fdroid.fdroid"

do_install:append() {
    install -D -m 0755 ${UNPACKDIR}/a4l-sandbox ${D}${bindir}/a4l-sandbox
    sed -i 's|@INSTALLERS@|${APERTA_A4L_INSTALLERS}|' ${D}${bindir}/a4l-sandbox
}

# The symbol fonts a4l's fonts.xml falls back to (a4l patch 0014): core, as
# the faces it names are
A4L_FONTS_CORE:append = " NotoSansSymbols-Regular-Subsetted.ttf NotoSansSymbols-Regular-Subsetted2.ttf"

# The tarball, its bionic layout header and dex2oat, from the runtime builder
APERTA_A4L_RUNTIME_UNPACK = "tarball offsets dex2oat"
require ../a4l-runtime-built.inc

# dex2oat compiles an app ahead of time on the device (a4l-aot), against the
# boot image of this runtime. A package of its own: without it apps run as
# before, interpreted and JIT-compiled.
do_install:append() {
    if [ -f ${UNPACKDIR}/dex2oat64 ]; then
        install -D -m 0755 ${UNPACKDIR}/dex2oat64 ${D}${A4L_RUNTIME_DIR}/art/bin/dex2oat64
    fi
}
PACKAGES =+ "${PN}-dex2oat"
FILES:${PN}-dex2oat = "${A4L_RUNTIME_DIR}/art/bin/dex2oat64"
# A glibc program (AOSP's linux_glibc target), unlike the bionic rest of the
# runtime. EXCLUDE_FROM_SHLIBS turns the recipe's automatic library
# dependencies off, so they are named here.
RDEPENDS:${PN}-dex2oat = "${PN} glibc libgcc"
ALLOW_EMPTY:${PN}-dex2oat = "1"

# The WebView engine extracted beside its APK (apk-libs)
inherit apk-libs
INSANE_SKIP:${PN}-webview += "file-rdeps ldflags dev-so already-stripped textrel libdir"
SKIP_FILEDEPS:${PN}-webview = "1"
do_install[postfuncs] += "aperta_webview_libs"
python aperta_webview_libs() {
    import os
    webview = d.getVar('D') + d.getVar('A4L_RUNTIME_DIR') + '/webview'
    if os.path.isfile(webview + '/webview.apk'):
        apk_extract_libs(webview + '/webview.apk', webview, d.getVar('APERTA_A4L_ABI'))
}
