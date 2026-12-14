extends SceneTree
## Exercise the synthesized foley without a physical sound device.
const Audio = preload("res://src/audio.gd")
const CUES := [
	"strip", "theft", "winch", "flare", "select", "build", "spill", "repeater",
	"arc", "mortar", "kill", "error", "start", "leak", "salvage", "clear", "won",
	"lost", "menu", "upgrade", "sell", "hook", "tow", "drop", "crush", "jam",
	"shunt", "warning", "rush", "plate",
]
var checks := 0
var failed := 0


func _initialize() -> void:
	call_deferred("run")


func check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		push_error(what)


func check_traffic(audio: Audio) -> void:
	audio.mute(false)
	var a := {"id": 101, "hook": 2, "hook_time": 1.12, "warning": 0.0}
	var b := {"id": 102, "hook": 3, "hook_time": .26, "warning": 0.0}
	var boss := {"id": 103, "hook": -1, "hook_time": 0.0, "warning": 1.4}
	var cable := audio._alerts.hook
	var horn := audio._alerts.warning
	audio.sync_traffic([b, a, boss], 1, false)
	check(cable.playing and horn.playing, "Hook and boss warning can sound together")
	check(audio._owners.hook == a.id, "Most urgent hook gets the winch voice")
	audio.sync_traffic([b, a, boss], 2, false)
	check(cable.pitch_scale == 2 and horn.pitch_scale == 2, "Alert speed follows 2x")
	a.hook = -1
	audio.sync_traffic([a, b, boss], 1, false)
	check(audio._owners.hook == b.id and cable.playing, "Hand off after the first cable drops")
	check(cable.pitch_scale == 1 and horn.pitch_scale == 1, "Alerts return to normal speed")
	audio.sync_traffic([a, b, boss], 1, true)
	check(not cable.playing and not horn.playing, "Pause silences both alerts")
	audio.sync_traffic([a, b, boss], 1, false)
	check(cable.playing and horn.playing, "Resume restores active telegraphs")
	b.hook = -1
	audio.sync_traffic([a, b, boss], 1, false)
	check(not cable.playing and horn.playing, "Released wreck stops its winch only")
	boss.warning = 0.0
	audio.sync_traffic([a, b, boss], 1, false)
	check(not horn.playing, "Charge ends the warning")
	a.hook = 2
	audio.sync_traffic([a], 1, false)
	audio.sync_traffic([], 1, false)
	check(not cable.playing, "Defeated Picker leaves no lingering cable sound")
	audio.mute(true)
	audio.sync_traffic([a], 1, false)
	check(not cable.playing, "Mute suppresses active traffic alerts")
	audio.mute(false)
	audio.sync_traffic([a], 1, false)
	audio.reset_traffic()
	check(not cable.playing and audio._owners.hook == -1, "Reset forgets previous run")


func check_busy_mix(audio: Audio) -> void:
	audio.mute(false)
	audio._next.clear()
	for i in 8:
		audio._players[i].stream = audio._clips.menu
		audio._players[i].play()
	audio.play("repeater")
	check(not audio._players[8].playing, "Combat leaves room for traffic")
	var started := Time.get_ticks_msec()
	audio.play("jam")
	audio.play("shunt")
	check(audio._players[8].playing and audio._players[9].playing, "Traffic can still be heard")
	check(audio._next.jam - started > 2500, "Nearby jams share a horn cooldown")
	check(audio._next.shunt - started > 750, "Shunts cannot chatter every frame")
	audio.play("plate")
	check(not audio._players[10].playing, "Road effects leave two slots for player feedback")
	audio.play("spill")
	audio.play("select")
	check(audio._players[10].playing and audio._players[11].playing, "Spill and menu feedback survive a jam")
	audio.play("hook")
	audio.play("warning")
	check(audio._alerts.hook.playing and audio._alerts.warning.playing, "Warnings survive full mix")
	audio.mute(true)
	check(not audio._alerts.hook.playing and not audio._alerts.warning.playing, "Mute stops both alerts")


func run() -> void:
	var audio := Audio.new()
	var start := Time.get_ticks_msec()
	root.add_child(audio)
	print("Synthesized %d cues in %d ms" % [audio._clips.size(), Time.get_ticks_msec() - start])
	check(audio._clips.size() == CUES.size(), "All shipped clips are listed for testing")
	var unique := {}
	for cue in CUES:
		check(audio._clips.has(cue), cue + " audio is missing")
		if not audio._clips.has(cue):
			continue
		var clip: AudioStreamWAV = audio._clips[cue]
		var pcm := clip.data
		var peak := 0
		for i in range(0, pcm.size(), 2):
			peak = maxi(peak, absi(pcm.decode_s16(i)))
		check(peak > 1000 and peak < 32767, cue + " is silent or clipped")
		check(clip.loop_mode == AudioStreamWAV.LOOP_DISABLED, cue + " must play once")
		check(not unique.has(hash(pcm)), cue + " duplicates another cue")
		unique[hash(pcm)] = true
		if cue == "menu":
			check(clip.get_length() >= 2 and clip.get_length() <= 4, "Title length")
		if cue in ["hook", "warning"]:
			check(absf(clip.get_length() - 2) < .001, "Two-second " + cue + " telegraph")
		var player: AudioStreamPlayer = audio._alerts.get(cue, audio._players[0])
		audio.mute(false)
		audio.play(cue)
		check(player.playing and player.stream == clip, cue + " failed to start")
		audio.play(cue)
		check(not audio._players[1].playing, cue + " cooldown")
		audio.mute(true)
		check(not player.playing, cue + " failed to stop")
	check_traffic(audio)
	check_busy_mix(audio)
	# The first frame includes synthesis time. Cooldowns use the wall clock.
	var after_cooldown := Time.get_ticks_msec() + 80
	while Time.get_ticks_msec() < after_cooldown:
		await process_frame
	audio.play("select")
	check(not audio._players[0].playing, "Muting blocks new sounds")
	audio.mute(false)
	audio.play("select")
	check(audio._players[0].playing, "Selection plays again after cooldown")
	await create_timer(.3).timeout
	check(not audio._players[0].playing, "One-shot playback stopped")
	audio.queue_free()
	await process_frame
	check(not is_instance_valid(audio), "Audio node released")
	print("Audio cues: %d checks, %d failed" % [checks,failed])
	quit(1 if failed else 0)
