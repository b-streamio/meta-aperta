SUMMARY = "Starts the Phosh touch shell at boot on the first virtual console"
DESCRIPTION = "Aperta glue: phosh installs no system service of its own. This \
starts phosh-session (phoc, gnome-session, phosh) on tty1 as APERTA_USER, a \
user created here, for the smart TV, phone and tablet products."
HOMEPAGE = "https://codeberg.org/anis/meta-aperta"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

S = "${UNPACKDIR}"

SRC_URI = " \
    file://phosh.service.in \
    file://phosh-launcher.tmpfiles.in \
    file://90_phosh-launcher.gschema.override \
"

inherit systemd useradd gsettings allarch

# The session user: not root, and without a password. pam_unix refuses an
# empty password, so Phosh does not lock the screen (gschema override)
APERTA_USER ?= "aperta"

USERADD_PACKAGES = "${PN}"
USERADD_PARAM:${PN} = "-U -m -d /home/${APERTA_USER} -s /bin/sh -G video,audio,input,users \
    -p '' ${APERTA_USER}"

RDEPENDS:${PN} = "phosh"

SYSTEMD_SERVICE:${PN} = "phosh.service"
SYSTEMD_AUTO_ENABLE = "enable"

do_install() {
    install -d ${D}${systemd_system_unitdir} ${D}${nonarch_libdir}/tmpfiles.d
    install -D -m 0644 ${UNPACKDIR}/90_phosh-launcher.gschema.override \
        ${D}${datadir}/glib-2.0/schemas/90_phosh-launcher.gschema.override
    sed -e 's|@USER@|${APERTA_USER}|g' -e 's|@BINDIR@|${bindir}|g' \
        ${UNPACKDIR}/phosh.service.in > ${D}${systemd_system_unitdir}/phosh.service
    sed -e 's|@USER@|${APERTA_USER}|g' \
        ${UNPACKDIR}/phosh-launcher.tmpfiles.in > ${D}${nonarch_libdir}/tmpfiles.d/phosh-launcher.conf
    chmod 0644 ${D}${systemd_system_unitdir}/phosh.service ${D}${nonarch_libdir}/tmpfiles.d/phosh-launcher.conf
}

FILES:${PN} += "${systemd_system_unitdir} ${nonarch_libdir}/tmpfiles.d ${datadir}/glib-2.0/schemas"
