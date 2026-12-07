SUMMARY = "Compiles Android apps ahead of time for a4l"
DESCRIPTION = "a4l-aot compiles an APK with the runtime's dex2oat \
(a4l-aosp-runtime-dex2oat), what Android does when it installs an app, so \
that it starts compiled instead of interpreted. A user service runs it at \
login for the APKs of the image (APERTA_APK_DIR) and of the user, and again \
when an app store installs one; an APK is compiled again only when it, the \
boot image or a4l changed."
HOMEPAGE = "https://codeberg.org/anis/meta-aperta"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

PV = "1.0"

SRC_URI = " \
    file://a4l-aot \
    file://a4l-aot.service \
    file://a4l-aot.path \
"
S = "${UNPACKDIR}"

inherit systemd allarch

SYSTEMD_SERVICE:${PN} = "a4l-aot.service a4l-aot.path"

do_install() {
    install -D -m 0755 ${S}/a4l-aot ${D}${bindir}/a4l-aot
    sed -i -e 's|@A4L_RUNTIME_DIR@|${A4L_RUNTIME_DIR}|g' -e 's|@APKDIR@|${APERTA_APK_DIR}|g' \
        ${D}${bindir}/a4l-aot
    install -d ${D}${systemd_user_unitdir}
    for u in a4l-aot.service a4l-aot.path; do
        sed -e 's|@BINDIR@|${bindir}|g' ${S}/$u > ${D}${systemd_user_unitdir}/$u
        chmod 0644 ${D}${systemd_user_unitdir}/$u
    done
}

FILES:${PN} += "${systemd_user_unitdir}"
RDEPENDS:${PN} = "a4l a4l-aosp-runtime-dex2oat coreutils"
