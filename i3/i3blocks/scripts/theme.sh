#!/usr/bin/env bash
# Light/dark theme status block (see bin/auto-theme). Shown next to redshift.
# Left click toggles the theme, right click goes back to following the sun.
# "*" marks a manual choice (kept until the sun next crosses the threshold).
# Updated instantly via the [theme] signal in i3blocks/config (auto-theme sends it); the
# interval is a fallback.

source "$(dirname "$0")/colors.sh"

AUTO_THEME="$HOME/bin/auto-theme"

case "$BLOCK_BUTTON" in
    1) "$AUTO_THEME" toggle ;;
    3) "$AUTO_THEME" auto ;;
esac

read -r MODE SOURCE < <("$AUTO_THEME" status --porcelain 2>/dev/null)

if [ -z "$MODE" ]; then
    echo "<span foreground=\"$GRAY\">◐ --</span>"
    exit 0
fi

MARK=""
[ "$SOURCE" = "manual" ] && MARK="<span foreground=\"$ORANGE\">*</span>"

if [ "$MODE" = "dark" ]; then
    echo "<span foreground=\"$TEAL\">◑ dark</span>$MARK"
else
    echo "<span foreground=\"$GRAY\">◐ light</span>$MARK"
fi
echo "$MODE"
