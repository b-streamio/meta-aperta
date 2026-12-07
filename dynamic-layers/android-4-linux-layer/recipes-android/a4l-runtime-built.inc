# With APERTA_A4L_RUNTIME_BUILD = "1" (conf/layer.conf), what the recipe takes
# from A4L_AOSP_RUNTIME_DIR comes from a4l-aosp-runtime-build, which builds it
# first when its inputs changed. The file:// entries of the recipe would be
# checksummed when bitbake parses, before anything is built: they are left
# out, and do_unpack copies the files to where the fetcher puts them, ahead
# of its QA check that S exists.
# The recipe's tasks then follow the builder's signature, not the tarball's.
#
# APERTA_A4L_RUNTIME_UNPACK: what the recipe takes. offsets is the bionic
# layout header, at ${UNPACKDIR}${A4L_AOSP_RUNTIME_DIR}/; tarball the runtime,
# unpacked into ${UNPACKDIR}/runtime; dex2oat the target's dex2oat64, at
# ${UNPACKDIR}/dex2oat64.

APERTA_A4L_RUNTIME_ON = "${@'1' if d.getVar('APERTA_A4L_RUNTIME_BUILD') == '1' and d.getVar('A4L_AOSP_RUNTIME_DIR') else ''}"

# What to leave out of SRC_URI. Read with d.getVar: a ${VAR} a recipe does
# not define (A4L_AOSP_RUNTIME_TARBALL in a4l) would stop the expression from
# being evaluated at all.
def aperta_a4l_runtime_files(d):
    if not d.getVar('APERTA_A4L_RUNTIME_ON'):
        return ''
    files = ['file://%s/%s' % (d.getVar('A4L_AOSP_RUNTIME_DIR'), d.getVar('A4L_BIONIC_OFFSETS'))]
    if 'tarball' in d.getVar('APERTA_A4L_RUNTIME_UNPACK').split():
        files.append('file://%s;subdir=runtime' % d.getVar('A4L_AOSP_RUNTIME_TARBALL'))
    return ' '.join(files)

SRC_URI:remove = "${@aperta_a4l_runtime_files(d)}"

do_unpack[depends] += "${@'a4l-aosp-runtime-build:do_deploy' if d.getVar('APERTA_A4L_RUNTIME_ON') else ''}"
do_unpack[postfuncs] =+ "aperta_runtime_unpack"
aperta_runtime_unpack() {
    [ -n "${APERTA_A4L_RUNTIME_ON}" ] || return 0
    dir=${A4L_AOSP_RUNTIME_DIR}
    install -D -m 0644 $dir/${A4L_BIONIC_OFFSETS} ${UNPACKDIR}$dir/${A4L_BIONIC_OFFSETS}
    case " ${APERTA_A4L_RUNTIME_UNPACK} " in
    *" tarball "*)
        rm -rf ${UNPACKDIR}/runtime
        install -d ${UNPACKDIR}/runtime
        tar -I zstd -xf ${A4L_AOSP_RUNTIME_TARBALL} -C ${UNPACKDIR}/runtime
        ;;
    esac
    case " ${APERTA_A4L_RUNTIME_UNPACK} " in
    *" dex2oat "*)
        install -m 0755 $dir/a4l-aosp-runtime-${TARGET_ARCH}.dex2oat64 ${UNPACKDIR}/dex2oat64
        ;;
    esac
}
