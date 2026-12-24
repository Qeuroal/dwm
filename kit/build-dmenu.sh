#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
export LC_ALL=C
shopt -s nullglob

patches=(patch/dmenu/*.diff)
inputs=$(
    sha256sum Makefile kit/build-dmenu.sh
    find dmenu patch/dmenu -type f -print0 | LC_ALL=C sort -z | xargs -0 sha256sum
)
if [[ -L build-dmenu || (-e build-dmenu && ! -f build-dmenu/.dmenu-inputs) ]]; then
    echo 'Refusing to replace an unmanaged dmenu build directory.' >&2
    exit 1
fi
if [[ -f build-dmenu/.dmenu-inputs && $(<build-dmenu/.dmenu-inputs) == "$inputs" ]]; then
    exit 0
fi

stage=$(mktemp -d .dmenu-build.XXXXXXXX)
trap 'rm -rf -- "$stage"' EXIT
cp -a dmenu/. "$stage/"
for file in "${patches[@]}"; do
    if ! patch --batch --forward --no-backup-if-mismatch -d "$stage" < "$file"; then
        echo "Failed to apply $file" >&2
        exit 1
    fi
done
printf '%s\n' "$inputs" > "$stage/.dmenu-inputs"
if [[ -d build-dmenu ]]; then
    rm -rf -- build-dmenu
fi
mv -T "$stage" build-dmenu
