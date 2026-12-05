SUMMARY = "10-foot kiosk launcher: runs one fullscreen app under the cage compositor"
DESCRIPTION = "Aperta glue: a systemd service that boots straight into a single \
fullscreen Wayland application under the cage kiosk compositor, for TV, projector \
and car head-unit targets. The launched app is set in /etc/default/cage-kiosk \
(default: kodi)."
HOMEPAGE = "https://codeberg.org/anis/meta-aperta"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

SRC_URI = " \
    file://cage-kiosk.service \
    file://cage-kiosk.env \
"

inherit systemd allarch

RDEPENDS:${PN} = "cage"

SYSTEMD_SERVICE:${PN} = "cage-kiosk.service"
SYSTEMD_AUTO_ENABLE = "enable"

# NOTE: on walnascar (Yocto 5.2) file:// sources unpack to ${UNPACKDIR};
# on scarthgap they unpack to ${WORKDIR}. Adjust if your release complains.
do_install() {
    install -d ${D}${systemd_system_unitdir}
    install -m 0644 ${WORKDIR}/cage-kiosk.service ${D}${systemd_system_unitdir}/

    install -d ${D}${sysconfdir}/default
    install -m 0644 ${WORKDIR}/cage-kiosk.env ${D}${sysconfdir}/default/cage-kiosk
}

FILES:${PN} += "${systemd_system_unitdir} ${sysconfdir}/default/cage-kiosk"
CONFFILES:${PN} = "${sysconfdir}/default/cage-kiosk"
