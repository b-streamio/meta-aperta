# The image's Android apps (APERTA_APK_DIR) compiled ahead of time when the
# image is built: a4l-aot as on the device, with the build machine's dex2oat
# and the image's a4l under qemu (its baseline profile converter). The code is
# beside each APK, read-only and signed with the image (IMA), where the device
# could only write it to /var, where nothing runs. An image without a4l-aot,
# or a runtime without the build machine's dex2oat, is left as it is.
inherit qemu

A4L_AOT_IMAGE_DEX2OAT ?= "${A4L_AOSP_RUNTIME_DIR}/a4l-aosp-runtime-${BUILD_ARCH}.dex2oat64"
# dex2oat's compiler filter: speed compiles every method, so that the apps run
# without the JIT (a4l-sandbox), whose code is not signed. Empty: the methods
# of each APK's baseline profile (speed-profile), far smaller.
A4L_AOT_IMAGE_FILTER ?= "speed"

ROOTFS_POSTPROCESS_COMMAND += "a4l_aot_image"
do_rootfs[depends] += "qemu-native:do_populate_sysroot"

a4l_aot_image() {
    [ -x ${IMAGE_ROOTFS}${bindir}/a4l-aot ] || return 0
    if [ ! -f "${A4L_AOT_IMAGE_DEX2OAT}" ]; then
        bbwarn "no ${A4L_AOT_IMAGE_DEX2OAT}: the image's apps are compiled on the device"
        return 0
    fi
    w=${WORKDIR}/a4l-aot
    rm -rf $w
    install -d $w
    # deployed as data (0644)
    install -m 0755 ${A4L_AOT_IMAGE_DEX2OAT} $w/dex2oat64
    printf '#!/bin/sh\nexec env %s %s "$@"\n' \
        "${@qemu_wrapper_cmdline(d, d.getVar('IMAGE_ROOTFS'), [d.expand('${IMAGE_ROOTFS}${libdir}'), d.expand('${IMAGE_ROOTFS}${base_libdir}')])}" \
        ${IMAGE_ROOTFS}${bindir}/a4l > $w/a4l
    chmod 0755 $w/a4l
    A4L_AOT_ROOT=${IMAGE_ROOTFS} A4L_AOT_ISA=${TARGET_ARCH} A4L_AOT_DEX2OAT=$w/dex2oat64 \
        A4L_AOT_A4L=$w/a4l A4L_AOT_FILTER=${A4L_AOT_IMAGE_FILTER} XDG_DATA_HOME=$w \
        sh ${IMAGE_ROOTFS}${bindir}/a4l-aot
    # the stamps name the build's paths: the device does not read them
    find ${IMAGE_ROOTFS}${APERTA_APK_DIR} -name '*.a4l-aot' -delete
}
