#!/usr/bin/env bash
# Run under a native desktop or xvfb-run -a -s "-screen 0 1920x1080x24".
set -euo pipefail
job=${1:?job}
out=${2:?output directory}
fps=${FPS:-20}
mkdir -p "$out"
out=$(realpath "$out")
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
mkdir "$tmp/stage"
ln -s "$PWD"/{art,src,test,tools,.godot,main.tscn,project.godot} "$tmp/stage/"
cat >"$tmp/stage/override.cfg" <<'CFG'
[display]
window/size/mode=0
window/size/viewport_width=1920
window/size/viewport_height=1080
window/size/window_width_override=1920
window/size/window_height_override=1080
CFG
export XDG_DATA_HOME="$tmp/profile"
log="$out/$job.log"
file="$out/Crew-$job.mp4"
"${GODOT:-godot}" --path "$tmp/stage" --windowed --resolution 1920x1080 --position 0,0 --audio-driver Dummy \
    --fixed-fps "$fps" --write-movie "$tmp/live.avi" -s test/frontier/line/crew_reel.gd -- "$job" "$fps" 2>&1 | tee "$log"
if grep -E "ERROR:" "$log" |grep -v 'resources still in use at exit'; then exit 1; fi
grep -q "^Captured $job " "$log"
for side in Q3 E3; do grep -q "^PROOF $job $side " "$log";done
frames=$((fps*8))
count=$(ffprobe -v error -select_streams v:0 -show_entries stream=nb_frames -of csv=p=0 "$tmp/live.avi")
skip=$((count-frames))
if ((skip<0 || skip>8));then echo "Unexpected AVI length $count" >&2; exit 1; fi
offset=$(awk -v s=$skip -v fps=$fps 'BEGIN {printf "%.8f",s/fps}')
proof=$(grep '^PROOF ' "$log" |paste -sd'|' -)
ffmpeg -nostdin -v error -y -ss "$offset" -i "$tmp/live.avi" -t 8 \
    -c:v libx264 -pix_fmt yuv420p -crf 15 -preset veryfast -threads 3 \
    -af 'afade=t=in:d=0.02,afade=t=out:st=7.96:d=0.04' -c:a aac -b:a 224k \
    -metadata title="Dustline · $job · Q3 / E3" -metadata comment="$proof" \
    -movflags +faststart "$file"
python3 - "$file" "$fps" <<'PY'
import json,subprocess,sys
path,fps=sys.argv[1:]
data=json.loads(subprocess.check_output(['ffprobe','-v','error','-show_streams','-show_format','-of','json',path]))
v,a=data['streams']
assert (v["width"],v["height"])==(1920,1080) and int(v['nb_frames'])==int(fps)*8
assert v['codec_name']=='h264' and a['codec_name']=='aac'
assert all(abs(float(i["duration"])-8)<.09 for i in (v,a))
assert data['format']['tags']['comment'].count('PROOF ')==2
PY
for second in 0 4; do
   ffmpeg -hide_banner -nostdin -ss "$second" -t 4 -i "$file" -vn -af volumedetect -f null - 2>&1 |grep 'mean_volume:' |tee "$tmp/meter"
   awk '/mean_volume/{if ($(NF-1)<-60) exit 1}' "$tmp/meter"
done
