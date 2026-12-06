SUMMARY = "Aperta smart TV / projector: a kiosk app or Phosh, media, Android apps"
LICENSE = "MIT"

inherit packagegroup

# With APERTA_KIOSK_APP (conf/layer.conf) the TV boots straight into that
# app, fullscreen under cage (cage-kiosk). Without, into the Phosh shell of
# the handhelds, where Android apps (a4l) installed from an app store sit
# beside the others.
RDEPENDS:${PN} = " \
    ${APERTA_PACKAGEGROUPS_COMMON} \
    packagegroup-aperta-media \
    ${@'cage-kiosk' if d.getVar('APERTA_KIOSK_APP') else 'packagegroup-aperta-handheld'} \
"
