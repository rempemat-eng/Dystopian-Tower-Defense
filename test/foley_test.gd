extends SceneTree
## Check the physical transients on the unpitched clips, before playback jitter.
const Audio = preload("res://src/audio.gd")
var checks := 0
var failed := 0


func _initialize() -> void:
	call_deferred("run")


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		push_error(label)


func peak(clip: AudioStreamWAV, from_ms: int, to_ms: int) -> int:
	var pcm := clip.data
	var value := 0
	var scale := clip.mix_rate / 1000.
	for i in range(roundi(from_ms * scale), mini(roundi(to_ms * scale), pcm.size() >> 1)):
		value = maxi(value, absi(pcm.decode_s16(i * 2)))
	return value


func run() -> void:
	var audio := Audio.new()
	root.add_child(audio)
	var basic := audio._clips.repeater
	var rotary := audio._rotary
	var cable := audio._clips.winch
	var shutter := audio._clips.watch
	check(rotary.data != basic.data and rotary.loop_mode == AudioStreamWAV.LOOP_DISABLED, "A separate rotary one-shot")
	check(peak(rotary, 0, 200) < 32767 and peak(rotary, 0, 10) > 1000, "Rotary attack is audible without clipping")
	check(peak(basic, 104, 119) > 2 * peak(basic, 87, 102), "A case lands after the main report")
	check(peak(rotary, 77, 102) > 2 * peak(basic, 77, 102), "Only the rotary clutch is still turning")
	check(peak(cable, 170, 187) > peak(cable, 150, 169), "Cable snaps tight after the reel speeds up")
	check(peak(shutter, 95, 111) > peak(shutter, 80, 94) and shutter.get_length() <= .19, "Shutter closes within the glint")

	var prints := {}
	for name in Audio.COMBAT:
		var clip:AudioStreamWAV = audio._clips[name]
		check(clip.loop_mode == AudioStreamWAV.LOOP_DISABLED and Audio.COOLDOWN_MS.has(name),name+" has a limited one-shot")
		check(not prints.has(hash(clip.data)),name+" has its own recording")
		prints[hash(clip.data)] = name
	check(peak(audio._clips.comb,48,63)>peak(audio._clips.comb,30,47),"Second Road comb link slaps after the first")
	check(peak(audio._clips.flak,74,86)>peak(audio._clips.flak,60,73),"Flak has two separated transients")
	check(peak(audio._clips.standpipe,261,270)>peak(audio._clips.standpipe,247,260),"Valve seats as the spray dies")
	check(audio._clips.mortar.get_length()<.25 and audio._clips.impact.get_length()>.4,"Short lob and longer impact can be played on separate ticks")
	var voice := audio._players[0]
	audio.play("repeater", 0)
	check(voice.stream == rotary and voice.playing, "Ratchet selects the prebuilt clutch clip")
	audio.play("repeater", 1)
	check(not audio._players[1].playing, "Switching takes cannot bypass the shared cooldown")
	audio.mute(true)
	check(not voice.playing, "Mute cuts the rotary take")
	audio.mute(false)
	for branch in [-1, 1]:
		audio._next.clear()
		audio.play("repeater", branch)
		check(voice.stream == basic and voice.playing, "Base and split feed keep the single report")
		voice.stop()
	audio.play("winch", 0)
	check(voice.stream == cable and voice.playing, "Other branches keep their own sound")
	audio.mute(true)
	# The dummy mixer releases stopped playback handles asynchronously.
	# Wait after testing immediate mute, before tearing down the audio node.
	await create_timer(.8).timeout
	audio.queue_free()
	await process_frame
	print("Mechanical foley: %d checks, %d failed" % [checks, failed])
	quit(1 if failed else 0)
