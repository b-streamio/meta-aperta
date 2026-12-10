# An APK's native libraries extracted beside it, lib/<abi>/ for the target
# (APERTA_A4L_ABI): a4l loads them from there, read-only and signed with the
# image, where IMA refuses the copies it would extract into its cache (a4l
# patch 0032). They are the APK's, for bionic: as they are, and not offered
# to or resolved against the image's own libraries.
INHIBIT_PACKAGE_STRIP = "1"
INHIBIT_PACKAGE_DEBUG_SPLIT = "1"
EXCLUDE_FROM_SHLIBS = "1"
SKIP_FILEDEPS:${PN} = "1"
INSANE_SKIP:${PN} += "file-rdeps ldflags dev-so already-stripped textrel libdir"

def apk_extract_libs(apk, dest, abi):
    import os, zipfile
    with zipfile.ZipFile(apk) as z:
        for name in z.namelist():
            if abi and name.startswith('lib/%s/' % abi) and name.endswith('.so') and name.count('/') == 2:
                os.makedirs(os.path.join(dest, os.path.dirname(name)), exist_ok=True)
                with open(os.path.join(dest, name), 'wb') as f:
                    f.write(z.read(name))
                os.chmod(os.path.join(dest, name), 0o755)
