extends SceneTree
## Exercise the synthesized foley and looping score without a physical sound device.
const Audio = preload("res://src/audio.gd")
const CUES := [
	"strip", "theft", "winch", "flare", "select", "build", "spill", "repeater",
	"arc", "mortar", "kill", "error", "start", "leak", "salvage", "clear", "won",
	"lost", "menu", "upgrade", "sell", "hook", "tow", "drop", "crush", "jam",
	"shunt", "warning", "rush", "plate", "aim_fan", "scour", "pulse", "rebuild", "returned", "crane",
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
	audio.play("pulse")
	check(not audio._players[8].playing, "Combat leaves room for traffic")
	var started := Time.get_ticks_msec()
	audio.play("jam")
	audio.play("shunt")
	check(audio._players[8].playing and audio._players[9].playing, "Traffic can still be heard")
	check(audio._next.jam - started > 2500, "Nearby jams share a horn cooldown")
	check(audio._next.shunt - started > 750, "Shunts cannot chatter every frame")
	audio.play("scour")
	check(not audio._players[10].playing, "Clearing lime cannot consume player feedback slots")
	audio.play("plate")
	audio.play("returned")
	check(not audio._players[10].playing, "Road effects leave two slots for player feedback")
	audio.play("spill")
	audio.play("select")
	check(audio._players[10].playing and audio._players[11].playing, "Spill and menu feedback survive a jam")
	audio.play("hook")
	audio.play("warning")
	audio.play("rebuild")
	check(audio._alerts.rebuild.playing, "A repair is audible over all twelve one-shots")
	check(audio._alerts.hook.playing and audio._alerts.warning.playing, "Warnings survive full mix")
	audio.mute(true)
	check(not audio._alerts.rebuild.playing, "Mute cancels the welder")
	audio.mute(false)
	for i in 10:
		audio._players[i].stream = audio._clips.menu
		audio._players[i].play()
	audio.play("crane")
	check(audio._players[10].playing and audio._players[10].stream == audio._clips.crane, "Crane feedback gets a player slot over traffic")
	audio.mute(true)
	check(not audio._alerts.hook.playing and not audio._alerts.warning.playing, "Mute stops both alerts")


func check_score(audio: Audio) -> void:
	var music := audio._music
	var score := audio._score
	var cue := audio._players[0]
	var horn := audio._alerts.warning
	audio.set_process(false)
	check(score.stream_count == 2, "Two music arrangements")
	for i in score.stream_count:
		var layer := score.get_sync_stream(i) as AudioStreamOggVorbis
		check(layer != null and layer.loop and layer.loop_offset == 0, "Full-length loop")
		check(is_equal_approx(layer.get_length(), 100.0), "Matched loop lengths")
		check(layer.bpm == 96 and layer.beat_count == 160 and layer.bar_beats == 4, "Forty bars")
	check(score.get_sync_stream(0) != score.get_sync_stream(1), "Distinct build and wave music")
	audio.set_levels(0, 80)
	audio.sync_music("menu", true)
	check(not music.playing, "Zero saved music starts silently")
	audio.set_levels(80, 80)
	audio.sync_music("menu", true)
	audio._process(1.0)
	check(music.playing and music.stream == score, "Title starts the synchronized pair")
	var playback := music.get_stream_playback()
	var full := music.volume_linear
	var effects := cue.volume_linear
	check(full > 0 and score.get_sync_stream_volume(0) == 0, "Title has build arrangement")
	audio.set_levels(40, 80)
	check(is_equal_approx(music.volume_linear, full * .5), "Music level halved")
	check(is_equal_approx(cue.volume_linear, effects), "Independent effects level")
	audio.set_levels(80, 40)
	check(is_equal_approx(cue.volume_linear, effects * .5), "Effects level halved")
	check(is_equal_approx(horn.volume_linear, cue.volume_linear), "Telegraphs use effects level")
	check(is_equal_approx(music.volume_linear, full), "Independent music level")

	audio.sync_music("build", false)
	audio._process(.5)
	check(score.get_sync_stream_volume(1) < -90, "Wave arrangement silent during building")
	audio.sync_music("wave", false)
	audio._process(.625)
	var a := db_to_linear(score.get_sync_stream_volume(0))
	var b := db_to_linear(score.get_sync_stream_volume(1))
	check(is_equal_approx(a, b) and is_equal_approx(a*a + b*b, 1), "Equal-power midpoint")
	audio._process(.625)
	check(score.get_sync_stream_volume(0) < -90 and score.get_sync_stream_volume(1) == 0, "Wave replaces build")
	check(music.get_stream_playback() == playback, "Change arrangement without restarting music")
	var hazard := {"id": 2, "hook": -1, "hook_time": 0, "warning": 1.4}
	audio.sync_traffic([hazard], 2, false)
	audio._process(.2)
	check(music.volume_linear < full and music.pitch_scale == 1, "Telegraph ducks music even at 2x")
	audio.set_levels(80, 0)
	audio.sync_traffic([hazard], 1, false)
	audio.play("upgrade")
	audio._process(.5)
	check(not horn.playing and not cue.playing, "Effects zero suppresses alerts and foley")
	check(music.playing and is_equal_approx(music.volume_linear, full), "Quiet effects release music duck")
	audio.sync_music("wave", true)
	audio._process(.5)
	check(music.volume_linear < full and score.get_sync_stream_volume(1) == 0, "Pause lowers the current arrangement")
	audio.set_levels(0, 65)
	audio.sync_music("wave", false)
	audio.play("upgrade")
	check(music.stream_paused and cue.playing, "Music zero leaves effects audible")
	audio.set_levels(80, 65)
	audio.sync_music("wave", false)
	check(music.get_stream_playback() == playback and music.playing, "Restoring volume resumes the current beat")
	audio.mute(true)
	audio.sync_music("wave", false)
	check(music.stream_paused and not cue.playing, "Mute silences both layers and effects")
	audio.mute(false)
	audio.sync_music("wave", false)
	audio._process(1.0)
	check(music.playing and is_equal_approx(music.volume_linear, full), "Unmute restores saved gains")
	for phase in ["won", "lost"]:
		audio.sync_music(phase, true)
		audio._process(1.25)
		check(music.volume_linear < full and score.get_sync_stream_volume(0) == 0, "End sting has room")
	audio.set_levels(105, -8)
	check(audio._music_level == 100 and audio._effects_level == 0, "Clamp out-of-range levels")
	music.stop()


func check_quarry(audio: Audio) -> void:
	var music := audio._music
	audio.set_levels(75, 75)
	audio.sync_music("menu", true, "limekiln")
	audio._process(1.0)
	var full := music.volume_linear
	check(audio._score.get_sync_stream(0) == Audio.THEMES[0], "Returning from the Cut plays the title score")
	audio.sync_music("build", false, "limekiln")
	audio._process(.1)
	check(music.volume_linear < full and music.volume_linear > 0, "Fade out the old meter")
	audio._process(.1)
	var score := audio._score
	check(score.stream_count == 2 and score == music.stream, "Only the current pair is active")
	for i in 2:
		var layer := score.get_sync_stream(i) as AudioStreamOggVorbis
		check(layer == Audio.QUARRY[i] and layer not in Audio.THEMES, "Dedicated quarry arrangement")
		check(layer.loop and layer.loop_offset == 0, "Quarry loops full length")
		check(is_equal_approx(layer.get_length(), 108.0), "Quarry pair matches length")
		check(layer.bpm == 100 and layer.beat_count == 180 and layer.bar_beats == 4, "45 bars in dotted beats")
	check(score.get_sync_stream(0) != score.get_sync_stream(1), "Two distinct quarry arrangements")
	audio._process(1.0)
	check(is_equal_approx(music.volume_linear, full) and score.get_sync_stream_volume(1) < -90, "Fade in First draw")
	var playback := music.get_stream_playback()
	audio.sync_music("wave", false, "limekiln")
	audio._process(.6)
	var a := db_to_linear(score.get_sync_stream_volume(0))
	var b := db_to_linear(score.get_sync_stream_volume(1))
	check(is_equal_approx(a, b) and is_equal_approx(a*a + b*b, 1), "Equal power after one quarry beat")
	audio._process(.6)
	check(score.get_sync_stream_volume(0) < -90 and score.get_sync_stream_volume(1) == 0, "Wheel slip takes over after two quarry beats")
	audio.sync_music("build", false, "limekiln")
	audio._process(1.2)
	check(music.get_stream_playback() == playback and audio._blend == 0, "Returning to the yard keeps phase")
	audio.mute(true)
	audio.sync_music("menu", true, "limekiln")
	check(not music.playing and audio._score.get_sync_stream(0) == Audio.THEMES[0], "Exit while muted swaps scores silently")
	audio.set_levels(0, 55)
	audio.mute(false)
	audio.sync_music("wave", false, "limekiln")
	check(not music.playing and audio._score.get_sync_stream(1) == Audio.QUARRY[1], "Volume zero loads the right music silently")
	audio.set_levels(65, 55)
	audio.sync_music("wave", false, "limekiln")
	audio._process(1.0)
	check(music.playing and audio._score.get_sync_stream_volume(0) < -90, "Unmute in traffic starts with the wave")
	audio.sync_music("build", false, "deadwater")
	audio._process(.2)
	check(music.playing and audio._score.get_sync_stream(0) == Audio.THEMES[0], "Replaying Deadwater restores its own score")
	music.stop()


func check_exchange(audio: Audio) -> void:
	var music := audio._music
	audio.set_levels(70, 70)
	audio.sync_music("build", false, "salt")
	audio._process(1)
	var score := audio._score
	var full := music.volume_linear
	check(score.stream_count == 2 and score == music.stream and full > 0, "Exchange plays one synchronized pair")
	for i in 2:
		var layer := score.get_sync_stream(i) as AudioStreamOggVorbis
		check(layer == Audio.EXCHANGE[i] and layer not in Audio.QUARRY and layer not in Audio.THEMES, "Exchange has its own arrangements")
		check(layer.loop and layer.loop_offset == 0 and is_equal_approx(layer.get_length(), 100.0), "Both exchange loops wrap on bar 36")
		check(layer.bpm == 108 and layer.beat_count == 180 and layer.bar_beats == 5, "The points change in five")
	check(score.get_sync_stream(0) != score.get_sync_stream(1), "Exchange wave and build tracks differ")
	var playback := music.get_stream_playback()
	audio.sync_music("wave", false, "salt")
	audio._process(60.0 / 108)
	var a := db_to_linear(score.get_sync_stream_volume(0))
	var b := db_to_linear(score.get_sync_stream_volume(1))
	check(is_equal_approx(a, b) and is_equal_approx(a*a+b*b, 1), "One beat to the midpoint")
	audio._process(60.0 / 108)
	check(music.get_stream_playback() == playback and score.get_sync_stream_volume(1) == 0, "Points locked takes over without restarting")
	var truck := {"id": 301, "hook": -1, "warning": 0, "working": true, "repair": .37}
	var first := {"id": 297, "hook": -1, "warning": 0, "working": true, "repair": 1.93}
	var arc := audio._alerts.rebuild
	audio.sync_traffic([truck, first], 2, false)
	audio._process(.15)
	check(arc.playing and arc.pitch_scale == 2 and audio._owners.rebuild == first.id, "Most advanced repair follows convoy speed")
	check(music.volume_linear < full and music.pitch_scale == 1, "Spot welding lowers the band at constant tempo")
	first.working = false
	audio.sync_traffic([first, truck], 1, false)
	check(arc.playing and arc.pitch_scale == 1 and audio._owners.rebuild == truck.id, "Handoff after a repair is interrupted")
	audio.sync_traffic([truck], 1, true)
	check(not arc.playing and audio._owners.rebuild == -1, "Pausing releases the welder")
	audio.sync_traffic([truck], 1, false)
	check(arc.playing and audio._owners.rebuild == truck.id, "Resuming picks up the repair")
	audio.sync_traffic([], 1, false)
	audio._process(.6)
	check(not arc.playing and is_equal_approx(music.volume_linear, full), "Defeating the flatbed brings music back")
	audio.set_levels(70, 0)
	audio.sync_traffic([truck], 1, false)
	check(not arc.playing, "Zero effects level suppresses repair sound")
	audio.set_levels(70, 70)
	audio.sync_music("wave", false, "limekiln")
	audio._process(.2)
	check(audio._score.get_sync_stream(1) == Audio.QUARRY[1], "Direct Salt to quarry handoff keeps the wave")
	audio.mute(true)
	audio.sync_music("build", false, "salt")
	check(not music.playing and audio._score.get_sync_stream(0) == Audio.EXCHANGE[0], "Muted handoff stays silent")
	audio.sync_music("menu", true, "salt")
	check(audio._score.get_sync_stream(0) == Audio.THEMES[0], "Leave Salt for the title arrangement")
	music.stop()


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
		if cue == "aim_fan":
			check(clip.get_length() > .3 and clip.get_length() < .4, "Fan bearing seats within a short turn")
		if cue == "scour":
			check(clip.get_length() < Audio.COOLDOWN_MS.scour / 1000.0, "One gust at a time across adjacent dust patches")
		if cue == "rebuild":
			check(absf(clip.get_length() - 2.5) < .001, "Welding lasts exactly one repair")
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
	check_score(audio)
	check_quarry(audio)
	check_exchange(audio)
	await create_timer(.3).timeout
	audio.queue_free()
	await process_frame
	check(not is_instance_valid(audio), "Audio node released")
	print("Audio cues: %d checks, %d failed" % [checks,failed])
	quit(1 if failed else 0)
