#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
export LC_ALL=C
shopt -s nullglob

sources=(config.mk config.def.h drw.c drw.h dwm.c dwm.1 util.c util.h)
patches=(patch/*.diff patch/after/*.diff patch/custom/*.diff)
# Include filenames so adding or removing a patch invalidates the prepared tree.
inputs=$(sha256sum Makefile kit/build.sh "${sources[@]}" "${patches[@]}")
if [[ -L build || ( -e build && ! -f build/.dwm-inputs ) ]]; then
    echo 'Refusing to replace an unmanaged build directory.' >&2
    exit 1
fi
if [[ -f build/.dwm-inputs && $(<build/.dwm-inputs) == "$inputs" ]]; then
    exit 0
fi

stage=$(mktemp -d .dwm-build.XXXXXXXX)
trap 'rm -rf -- "$stage"' EXIT
cp "${sources[@]}" "$stage/"
for file in "${patches[@]}"; do
    if ! patch --batch --forward --no-backup-if-mismatch -d "$stage" < "$file"; then
        echo "Failed to apply $file" >&2
        exit 1
    fi
done
printf '%s\n' "$inputs" > "$stage/.dwm-inputs"
if [[ -d build ]]; then
    rm -rf -- build
fi
mv -T "$stage" build
