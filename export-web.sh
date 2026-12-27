#!/usr/bin/env bash
# Export and validate a fresh package without touching earlier builds.
set -euo pipefail
cd "$(dirname "$0")"
engine=${GODOT:-"$PWD/.tools/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64"}
test "$("$engine" --version | cut -d. -f1-4)" = 4.7.2.stable
python3 prepare-bosses.py
sha256sum --check runtime-assets.sha256
diff -u <(cut -c67- runtime-assets.sha256 | LC_ALL=C sort) <(find desync-starter/art -type f ! -name '*.import' | LC_ALL=C sort)
./verify.sh
work=$(mktemp -d "$PWD/build/export.XXXXXXXX")
mkdir "$work/web"
"$engine" --headless --path desync-starter --export-release Web "$work/web/index.html" >"$work/export.log" 2>&1
if grep -E 'ERROR|WARNING|Storing File: res://(tests|dev|incoming|backups|staging|regions/core|mechanics/delay|mechanics/shift|world/timeworn_forest|world/mirror_fracture)|Storing File: .*\.zip' "$work/export.log"; then
    echo "Inspect $work/export.log" >&2
    exit 1
fi
for file in camp echoing_dunes clockwork_ruins; do
    grep -Fq "res://world/$file.tscn.remap" "$work/export.log"
done
for boss in timeline depths clockwork; do
    grep -Fq "res://art/bosses/$boss.png.import" "$work/export.log"
    grep -Fq "res://visuals/bosses/$boss.tres.remap" "$work/export.log"
done
grep -Fq 'res://regions/clockwork/golem.tscn.remap' "$work/export.log"
for file in a/timeline_a_fixture b/section_b b/timeline_full; do
    grep -Fq "res://regions/timeline/$file.tscn.remap" "$work/export.log"
done
for file in depths_greybox b/depths_b; do
    grep -Fq "res://regions/depths/$file.tscn.remap" "$work/export.log"
done
grep -Fq 'res://mechanics/replay/corrupted_echo.gd.remap' "$work/export.log"
grep -q 'GODOT_THREADS_ENABLED = false' "$work/web/index.html"
# Run an external keyboard driver against the actual exported scenes and scripts.
# Nested instance overrides can be present in editor tests but lost on export.
timeout 120 "$engine" --headless --main-pack "$work/web/index.pck" --fixed-fps 60 \
    --script "$PWD/desync-starter/tests/playthrough.gd" >"$work/pack-test.log" 2>&1 || {
    cat "$work/pack-test.log"
    exit 1
}
cat "$work/pack-test.log"
if grep -E 'ERROR|WARNING|^FAIL ' "$work/pack-test.log"; then exit 1; fi
grep -q '^PLAYTHROUGH PASS' "$work/pack-test.log"
mkdir "$work/web/licenses"
cp ASSET_CREDITS.md licenses/Godot-*.txt "$work/web/licenses/"
archive=DESYNC-integrated-web.zip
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
