SUMMARY = "10-foot kiosk launcher: runs one fullscreen app under the cage compositor"
DESCRIPTION = "Aperta glue: a systemd service that boots straight into a single \
fullscreen Wayland application under the cage kiosk compositor, for TV, projector \
and car head-unit targets. The launched app is set in /etc/default/cage-kiosk, \
from APERTA_KIOSK_APP (default: kodi)."
HOMEPAGE = "https://codeberg.org/anis/meta-aperta"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

S = "${UNPACKDIR}"

SRC_URI = " \
    file://cage-kiosk.service \
    file://cage-kiosk.env \
"

inherit systemd allarch

RDEPENDS:${PN} = "cage"

# KIOSK_APP of /etc/default/cage-kiosk: APERTA_KIOSK_APP (conf/layer.conf), or
# kodi when it is empty. A | or & in it needs a backslash (sed).
CAGE_KIOSK_APP = "${@d.getVar('APERTA_KIOSK_APP') or 'kodi'}"

SYSTEMD_SERVICE:${PN} = "cage-kiosk.service"
SYSTEMD_AUTO_ENABLE = "enable"

do_install() {
    install -d ${D}${systemd_system_unitdir}
    install -m 0644 ${UNPACKDIR}/cage-kiosk.service ${D}${systemd_system_unitdir}/

    install -d ${D}${sysconfdir}/default
    sed -e 's|@KIOSK_APP@|${CAGE_KIOSK_APP}|' ${UNPACKDIR}/cage-kiosk.env \
        > ${D}${sysconfdir}/default/cage-kiosk
    chmod 0644 ${D}${sysconfdir}/default/cage-kiosk
}

FILES:${PN} += "${systemd_system_unitdir} ${sysconfdir}/default/cage-kiosk"
CONFFILES:${PN} = "${sysconfdir}/default/cage-kiosk"
