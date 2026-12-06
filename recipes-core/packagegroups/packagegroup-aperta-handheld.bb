SUMMARY = "Phosh touch shell shared by Aperta phones, tablets and TVs"
LICENSE = "MIT"

inherit packagegroup

# phosh, phoc, squeekboard, feedbackd, gmobile come from meta-wayland;
# phosh-launcher starts the session at boot.
RDEPENDS:${PN} = " \
    phosh \
    phosh-launcher \
    phoc \
    squeekboard \
    feedbackd \
    gmobile \
    phosh-mobile-settings \
"

# Extras that need other layers. The browser follows meta-browser; anything
# else (e.g. iio-sensor-proxy for auto-rotation, meta-luneos) goes in
# APERTA_HANDHELD_EXTRA from local.conf.
APERTA_HANDHELD_EXTRA ?= ""
RDEPENDS:${PN} += " \
    ${@bb.utils.contains('BBFILE_COLLECTIONS', 'browser-layer', 'firefox mobile-config-firefox', '', d)} \
    ${APERTA_HANDHELD_EXTRA} \
"
