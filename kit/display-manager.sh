#!/bin/sh
# Inspect persistent configuration without requiring a running system bus.
unit=$(readlink -e /etc/systemd/system/display-manager.service) || exit 1
case "${unit##*/}" in
    lightdm.service) program=/usr/bin/lightdm ;;
    sddm.service) program=/usr/bin/sddm ;;
    lxdm.service) program=/usr/bin/lxdm ;;
    gdm.service) program=/usr/lib/gdm-x-session ;;
    *) exit 1 ;;
esac

[ -x "$program" ] &&
    [ "$(systemctl --root=/ get-default)" = graphical.target ] &&
    [ "$(systemctl --root=/ is-enabled "${unit##*/}")" = enabled ]
