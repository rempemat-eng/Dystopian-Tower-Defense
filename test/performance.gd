extends SceneTree
## External, pack-compatible profiler. No in-game changes or profile file.
## Add -- --overtime for the first extended dispatch book (11–15).
## Add -- --no-shadows for the lower-cost setting.
## Use --headless for scan only, --headless -- --dry for render-path assertions.
const G = preload("res://src/game.gd")
const D = preload("res://test/defense.gd")
const SCENE = preload("res://main.tscn")
const TICKS := 15 # pilot issues orders every quarter second
const SAMPLES := 120
var app
var dry := false
var options := {}
var failed := false

# The live scene retains its own clock, audio, animation and F3 processing.
# Apply the exact same clicks at the start of the appropriate game ticks
# even when several simulation ticks fall within one rendered frame.
class Playback extends G:
	var pilot: WeakRef
	var ticks := 0
	var observed := 0
	func _spawn() -> void:
		if pilot:
			observed = maxi(observed, enemies.size())
			if ticks % 15 == 0:
				var d = pilot.get_ref()
				d.act()
				d.clock += .25
				d.elapsed += .25
			ticks += 1
		super._spawn()

func _initialize():
	call_deferred("run")

func error(message):
	push_error(message)
	failed = true

func plans(stop: int) -> Dictionary:
	var script: Script = D
	var books: Dictionary = script.get_script_constant_map()
	return books.get(["PLANS", "QUARRY", "SALT", "COAST"][stop], {})

func advance(d, ticks: int):
	d.act()
	d.g.step(G.TICK * ticks)
	d.elapsed += .25
	d.clock += .25
	d.g.events.clear()

func clear_wrecks(d):
	if d.g.phase == "build":
		for w in d.g.wrecks.duplicate():
			d.g.collect(w.id)

# Drive the exact reference plan once and inspect every 60 Hz tick.
# Tie-break equal maxima by later wave, then the longest continuous
# interval at that maximum (use the center as the sampling anchor).
func scan(stop: int, key: String) -> Dictionary:
	var d = D.new(plans(stop)[key], true)
	var overtime:=options.has("--overtime")
	d.g = G.new(stop, 1, 0, {}, false, overtime)
	var g = d.g
	var out := {"map":g.map.title, "stop":stop, "plan":key, "wave":0,
		"peak":0, "peak_tick":0, "maxima":[], "ends":[]}
	for wave in range(1, 16 if overtime else 11):
		d.prepare_profile(key)
		if not g.start_wave(): break
		var ticks := 0
		var high := 0
		var streak := 0
		var longest := 0
		var anchor := 0
		while g.phase == "wave" and d.clock < 150.:
			d.act()
			for i in TICKS:
				g.step(G.TICK)
				ticks += 1
				var n: int = g.enemies.size()
				if n > high:
					high = n
					longest = 0
					streak = 0
				streak = streak+1 if n == high else 0
				if streak > longest:
					longest = streak
					anchor = ticks - floori(streak * .5)
				if g.phase != "wave": break
			d.elapsed += .25
			d.clock += .25
			g.events.clear()
		if high >= out.peak and (not overtime or wave>10):
			out.wave = wave
			out.peak = high
			out.peak_tick = anchor
		out.maxima.append(high)
		clear_wrecks(d)
		out.ends.append([g.water,g.scrap])
		if out.wave == wave: out.wave_ticks = ticks
		if g.phase != "build": break
	out.phase = g.phase
	out.peak_seconds = out.peak_tick * G.TICK
	print("SCAN ", JSON.stringify(out))
	if (g.phase != "won" and not overtime) or (overtime and not out.wave):
		error("%s %s: select a winning Standard replay" % [out.map,key])
	return out

func seek(target: Dictionary):
	var d = D.new(plans(target.stop)[target.plan], true)
	var g := Playback.new(target.stop, 1, 0, {}, false, options.has("--overtime"))
	d.g = g
	for wave in range(1, target.wave + 1):
		d.prepare_profile(target.plan)
		if not g.start_wave():
			error("Could not start wave " + str(wave))
			return null
		if wave == target.wave:
			# Allow 60 live frames before peak at the game's slowest possible
			# step (150 ms), eight warm-up frames and a short margin. If
			# peak falls near wave end, move the window earlier.
			var lead := 630 + maxi(0, 558 - (target.wave_ticks - target.peak_tick))
			if options.has("--matched"):lead=225
			var frames := maxi(0, floori(float(target.peak_tick - lead) / TICKS))
			for j in frames:
				advance(d, TICKS)
			g.ticks = frames * TICKS
			g.pilot = weakref(d)
			return d
		while g.phase == "wave" and d.clock < 150.: advance(d, TICKS)
		clear_wrecks(d)
		if [g.water, g.scrap] != target.ends[wave - 1]:
			error("Replay diverged after wave %d, expected %s got %d/%d" % [wave, str(target.ends[wave - 1]),g.water,g.scrap])
			return null
	return null

