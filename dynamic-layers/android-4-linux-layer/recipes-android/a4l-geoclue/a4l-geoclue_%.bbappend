# GeoClue2 keeps one agent per user, the last to register. Phosh is the agent
# of the handheld products, which asks the user: GeoClue's demo agent only
# where there is no Phosh (the TV and car kiosks).
do_install:append() {
    sed -i '/^\[Unit\]/a ConditionPathExists=!${libexecdir}/phosh' \
        ${D}${systemd_user_unitdir}/a4l-geoclue-agent.service
}
