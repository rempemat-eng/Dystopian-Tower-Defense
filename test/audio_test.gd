extends SceneTree
## Exercise the synthesized foley and looping score without a physical sound device.
const Audio = preload("res://src/audio.gd")
const CUES := [
	"ball","ferry_hand","bore",
	"charge","detonate","blockade","breach",
	"drill_in","drill_out",
	"blade","nest","gang","scale","bell","condenser","block","sorter","capstan","grit","decant",
	"strip", "theft", "winch", "watch", "select", "build", "spill", "repeater",
	"pitch", "standpipe", "sight", "flak", "rack", "impact", "mortar", "kill", "wreck", "error", "start", "leak", "salvage", "clear", "won",
	"lost", "menu", "upgrade", "sell", "hook", "tow", "drop", "crush", "jam",
	"shunt", "warning", "rush", "plate", "aim_fan", "scour", "comb", "rebuild", "returned", "crane", "repair", "pump", "tide",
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


# Measure the fraction of a release carried by one audible action, not
# its raw sample hash. Duplicating the Ratchet and trimming its gain, for
# example, should not pass as a separate magazine-fed report.
func energy_in(clip: AudioStreamWAV, start: float, end: float) -> float:
	var pcm := clip.data
	var first := roundi(start * clip.mix_rate) * 2
	var last := roundi(end * clip.mix_rate) * 2
	var band := 0.
	var total := 0.
	for i in range(0, pcm.size(), 2):
		var sample := float(pcm.decode_s16(i))
		total += sample * sample
		if first <= i and i < last:
			band += sample * sample
	return band / maxf(1., total)


func check_posts(audio: Audio) -> void:
	var jobs := preload("res://src/union_mark.gd").DEPTS.keys()
	var actions := ["gang","scale","bell","condenser","block","sorter","capstan","grit","decant"]
	check(jobs.size() == 24, "Every Union post has a report")
	for job: String in jobs:
		audio.mute(false)
		audio._next.clear()
		audio.event({"kind": "act" if job in actions else "shot", "type": job})
		var voice := audio._players[0]
		check(voice.playing and voice.stream == audio._clips[job], job + " routed the wrong release")
		check(audio._combat_streams.has(voice.stream), job + " ignores combat ducking")
		audio.mute(true)
	var bank := audio._clips
	check(energy_in(bank.bore, .180, .32) > .003, "Bore gun shaft guide never seats")
	check(energy_in(bank.ball, .07, .30) > .06, "Wrecking ball chain lacks a return stroke")
	check(energy_in(bank.ferry_hand, .11, .18) > .01, "Quay runner breech has no latch")
	check(energy_in(bank.nest, .10, .16) < .01, "Gun nest magazine latch closes promptly")
	check(energy_in(bank.repeater, .10, .16) > .03, "Ratchet link did not land on the sill")
	check(energy_in(bank.sight, .2, .31) > .13, "Long sight bolt did not seat after the echo")
	check(energy_in(bank.flak, .07, .11) > .24, "Cloudburst lost its second barrel")
	check(energy_in(bank.pitch, .14, .22) > .2, "Pitch pot pilot never catches")
	check(energy_in(bank.standpipe, .26, .32) > .07, "Standpipe valve does not seat")
	check(energy_in(bank.condenser, .11, .27) > .22, "Condenser lost the impeller pulses")
	# At a busy bend a freshly lit cab can be shot on the same step.
	for order in [["watch", "repeater"], ["repeater", "watch"]]:
		audio.mute(false)
		audio._next.clear()
		for job in order:
			audio.event({"kind": "shot", "type": job})
		check(audio._players[1].playing and audio._players[1].stream == bank[order[1]], "Shutter and gun share the same tick")
		audio.mute(true)
	audio._next.clear()


func check_traffic(audio: Audio) -> void:
	audio.mute(false)
	var a := {"id": 101, "hook": 2, "hook_time": 1.12, "warning": 0.0}
	var b := {"id": 102, "hook": 3, "hook_time": .26, "warning": 0.0}
	var boss := {"id": 103, "hook": -1, "hook_time": 0.0, "warning": 1.4}
	var cable := audio._alerts.hook
	var horn := audio._alerts.warning
	var arc := audio._alerts.rebuild
	var truck := {"id": 104, "hook": -1, "warning": 0., "working": true, "repair": .29}
	# A working Patch balloon has no flatbed rebuild timer.
	var patch := {"id": 105, "hook": -1, "warning": 0., "working": true}
	audio.sync_traffic([patch], 1, false)
	check(not arc.playing, "Only a flatbed can start the rebuild cue")
	audio.sync_traffic([b, a, boss], 1, false)
	check(not cable.playing and horn.playing, "Boss owns the foreground")
	audio.sync_traffic([truck, b, a, boss], 2, false)
	check(not cable.playing and not arc.playing and horn.pitch_scale == 2, "2x keeps one urgent voice")
	audio.sync_traffic([boss, a, truck, b], 1, false)
	check(audio._owner == boss.id and horn.pitch_scale == 1, "Order independent. Return to normal speed")
	audio.sync_traffic([boss, a, truck, b], 1, true)
	check(not cable.playing and not horn.playing and not arc.playing, "Pause silences all alerts")
	audio.sync_traffic([boss, a, truck, b], 1, false)
	check(horn.playing and not cable.playing, "Resume only the active telegraph")
	boss.warning_seconds = 2.5
	audio.sync_traffic([boss], 2, false)
	check(is_equal_approx(horn.pitch_scale, 1.6), "Longer machine signal finishes on the last tick at 2x")
	boss.erase("warning_seconds")
	boss.warning = 0.
	audio.sync_traffic([truck, a, b], 2, false)
	check(not horn.playing and not cable.playing and not arc.playing, "Leave room after a charge")
	audio._process(Audio.ALERT_GAP * .9)
	audio.sync_traffic([truck, a, b], 2, false)
	check(not cable.playing, "2x still uses a real-time gap")
	audio._process(Audio.ALERT_GAP * .11)
	audio.sync_traffic([truck, a, b], 2, false)
	check(cable.playing and not arc.playing and audio._owner == a.id, "Most urgent hook before the welder")
	check(cable.pitch_scale == 2, "Winch follows 2x")
	a.hook = -1
	audio.sync_traffic([truck, a, b], 1, false)
	check(not cable.playing, "Handoff is not instantaneous")
	audio._process(Audio.ALERT_GAP)
	audio.sync_traffic([truck, a, b], 1, false)
	check(audio._owner == b.id and cable.playing, "Handoff to the remaining cable")
	check(cable.pitch_scale == 1, "Alerts return to normal speed")
	b.hook = -1
	audio.sync_traffic([truck, patch], 2, false)
	audio._process(Audio.ALERT_GAP)
	audio.sync_traffic([truck, patch], 2, false)
	check(not cable.playing and arc.playing, "Repair takes over at current progress")
	boss.warning = 1.5
	audio.sync_traffic([truck, boss], 2, false)
	check(not arc.playing and horn.playing, "Boss interrupts repair without waiting")
	boss.warning = 0.
	audio.sync_traffic([truck, patch], 2, false)
	audio._process(Audio.ALERT_GAP)
	audio.sync_traffic([], 2, false)
	check(not arc.playing and not horn.playing, "No stale alarm when a repair stops during the gap")
	a.hook = 2
	a.hook_seconds = 3.5
	b.hook = 3
	audio.sync_traffic([a, b], 1, false)
	check(audio._owner == b.id, "Safety cable loses priority to a hook completing sooner")
	audio.sync_traffic([], 1, false)
	check(not cable.playing, "Defeated Picker leaves no lingering cable sound")
	audio.mute(true)
	audio.sync_traffic([a], 1, false)
	check(not cable.playing, "Mute suppresses active traffic alerts")
	audio.mute(false)
	audio.sync_traffic([a], 1, false)
	audio.reset_traffic()
	check(not cable.playing and audio._owner == -1, "Reset forgets previous run")


func check_busy_mix(audio: Audio) -> void:
	audio.mute(false)
	audio._next.clear()
	for i in 8:
		audio._players[i].stream = audio._clips.menu
		audio._players[i].play()
	audio.play("repeater")
	audio.play("comb")
	check(not audio._players[8].playing, "Combat leaves room for traffic")
	var started := Time.get_ticks_msec()
	audio.play("jam")
	audio.play("shunt")
	check(audio._players[8].playing and audio._players[9].playing, "Traffic can still be heard")
	check(audio._next.jam - started > 2500, "Nearby jams share a horn cooldown")
	check(audio._next.shunt - started > 750, "Shunts cannot chatter every frame")
	audio.play("leak")
	audio.play("rush")
	check(not audio._next.has("leak") and not audio._next.has("rush"), "Road horns never stack")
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
	check(not audio._alerts.rebuild.playing and not audio._alerts.warning.playing, "Batch resolves after movement")
	var truck := {"id": 104, "hook": -1, "warning": 0., "working": true, "repair": .29}
	audio.sync_traffic([truck], 2, false)
	check(audio._alerts.rebuild.playing and not audio._players[8].playing, "Repair displaces the jam horn")
	audio.play("rush")
	check(not audio._next.has("rush"), "Active repair suppresses incidental horns")
	truck.warning = .85
	audio.sync_traffic([truck], 2, false)
	check(not audio._alerts.rebuild.playing and audio._alerts.warning.playing, "One warning survives the full mix")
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
	audio.play("leak")
	audio._process(.12)
	check(audio._gate.playing and music.volume_linear < full, "The debit clears room in the score")
	var pressure := music.volume_linear
	var hazard := {"id": 2, "hook": -1, "hook_time": 0, "warning": 1.4}
	audio.sync_traffic([hazard], 2, false)
	audio._process(.2)
	check(audio._gate.playing and music.volume_linear < pressure, "Boss takes priority over a draining depot")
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


func check_district_keys(audio: Audio) -> void:
	audio.mute(true)
	for pair in [["mill", Audio.QUARRY], ["canal", Audio.THEMES], ["thaw", Audio.EXCHANGE], ["dock", Audio.COAST],
		["beds", Audio.COAST], ["gallery", Audio.EXCHANGE], ["zero", Audio.THEMES], ["taps", Audio.QUARRY]]:
		audio.sync_music("wave", false, pair[0])
		check(audio._score.get_sync_stream(1) == pair[1][1], "Benchmark uses the shift's wave score at " + pair[0])
	audio.sync_music("menu", true, "dock")
	check(audio._score.get_sync_stream(0) == Audio.THEMES[0], "A district return respects the title score")
	audio.mute(false)
	audio._music.stop()


func snap_fraction(clip: AudioStreamWAV) -> float:
	# Goertzel bins in the attack only, before the longer resonance and tail.
	var count := roundi(.05 * clip.mix_rate)
	var samples := clip.data
	var total := 0.
	var attack := PackedFloat64Array()
	for i in count:
		var value := float(samples.decode_s16(i * 2))
		total += value * value
		attack.append(value)
	var band := 0.
	for bin in range(100, 250): # 20 Hz per bin, 2 to 5 kHz
		var k := 2. * cos(TAU * bin / count)
		var a := 0.
		var b := 0.
		for sample in attack:
			var v: float = sample + k * a - b
			b = a
			a = v
		band += a * a + b * b - k * a * b
	return 2. * band / maxf(total * count, 1.)


func check_output(audio: Audio) -> void:
	var buses := AudioServer.bus_count
	Audio._ensure_buses()
	var bed := AudioServer.get_bus_index(Audio.BED)
	var mix := AudioServer.get_bus_index(Audio.OUTPUT)
	check(AudioServer.bus_count == buses, "A new region must not duplicate the effects chain")
	check(AudioServer.get_bus_send(bed) == Audio.OUTPUT, "Traffic and music share the final limiter")
	var eq := AudioServer.get_bus_effect(bed, 0) as AudioEffectEQ10
	check(eq.get_band_gain_db(2) <= -5. and eq.get_band_gain_db(3) <= -3., "Clear room at 125 and 250 Hz")
	var limiter := AudioServer.get_bus_effect(mix, 0) as AudioEffectHardLimiter
	check(limiter.ceiling_db <= -1. and limiter.ceiling_db >= -2., "Overlap leaves true-peak headroom")
	check(audio._music.bus == Audio.BED and audio._gate.bus == Audio.OUTPUT, "The depot bypasses traffic EQ")
	for player in audio._alerts.values():
		check(player.bus == Audio.OUTPUT, "Telegraphs bypass traffic EQ")
	for cue in ["repeater", "nest", "sight", "mortar", "flak", "wreck", "kill", "impact", "plate"]:
		check(snap_fraction(audio._clips[cue]) > .075, "Missing bright attack on " + cue)
	audio._recording = true
	audio._movie_ms = 1000.
	audio._next.clear()
	audio.play("shunt")
	audio.play("repeater")
	check(audio._players[0].bus == Audio.BED and audio._players[1].bus == Audio.OUTPUT, "Shunt under the volley")
	audio.play("nest")
	check(not audio._next.has("nest"), "A slow render cannot pile up simultaneous reports")
	audio._process(.05)
	audio.play("nest")
	check(audio._next.nest == 1050 + Audio.COOLDOWN_MS.nest, "Movie Maker advances on the audio timeline")
	var dry := audio._players[1].volume_db
	audio.play("impact")
	check(audio._players[1].volume_db < dry - 5., "A hit cuts through an ongoing burst")
	audio.reset_traffic()
	check(is_equal_approx(dry, audio._players[1].volume_db), "Pause or retry during a hit releases ducking")
	audio.mute(true)
	audio._next.clear()
	audio._recording = false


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
	check(arc.playing and arc.pitch_scale == 2 and audio._owner == first.id, "Most advanced repair follows convoy speed")
	check(music.volume_linear < full and music.pitch_scale == 1, "Spot welding lowers the band at constant tempo")
	first.working = false
	audio.sync_traffic([first, truck], 1, false)
	check(not arc.playing, "Leave room when a repair is interrupted")
	audio._process(Audio.ALERT_GAP)
	audio.sync_traffic([first, truck], 1, false)
	check(arc.playing and arc.pitch_scale == 1 and audio._owner == truck.id, "Handoff after a repair is interrupted")
	audio.sync_traffic([truck], 1, true)
	check(not arc.playing and audio._owner == -1, "Pausing releases the welder")
	audio.sync_traffic([truck], 1, false)
	check(arc.playing and audio._owner == truck.id, "Resuming picks up the repair")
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


func check_coast(audio: Audio) -> void:
	audio.mute(false)
	audio.sync_music("build", false, "coast")
	audio._process(1)
	var score := audio._score
	var clock := audio._music.get_stream_playback()
	check(score.stream_count == 2 and score.get_sync_stream(0) != score.get_sync_stream(1), "Two Works arrangements")
	for i in 2:
		var layer := score.get_sync_stream(i) as AudioStreamOggVorbis
		check(layer == Audio.COAST[i] and layer not in Audio.EXCHANGE, "Dedicated coastal arrangement")
		check(layer.loop and layer.loop_offset == 0 and is_equal_approx(layer.get_length(), 96.0), "Both coastal loops wrap after 48 bars")
		check(layer.bpm == 90 and layer.beat_count == 144 and layer.bar_beats == 3, "Three chain clicks per turn")
	audio.sync_music("wave", false, "coast")
	audio._process(60.0 / 90)
	var a := db_to_linear(score.get_sync_stream_volume(0))
	var b := db_to_linear(score.get_sync_stream_volume(1))
	check(is_equal_approx(a, b) and is_equal_approx(a*a+b*b, 1), "Both meters meet at full power")
	audio._process(60.0 / 90)
	check(audio._music.get_stream_playback() == clock and score.get_sync_stream_volume(1) == 0, "Breakers joins in time")
	audio._next.clear()
	audio.play("tide")
	audio.play("rush")
	check(audio._next.has("tide") and not audio._next.has("rush"), "Tide bell holds off incidental road horns")
	audio.sync_traffic([{"id": 9, "warning": .5, "hook": -1}], 2, false)
	check(not audio._players[0].playing and audio._alerts.warning.playing, "Boss cuts through the tide bell")
	audio.play("pump")
	check(audio._players[0].playing and audio._players[0].stream == audio._clips.pump, "Pump response survives alerts")
	audio.mute(true)
	audio._music.stop()


func check_outfall(audio: Audio) -> void:
	audio.mute(false)
	audio.sync_music("won", true, "coast")
	audio._process(1.)
	var win := audio._music.volume_linear
	audio.sync_music("ending", true, "coast")
	audio._process(.21)
	audio._process(1.)
	var track := audio._score.get_sync_stream(0) as AudioStreamOggVorbis
	check(audio._score.stream_count == 1 and track == Audio.OUTFALL, "Ending gives the band a coda")
	check(track.loop and is_equal_approx(track.get_length(), 24.) and track.loop_offset == 0, "Coda loops through the credits")
	check(track.bpm == 90 and track.beat_count == 36 and track.bar_beats == 3, "Coda stays in the Works meter")
	check(audio._music.volume_linear > win and audio._gain == 1., "Illustrations bring the music up to full volume")
	var clock := audio._music.get_stream_playback()
	audio.sync_music("credits", true)
	audio._process(1.)
	check(audio._music.get_stream_playback() == clock, "Credits continue the final phrase")
	audio.sync_music("menu", true)
	audio._process(.21)
	check(audio._score.stream_count == 2 and audio._score.get_sync_stream(0) == Audio.THEMES[0], "Leaving the coda restores the title arrangement")
	audio.mute(true)
	audio.sync_music("credits", true)
	check(not audio._music.playing and audio._score.get_sync_stream(0) == track, "Credits from the title respect mute")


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
		if cue == "repair":
			check(clip.get_length() < Audio.COOLDOWN_MS.repair / 1000.0, "Repeated refills leave room for the coupler")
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
		if cue in audio._alerts:
			audio._follow(cue, 1, 0., 1.)
		check(player.playing and player.stream == clip, cue + " failed to start")
		audio.play(cue)
		check(not audio._players[1].playing, cue + " cooldown")
		audio.mute(true)
		check(not player.playing, cue + " failed to stop")
	check_posts(audio)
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
	# The mixer uses real time, even when --fixed-fps advances several
	# seconds of game time before the next audio buffer is consumed.
	check(audio._clips.select.get_length() < .3, "Selector detent fits the feedback window")
	var mixer_deadline := Time.get_ticks_msec() + 1000
	while audio._players[0].playing and Time.get_ticks_msec() < mixer_deadline:
		await process_frame
	check(not audio._players[0].playing, "Selector did not finish on the audio clock")
	var gain := audio._bed_db(audio._clips.repeater)
	var impact := audio._bed_db(audio._clips.impact)
	var salvage := audio._bed_db(audio._clips.salvage)
	check(impact > gain + 6., "Landings are in front of repeated shots")
	audio._duck=Audio.RELEASE
	check(audio._bed_db(audio._clips.repeater)<gain-4.,"A blast opens space in the combat bed")
	check(audio._bed_db(audio._clips.impact)==impact and audio._bed_db(audio._clips.salvage)==salvage,"Landings and receipts stay clear")
	audio._process(.25)
	check(audio._bed_db(audio._clips.repeater)==gain,"Recover after one short beat")
	check_score(audio)
	check_quarry(audio)
	check_exchange(audio)
	check_coast(audio)
	check_outfall(audio)
	check_district_keys(audio)
	check_output(audio)
	# Give the mixer real time to release the stopped music streams.
	var release_at := Time.get_ticks_msec()+300
	while Time.get_ticks_msec()<release_at:
		await process_frame
	audio.queue_free()
	await process_frame
	check(not is_instance_valid(audio), "Audio node released")
	print("Audio cues: %d checks, %d failed" % [checks,failed])
	quit(1 if failed else 0)
