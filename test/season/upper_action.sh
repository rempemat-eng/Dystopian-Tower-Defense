#!/bin/bash
set -euo pipefail
case "$1" in
  bore|clearing|cornice|manifold|mainhead) key="$1";;
  *) exit 2;;
esac
engine="${GODOT:-godot}"
base="${2:?Use an output directory}/M4-$key"
log="$base.log"
if [[ "${3:-false}" == true ]]; then
  mode=(--headless)
  screen=()
else
  mode=(--resolution 1920x1080 --disable-vsync --write-movie "$base.avi" --fixed-fps 12)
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
duration=$(ffprobe -v error -select_streams v -show_entries stream=duration -of default=nw=1:nk=1 "$base.avi")
trim=$(python3 -c 'import sys; print(max(0.,float(sys.argv[1])-6.))' "$duration")
ffmpeg -loglevel error -y -i "$base.avi" -ss "$trim" -t 6 -pix_fmt yuv420p -vcodec libx264 -threads 2 -crf 17 -maxrate 7M -bufsize 8M -acodec aac -b:a 192k -movflags +faststart "$base.mp4"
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
