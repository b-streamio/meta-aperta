# meta-android-4-linux targets wrynose. This default lets its recipes parse
# and build on scarthgap/walnascar too, and changes nothing on wrynose, where
# bitbake already defines it. UNPACKDIR comes from conf/layer.conf.
BB_GIT_DEFAULT_DESTSUFFIX ?= "git"
