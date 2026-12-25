#!/usr/bin/env bash
# Export and validate a fresh package without touching earlier builds.
set -euo pipefail
cd "$(dirname "$0")"
engine=${GODOT:-"$PWD/.tools/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64"}
test "$("$engine" --version | cut -d. -f1-4)" = 4.7.2.stable
sha256sum --check runtime-assets.sha256
./verify.sh
work=$(mktemp -d "$PWD/build/export.XXXXXXXX")
mkdir "$work/web"
"$engine" --headless --path desync-starter --export-release Web "$work/web/index.html" >"$work/export.log" 2>&1
if grep -E 'ERROR|WARNING|Storing File: res://(tests|dev)/' "$work/export.log"; then
    echo "Inspect $work/export.log" >&2
    exit 1
fi
for file in camp timeworn_forest echoing_dunes mirror_fracture; do
    grep -Fq "res://world/$file.tscn.remap" "$work/export.log"
done
grep -q 'GODOT_THREADS_ENABLED = false' "$work/web/index.html"
mkdir "$work/web/licenses"
cp licenses/Godot-*.txt "$work/web/licenses/"
archive=DESYNC-starter-web.zip
(
    cd "$work/web"
    for file in index.html index.js index.wasm index.pck; do test -s "$file"; done
    zip -X -r "../$archive" .
    unzip -t "../$archive"
    zipinfo -1 "../$archive" | grep -x 'index.html'
)
# Retain previous output outside the new web folder. Never append to an old ZIP.
if test -e build/web; then mv build/web "$work/previous-web"; fi
if test -e "build/$archive"; then mv "build/$archive" "$work/previous.zip"; fi
mv "$work/web" build/web
mv "$work/$archive" "build/$archive"
sha256sum "build/$archive"
