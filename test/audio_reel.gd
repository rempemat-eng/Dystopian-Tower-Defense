extends SceneTree
## Short event demonstration through the live Godot mixer, including the score.
## godot --headless -s test/audio_reel.gd -- "$PWD/review/feel/audio/Dispatch.wav"
const Audio = preload("res://src/audio.gd")
const Game = preload("res://src/game.gd")
const LENGTH := 12.0
const MARKS := [
	[.12, "start"], [1.15, "repeater"], [1.38, "rotary"], [1.54, "rotary"],
	[1.83, "flak"], [2.23, "sight"], [2.23, "plate"],
	[2.69, "mortar"], [3.11, "impact"], [3.11, "kill"], [3.64, "wreck"],
	[4.26, "hook"], [4.62, "repeater"], [4.86, "repeater"], [5.07, "drop"],
	[5.66, "salvage"], [6.23, "clear"], [7.72, "start"],
	[8.82, "leak"], [9.64, "jam"], [9.94, "leak"], [9.94, "lost"],
]

var sound := Audio.new()
var game := Game.new()


func _initialize() -> void:
	call_deferred("record")


func mark(cue: String) -> void:
	match cue:
		"start", "clear", "lost":
			sound.play(cue)
			var phase := {"start":"wave", "clear":"build", "lost":"lost"}
			sound.sync_music(phase[cue], cue == "lost")
		"hook":
			sound.sync_traffic([{"id":8, "hook":1, "hook_time":0., "warning":0.}], 1, false)
		"drop":
			sound.sync_traffic([], 1, false)
			sound.event({"kind":"drop"})
		"kill", "wreck", "leak":
			var kind := "h" if cue == "wreck" else "b"
			var enemy := game._make_enemy(game.convoy[kind], 1)
			if cue == "leak":
				enemy.distance = game.map.distances.back()
				game._departures()
			else:
				game._kill(enemy)
			for e in game.events:
				sound.event(e)
			game.events.clear()
		"rotary": sound.event({"kind":"shot", "type":"repeater", "branch":0})
		"repeater", "sight", "flak", "mortar": sound.event({"kind":"shot", "type":cue})
		_: sound.event({"kind":cue})


func record() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or not args[0].ends_with(".wav"):
		push_error("Specify a WAV destination after --")
		quit(2)
		return
	root.add_child(sound)
	game.events.clear()
	game.water = 2
	var capture := AudioEffectCapture.new()
	var hz := int(AudioServer.get_mix_rate())
	var count := roundi(LENGTH * hz)
	var index := AudioServer.get_bus_effect_count(0)
	capture.buffer_length = LENGTH + 2.
	AudioServer.add_bus_effect(0, capture)
	sound.sync_music("build", false)
	var cursor := 0
	var deadline := Time.get_ticks_msec() + 60000
	while capture.get_frames_available() < count and Time.get_ticks_msec() < deadline:
		var now := capture.get_frames_available() / float(hz)
		while cursor < MARKS.size() and MARKS[cursor][0] <= now:
			mark(MARKS[cursor][1])
			cursor += 1
		await process_frame
	var samples := capture.get_buffer(count)
	AudioServer.remove_bus_effect(0, index)
	sound.queue_free()
	await process_frame
	if samples.size() != count or capture.get_discarded_frames() or cursor != MARKS.size():
		push_error("Incomplete master capture")
		quit(1)
		return
	var pcm := PackedByteArray()
	pcm.resize(count * 4)
	var peak := 0.
	for i in count:
		peak = maxf(peak, maxf(absf(samples[i].x), absf(samples[i].y)))
		var scale := 32767. * minf(1., (count - 1 - i) / (.23 * hz))
		pcm.encode_s16(i * 4, roundi(samples[i].x * scale))
		pcm.encode_s16(i * 4 + 2, roundi(samples[i].y * scale))
	if peak >= 1. or peak < .03:
		push_error("Silent or overloaded master")
		quit(1)
		return
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.stereo = true
	clip.mix_rate = hz
	clip.data = pcm
	print("Master %.2f dBFS, %d stereo frames, %d Hz" % [linear_to_db(peak), count, hz])
	quit(clip.save_to_wav(args[0]))
