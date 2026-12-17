#!/usr/bin/env bash
# From a freshly imported project. Use a native desktop or wrap the command
# in xvfb-run -a -s "-screen 0 1920x1080x24". No screen scaling or filters.
# For example, for the three spells in one 30 s comparison:
# for shot in spill charge blockade assemble; do bash test/dispatch_film.sh "$shot" /tmp/film; done
# With parallel workers, repeat each take with front or back as the third
# argument. Copy both halves into the output directory and run assemble
# for the three spells, or assemble-auger for the separate Limekiln shot.
set -euo pipefail
take=${1:?spill, charge, blockade, auger or assemble}
out=${2:?output directory}
half=${3:-whole}
mkdir -p "$out"
if [[ "$take" == assemble || "$take" == assemble-auger ]]; then
    (
        cd "$out"
        output=Spells.mp4
        if [[ "$take" == assemble-auger ]]; then
            printf "file '%s.mp4'\n" Auger-front Auger-back > cuts.txt
            output=Auger.mp4
        elif [[ -s spill-front.mp4 ]];then
            printf "file '%s.mp4'\n" {spill,charge,blockade}-{front,back} > cuts.txt
        else
            printf "file '%s.mp4'\n" spill charge blockade > cuts.txt
        fi
        ffmpeg -nostdin -v error -y -f concat -safe 0 -i cuts.txt \
            -c:v copy -c:a aac -b:a 224k -movflags +faststart "$output"
        ffprobe -v error -show_entries stream=codec_name,width,height,duration,nb_frames "$output"
    )
    exit
fi
case "$take" in
    spill|charge|blockade) driver=spell; seconds=10; audio=(-c:a alac); name="$take" ;;
    auger) driver=auger; seconds=7; audio=(-c:a aac -b:a 224k); name=Auger ;;
    *) echo "Choose spill, charge, blockade, auger or assemble." >&2; exit 2 ;;
esac
fps=30
case "$half" in
    whole) ;;
    front|back) name="$name-$half"; fps=15; audio=(-c:a alac) ;;
    *) echo "Choose whole, front or back." >&2; exit 2 ;;
esac
frames=$((seconds*fps))
begin=0
end=$frames
if [[ $half == front ]]; then end=$((frames/2)); fi
if [[ $half == back ]]; then begin=$((frames/2)); fi
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
# MovieWriter takes its file dimensions from the project before the
# window opens. Override that setting only in this disposable project.
# The scripts restore the normal 1280-wide HUD coordinate system.
mkdir "$tmp/stage"
ln -s "$PWD"/{art,src,test,tools,.godot,main.tscn,project.godot} "$tmp/stage/"
cat > "$tmp/stage/override.cfg" <<'CFG'
[display]
window/size/viewport_width=1920
window/size/viewport_height=1080
window/size/window_width_override=1920
window/size/window_height_override=1080
CFG
"${GODOT:-godot}" --path "$tmp/stage" --windowed --resolution 1920x1080 --position 0,0 --audio-driver Dummy \
    --fixed-fps "$fps" --write-movie "$tmp/take.avi" -s "test/${driver}_film.gd" -- "$take" "$half" \
    2>&1 | tee "$out/$take.log"
grep -q "^Captured $take " "$out/$take.log"
if grep -E "ERROR:" "$out/$take.log" | grep -v "resources still in use at exit"; then exit 1; fi
# Discard only engine initialisation, before the first world frame.
size=$(ffprobe -v error -select_streams v:0 -show_entries stream=width,height -of csv=p=0 "$tmp/take.avi")
[[ "$size" == "1920,1080" ]] || { echo "Writer resolution mismatch: $size" >&2; exit 1; }
count=$(ffprobe -v error -select_streams v:0 -show_entries stream=nb_frames -of csv=p=0 "$tmp/take.avi")
skip=$((count-end))
if ((skip < 0 || skip > 3)); then echo "Unexpected movie length $count" >&2; exit 1; fi
at() { awk -v n="$1" -v fps="$fps" 'BEGIN {printf "%.9f",n/fps}'; }
offset=$(at "$((begin+skip))")
duration=$(at "$((end-begin))")
fade=$(awk -v n="$duration" 'BEGIN {printf "%.6f",n-0.04}')
filters="afade=t=in:d=0.025,afade=t=out:st=$fade:d=0.04"
if [[ $half == front ]]; then filters="afade=t=in:d=0.025"; fi
if [[ $half == back ]]; then filters="afade=t=out:st=$fade:d=0.04"; fi
ffmpeg -nostdin -v error -y -ss "$offset" -i "$tmp/take.avi" -t "$duration" \
    -c:v libx264 -crf 15 -threads 3 -pix_fmt yuv420p -preset veryfast \
    -af "$filters" "${audio[@]}" \
    -movflags +faststart "$out/$name.mp4"
ffprobe -v error -show_entries stream=codec_name,width,height,duration,nb_frames "$out/$name.mp4"
