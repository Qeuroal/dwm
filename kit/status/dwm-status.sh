#!/bin/bash

base="${XDG_RUNTIME_DIR:-/run/user/$UID}/dwm-status"
owner=
if [[ ${DWM_PID:-} =~ ^[1-9][0-9]*$ ]]; then
    owner=$DWM_PID
    base+=.$owner
fi
if [[ ${1:-} != --locked ]]; then
    exec flock -n -E 0 --close "$base.lock" /bin/bash "$0" --locked
fi

pid_file="$base.pid"
trap ':' USR1
trap 'rm -f "$pid_file"' EXIT
printf '%s\n' "$$" > "$pid_file" || exit 1

while [[ -z $owner ]] || kill -0 "$owner" 2>/dev/null; do
    . ~/.dwm/kit/status/dwm-status-refresh.sh
    sleep 2 &
    timer=$!
    wait "$timer" || {
        kill "$timer" 2>/dev/null
        wait "$timer" 2>/dev/null
    }
done
