require ../a4l-compat.inc
S = "${UNPACKDIR}/${BB_GIT_DEFAULT_DESTSUFFIX}"

# Skia (a4l-skia) is built with clang, which oe-core has only from styhead on;
# on scarthgap it needs meta-clang. Without either, a4l presents through
# wl_shm instead of the zero-copy Vulkan path.
APERTA_A4L_HAS_CLANG = "${@'1' if 'clang-layer' in d.getVar('BBFILE_COLLECTIONS').split() \
    or 'scarthgap' not in d.getVar('LAYERSERIES_CORENAMES').split() else ''}"
PACKAGECONFIG:remove = "${@'' if d.getVar('APERTA_A4L_HAS_CLANG') else 'skia'}"

# Aperta's audio server is PulseAudio; a4l plays through ALSA, so route the
# default ALSA device to PulseAudio instead of grabbing the card directly.
RRECOMMENDS:${PN}:append = " \
    ${@bb.utils.contains('DISTRO_FEATURES', 'pulseaudio', 'alsa-plugins-pulseaudio-conf', '', d)} \
"
