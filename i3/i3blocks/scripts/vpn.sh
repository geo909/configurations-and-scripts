#!/usr/bin/env bash
# VPN status block (openvpn3). Left click opens the rofi-connect VPN menu.
# Updated instantly via the [vpn] signal in i3blocks/config (rofi-connect sends it after a
# VPN action); the interval is only a safety net.
# State is read from the tun interface, which is instant (unlike `openvpn3 sessions-list`, ~1.5s).

source "$(dirname "$0")/colors.sh"

if [ "$BLOCK_BUTTON" = "1" ]; then
    setsid -f rofi-connect vpn >/dev/null 2>&1 </dev/null
fi

MARK="${XDG_RUNTIME_DIR:-/tmp}/rofi-connect-vpn-connecting"

if compgen -G "/sys/class/net/tun*" >/dev/null; then
    echo "<span foreground=\"$GREEN_LIGHT\">VPN 🔒</span>"
    echo "VPN"
elif [ -f "$MARK" ] && [ $(( $(date +%s) - $(stat -c %Y "$MARK") )) -lt 180 ]; then
    echo "<span foreground=\"$ORANGE\">VPN 🔓</span>"
    echo "VPN"
else
    echo "<span foreground=\"$GRAY\">VPN 🔓</span>"
    echo "VPN"
fi
