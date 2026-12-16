extends SceneTree
## Reproduce the 1.4.6 audio fixture after changes to wave pacing. Use
## godot --windowed --resolution 64x40 --write-movie /tmp/mix.avi --fixed-fps 30 -s test/survey/mix_play.gd
## ffmpeg -ss 0.12 -t 7.8 -i /tmp/mix.avi -vn -c:a aac -b:a 192k /tmp/mix.m4a
## python3 tools/meter_mix.py --check /tmp/mix.m4a
##
## Recorded from 6129584 at test/survey/play_sound.gd -- --stop=0 --at=9:1545.
## In-frame order and duplicates matter for cooldowns and the voice limit.
## There were no active hook, repair or ram alerts in these 240 frames.
const Audio = preload("res://src/audio.gd")
const CUES := {
	"R": {"kind": "shot", "type": "repeater", "branch": 1},
	"M": {"kind": "shot", "type": "mortar", "branch": 0},
	"W": {"kind": "shot", "type": "winch", "branch": 1},
	"I": {"kind": "impact", "type": "mortar"}, "K": {"kind": "kill"}, "J": {"kind": "jam"},
}
const TAPE := {
	3: "R", 7: "IK", 8: "RR", 9: "RR", 12: "I", 13: "W", 15: "RR", 17: "RR", 20: "RR", 22: "RR",
	27: "M", 28: "RRMW", 33: "RR", 34: "RR", 39: "RR", 40: "IRR", 41: "IK", 43: "W", 45: "RRRR",
	51: "RR", 57: "RR", 58: "W", 59: "RR", 60: "M", 62: "MRR", 64: "RR", 68: "R", 73: "IMWR",
	75: "IKM", 77: "R", 82: "RRR", 86: "IKK", 88: "IRRRW", 93: "RR", 94: "R", 99: "RR", 101: "M",
	103: "MW", 105: "RR", 110: "RR", 114: "I", 116: "IK", 118: "W", 124: "RR", 130: "RR",
	133: "W", 135: "MRR", 137: "M", 141: "RR", 146: "R", 148: "IW", 150: "IKKR", 152: "R",
	158: "R", 159: "R", 163: "RW", 164: "R", 168: "M", 169: "R", 170: "MR", 175: "R", 176: "R",
	178: "W", 180: "R", 181: "IR", 183: "I", 187: "R", 193: "W", 194: "RR", 200: "RR", 201: "RR",
	202: "M", 204: "M", 205: "RR", 206: "RR", 208: "W", 211: "J", 212: "RR", 214: "RR", 215: "I",
	217: "I", 218: "RR", 220: "RR", 223: "WRR", 225: "RR", 229: "RR", 231: "RR", 234: "RR",
	236: "M", 237: "RR", 238: "MW",
}


func _initialize() -> void:
	call_deferred("run")


func run() -> void:
	if Engine.get_write_movie_path().is_empty():
		printerr("Use --write-movie /tmp/mix.avi --fixed-fps 30")
		quit(1)
		return
	var sound := Audio.new()
	root.add_child(sound)
	sound.mute(true)
	# Match the start of the recorded picture.
	for frame in 3:
		await process_frame
	sound.sync_music("wave", false, "deadwater")
	sound.mute(false)
	for frame in 240:
		for code in TAPE.get(frame, ""):
			sound.event(CUES[code])
		sound.sync_traffic([], 1, false)
		sound.sync_music("wave", false, "deadwater")
		await RenderingServer.frame_post_draw
	sound.mute(true)
	sound._music.stop()
	await process_frame
	quit()
