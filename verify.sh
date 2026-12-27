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
# Check the result of each suite rather than an aggregate count.
expect_result() {
    local marker="$1"
    shift
    local start
    start=$(wc -l < "$log")
    run_check "$@"
    if ! tail -n "+$((start+1))" "$log" | grep -E "$marker" >/dev/null; then
        echo "Missing result $marker from $*" >&2
        exit 1
    fi
}
for suite in run clockwork/a/test_rates clockwork/a/test_hammer clockwork/a/test_volley clockwork/b/test_gears clockwork/test_golem; do
    expect_result '^RESULT checks=[1-9][0-9]* failures=0' --fixed-fps 60 --script "res://tests/$suite.gd"
done
for rate in 30 60 120; do
    echo "Fixed frame cadence $rate" | tee -a "$log"
    expect_result '^PLAYTHROUGH PASS' --fixed-fps "$rate" --script res://tests/playthrough.gd
    expect_result '^PLAYTHROUGH PASS' --fixed-fps "$rate" --script res://tests/playthrough.gd -- --reverse
done
