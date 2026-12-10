require ../a4l-compat.inc
S = "${UNPACKDIR}/${BB_GIT_DEFAULT_DESTSUFFIX}"

# Skia (a4l-skia) is built with clang, which oe-core has only from styhead on;
# on scarthgap it needs meta-clang. a4l without Skia presents through wl_shm
# only, where Android apps do not show: no a4l without clang.
APERTA_A4L_HAS_CLANG = "${@'1' if 'clang-layer' in d.getVar('BBFILE_COLLECTIONS').split() \
    or 'scarthgap' not in d.getVar('LAYERSERIES_CORENAMES').split() else ''}"
python () {
    if not d.getVar('APERTA_A4L_HAS_CLANG'):
        raise bb.parse.SkipRecipe("a4l needs clang for Skia: on scarthgap add meta-clang")
}

# MediaCodec decodes the apps' video and audio with FFmpeg: where its
# "commercial" license flag is accepted (aperta-features.inc)
PACKAGECONFIG:append = "${@' ffmpeg' if bb.utils.filter('LICENSE_FLAGS_ACCEPTED', \
    'commercial commercial_ffmpeg', d) else ''}"

# Aperta's audio server is PulseAudio; a4l plays through ALSA, so route the
# default ALSA device to PulseAudio instead of grabbing the card directly.
RRECOMMENDS:${PN}:append = " \
    ${@bb.utils.contains('DISTRO_FEATURES', 'pulseaudio', 'alsa-plugins-pulseaudio-conf', '', d)} \
"

# a4l changes Aperta carries until a4l has them: an app store installs apps
# through PackageInstaller and phosh lists them, and what YouTube's native
# libraries and classes need to load. The runtime builder
# (a4l-aosp-runtime-build) applies the same files to its a4l checkout, so the
# executable and the runtime's jars agree.
FILESEXTRAPATHS:prepend := "${THISDIR}/a4l:"
require ../a4l-patches.inc
SRC_URI += "${APERTA_A4L_PATCHES}"

# The bionic layout header, from the runtime builder
APERTA_A4L_RUNTIME_UNPACK = "offsets"
require ../a4l-runtime-built.inc
