# meta-android-4-linux targets wrynose. These defaults let its recipes parse
# and build on scarthgap/walnascar too, and change nothing on wrynose, where
# bitbake already defines both variables.
BB_GIT_DEFAULT_DESTSUFFIX ?= "git"
# scarthgap has no UNPACKDIR. From styhead on, bitbake.conf sets it as a weak
# default (??=), which a ?= replaces: keep its value there.
UNPACKDIR ?= "${@'${WORKDIR}' if 'scarthgap' in d.getVar('LAYERSERIES_CORENAMES').split() else '${WORKDIR}/sources'}"
