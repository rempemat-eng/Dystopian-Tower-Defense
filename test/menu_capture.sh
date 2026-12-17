#!/usr/bin/env bash
# From a Godot project root with art already imported, run for each checkout:
#   DUSTLINE_SCREENSHOT_DIR=/tmp/dustline bash test/menu_capture.sh before 1920
#   DUSTLINE_SCREENSHOT_DIR=/tmp/dustline bash test/menu_capture.sh before 3456 layout
#   DUSTLINE_SCREENSHOT_DIR=/tmp/dustline bash test/menu_capture.sh after 1920 layout
#   DUSTLINE_SCREENSHOT_DIR=/tmp/dustline bash test/menu_capture.sh after 3456 layout
#   DUSTLINE_SCREENSHOT_DIR=/tmp/dustline bash test/menu_capture.sh after 3456 1.4.9
# The 1.4.9 run opens the campaign, plays both Standard reference shifts
# and records Title, Refit, Pause, Leave, Defeat, Victory and Route.
# Optional suffixes: desk (seven out-of-game screens), play (six in-game),
# pause-only or classic-only (single capture each). With layout, render the real first dispatch
# and fixed win/loss examples. Omit layout to run both shifts in full.
# Use test results, never menu capture fixtures, to assess gameplay balance.
# Pass the same script path on both checkouts if the older tree predates it.
# A dedicated display ensures the whole native window is captured on tall screens
# without collecting anything from the player's actual desktop.
set -euo pipefail
scripts=$(cd -- "$(dirname -- "$0")" && pwd)
test -f project.godot
case "${1:-}" in before|after) ;; *) echo 'Specify before or after' >&2; exit 2;; esac
case "${2:-}" in 1920) size=1920x1080;; 3456) size=3456x2168;; *) echo 'Specify 1920 or 3456' >&2; exit 2;; esac
if [[ " $* " == *" 1.4.9 "* && ( $# != 3 || $1 != after ) ]]; then
  echo 'Use after 3456 1.4.9 without other screen or fixture flags' >&2
  exit 2
fi
out=${DUSTLINE_SCREENSHOT_DIR:-"$PWD/screens"}
mkdir -p "$out"
DUSTLINE_SCREENSHOT_DIR=$(cd "$out" && pwd)
export DUSTLINE_SCREENSHOT_DIR
export XDG_DATA_HOME="$DUSTLINE_SCREENSHOT_DIR/share" XDG_CONFIG_HOME="$DUSTLINE_SCREENSHOT_DIR/config" XDG_CACHE_HOME="$DUSTLINE_SCREENSHOT_DIR/cache"
export DUSTLINE_ISOLATED=1 LP_NUM_THREADS=${LP_NUM_THREADS:-2}
xvfb-run -a -s "-screen 0 ${size}x24 -noreset -nolisten tcp" "${GODOT:-godot}" \
  --audio-driver Dummy --resolution "$size" --position 0,0 --windowed -s "$scripts/menu_capture.gd" -- "$@"
