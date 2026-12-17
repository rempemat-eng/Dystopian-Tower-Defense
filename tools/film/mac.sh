#!/usr/bin/env bash
# Execute only on an ephemeral GitHub macOS Actions runner.
set -euo pipefail
test "${GITHUB_ACTIONS:-}" = true
test "$(uname)" = Darwin
cd "$GITHUB_WORKSPACE"
base="$RUNNER_TEMP/dust-film"
mkdir -p "$base" /tmp/films
clang -fobjc-arc -fmodules -framework Cocoa -framework CoreGraphics tools/film/display.m -o "$base/screen"
"$base/screen" "$base/index" &
helper=$!
trap 'kill "$helper" 2>/dev/null || :' EXIT
for i in {1..100}; do
    [[ -s "$base/index" ]] && break
    kill -0 "$helper" 2>/dev/null || break
    sleep .1
done
export SCREEN=$(cat "$base/index" 2>/dev/null || echo 0)
echo "::notice::Requested screen $SCREEN"
# Do not change the game or install any display utilities. Configure only
# the temporary capture project's window and renderer timing.
python3 - <<'PY'
import os
from pathlib import Path
p=Path('test/frontier/line/film.sh')
s=p.read_text().replace('window/size/viewport_width=1920','''window/size/mode=0
window/size/borderless=true
window/size/initial_position_type=2
window/size/initial_screen='''+os.environ['SCREEN']+'''
window/size/viewport_width=1920''').replace('--position 0,0','--screen "$SCREEN"')
p.write_text(s)
p=p.with_name('live_film.gd')
s=p.read_text().replace('print("Starting live dispatch")','''print("Starting live dispatch")
		var display:Window=get_tree().root
		print("Hosted display ",DisplayServer.get_screen_count()," screens ",display.current_screen," initial ",display.size)
		if display.size!=SIZE:
			display.mode=Window.MODE_WINDOWED
			display.borderless=true
			display.current_screen=int(OS.get_environment("SCREEN"))
			display.size=SIZE
			await get_tree().process_frame
			print("Window size ",display.size)
		if display.size!=SIZE:return fail("Need 1920 x 1080, got "+str(display.size))''')
if os.getenv("PROBE")=="true":
    s=s.replace('length=60*fps','length=4*fps')
p.write_text(s)
PY
wave=final
if [[ "$VERSION" != "1.6.2" ]]; then
  case "$STOP" in
    dock) wave=11 ;;
    limekiln|coast) wave=9 ;;
  esac
fi
FPS=12 bash test/frontier/line/film.sh "$STOP" /tmp/films "$wave" whole 2>&1 | tee "$base/live.log" | awk '
  /Hosted display|Window size|OpenGL API|Starting live|Measured |^Film |^Captured |^ERROR|^SCRIPT ERROR|^ERROR:|^Unexpected|^Writer |^duration|^width|^height|^nb_frames/ {print "::notice::" substr($0,1,290); fflush(); next}
  {print}
'
cd /tmp/films
python3 - <<'PY'
import json, os, struct, subprocess
data=json.loads(subprocess.check_output(['ffprobe','-v','error','-show_streams','-of','json','Play.mp4']))
t={p['codec_type']:p for p in data['streams']}
assert int(t['video']['nb_frames'])==(48 if os.getenv('PROBE')=='true' else 720)
assert t['video']['width']==1920 and t['video']['height']==1080 and t['audio']['codec_name']=='aac'
assert abs(float(t['audio']['duration'])-float(t['video']['duration']))<.2
for shot in ['Opening','Midpoint','Final']:
    assert struct.unpack('>II',open(shot+'.png','rb').read(24)[16:24])==(1920,1080)
PY
ffmpeg -i Play.mp4 -af volumedetect -f null - 2>&1 | grep mean_volume | tee sound.txt
sed 's/^/::notice::/' sound.txt
awk '/mean_volume/{if ($(NF-1)<-60) exit 1}' sound.txt
mv Play.mp4 "$STOP-Play.mp4"
zip -q "$STOP-Frames.zip" Opening.png Midpoint.png Final.png
