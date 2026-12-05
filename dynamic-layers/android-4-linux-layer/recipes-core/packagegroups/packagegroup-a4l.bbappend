# Aperta images run NetworkManager, so a4l answers ConnectivityManager and
# WifiManager (SSID, signal) from it. Bluetooth follows DISTRO_FEATURES upstream.
A4L_SERVICES:append = " networkmanager"
