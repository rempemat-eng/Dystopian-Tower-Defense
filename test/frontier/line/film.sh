#!/usr/bin/env bash
# From the imported project root, under e.g. xvfb-run -a -s '-screen 0 1920x1080x24'.
# bash test/frontier/line/film.sh mill /tmp/mill [wave or final] [whole|front|back|stills|brief|join]
set -euo pipefail
site=${1:?campaign stop id}
out=${2:?output directory}
wave=${3:-final}
shot=${4:-whole}
fps=${FPS:-12}
mkdir -p "$out"
out=$(realpath "$out")
case "$shot" in
    join)
        cd "$out"
        printf "file '%s.mp4'\n" Play-front Play-back > join.txt
        ffmpeg -nostdin -v error -y -f concat -safe 0 -i join.txt -c:v copy -c:a aac -b:a 224k -movflags +faststart Play.mp4
        ffprobe -v error -show_entries stream=codec_name,width,height,duration,nb_frames Play.mp4
        exit ;;
    whole|front|back|stills|brief) ;;
    *) echo "Choose whole, front, back, stills or join." >&2; exit 2 ;;
esac
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
mkdir "$tmp/stage"
ln -s "$PWD"/{art,src,test,tools,.godot,main.tscn,project.godot} "$tmp/stage/"
cat > "$tmp/stage/override.cfg" <<'CFG'
[display]
window/size/viewport_width=1920
window/size/viewport_height=1080
window/size/window_width_override=1920
window/size/window_height_override=1080
CFG
export XDG_DATA_HOME="$tmp/profile"
log="$out/$site-$shot.log"
movie=()
# A failed deferred call must not leave the window recording indefinitely.
limit=40
if [[ "$shot" != stills && "$shot" != brief ]]; then
    movie=(--write-movie "$tmp/play.avi")
    limit=$((limit+60*fps))
fi
"${GODOT:-godot}" --path "$tmp/stage" --windowed --resolution 1920x1080 --position 0,0 --audio-driver Dummy \
    --fixed-fps "$fps" --quit-after "$limit" "${movie[@]}" -s test/frontier/line/live_film.gd -- "$site" "$out" "$wave" "$shot" "$fps" \
    2>&1 | tee "$log"
grep -q "^Captured $site " "$log"
if grep -E "ERROR:" "$log" | grep -v "resources still in use at exit"; then exit 1; fi
if [[ "$shot" == stills || "$shot" == brief ]]; then exit; fi
name=Play
audio=(-c:a aac -b:a 224k)
if [[ "$shot" != whole ]]; then name="Play-$shot"; audio=(-c:a alac); fi
size=$(ffprobe -v error -select_streams v:0 -show_entries stream=width,height -of csv=p=0 "$tmp/play.avi")
[[ "$size" == "1920,1080" ]] || { echo "Writer resolution mismatch: $size" >&2; exit 1; }
count=$(ffprobe -v error -select_streams v:0 -show_entries stream=nb_frames -of csv=p=0 "$tmp/play.avi")
frames=$(awk '/^Captured / {print $3}' "$log")
skip=$((count-frames))
if ((skip < 0 || skip > 32)); then echo "Unexpected movie length $count" >&2; exit 1; fi
at() { awk -v n="$1" -v fps="$fps" 'BEGIN {printf "%.9f",n/fps}'; }
offset=$(at "$skip")
duration=$(at "$frames")
fade=$(awk -v n="$duration" 'BEGIN {printf "%.6f",n-0.04}')
filters="afade=t=in:d=0.025,afade=t=out:st=$fade:d=0.04"
if [[ "$shot" == front ]]; then filters="afade=t=in:d=0.025"; fi
if [[ "$shot" == back ]]; then filters="afade=t=out:st=$fade:d=0.04"; fi
ffmpeg -nostdin -v error -y -ss "$offset" -i "$tmp/play.avi" -t "$duration" \
    -c:v libx264 -crf 15 -threads 3 -pix_fmt yuv420p -preset veryfast \
    -af "$filters" "${audio[@]}" -movflags +faststart "$out/$name.mp4"
ffprobe -v error -show_entries stream=codec_name,width,height,duration,nb_frames "$out/$name.mp4"
