extends SceneTree
## Check the physical transients on the unpitched clips, before playback jitter.
const Audio = preload("res://src/audio.gd")
const Game = preload("res://src/game.gd")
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


func check_events(audio: Audio) -> void:
	var game := Game.new()
	audio._next.clear()
	audio.mute(false)
	audio.event({"kind":"shot", "type":"watch", "jump":true})
	check(not audio._players[0].playing, "Secondary arc shares its source's report")
	audio.event({"kind":"shot", "type":"repeater", "branch":0})
	audio.event({"kind":"shot", "type":"flak"})
	check(audio._players[0].stream == audio._rotary and not audio._players[1].playing,
		"One light report for a simultaneous volley, with the correct branch")
	audio.event({"kind":"wash"})
	check(audio._players[1].stream == audio._clips.standpipe, "Spray remains distinct under a volley")

	var boss := {"id":44, "hook":-1, "warning":1.75}
	var level := audio._players[0].volume_db
	audio.sync_traffic([boss], 2, false)
	check(audio._players[0].volume_db < level, "Existing reports yield to the boss")
	for key in ["b", "h"]:
		game.events.clear()
		game._kill(game._make_enemy(game.convoy[key], 1))
		for e in game.events:
			audio.event(e)
	check(game.wrecks.size() == 1 and audio._players[2].stream == audio._clips.kill and
		audio._players[3].stream == audio._clips.wreck, "Only the Bowser leaves an audible wreck")
	audio.play("salvage")
	check(audio._players[3].volume_db < level and audio._players[4].volume_db == level,
		"New combat tails duck under warnings while receipts keep their level")
	audio.set_levels(30, 47)
	check(audio._players[0].volume_db < audio._players[4].volume_db, "Mix survives mid-warning volume change")
	audio.sync_traffic([], 2, false)
	check(audio._players[0].volume_db == audio._players[4].volume_db, "Release immediately when the warning ends")
	audio.mute(true)


func check_gate(audio: Audio) -> void:
	audio._next.clear()
	audio.mute(false)
	var gate := audio._gate
	var pulse := gate.stream as AudioStreamWAV
	check(peak(pulse, 0, 10) > 1000 and peak(pulse, 0, 600) < 32767 and
		peak(pulse, 119, 152) > peak(pulse, 95, 116), "Valve closes, then pressure returns up the line")
	audio.play("jam")
	audio.event({"kind":"leak"})
	var first := gate.get_stream_playback()
	audio.event({"kind":"leak"})
	check(gate.playing and not audio._next.has("leak") and gate.get_stream_playback() == first,
		"Multiple arrivals share one valve slam under a jam horn")
	audio.sync_traffic([{"id":8, "hook":1, "hook_time":.5, "warning":0.}], 2, false)
	check(gate.playing and audio._alerts.hook.playing and not audio._players[0].playing,
		"The hook replaces the jam horn but the physical debit survives")
	audio.play("lost")
	check(audio._dispatch.stream == audio._clips.lost and not audio._alerts.hook.playing and
		gate.get_stream_playback() == first, "Defeat winds down without layering another alarm")
	audio.play("start")
	check(audio._dispatch.stream == audio._clips.start and not gate.playing,
		"Immediate restart releases the previous gate and end signal")
	audio.event({"kind":"leak"})
	check(gate.playing and audio._next.has("leak"), "The free foreground carries the siren")
	audio.set_levels(30, 0)
	check(not gate.playing and not audio._dispatch.playing, "Zero effects stops dedicated and pooled players")
	audio.set_levels(65, 85)
	for player in audio._players:
		player.stream = audio._clips.sight
		player.play()
	audio.play("clear")
	check(audio._dispatch.playing and audio._dispatch.stream == audio._clips.clear, "Receipt survives a full pool")
	audio.mute(true)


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
	check(peak(audio._clips.mortar, 130, 174) > peak(audio._clips.mortar, 104, 129) and
		peak(audio._clips.sight, 221, 242) > peak(audio._clips.sight, 193, 219), "Return strokes follow the reports")
	for cue in ["kill","impact"]:
		var clip := audio._clips[cue]
		check(peak(clip, 286, 313) > peak(clip, 218, 245) and
			peak(clip, 286, 313) > peak(clip, 448, 473), cue + " debris loses energy with each bounce")
	check(peak(audio._clips.kill, 0, 22) == 0 and peak(audio._clips.plate, 0, 21) == 0,
		"Both body and armour responses leave the source transient audible")
	check(peak(audio._clips.lost, 0, 146) == 0 and peak(audio._clips.clear, 0, 160) == 0,
		"The gate pulse has space before either outcome")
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
	check_events(audio)
	check_gate(audio)
	# The dummy mixer releases stopped playback handles asynchronously.
	# Wait after testing immediate mute, before tearing down the audio node.
	await create_timer(.8).timeout
	audio.queue_free()
	await process_frame
	print("Mechanical foley: %d checks, %d failed" % [checks, failed])
	quit(1 if failed else 0)
