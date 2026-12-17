#!/usr/bin/env bash
# From the game root, assemble native pairs without resampling.
# E.g. DUSTLINE_SCREENSHOT_DIR=/tmp/dustline bash test/menu_pairs.sh review/menus
# Optional second argument lists the required panels as quoted, space-separated stems.
set -euo pipefail
project=$PWD
input=${DUSTLINE_SCREENSHOT_DIR:-"$project/screens"}
out=${1:-"$input/comparisons"}
mkdir -p "$out"
out=$(realpath "$out")
cd "$input"
font="$project/art/fonts/barlow-condensed.ttf"
for width in ${DUSTLINE_WIDTHS:-1920 3456}; do
  mkdir -p "$out/$width"
  height=1080
  [[ "$width" == "3456" ]] && height=2168
  for page in ${2:-Title Settings ClassicGuide Route Guide Training Loadout Crew Refit Pause Clear Victory Defeat}; do
    for side in before after; do
      image="$side/$width/$page.png"
      [[ $(LC_ALL=C file -b "$image") == "PNG image data, $width x $height,"* ]] || { echo "Missing or wrong size $image" >&2; exit 1; }
    done
    header=$((width/24))
    size=$((header/2))
    label="drawtext=fontfile='$font':fontsize=$size:fontcolor=0xebdfc4:y=$size-text_h/2"
    name="   /   $page     •     $width × $height"
    # Stay in RGB. Write to a temporary file so an interrupted run can be resumed.
    ffmpeg -nostdin -loglevel error -y -filter_complex_threads 1 \
      -threads 1 -i "before/$width/$page.png" -threads 1 -i "after/$width/$page.png" \
      -filter_complex "[0:v][1:v]hstack=inputs=2,format=rgb24,pad=$((2*width)):$((height+header)):0:$header:0x182322,$label:text='1.4.7$name':x=$((width/2))-text_w/2,$label:text='1.4.8$name':x=$((3*width/2))-text_w/2" \
      -frames:v 1 -threads 1 -pred sub -compression_level 3 -update 1 "$out/$width/.$page.png"
    mv "$out/$width/.$page.png" "$out/$width/$page.png"
    echo "Wrote $out/$width/$page.png"
  done
done
