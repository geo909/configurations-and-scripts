#!/usr/bin/env bash
# Time since your last break, as an emoji ladder (the please-take-a-break tool, separate repo:
# ~/git/please-take-a-break). Ladder, thresholds and notifications live in its config,
# ~/.config/please-take-a-break/config.toml. Refreshed instantly via the [streak] signal in
# i3blocks/config (the daemon sends it when you step up a rung or take a break); the
# interval keeps the minute counter moving.
# Left click: snooze notifications (length in the snooze call below), click again to cancel.

PTAB="$HOME/.local/bin/ptab"

if [ "$BLOCK_BUTTON" = "1" ]; then
    "$PTAB" snooze 30 --toggle >/dev/null 2>&1
fi

# Drop the "Since break" caption to save bar space (minutes + emoji only)
"$PTAB" status --format i3blocks 2>/dev/null | sed -e 's|<span foreground="[^"]*">Since break</span> ||' -e 's|^Since break ||' \
    | grep . || echo "⚪ ptab?"
