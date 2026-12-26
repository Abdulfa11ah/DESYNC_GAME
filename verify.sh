#!/usr/bin/env bash
# Run from any directory. GODOT can override the pinned project-local installation.
set -euo pipefail
cd "$(dirname "$0")"
engine=${GODOT:-"$PWD/.tools/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64"}
mkdir -p build
cd desync-starter
log=../build/verification.log
: > "$log"
run_check() {
    timeout 90 "$engine" --headless --path . "$@" 2>&1 | tee -a "$log"
    if grep -qE 'SCRIPT ERROR|ERROR:|^FAIL ' "$log"; then
        echo "Godot failed, see build/verification.log" >&2
        exit 1
    fi
}
run_check --import
while IFS= read -r script; do
    run_check --check-only --script "$script"
done < <(find app dev mechanics player regions tests ui visuals world -name '*.gd' | sort)
run_check --fixed-fps 60 --script res://tests/run.gd -- --sweep
run_check --fixed-fps 60 --script res://tests/clockwork/a/test_rates.gd
run_check --fixed-fps 60 --script res://tests/clockwork/b/test_gears.gd
run_check --fixed-fps 60 --script res://tests/core/a/test_core.gd
run_check --fixed-fps 60 --script res://tests/core/b/test_finale.gd
test "$(grep -c '^RESULT checks=.* failures=0' "$log")" = 5
for rate in 30 60 120; do
    echo "Fixed frame cadence $rate"
    run_check --fixed-fps "$rate" --script res://tests/world_route.gd
    run_check --fixed-fps "$rate" --script res://tests/timeline_route.gd
    run_check --fixed-fps "$rate" --script res://tests/depths_route.gd
    run_check --fixed-fps "$rate" --script res://tests/playthrough.gd
    run_check --fixed-fps "$rate" --script res://tests/playthrough.gd -- --reverse
done
test "$(grep -c 'PLAYTHROUGH PASS' "$log")" = 6
test "$(grep -c '^WORLD PASS' "$log")" = 3
test "$(grep -c '^TIMELINE PASS' "$log")" = 3
test "$(grep -c '^DEPTHS PASS' "$log")" = 3
