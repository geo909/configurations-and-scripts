#!/usr/bin/env bash
# Time since your last break, as an emoji ladder (the please-take-a-break tool, separate repo:
# ~/git/please-take-a-break). Ladder, thresholds and notifications live in its config,
# ~/.config/please-take-a-break/config.toml. Refreshed instantly via the [streak] signal in
# i3blocks/config (the daemon sends it when you step up a rung or take a break); the
# interval keeps the minute counter moving.
# Right click: mute the sounds until the next break, click again to unmute.

PTAB="$HOME/.local/bin/ptab"

if [ "$BLOCK_BUTTON" = "3" ]; then
    "$PTAB" mute --toggle >/dev/null 2>&1
fi

# Drop the "Since break" caption to save bar space (minutes + emoji only)
"$PTAB" status --format i3blocks 2>/dev/null | sed -e 's|<span foreground="[^"]*">Since break</span> ||' -e 's|^Since break ||' \
    | grep . || echo "⚪ ptab?"
