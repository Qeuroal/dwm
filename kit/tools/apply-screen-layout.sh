#!/bin/sh

layout_dir=${DWM_SCREENLAYOUT_DIR:-"$HOME/.screenlayout"}

state=$(xrandr --query) || exit 1
screen_count=$(printf '%s\n' "$state" | awk '$2 == "connected" { count++ } END { print count + 0 }')

case "$screen_count" in
    1) layout=single.sh ;;
    2) layout=dual.sh ;;
    3) layout=triple.sh ;;
    *)
        printf 'No saved layout for %s connected displays; leaving the layout unchanged.\n' "$screen_count" >&2
        exit 1
        ;;
esac

if [ ! -r "$layout_dir/$layout" ]; then
    printf 'Cannot read screen layout: %s/%s\n' "$layout_dir" "$layout" >&2
    exit 1
fi

exec /bin/sh "$layout_dir/$layout"
