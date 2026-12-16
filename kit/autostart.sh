#!/bin/bash

# Wait for the StatusNotifier watcher before launching tray applications.
if command -v snixembed >/dev/null && ! pgrep -xu "$UID" snixembed >/dev/null; then
    snixembed --fork
fi

/bin/bash ~/.dwm/kit/status/dwm-status.sh &
/bin/bash ~/.dwm/kit/wallpaper/wp-autochange.sh &
#picom -o 0.95 -i 0.88 --detect-rounded-corners --vsync --blur-background-fixed -f -D 5 -c -b
if command -v picom &> /dev/null; then
    picom --config ~/.dwm/kit/profiles/picom.conf -b
fi
/bin/bash ~/.dwm/kit/input/tap-to-click.sh &
/bin/bash ~/.dwm/kit/input/inverse-scroll.sh &
# /bin/bash ~/.dwm/kit/input/setxmodmap-colemak.sh &
if command -v nm-applet &> /dev/null; then
    nm-applet &
fi
if command -v xfce4-power-manager &> /dev/null; then
    xfce4-power-manager &
fi
#xfce4-volumed-pulse &
/bin/bash ~/.dwm/kit/tools/run-mailsync.sh &
# ~/.dwm/kit/tools/autostart_wait.sh &

# Read environment@@program@@arguments entries, preserving any @@ in the arguments.
while IFS= read -r entry || [[ -n "$entry" ]]; do
    if [[ "$entry" == \#* || "$entry" != *@@*@@* ]]; then
        continue
    fi

    environment=${entry%%@@*}
    entry=${entry#*@@}
    program=${entry%%@@*}
    arguments=${entry#*@@}
    if [[ -z "$program" ]] || ! command -v -- "$program" >/dev/null 2>&1; then
        continue
    fi

    read -r -a launch_environment <<< "$environment"
    read -r -a program_args <<< "$arguments"
    "${launch_environment[@]}" "$program" "${program_args[@]}" </dev/null &
done < "$HOME/.dwm/kit/autostart_apps.list"

if command -v fcitx5 &> /dev/null ; then
    fcitx5 -d
fi

