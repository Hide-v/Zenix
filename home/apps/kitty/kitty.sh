if [[ -n "${KITTY_WINDOW_ID:-}" && -t 0 && -t 1 ]] &&
    kitty @ set-spacing --match "id:$KITTY_WINDOW_ID" padding=0 margin=0; then
    trap 'kitty @ set-spacing --match "id:$KITTY_WINDOW_ID" padding=default margin=default' EXIT
fi

nvim "$@"
