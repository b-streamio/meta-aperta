SUMMARY = "Aperta smart TV / projector: fullscreen kiosk, media, Android apps"
LICENSE = "MIT"

inherit packagegroup

# cage-kiosk boots into KIOSK_APP (/etc/default/cage-kiosk): kodi (meta-kodi),
# plasma-bigscreen (meta-kde) or an Android TV app through a4l-run.
RDEPENDS:${PN} = " \
    ${APERTA_PACKAGEGROUPS_COMMON} \
    packagegroup-aperta-media \
    cage-kiosk \
"
