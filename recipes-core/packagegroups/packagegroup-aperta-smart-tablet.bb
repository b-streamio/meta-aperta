SUMMARY = "Aperta smart tablet: Phosh without a modem, Android apps"
LICENSE = "MIT"

inherit packagegroup

RDEPENDS:${PN} = " \
    ${APERTA_PACKAGEGROUPS_COMMON} \
    packagegroup-aperta-handheld \
"

RRECOMMENDS:${PN} = "megapixels"
