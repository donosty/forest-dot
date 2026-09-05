#!/bin/bash

status=$(playerctl status 2>/dev/null)

if [[ -z "$status" || "$status" == "No players found" ]]; then
    exit 0
fi

title=$(playerctl metadata --format '{{title}}' 2>/dev/null)
artist=$(playerctl metadata --format '{{artist}}' 2>/dev/null)

case "$status" in
    Playing)
        icon="󰏤"
        ;;
    Paused)
        icon="󰐊"
        ;;
    *)
        exit 0
        ;;
esac

if [[ -n "$artist" ]]; then
    tooltip="$artist — $title"
else
    tooltip="$title"
fi

printf '{"text":"󰒮  %s  󰒭","tooltip":"%s","class":"%s"}\n' \
    "$icon" \
    "$tooltip" \
    "$status"
