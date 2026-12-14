extends SceneTree
## Exercise the synthesized foley without a physical sound device.
const Audio = preload("res://src/audio.gd")
const CUES := [
	"strip", "theft", "winch", "flare", "select", "build", "boost", "repeater",
	"arc", "mortar", "kill", "error", "start", "leak", "salvage", "clear", "won",
	"lost", "menu", "upgrade", "sell",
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


func run() -> void:
	var audio := Audio.new()
	var start := Time.get_ticks_msec()
	root.add_child(audio)
	print("Synthesized %d cues in %d ms" % [audio._clips.size(), Time.get_ticks_msec() - start])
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
		audio.mute(false)
		audio.play(cue)
		check(audio._players[0].playing, cue + " failed to start")
		audio.play(cue)
		check(not audio._players[1].playing, cue + " cooldown")
		audio.mute(true)
		check(not audio._players[0].playing, cue + " failed to stop")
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
