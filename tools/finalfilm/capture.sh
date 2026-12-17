#!/usr/bin/env bash
# Run on an ephemeral macOS runner after the source import. Use a scratch
# project so no window settings, profiles or source files are ever rewritten.
set -euo pipefail
[[ "$GITHUB_ACTIONS" == true && "$GITHUB_REF" == refs/heads/campaign-qa && "$(uname)" == Darwin ]]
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
python3 tools/finalfilm/plan.py "$STOP" "$base" --commit "$GITHUB_SHA"
out="$base/$STOP"
for take in Opening Midpoint Final Play; do
    log="$out/$take.log"
    if [[ "$take" == Play ]]; then
        set -- --write-movie "$base/play.avi" --quit-after 762
    else
        set -- --quit-after 42
    fi
    "$GODOT" --path "$stage" --windowed --resolution 1920x1080 --screen "$SCREEN" --audio-driver Dummy \
        --fixed-fps 12 "$@" -s test/ultra/film.gd -- "$out" "$take" 2>&1 | tee "$log"
    grep -q "^Captured $STOP " "$log"
    if grep -E "ERROR:" "$log" | grep -v "resources still in use at exit"; then exit 1; fi
done
python3 tools/finalfilm/finish.py "$out" "$base/play.avi" "$RUNNER_TEMP/review"
