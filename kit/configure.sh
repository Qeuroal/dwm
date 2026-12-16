#!/bin/bash
set -euo pipefail
if [[ $# != 1 || ( $1 != yes && $1 != no ) ]]; then
    echo 'Usage: bash kit/configure.sh yes|no' >&2
    exit 2
fi
has_dm=$1

cd "$(dirname "$0")/.."
project_dir=$(pwd -P)
config_dir=${XDG_CONFIG_HOME:-$HOME/.config}
. /etc/os-release

backup() {
    local dest=$1.bak n=0
    while [[ -e $dest || -L $dest ]]; do
        ((++n))
        dest=$1.bak.$n
    done
    printf 'Backup %s -> %s\n' "$1" "$dest"
    mv -T -- "$1" "$dest"
}

link_config() {
    local source=$1 target=$2
    if [[ -L $target && $target -ef $source ]]; then
        return
    fi
    if [[ -e $target || -L $target ]]; then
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

mkdir -p "$HOME/.dwm" "$config_dir/flameshot"
link_config "$project_dir/kit" "$HOME/.dwm/kit"
for name in autostart.sh start-dwm.sh; do
    link_config "$project_dir/kit/$name" "$HOME/.dwm/$name"
done
link_config "$project_dir/kit/profiles/status_config" "$HOME/.dwm/status_config"
link_config "$project_dir/dotfiles/.xprofile" "$HOME/.dwm/xprofile"
for name in dunst gtk-3.0 gtk-4.0 flameshot/flameshot.ini; do
    link_config "$project_dir/kit/profiles/$name" "$config_dir/$name"
done

if [[ -L $HOME/.xprofile && $HOME/.xprofile -ef $project_dir/dotfiles/.xprofile ]]; then
    unlink "$HOME/.xprofile"
fi
if [[ $ID == arch || $has_dm == no ]]; then
    configure_xinit
fi