func measure(target: Dictionary):
	var d = seek(target)
	if not d: return
	var g: Playback = d.g
	app.set_process(false)
	app.profile.set_lesson_complete(target.stop, true)
	app.new_run(false, [target.stop, 1, 0])
	app.game = g
	if app.rigs.sun.shadow_enabled == (options.has("--no-shadows") or int(options.get("--tier",2))<2):
		error("Shadow setting mismatch")
		return
	app.clock = d.elapsed
	app.cursor = Vector2(-100,-100)
	app._process(0.)
	app.overlay.snap_counters()
	# Compile scenery/material shaders before the live window.
	for i in 6: await process_frame
	var f = app.diagnostics
	if f.visible: f.toggle()
	f.toggle()
	var matched := options.has("--matched")
	app.set_process(not matched)
	var samples := []
	var prior := 0
	var crossed := false
	var after := 0
	var frame := 0
	while frame < 2400:
		if matched:app._process(.05)
		await process_frame
		frame += 1
		var now: int = f.previous
		if now <= prior: continue
		var interval: int = now - prior
		prior = now
		if g.phase != "wave": break
		if frame <= 8: continue # first live frames
		if not crossed and g.ticks >= target.peak_tick: crossed = true
		if crossed: after += 1
		samples.append([interval, g.ticks, g.enemies.size(),
			int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
			int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)),
			app.rigs.get_render_info(Viewport.RENDER_INFO_TYPE_SHADOW,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME),
			app.effects.size(),int(Performance.get_monitor(Performance.MEMORY_STATIC))])
		if samples.size() > SAMPLES: samples.pop_front()
		if samples.size() == SAMPLES and after >= SAMPLES/2: break
	app.set_process(false)
	if samples.size() < SAMPLES or not crossed or not f.fps:
		error("Insufficient live samples for " + target.map + " (" + str(samples.size()) + ")")
		return
	var sorted := []
	var total := 0
	var shown := 0
	for row in samples:
		total += row[0]
		shown = maxi(shown, row[2])
		sorted.append(row[0])
	sorted.sort()
	if maxi(g.observed, shown) != target.peak or not (samples[0][1] <= target.peak_tick and samples[-1][1] >= target.peak_tick):
		error("Live interval missed the reference peak in " + target.map)
		return
	var report := {"preset":app.quality.NAMES[app.quality.tier], "map":target.map, "plan":target.plan, "wave":target.wave,
		"peak_simulated":target.peak, "peak_displayed":shown, "frames":SAMPLES,
		"first_s":snappedf(samples[0][1]*G.TICK,.001), "last_s":snappedf(samples[-1][1]*G.TICK,.001),
		"fps":snappedf(SAMPLES * 1e6 / total,.01),
		"mean_ms":snappedf(total * .001 / SAMPLES,.01),
		"median_ms":snappedf((sorted[SAMPLES/2-1]+sorted[SAMPLES/2])*.0005,.01),
		"p95_ms":snappedf(sorted[ceili(.95*SAMPLES)-1]*.001,.01),
		"peak_ms":snappedf(sorted.back()*.001,.01),
		"last_F3_half_second":[snappedf(f.fps,.1),snappedf(f.average,.1),snappedf(f.worst,.1)]}
	if dry:
		print("DRY PASS ", target.map, " wave ", target.wave, " simulated/displayed peak ",target.peak,"/",shown," frames ",SAMPLES)
	else:
		print("PERF ", JSON.stringify(report))
		print("F3 ",f.renderer," ",f.resolution," | ",RenderingServer.get_video_adapter_name())
		var variant := "" if app.prefs.shadows else "-unshadowed"
		var path:String=options.get("--out","user://dustline-frame")
		if options.has("--tiers"):path+="-"+report.preset.to_lower()
		var handle := FileAccess.open("%s-%d%s.csv"%[path,target.stop,variant],FileAccess.WRITE)
		if handle:
			handle.store_line("frame_us,sim_tick,vehicles,calls,primitives,shadow_calls,effects,static_bytes")
			for row in samples: handle.store_line("%d,%d,%d,%d,%d,%d,%d,%d" % row)
			handle.close()
	f.toggle()

func run():
	for arg in OS.get_cmdline_user_args():
		var kv := arg.split("=", true, 1)
		options[kv[0]] = kv[1] if kv.size()>1 else true
	dry = DisplayServer.get_name() == "headless"
	var targets := []
	for stop in G.Map.MAPS.size():
		if options.has("--stop") and int(options["--stop"]) != stop: continue
		var book := plans(stop)
		if not book:
			error("Missing plan for stop %d" % stop)
			break
		var defaults:Array=D.OT_NAMES if options.has("--overtime") else ["Tow","Lift","Points","Lock"]
		var key: String = options.get("--plan%d"%stop, defaults[stop])
		if not book.has(key):
			error("Unknown plan " + key)
			break
		targets.append(scan(stop,key))
	if not targets: error("No selected stops")
	if failed or (dry and not options.has("--dry")) or options.has("--scan"):
		quit(int(failed))
		return
	app = SCENE.instantiate()
	app.profile_path = ""
	root.add_child(app)
	current_scene = app
	if "quality" in app:
		app.prefs.graphics=int(options.get("--tier",2))
		app.prefs.auto_graphics=false
		app.quality.configure(app.prefs.graphics,false)
		app._apply_settings()
	if options.has("--no-shadows"):
		app.prefs.shadows=false
		app._apply_settings()
	app.set_process(false)
	if not dry:
		root.size = Vector2i(1280,720)
		print("HOST ", OS.get_name(), " | ", OS.get_processor_name(), " | cap ",Engine.max_fps," | shadows ",app.prefs.shadows)
	for i in 4: await process_frame
	if not dry and root.size != Vector2i(1280,720):
		error("Expected a 1280x720 window, got %s" % root.size)
	# Reuse the reference wave scan. Each tier replays the same orders
	# and checks every end-of-wave balance on the way to the sample.
	var tiers:=[int(options.get("--tier",2))]
	if options.has("--tiers"): tiers=[2,1,0]
	for tier in tiers:
		options["--tier"]=tier
		app.prefs.graphics=tier
		app.quality.configure(tier,false)
		app._apply_settings()
		for target in targets:
			if failed: break
			await measure(target)
	app.sound.mute(true)
	app.sound._music.stop()
	await create_timer(.25).timeout
	quit(int(failed))
