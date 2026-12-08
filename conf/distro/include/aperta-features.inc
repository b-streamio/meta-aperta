# Drop-in distro fragment for Aperta images.
# Include from your distro .conf, or `require` it from local.conf for testing:
#     require conf/distro/include/aperta-features.inc

# Aperta's sessions are Wayland-only: no image installs an X server. The x11
# feature stays on for the X11 *libraries* alone, because meta-gnome's
# gnome-desktop (needed by phosh, phoc and squeekboard) requires it.
# vulkan is for a4l's zero-copy present path (Android apps).
DISTRO_FEATURES:append = " wayland x11 opengl vulkan pam polkit pulseaudio bluetooth usbgadget"

# FFmpeg decodes the Android apps' video and audio (a4l's MediaCodec): its
# codecs are under patents, which this license flag accepts
LICENSE_FLAGS_ACCEPTED:append = " commercial_ffmpeg"

# systemd is strongly recommended (the mobile stack ships systemd units;
# pmaports' OpenRC scripts would need porting otherwise).
INIT_MANAGER ?= "systemd"

# Mesa / GL for the Phosh and TV compositors.
PREFERRED_PROVIDER_virtual/libgl ?= "mesa"
PREFERRED_PROVIDER_virtual/egl ?= "mesa"

# Audio: PulseAudio by default. For PipeWire instead, set:
#   VIRTUAL-RUNTIME_pulseaudio = ""   and add pipewire + wireplumber + pipewire-pulse
