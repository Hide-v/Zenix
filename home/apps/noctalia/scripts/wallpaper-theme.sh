#!/usr/bin/env bash

set -euo pipefail

mode_change_marker="${XDG_RUNTIME_DIR:-/tmp}/noctalia-wallpaper-theme-mode-change"

case "${NOCTALIA_WALLPAPER_PATH-}" in
    */Dark/*)
        mode=dark
        ;;

    */Light/*)
        mode=light
        ;;

    *)
        exit 0
        ;;
esac

if [[ "$(noctalia msg theme-mode-get | tr '[:upper:]' '[:lower:]' | tr -d '[:space:]')" != "$mode" ]]; then
    : > "$mode_change_marker"
    noctalia msg theme-mode-set "$mode"
fi
