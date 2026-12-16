#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../.."
work=$(mktemp -d)
trap 'rm -f "$work/crossings" "$work/frames" "$work/log"; rmdir "$work"' EXIT
"${CXX:-c++}" -std=c++17 -O3 test/survey/crossings.cpp -o "$work/crossings"
"${GODOT:-godot}" --headless -s test/survey/people.gd -- "$work/frames" "$@" >"$work/log" 2>&1 || { cat "$work/log"; exit 1; }
if grep -qE 'ERROR:|SCRIPT ERROR' "$work/log"; then cat "$work/log"; exit 1; fi
"$work/crossings" "$work/frames"
