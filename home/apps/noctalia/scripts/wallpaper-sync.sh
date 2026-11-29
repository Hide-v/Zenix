#!/usr/bin/env bash

set -euo pipefail

mode_change_marker="${XDG_RUNTIME_DIR:-/tmp}/noctalia-wallpaper-theme-mode-change"

if [[ -e "$mode_change_marker" ]]; then
    rm -f "$mode_change_marker"
    exit 0
fi

mode=$(noctalia msg theme-mode-get | tr '[:upper:]' '[:lower:]' | tr -d '[:space:]')

case "$mode" in
    light)
        wallpaper_dir="$HOME/Pictures/Wallpapers/Light"
        ;;
    dark)
        wallpaper_dir="$HOME/Pictures/Wallpapers/Dark"
        ;;
    *)
        printf 'Unsupported theme mode: %s\n' "$mode" >&2
        exit 1
        ;;
esac

if [[ ! -d "$wallpaper_dir" ]]; then
    exit 0
fi

shopt -s nullglob nocaseglob nocasematch
wallpapers=()
for wallpaper in "$wallpaper_dir"/*; do
    if [[ -f "$wallpaper" && "$wallpaper" =~ \.(jpe?g|png|webp|gif|bmp|tiff?)$ ]]; then
        wallpapers+=("$wallpaper")
    fi
done

if ((${#wallpapers[@]} == 0)); then
    exit 0
fi

selected_wallpaper=${wallpapers[RANDOM % ${#wallpapers[@]}]}
noctalia msg wallpaper-set "$selected_wallpaper"
