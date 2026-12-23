#!/usr/bin/env bash
# Swap indicator: one circle per monitor, left to right, after a grey "⇄" label that marks
# it as the swap button. The FILLED circle is the monitor holding the first workspace group
# (GROUP_A in i3/scripts/swap-sides) right now; one monitor shows a single circle.
# After them, the countdown to the next automatic swap (minutes, seconds in the last minute),
# read from the file auto-swap-sides publishes; nothing when auto swap is off.
# Left click swaps. Updated instantly via the [swap] signal in i3blocks/config (swap-sides
# sends it); the interval is only a safety net for reloads and monitor blips.

source "$(dirname "$0")/colors.sh"

if [ "$BLOCK_BUTTON" = "1" ]; then
    setsid -f "$(dirname "$0")/../../scripts/swap-sides" >/dev/null 2>&1 </dev/null
    exit 0
fi

left_t=""
next=$(cat "${XDG_RUNTIME_DIR:-/tmp}/auto-swap-sides.next" 2>/dev/null)
if [ -n "$next" ]; then
    rem=$((next - $(date +%s)))
    if [ "$rem" -gt 60 ]; then left_t=" $(((rem + 59) / 60))m"
    elif [ "$rem" -gt 0 ]; then left_t=" ${rem}s"; fi
fi

outs=$(i3-msg -t get_outputs | jq -c '[.[] | select(.active and .name != "xroot-0")] | sort_by(.rect.x)')
n=$(jq 'length' <<<"$outs")

if [ "$n" -lt 2 ]; then
    echo "<span foreground=\"$GRAY\">⇄</span> <span foreground=\"$GREEN_LIGHT\">●</span>"
    echo "⇄ ●"
    exit 0
fi

# output holding group A; if it has no workspaces, the one that does not hold group B
# (same groups as GROUP_A / GROUP_B in i3/scripts/swap-sides)
ws=$(i3-msg -t get_workspaces)
holder=$(jq -r '[.[] | select((.num >= 1 and .num <= 6) or (.num >= 11 and .num <= 16))] | sort_by(.num) | .[0].output // empty' <<<"$ws")
if [ -z "$holder" ]; then
    b=$(jq -r '[.[] | select((.num >= 7 and .num <= 10) or (.num >= 17 and .num <= 20))] | sort_by(.num) | .[0].output // empty' <<<"$ws")
    holder=$(jq -r --arg b "$b" '[.[0].name, .[-1].name] | map(select(. != $b)) | .[0] // empty' <<<"$outs")
fi

# filled = holds group A
left=$(jq -r '.[0].name' <<<"$outs")
if [ "$holder" = "$left" ]; then l="●"; r="○"; else l="○"; r="●"; fi

echo "<span foreground=\"$GRAY\">⇄</span> <span foreground=\"$GREEN_LIGHT\">$l</span> <span foreground=\"$ORANGE\">$r</span><span foreground=\"$GRAY\">$left_t</span>"
echo "⇄ $l $r$left_t"
