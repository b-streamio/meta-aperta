SUMMARY = "Aperta smart phone: Phosh, telephony, SMS/MMS, Android apps"
LICENSE = "MIT"

inherit packagegroup

RDEPENDS:${PN} = " \
    ${APERTA_PACKAGEGROUPS_COMMON} \
    packagegroup-aperta-handheld \
    calls \
    callaudiod \
    chatty \
    mmsd-tng \
    modemmanager \
"

# Device-dependent: Quectel EG25 modem, PinePhone-class camera.
RRECOMMENDS:${PN} = "eg25-manager megapixels"
