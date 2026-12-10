# The a4l changes Aperta carries until a4l has them, in the order they apply:
# the a4l bbappend applies them to the executable, the runtime builder
# (a4l-aosp-runtime-build) to its a4l checkout, so that the executable and the
# runtime's jars and acl-art-host agree. A recipe takes them with
# FILESEXTRAPATHS on a4l/a4l.
APERTA_A4L_PATCHES = " \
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
    file://0025-ime-a-burst-of-show-requests-shows-the-keyboard-once.patch \
    file://0026-graphics-Bitmap.sameAs-compares-the-size-config-and-pixels.patch \
    file://0027-role-RoleManager-the-sandbox-s-app-holds-every-role.patch \
    file://0028-broadcast-an-install-result-waits-for-its-installer-s-receiver.patch \
    file://0029-props-the-ABI-list-is-the-one-of-the-machine-a4l-is-built-for.patch \
    file://0030-art-host-ACL_ART_OPTS-as-in-the-in-process-VM.patch \
    file://0031-ndk-the-linker-s-patched-page-stays-executable.patch \
    file://0032-pkg-an-image-app-s-native-libraries-are-used-where-it-ships-them.patch \
"
