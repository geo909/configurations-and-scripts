#!/usr/bin/env bash
# Swap indicator: one circle per monitor, left to right, after a grey "⇄" label that marks
# it as the swap button. The FILLED circle is the monitor holding the first workspace group
# (GROUP_A in i3/scripts/swap-sides) right now; one monitor shows a single circle.
# Left click swaps. Updated instantly via the [swap] signal in i3blocks/config (swap-sides
# sends it); the interval is only a safety net for reloads and monitor blips.

source "$(dirname "$0")/colors.sh"

if [ "$BLOCK_BUTTON" = "1" ]; then
    setsid -f "$(dirname "$0")/../../scripts/swap-sides" >/dev/null 2>&1 </dev/null
    exit 0
fi

outs=$(i3-msg -t get_outputs | jq -c '[.[] | select(.active and .name != "xroot-0")] | sort_by(.rect.x)')
n=$(jq 'length' <<<"$outs")

if [ "$n" -lt 2 ]; then
    echo "<span foreground=\"$GRAY\">⇄</span> <span foreground=\"$GREEN_LIGHT\">●</span>"
    echo "⇄ ●"
    exit 0
fi

# output holding workspaces 1-6; if there are none, it is the one that does not hold 7-10
ws=$(i3-msg -t get_workspaces)
holder=$(jq -r '[.[] | select(.num >= 1 and .num <= 6)] | sort_by(.num) | .[0].output // empty' <<<"$ws")
if [ -z "$holder" ]; then
    b=$(jq -r '[.[] | select(.num >= 7 and .num <= 10)] | sort_by(.num) | .[0].output // empty' <<<"$ws")
    holder=$(jq -r --arg b "$b" '[.[0].name, .[-1].name] | map(select(. != $b)) | .[0] // empty' <<<"$outs")
fi

# filled = holds 1-6
left=$(jq -r '.[0].name' <<<"$outs")
if [ "$holder" = "$left" ]; then l="●"; r="○"; else l="○"; r="●"; fi

echo "<span foreground=\"$GRAY\">⇄</span> <span foreground=\"$GREEN_LIGHT\">$l</span> <span foreground=\"$ORANGE\">$r</span>"
echo "⇄ $l $r"
