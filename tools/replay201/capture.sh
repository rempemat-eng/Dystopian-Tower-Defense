#!/usr/bin/env bash
# Run on an ephemeral macOS runner after the source import. Use a scratch
# project so no window settings, profiles or source files are ever rewritten.
set -euo pipefail
[[ "$GITHUB_ACTIONS" == true && "$GITHUB_REF" == refs/heads/main && "$(uname)" == Darwin ]]
base="$RUNNER_TEMP/film"
stage="$base/stage"
mkdir -p "$stage"
clang -fobjc-arc -fmodules -framework Cocoa -framework CoreGraphics tools/film/display.m -o "$base/screen"
"$base/screen" "$base/index" &
helper=$!
trap 'kill "$helper" 2>/dev/null || :' EXIT
for i in {1..100}; do
    [[ -s "$base/index" ]] && break
    kill -0 "$helper" 2>/dev/null || break
    sleep .1
done
SCREEN=$(cat "$base/index" 2>/dev/null || echo 0)
export SCREEN
[[ "$SCREEN" =~ ^[0-9]+$ ]]
echo "Requested screen $SCREEN"
for name in art src test tools .godot main.tscn project.godot; do
    ln -s "$PWD/$name" "$stage/"
done
cat > "$stage/override.cfg" <<CFG
[display]
window/size/mode=0
window/size/borderless=true
window/size/initial_position_type=2
window/size/initial_screen=$SCREEN
window/size/viewport_width=1920
window/size/viewport_height=1080
window/size/window_width_override=1920
window/size/window_height_override=1080
CFG
out="$base/proof"
mkdir -p "$out"
trouble() {
    local last note
    last=$(ls -t "$base"/*.log | head -n 1)
    note=$(tail -c 1300 "$last" | tr '\n\r' ' ')
    echo "::error::${note//%/%25}"
}
trap trouble ERR
set -E
take(){
    local mode=$1 fps=$2 limit=$3
    shift 3
    local log="$base/$mode.log"
    "$GODOT" --path "$stage" --windowed --resolution 1920x1080 --screen "$SCREEN" --audio-driver Dummy \
        --fixed-fps "$fps" --quit-after "$limit" "$@" -s test/season/replay201.gd -- "$out" "$mode" 2>&1 | tee "$log"
    if grep -E "ERROR:" "$log" | grep -v "resources still in use at exit"; then exit 1; fi
    grep -qE "^(Captured|Measured) $STOP " "$log"
}
# All traffic is replayed from a new, legal loadout with no saved profile.
"$GODOT" --path "$stage" --headless -s test/season/replay201.gd -- "$out" Measure 2>&1 | tee "$base/Measure.log"
grep -q "^Measured $STOP " "$base/Measure.log"
take Photos 12 52
take Play 12 766 --write-movie "$base/Play.avi"
if [[ $STOP != salt ]]; then take Focus 20 206 --write-movie "$base/Focus.avi";fi
python3 tools/replay201/check.py "$out"
