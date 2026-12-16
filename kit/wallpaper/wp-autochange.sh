#!/bin/bash

change="$HOME/.dwm/kit/wallpaper/wp-change.sh"
if [[ ! ${DWM_PID:-} =~ ^[1-9][0-9]*$ ]]; then
    exec bash "$change"
fi

while kill -0 "$DWM_PID" 2>/dev/null; do
    bash "$change"
    # Only a timeout starts another cycle. tail exits when dwm exits.
    env --default-signal=CHLD timeout 10m tail --pid="$DWM_PID" -f /dev/null
    case $? in
        0) exit 0 ;;
        124) continue ;;
        *) exit 1 ;;
    esac
done
