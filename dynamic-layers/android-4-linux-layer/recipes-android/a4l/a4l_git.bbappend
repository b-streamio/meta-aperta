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

# a4l changes Aperta carries until a4l has them: an app store installs apps
# through PackageInstaller and phosh lists them. The runtime builder
# (a4l-aosp-runtime-build) applies the same files to its a4l checkout, so the
# executable and the runtime's jars agree.
FILESEXTRAPATHS:prepend := "${THISDIR}/a4l:"
SRC_URI += " \
    file://0001-pkg-PackageInstaller-sessions-install-apps.patch \
    file://0002-net-WorkManager-jobs-that-need-the-network-run.patch \
    file://0003-storage-IStorageManager-answers-getVolumes-and-getAllocatableBytes.patch \
    file://0004-pkg-getSharedLibraries-gives-no-libraries.patch \
    file://0005-ndk-libnativewindow.so.patch \
"

# The bionic layout header, from the runtime builder
APERTA_A4L_RUNTIME_UNPACK = "offsets"
require ../a4l-runtime-built.inc
