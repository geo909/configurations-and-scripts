#!/bin/sh
# Keyboard setup for i3 + xfce, no root needed. Safe to re-run.
#
# xfsettingsd (started from the i3 config) re-applies the layout stored in xfconf
# whenever X resets it on dock/keyboard hotplug. See "Keeping the keyboard layout"
# in the repo README.
#
# Settings are written to ~/.config/xfce4/xfconf/xfce-perchannel-xml/ (not in the repo).
set -eu

command -v xfconf-query >/dev/null || { echo "xfconf-query not found (install xfce4-settings)" >&2; exit 1; }

# --- Layout -------------------------------------------------------------
kb() { xfconf-query -c keyboard-layout "$@"; }

kb -n -p /Default/XkbDisable -t bool   -s false          # i.e. "Use system defaults" off
kb -n -p /Default/XkbModel   -t string -s pc105
kb -n -p /Default/XkbLayout  -t string -s "us,gr"
kb -n -p /Default/XkbVariant -t string -s ","

# xfsettingsd has no slot for general xkb options, only "Group" (layout switch) and
# "Compose". Both are passed to X as-is, so everything goes in Group as one list.
# The xfce4-keyboard-settings "Change layout option" dropdown then shows blank. That
# is expected. Do not touch that dropdown, it would overwrite this string.
kb -n -p /Default/XkbOptions/Group -t string \
   -s "grp:win_space_toggle,grp:alt_shift_toggle,caps:swapescape"

# --- Print screen belongs to i3 (flameshot), not xfce4-screenshooter ----
# Both i3 and xfsettingsd grab these keys and xfce can win the race after a keymap
# change. Remove xfce's custom Print shortcuts so only i3 binds Print.
sc() { xfconf-query -c xfce4-keyboard-shortcuts "$@"; }
for key in 'Print' '<Shift>Print' '<Alt>Print'; do
    sc -p "/commands/custom/$key" -r 2>/dev/null || true
done

# On a fresh machine the xfce system defaults may still map Print. Warn, since this
# script cannot tell whether they are active (they are ignored once the GUI has created
# /commands/custom with override=true).
if [ "$(sc -p /commands/custom/override 2>/dev/null || echo false)" != "true" ] \
   && sc -lv 2>/dev/null | grep -qi 'print.*screenshooter'; then
    echo "warning: xfce default Print shortcuts may still be active." >&2
    echo "         Remove them in xfce4-keyboard-settings > Application Shortcuts, then run: i3-msg reload" >&2
fi

echo "Applied. Current keyboard layout:"
setxkbmap -query | grep -E 'layout|options'
