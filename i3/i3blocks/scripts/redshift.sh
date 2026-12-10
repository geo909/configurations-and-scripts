#!/usr/bin/env bash
# Redshift status block. Left click toggles redshift on/off (SIGUSR1).
# The current colour temperature is estimated from the xrandr gamma of the
# first output (blue channel), so it is approximate (rounded to 500K).

source "$(dirname "$0")/colors.sh"

if [ "$BLOCK_BUTTON" = "1" ]; then
    pkill -USR1 -x redshift
    sleep 0.3
fi

if ! pgrep -x redshift >/dev/null; then
    echo "<span foreground=\"$GRAY\">☀ off</span>"
    echo "off"
    exit 0
fi

BLUE_GAMMA=$(xrandr --verbose 2>/dev/null | awk '/Gamma:/ {split($2, g, ":"); print g[3]; exit}')

if [ -z "$BLUE_GAMMA" ]; then
    echo "<span foreground=\"$GRAY\">-- K</span>"
    exit 0
fi

# Interpolate blue gamma -> colour temperature (calibrated with redshift -O).
TEMP=$(awk -v b="$BLUE_GAMMA" 'BEGIN {
    n = split("1.0 1.2 1.5 1.9 2.5 3.4 4.6", G, " ")
    split("6500 5500 5000 4500 4000 3500 3000", T, " ")
    if (b <= G[1]) { t = T[1] }
    else if (b >= G[n]) { t = T[n] }
    else for (i = 1; i < n; i++) if (b >= G[i] && b <= G[i+1]) {
        t = T[i] + (b - G[i]) / (G[i+1] - G[i]) * (T[i+1] - T[i]); break
    }
    printf "%d", int(t / 500 + 0.5) * 500
}')

if [ "$TEMP" -ge 6500 ]; then
    echo "<span foreground=\"$GRAY\">☀ ${TEMP}K</span>"
else
    echo "<span foreground=\"$ORANGE\">🌙 ~${TEMP}K</span>"
fi
echo "${TEMP}K"
