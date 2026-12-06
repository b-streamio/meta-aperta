# 0.54 links libsensors (librem5 plugin, always built) and needs gsound,
# libfeedback and yaml-0.1, meta-wayland's recipe lists none of them
DEPENDS += "lmsensors gsound feedbackd libyaml"
