# meta-android-4-linux targets wrynose. These defaults let its recipes parse
# and build on scarthgap/walnascar too, and change nothing on wrynose, where
# bitbake already defines both variables.
BB_GIT_DEFAULT_DESTSUFFIX ?= "git"
UNPACKDIR ?= "${WORKDIR}"
