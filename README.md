# meta-aperta

A Yocto/OpenEmbedded layer aiming at an open-source candidate to replace
Android across **phones, tablets, smart TVs/projectors and car head units** —
one Linux userland, four form factors, and native Android apps through
[a4l](https://github.com/android-4-linux/a4l).

`aperta` (Latin, "open"). Wayland sessions, systemd, Phosh on handhelds and a
fullscreen cage kiosk on the big screen and the dashboard.

## Form factors

Each form factor is one packagegroup and one image, composed from shared
building blocks:

| Image | Packagegroup | Built from |
| --- | --- | --- |
| `aperta-smart-phone-image` | `packagegroup-aperta-smart-phone` | base, android, handheld + calls, chatty, mmsd-tng, ModemManager |
| `aperta-smart-tablet-image` | `packagegroup-aperta-smart-tablet` | base, android, handheld |
| `aperta-smart-tv-image` | `packagegroup-aperta-smart-tv` | base, android, media + cage-kiosk |
| `aperta-smart-car-image` | `packagegroup-aperta-smart-car` | base, android, media + cage-kiosk, can-utils, gpsd, geoclue, oFono |

| Building block | Contents |
| --- | --- |
| `packagegroup-aperta-base` | NetworkManager, BlueZ, PulseAudio |
| `packagegroup-aperta-android` | `packagegroup-a4l` when enabled, else empty (see below) |
| `packagegroup-aperta-handheld` | phosh, phoc, squeekboard, feedbackd, gmobile, phosh-mobile-settings (+ Firefox with meta-browser) |
| `packagegroup-aperta-media` | GStreamer base/good/bad |

Every image recipe is four lines: it sets `APERTA_FORM_FACTOR` and requires
`recipes-core/images/aperta-image.inc`. A new form factor is one
packagegroup plus one such image file.

## Scope

This layer holds only what is **missing** elsewhere: mobile apps with no
upstream Yocto recipe, plus the packagegroups, images and distro glue. Anything
that already has a recipe is referenced from its own layer, never duplicated.

| Provided here | Pulled from other layers |
| --- | --- |
| chatty, libphonenumber, mmsd-tng, eg25-manager, mobile-config-firefox, megapixels, cage-kiosk | phosh, phoc, phosh-mobile-settings, calls, squeekboard, feedbackd, callaudiod, gmobile, cage (meta-wayland) |
| packagegroups and images above | a4l, a4l-skia, a4l-aosp-runtime, packagegroup-a4l (meta-android-4-linux) |
| aperta-features.inc | ModemManager, NetworkManager (meta-networking); gnome-desktop (meta-gnome); gpsd, can-utils (meta-oe) |

## Android apps (a4l)

[a4l](https://github.com/android-4-linux/a4l) runs unmodified APKs on real ART
as ordinary Wayland clients — no emulator, no Android image, no binder.
Its Yocto recipes live upstream in
[meta-android-4-linux](https://github.com/android-4-linux/meta-android-4-linux);
meta-aperta reuses them instead of copying them:

meta-android-4-linux is built and tested on wrynose only. On scarthgap and
walnascar it is untested: it parses with `a4l-compat.inc`, but the versions
of a4l's dependencies (sdbus-c++, xdg-desktop-portal and others from meta-oe
and meta-gnome) have not been checked there.

1. Add meta-android-4-linux to `bblayers.conf` (on scarthgap/walnascar,
   untested, also append `LAYERSERIES_COMPAT_android-4-linux-layer:append = " scarthgap"`
   and add meta-filesystems for xdg-desktop-portal's fuse3). Aperta's glue
   lives in `dynamic-layers/android-4-linux-layer/` and is parsed only then:
   `a4l-compat.inc` lets the wrynose recipes build on older releases,
   NetworkManager becomes a4l's network backend, ALSA is routed to PulseAudio.
2. Point `A4L_AOSP_RUNTIME_DIR` at `${DEPLOY_DIR_IMAGE}/a4l-runtime`.
   `a4l-aosp-runtime-build` (`APERTA_A4L_RUNTIME_BUILD = "1"`, the default)
   deploys the AOSP runtime there before `a4l` and `a4l-aosp-runtime` use
   it, from sstate like any task output: a build directory whose sstate
   cache or mirror has it skips the AOSP build. Otherwise it builds it from:
   - a4l at `A4L_SRCREV`, fetched and patched by the recipe with the patches
     the `a4l` bbappend applies to the executable
     (`recipes-android/a4l/a4l/`), so the runtime's jars match it
   - the AOSP tree a4l pins (`tools/aosp/manifests/<tag>-pinned.xml` in a4l),
     synced and built under udocker (from HOSTTOOLS; no root) by
     `tools/aosp-builder/`, with the AOSP patches the recipe lists
   - for aarch64, what a4l's `tools/aosp/glibc-arm64/README.md` needs:
     Debian's arm64 glibc and GCC packages and llvm-project, fetched by the
     recipe with their checksums
   udocker keeps its images and containers in `${BUILDDIR}/udocker`, the AOSP
   tree and the output are in `${BUILDDIR}/a4l-runtime`. The first run needs
   ~250 GB and hours; later ones resume it. Jobs and the memory of the soong
   analysis follow the host's RAM (`APERTA_AOSP_JOBS`, `APERTA_AOSP_GOGC`,
   `APERTA_AOSP_GOMEMLIMIT`).
   With `APERTA_A4L_RUNTIME_BUILD = "0"`, `A4L_AOSP_RUNTIME_DIR` (e.g.
   `${TOPDIR}/a4l-runtime/out`) is used as it is, whatever built it, as long
   as it holds, per target architecture
   (`aarch64`, `x86_64`):
   - `a4l-aosp-runtime-<arch>.tar.zst`: layout 3, as written by
     meta-android-4-linux's `scripts/a4l-stage-aosp-runtime.sh`
   - `a4l-aosp-runtime-<arch>.bionic-offsets.h`: written beside it
   The runtime must be staged from the a4l commit in `A4L_SRCREV`, or the
   recipe refuses it. Optionally pin the tarball with
   `A4L_AOSP_RUNTIME_SHA256:aarch64 = "<sha256>"`.

With both, `APERTA_ANDROID` (`conf/layer.conf`) becomes `packagegroup-a4l` and
every smart-* image gains Android app support, and requires `vulkan` in
`DISTRO_FEATURES`. Set `APERTA_ANDROID = ""` to opt out. On the target:

```sh
a4l-run app.apk --present                         # phone, tablet (Phosh)
KIOSK_APP=a4l-run /path/app.apk --present         # car, TV with APERTA_KIOSK_APP: /etc/default/cage-kiosk
```

Android apps can also be packages of the image: a recipe that inherits
`apk-package` (`classes-recipe/`) fetches the APK with its checksum and
installs it under `APERTA_APK_DIR` (`/usr/share/a4l/apps/<package>/`) with a
desktop entry and its icon, so the shell lists it; add one with
`IMAGE_INSTALL:append = " apk-<app>"`.

The F-Droid client comes with Android support, as the app store, with free
and open source apps that need no Google Play services
(`packagegroup-aperta-fdroid-apps`, `recipes-apps/fdroid/`): NewPipe
(YouTube), Privacy Browser, Organic Maps,
Librera, Material Files, VLC and Element. Each is the APK f-droid.org built
and signed, pinned by version and checksum, so the client updates it.
`fdroid-app.inc` makes a recipe of another app from F-Droid's
`index-v2.json`. Aurora Store (`apk-aurora-store`, a client of Google Play)
is not in the image: add it, and `com.aurora.store` to
`APERTA_A4L_INSTALLERS`, for it to install apps.

`a4l-aot` compiles the apps ahead of time on the device with the runtime's
dex2oat (`a4l-aosp-runtime-dex2oat`), as Android does when it installs one:
a user service at login, and when an app store installs an app. An app is
compiled again only when it, the boot image or a4l changes.

a4l is built with its automotive profile (Car App Library host) by default,
which the smart-car image uses for Android Automotive apps. Its zero-copy
Vulkan path needs Skia, built with clang: on scarthgap meta-clang is required.
Without it the `a4l` recipe is skipped, as Android apps do not show through
`wl_shm` presentation alone.

## Layer dependencies (add to bblayers.conf)

- poky / openembedded-core — https://github.com/openembedded/openembedded-core
- meta-openembedded (meta-oe, meta-python, meta-networking, meta-multimedia, meta-gnome) — https://github.com/openembedded/meta-openembedded
- **meta-wayland — https://codeberg.org/flk/meta-wayland (Codeberg, not GitHub)**
- optional: meta-android-4-linux (Android apps), meta-browser (Firefox),
  meta-kodi or meta-kde (10-foot UI for the TV kiosk)
- your BSP layer (kernel, bootloader, DTB)

Pin every layer to the same release branch (`scarthgap`, `walnascar` or
`wrynose`).

## Build

```sh
# in bblayers.conf: BBLAYERS += ".../meta-aperta"
require conf/distro/include/aperta-features.inc   # or fold into your distro
bitbake aperta-smart-phone-image
bitbake aperta-smart-tablet-image
bitbake aperta-smart-tv-image
bitbake aperta-smart-car-image
```

`aperta-features.inc` keeps the `x11` distro feature for the X11 *libraries*
only: meta-gnome's gnome-desktop, which Phosh needs, requires it. No image
installs an X server.

Optional extras for handhelds go in `APERTA_HANDHELD_EXTRA`, e.g.
`iio-sensor-proxy` (auto-rotation) from a layer that provides it.

## Before first build: pin the recipes

The app recipes build as-is (`SRCREV = "${AUTOREV}"` fetches the latest commit),
but that is not reproducible. To pin them to real commit hashes, on a machine
with network access to the upstreams run:

```sh
./tools/pin-srcrev.sh            # pin each recipe to the tag named by its PV
./tools/pin-srcrev.sh --latest   # or pin to each repo's newest semver tag
```

`LIC_FILES_CHKSUM` is set to the standard verbatim-license md5 (GPLv3/GPLv2/
MPL-2.0). If a project ships a slightly different license file, the fetch fails
and bitbake prints the correct md5 — paste it in. Confirm each recipe's
`DEPENDS` against the project's current `meson.build`; search
https://layers.openembedded.org for any dependency's exact layer/version.

## Not in this layer (device enablement)

Per-device work that is not a package: kernel + DTB, ALSA UCM profiles, modem
firmware (rmtfs/tqftpserv/pd-mapper for Qualcomm), projector keystone/
autofocus/HDMI-CEC, and vehicle CAN/GNSS wiring. These belong in your BSP
layer.

## TODO

The priority is a stable `wrynose` branch: the other releases follow once it
is.

1. wrynose, Android apps (a4l):
   - some applications do not start
   - the on-screen keyboard reported to stay open
2. wrynose, the AOSP runtime build:
   - the soong analysis needs ~17 GB: under 32 GB of RAM it is killed
     unless the host has swap; make it fit, or document the requirement
   - rebuild the runtime only when an a4l patch changes its jars or JNI
     libraries, not for one of the executable alone
   - an sstate mirror with the runtime, so a build directory skips AOSP
3. Upstream the a4l patches (`recipes-android/a4l/a4l/`) to a4l, and drop them
   here as a4l takes them.
4. scarthgap and walnascar: untested with meta-android-4-linux; check the
   versions of a4l's dependencies there and report what breaks upstream.

## License

Layer metadata: MIT (see COPYING.MIT). Each recipe carries its upstream's
license.
