#!/usr/bin/env bash
# Partition long replays by map and difficulty. Use a dedicated log per job.
set -euo pipefail
cd "$(dirname "$0")/.."
out=${1:-$(mktemp -d)}
mkdir -p "$out"
export out
export GODOT=${GODOT:-godot}
for stop in 0 1 2 3; do
    for mode in 0 1 2; do echo "$stop $mode"; done
done | xargs -P "${JOBS:-3}" -n 2 bash -c '
  f="$out/$1$2"
  if ! "$GODOT" --headless -s test/matrix_test.gd -- "$1" "$2" >"$f" 2>&1 || grep -q "ERROR:" "$f" || ! grep -q "^Balance matrix: [1-9][0-9]* checks, 0 failed" "$f"; then
      cat "$f" >&2
      exit 1
  fi
  printf "%s%s  %s\n" "$1" "$2" "$(tail -n 1 "$f")"
' matrix
echo "Replay logs in $out"
