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
done < <(find app dev mechanics player tests ui visuals world -name '*.gd' | sort)
run_check --fixed-fps 60 --script res://tests/run.gd -- --sweep
grep -q 'RESULT checks=.* failures=0' "$log"
for rate in 30 60 120; do
    echo "Fixed frame cadence $rate"
    run_check --fixed-fps "$rate" --script res://tests/playthrough.gd
    run_check --fixed-fps "$rate" --script res://tests/playthrough.gd -- --reverse
done
test "$(grep -c 'PLAYTHROUGH PASS' "$log")" = 6
