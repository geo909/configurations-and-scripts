#!/usr/bin/env bash

source "$(dirname "$0")/../i3blocks/scripts/colors.sh"

# Configuration — pass hours-ahead as arguments, e.g.: weather.sh 3 6
HOURS_NEAR=${1:-3}   # first forecast horizon (hours ahead)
HOURS_FAR=${2:-6}    # second forecast horizon (hours ahead)
COLOR="$GRAY"

# Fetch weather data in JSON format
WEATHER_DATA=$(curl -s --max-time 3 "wttr.in/?format=j1")

# Fallback check if offline or API is down
if [ -z "$WEATHER_DATA" ] || ! echo "$WEATHER_DATA" | jq . >/dev/null 2>&1; then
    echo "<span foreground=\"$COLOR\">weather --°C</span>"
    echo "weather --°C"
    exit 0
fi

# 1. Calculate target hours for both forecasts
CURRENT_HOUR=$(date +%H)

TARGET_HOUR1=$(( 10#$CURRENT_HOUR + HOURS_NEAR ))
if [ "$TARGET_HOUR1" -ge 24 ]; then DAY1=1; TARGET_HOUR1=$(( TARGET_HOUR1 - 24 )); else DAY1=0; fi
HOURLY_INDEX1=$(( TARGET_HOUR1 / 3 ))
if [ "$HOURLY_INDEX1" -gt 7 ]; then HOURLY_INDEX1=7; fi

TARGET_HOUR2=$(( 10#$CURRENT_HOUR + HOURS_FAR ))
if [ "$TARGET_HOUR2" -ge 24 ]; then DAY2=1; TARGET_HOUR2=$(( TARGET_HOUR2 - 24 )); else DAY2=0; fi
HOURLY_INDEX2=$(( TARGET_HOUR2 / 3 ))
if [ "$HOURLY_INDEX2" -gt 7 ]; then HOURLY_INDEX2=7; fi

# 2. Extract Forecast Temperatures and Codes
FC1_TEMP=$(echo "$WEATHER_DATA" | jq -r ".weather[$DAY1].hourly[$HOURLY_INDEX1].tempC")
FC1_CODE=$(echo "$WEATHER_DATA" | jq -r ".weather[$DAY1].hourly[$HOURLY_INDEX1].weatherCode")
FC2_TEMP=$(echo "$WEATHER_DATA" | jq -r ".weather[$DAY2].hourly[$HOURLY_INDEX2].tempC")
FC2_CODE=$(echo "$WEATHER_DATA" | jq -r ".weather[$DAY2].hourly[$HOURLY_INDEX2].weatherCode")

# 3. Map forecast codes to icons
weather_icon() {
    case "$1" in
        113) echo "☀️" ;;
        116) echo "⛅" ;;
        119|122) echo "☁️" ;;
        143|248|260) echo "🌫️" ;;
        176|263|266|293|296|353) echo "🌦️" ;;
        299|302|356) echo "🌧️" ;;
        305|308|359) echo "☔" ;;
        179|182|185|227|230|323|326|329|332|335|338|368|371) echo "❄️" ;;
        200|386|389|392|395) echo "⛈️" ;;
        *) echo "🌐" ;;
    esac
}
FC1_ICON=$(weather_icon "$FC1_CODE")
FC2_ICON=$(weather_icon "$FC2_CODE")

# Format output (Icons are outside the span so they keep their native colors)
TEXT="$FC1_ICON <span foreground=\"$COLOR\">$FC1_TEMP°C →</span> $FC2_ICON <span foreground=\"$COLOR\">$FC2_TEMP°C</span>"

echo "$TEXT"
echo "$FC1_ICON $FC1_TEMP°C → $FC2_ICON $FC2_TEMP°C"
