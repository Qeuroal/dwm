#!/bin/bash
set -euo pipefail
if [[ $# != 1 || ( $1 != yes && $1 != no && $1 != confs ) ]]; then
    echo 'Usage: bash kit/configure.sh yes|no|confs' >&2
    exit 2
fi

cd "$(dirname "$0")/.."
project_dir=$(pwd -P)
config_dir=${XDG_CONFIG_HOME:-$HOME/.config}
. /etc/os-release

backup() {
    local base dest n=0
    base="$1.bak.$(date +%Y%m%d-%H%M%S)"
    dest=$base
    while [[ -e $dest || -L $dest ]]; do
        ((++n))
        dest=$base.$n
    done
    printf 'Backup %s -> %s\n' "$1" "$dest"
    mv -T -- "$1" "$dest"
}

link_config() {
    local source=$1 target=$2
    if [[ ! -e $source ]]; then
        printf 'Missing configuration source %s\n' "$source" >&2
        return 1
    fi
    if [[ -L $target ]]; then
        if [[ ! $target -ef $source ]]; then
            ln -sfT -- "$source" "$target"
        fi
        return
    fi
    if [[ -e $target ]]; then
        backup "$target"
    fi
    ln -sT -- "$source" "$target"
}

configure_xinit() {
    local file=$HOME/.xinitrc entry='exec "$HOME/.dwm/start-dwm.sh"'
    if [[ ! -e $file && ! -L $file ]]; then
        printf '%s\n' "$entry" > "$file"
    elif [[ -L $file || ! -f $file ]]; then
        echo "Keeping $file (not a regular file)."
    elif grep -Fxq "$entry" "$file"; then
        return
    elif [[ $(grep -cE '^[[:blank:]]*exec[[:blank:]]' "$file" || :) == 1 ]] &&
         grep -qx 'exec dwm' "$file"; then
        local tmp
        tmp=$(mktemp "$file.XXXXXXXX")
        sed 's|^exec dwm$|exec "$HOME/.dwm/start-dwm.sh"|' "$file" > "$tmp"
        chmod --reference="$file" "$tmp"
        backup "$file"
        mv -T "$tmp" "$file"
    else
        echo 'Keeping existing .xinitrc. To start dwm, run startx "$HOME/.dwm/start-dwm.sh".'
    fi
}

case "$ID" in
    arch|manjaro) ;;
    *) echo "Unsupported distribution: $ID" >&2; exit 1 ;;
esac

if [[ $1 == confs ]]; then
    mkdir -p "$config_dir/flameshot"
    for name in dunst gtk-3.0 gtk-4.0 flameshot/flameshot.ini mimeapps.list; do
        link_config "$project_dir/kit/profiles/$name" "$config_dir/$name"
    done
    exit 0
fi

autostart_dir="${XDG_DATA_HOME:-$HOME/.local/share}/dwm"
if [[ -d $autostart_dir && ( ! -f $autostart_dir/autostart.sh || ! -x $autostart_dir/autostart.sh ) ]]; then
    printf 'No executable autostart.sh in %s. dwm will skip ~/.dwm/autostart.sh.\n' "$autostart_dir" >&2
fi

has_dm=$1
mkdir -p "$HOME/.dwm"
link_config "$project_dir/kit" "$HOME/.dwm/kit"
for name in autostart.sh start-dwm.sh; do
    link_config "$project_dir/kit/$name" "$HOME/.dwm/$name"
done
link_config "$project_dir/kit/profiles/status_config" "$HOME/.dwm/status_config"
link_config "$project_dir/dotfiles/.xprofile" "$HOME/.dwm/xprofile"

if [[ -L $HOME/.xprofile && $HOME/.xprofile -ef $project_dir/dotfiles/.xprofile ]]; then
    unlink "$HOME/.xprofile"
fi
if [[ $ID == arch || $has_dm == no ]]; then
    configure_xinit
fi
