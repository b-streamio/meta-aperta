SUMMARY = "Aperta smart car / IVI head unit: kiosk, CAN, GNSS, hands-free, Android apps"
LICENSE = "MIT"

inherit packagegroup

# a4l builds its automotive profile (Car App Library host, vehicle
# properties) by default, so Android Automotive apps run in the kiosk.
RDEPENDS:${PN} = " \
    ${APERTA_PACKAGEGROUPS_COMMON} \
    packagegroup-aperta-media \
    cage-kiosk \
    can-utils \
    gpsd \
    geoclue \
    ofono \
"
