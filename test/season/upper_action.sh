#!/bin/bash
set -euo pipefail
case "$1" in
  bore|clearing|cornice|manifold|mainhead) key="$1";;
  *) exit 2;;
esac
engine="${GODOT:-godot}"
base="$(realpath "${2:?Use an output directory}")/M4-$key"
log="$base.log"
trap 'echo "::error::action encoding failed at line $LINENO"; if [[ -s "$base.json" ]]; then python3 -c "import json,sys;print(\"::error::\",[(x.get(\"duration\"),x.get(\"nb_frames\")) for x in json.load(open(sys.argv[1]))[\"streams\"]])" "$base.json"; fi' ERR
if [[ "${3:-false}" == true ]]; then
  mode=(--headless)
  screen=()
else
  # MovieWriter sizes the AVI from the project before it opens the
  # window. Give the recorder an isolated native viewport as well.
  stage="$base.stage"
  mkdir -p "$stage"
  ln -sfn "$PWD"/{art,src,test,tools,.godot,main.tscn,project.godot} "$stage/"
  cat >"$stage/override.cfg" <<'CONFIG'
[display]
window/size/mode=0
window/size/viewport_width=1920
window/size/viewport_height=1080
window/size/window_width_override=1920
window/size/window_height_override=1080
CONFIG
  mode=(--path "$stage" --windowed --position 0,0 --resolution 1920x1080 --audio-driver Dummy --disable-vsync --write-movie "$base.avi" --fixed-fps 12)
  screen=(xvfb-run -a -s '-screen 0 1920x1080x24 -noreset -nolisten tcp')
fi
timeout 1590 "${screen[@]}" "$engine" "${mode[@]}" -s test/season/upper_action.gd -- "$key" > "$log" 2>&1 || {
  tail -22 "$log" | cut -c1-196 | sed 's/^/::error::/'
  exit 1
}
grep '^ACTION ' "$log" | sed 's/^/::notice::/'
if grep -qE 'SCRIPT ERROR|^ERROR:' <(sed '/ACTION COMPLETE/q' "$log"); then
  tail -22 "$log" | cut -c1-196 | sed 's/^/::error::/'
  exit 1
fi
if [[ "${3:-false}" == true ]]; then exit 0; fi
grep -q '^ACTION COMPLETE ' "$log"
grep "Movie Maker mode" "$log" | sed 's/^/::notice::/'
echo "::notice::Engine movie ready"
count=$(ffprobe -v error -count_packets -select_streams v -show_entries stream=nb_read_packets -of default=nw=1:nk=1 "$base.avi")
echo "::notice::Source film $count frames"
[[ $count -ge 72 ]]
skip=$((count-72))
trim=$(python3 -c 'import sys; print(float(sys.argv[1])/12.)' "$skip")
ffmpeg -loglevel error -y -threads 2 -i "$base.avi" -vf "trim=start_frame=$skip,setpts=PTS-STARTPTS" -af "atrim=start=$trim,asetpts=PTS-STARTPTS,apad=whole_dur=6" -t 6 -pix_fmt yuv420p -vcodec libx264 -threads 2 -crf 17 -maxrate 7M -bufsize 8M -acodec aac -b:a 192k -movflags +faststart "$base.mp4" 2>"$base.fflog" || {
  tail -10 "$base.fflog" | cut -c1-180 | sed 's/^/::error::/'
  exit 1
}
ffprobe -v error -show_streams -of json "$base.mp4" > "$base.json"
python3 - "$base.json" <<'PY'
import json,sys
streams=json.load(open(sys.argv[1]))['streams']
v,a=streams
assert (v['width'],v['height'],v['nb_frames'])==(1920,1080,'72') and a['codec_type']=='audio'
assert abs(float(a['duration'])-6.)<.05
PY
ffmpeg -hide_banner -i "$base.mp4" -af volumedetect -vn -sn -dn -f null /dev/null > "$base.voices" 2>&1
grep -E 'mean_volume|max_volume' "$base.voices" | sed 's/^/::notice::/'
awk '/mean_volume:/{if ($(NF-1) > -60) detected=1} END{exit !detected}' "$base.voices"
