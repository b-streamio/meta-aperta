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
SRC_URI += " \
    file://0001-pkg-PackageInstaller-sessions-install-apps.patch \
    file://0002-net-WorkManager-jobs-that-need-the-network-run.patch \
    file://0003-storage-IStorageManager-answers-getVolumes-and-getAllocatableBytes.patch \
    file://0004-pkg-getSharedLibraries-gives-no-libraries.patch \
    file://0005-ndk-libnativewindow.so.patch \
    file://0006-ndk-libvulkan.so-without-a-driver.patch \
    file://0007-ndk-libandroid.so-has-the-system-font-and-trace-counter-calls.patch \
    file://0008-ndk-glEGLImageTargetRenderbufferStorageOES-is-forwarded.patch \
    file://0009-runtime-org.apache.http.legacy-is-on-the-app-s-class-path.patch \
    file://0010-ndk-bind-the-natives-a-loaded-library-s-own-dependencies-export.patch \
    file://0011-ime-the-focused-text-view-is-the-input-method-s-and-shown-again-on-request.patch \
    file://0012-services-a-service-in-an-isolated-process-is-not-started.patch \
    file://0013-runtime-libaudioeffect-jni.so-and-JNI-OnLoad-once-a-library.patch \
    file://0014-fonts-Android-s-symbols-as-fallbacks.patch \
    file://0015-ndk-libstdc-.so-from-the-tree-s-bionic-when-there-is-no-NDK.patch \
    file://0016-ndk-an-app-thread-that-ends-attached-to-the-VM-is-detached.patch \
    file://0017-framework-StatsEvent.Builder-has-the-array-writers-of-API-34.patch \
    file://0018-ndk-JNI_GetCreatedJavaVMs-gives-an-app-thread-the-wrapped-VM.patch \
    file://0019-ndk-a-CriticalNative-s-stub-passes-its-arguments-as-they-are.patch \
    file://0020-wm-a-window-is-raised-when-its-app-is-launched-again.patch \
    file://0021-pkg-the-platform-package-android-is-there.patch \
    file://0022-providers-a-provider-of-the-app-s-package-has-the-Application.patch \
    file://0023-ndk-natives-by-name-are-bound-when-a-method-s-types-are-not-there.patch \
    file://0024-location-the-GeoClue-proxy-is-freed-before-its-connection.patch \
    file://0025-ime-a-burst-of-show-requests-shows-the-keyboard-once.patch \
    file://0026-graphics-Bitmap.sameAs-compares-the-size-config-and-pixels.patch \
    file://0027-role-RoleManager-the-sandbox-s-app-holds-every-role.patch \
    file://0028-broadcast-an-install-result-waits-for-its-installer-s-receiver.patch \
    file://0029-props-the-ABI-list-is-the-one-of-the-machine-a4l-is-built-for.patch \
    file://0030-art-host-ACL_ART_OPTS-as-in-the-in-process-VM.patch \
"

# The bionic layout header, from the runtime builder
APERTA_A4L_RUNTIME_UNPACK = "offsets"
require ../a4l-runtime-built.inc
