#!/bin/sh

session_loads_profile() {
    [ "${DWM_FROM_DM:-}" = 1 ] || return 1
    case "$(readlink -e /etc/systemd/system/display-manager.service)" in
        */lightdm.service)
            wrapper=$(lightdm --show-config 2>&1 | awk -F= '/ session-wrapper=/{print $2; exit}')
            ;;
        */sddm.service) wrapper=/usr/share/sddm/scripts/Xsession ;;
        */lxdm.service) wrapper=/etc/lxdm/Xsession ;;
        */gdm.service) wrapper=/etc/gdm/Xsession ;;
        *) return 1 ;;
    esac
    [ -r "$wrapper" ] &&
        grep -Ev '^[[:space:]]*#' "$wrapper" |
        grep -Eq '(^|[;&|[:space:]])(source|\.)[[:space:]]+"?(\$HOME|\$\{HOME\}|~)/\.xprofile"?([[:space:];]|$)'
}

if [ -r "$HOME/.xprofile" ] && ! session_loads_profile; then
    . "$HOME/.xprofile"
fi
unset DWM_FROM_DM
. "$HOME/.dwm/xprofile"
exec dwm
