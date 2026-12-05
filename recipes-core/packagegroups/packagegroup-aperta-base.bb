SUMMARY = "Services shared by every Aperta form factor"
LICENSE = "MIT"

inherit packagegroup

RDEPENDS:${PN} = " \
    networkmanager \
    bluez5 \
    pulseaudio \
    pulseaudio-server \
"
