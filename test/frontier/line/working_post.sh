#!/bin/bash
# Same 1920x1080 window, same legal purchases and roadside exercise on both builds.
set -euo pipefail
crew=${1:?crew}
out=$(realpath -m "${2:?output}")
editor=$(realpath "${GODOT:-./godot}")
mkdir -p "$out"
repo=$PWD
for source in current baseline; do
  stage=$(mktemp -d)
  if [[ "$source" == current ]]; then
    ln -s "$repo"/{art,src,test,.godot,main.tscn,project.godot} "$stage/"
  else
    git archive refs/tags/v1.7.2 -- src art test main.tscn project.godot | tar -x -C "$stage"
    cp test/frontier/line/{working_post,crew_reel}.gd "$stage/test/frontier/line/"
    # Both trees use the same imported textures, fonts and music. Copy
    # the cache only after checking their source files. The Long sight
    # meshes are native .res files loaded from each tree separately.
    if git diff --quiet refs/tags/v1.7.2 HEAD -- art ':!art/crew_shift.res'; then
      cp -a "$repo/.godot" "$stage/"
    else
      "$editor" --headless --path "$stage" --import >"$stage/import.log"
    fi
  fi
  export XDG_DATA_HOME="$stage/save"
  # Override maximised mode to avoid interference from the host window manager.
  cat > "$stage/override.cfg" <<'CFG'
[display]
window/size/mode=0
window/size/viewport_width=1920
window/size/viewport_height=1080
window/size/window_width_override=1920
window/size/window_height_override=1080
CFG
  args=("$editor" --path "$stage" --windowed --resolution 1920x1080 --position 0,0 --audio-driver Dummy)
  "${args[@]}" -s test/frontier/line/working_post.gd -- "$out/$source" "$crew" 2>&1 | tee "$stage/road.log"
  test "$(grep -c '^Play · ' "$stage/road.log")" = 9
  ! grep -q 'SCRIPT ERROR:' "$stage/road.log" || exit 1
  if [[ "$source" == current ]]; then
    "${args[@]}" -s test/frontier/line/upgrade_proof.gd -- "$out/steps" "$crew" 2>&1 | tee "$stage/steps.log"
    grep -Fx 'Upgrade sheets: 1/1, 18 native views' "$stage/steps.log"
  fi
done
cd "$out"
zip -q "Workshop-$crew.zip" "current/$crew.png" "baseline/$crew.png" "steps/$crew.png"
