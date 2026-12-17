#!/bin/bash
# Run with an imported checkout of v1.10.0 and of 2.0.0 using Linux Godot.
set -euo pipefail
old=${1:?Path to v1.10.0}
new=${2:?Path to current checkout}
export DUSTLINE_TEST_HOME
DUSTLINE_TEST_HOME=$(mktemp -d)
trap 'rm -rf -- "$DUSTLINE_TEST_HOME"' EXIT
export XDG_DATA_HOME="$DUSTLINE_TEST_HOME" XDG_CONFIG_HOME="$DUSTLINE_TEST_HOME/config"
touch "$DUSTLINE_TEST_HOME/private-test"
driver=$(realpath "$new/test/finish/cross_edition.gd")
check(){
  "${GODOT:-godot}" --headless --path "$1" -s "$driver" -- "$2" >"$DUSTLINE_TEST_HOME/check" 2>&1 || { cat "$DUSTLINE_TEST_HOME/check"; exit 1; }
  grep -F '0 failed' "$DUSTLINE_TEST_HOME/check"
  if grep -E 'SCRIPT ERROR|^ERROR' "$DUSTLINE_TEST_HOME/check";then exit 1;fi
}
check "$old" issue
original=$(find "$DUSTLINE_TEST_HOME" -name main-06-v8.cfg -type f)
sha256sum "$original" >"$DUSTLINE_TEST_HOME/original"
check "$new" migrate
check "$new" reload
check "$old" rollback
sha256sum -c "$DUSTLINE_TEST_HOME/original"
