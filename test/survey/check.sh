#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../.."
# Pass --fittings to measure the supply kits against their host rather
# than the operators against every mesh. Optional crew-name filters follow.
# --all-stages runs both passes on one capture of all active crews × 9 steps.
mode=()
subject=test/survey/people.gd
if [[ "${1:-}" == --all-stages ]]; then
  mode=("$1")
  subject=test/survey/all_stages.gd
  shift
elif [[ "${1:-}" == --fittings ]]; then
  mode=("$1")
  shift
fi
work=$(mktemp -d)
trap 'rm -f "$work/crossings" "$work/frames" "$work/log"; rmdir "$work"' EXIT
"${CXX:-c++}" -std=c++17 -O3 test/survey/crossings.cpp -o "$work/crossings"
"${GODOT:-godot}" --headless -s "$subject" -- "$work/frames" "$@" >"$work/log" 2>&1 || { cat "$work/log"; exit 1; }
if grep -qE 'ERROR:|SCRIPT ERROR' "$work/log"; then cat "$work/log"; exit 1; fi
if [[ $subject == test/survey/all_stages.gd ]]; then cat "$work/log"; fi
"$work/crossings" "$work/frames" "${mode[@]}"
