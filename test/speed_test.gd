extends SceneTree
## Optional long test. Pass a stop and mode after -- to isolate one trace.
## Play every challenge at 2x in the live scene. Reload from disk between
## waves and compare to an uninterrupted 1x simulation of the same orders.
const Game = preload("res://src/game.gd")
const Profile = preload("res://src/profile.gd")
const Driver = preload("res://test/defense.gd")
const PLANS = [Driver.PLANS.Air, Driver.QUARRY.Latch, Driver.SALT.Ballast, Driver.COAST.Cable]
const FRAME := .125
var app
var path := "user://fast_%d.json" % Time.get_ticks_usec()
var checks := 0
var failed := 0


func _initialize():
	call_deferred("run")


func check(ok: bool, reason: String):
	checks += 1
	if not ok:
		failed += 1
		push_error(reason)


func snapshot(game: Game) -> Dictionary:
	var state := Profile._encode(game)
	state.report = game.run_summary()
	# The JSON parser can round a double by one unit in the last place.
	# Compare braking to the nanosecond and keep all award points exact.
	for tower in state.towers + [state.sold_best, state.report.best]:
		if tower.has("braking"):
			tower.braking = roundi(tower.braking * 1e9)
	return state


func replay(stop: int, mode: int):
	var label := "%s / %s" % [Profile.stop_name(stop), Game.MODES[mode]]
	var base := Driver.new(PLANS[stop], true)
	var fast := Driver.new(PLANS[stop], true)
	base.g = Game.new(stop, mode, 0, {}, true)
	app.new_run(false, [stop, mode, 0, true])
	var results := []
	for wave in range(1, 11):
		if wave > 1:
			app.profile = Profile.new(path)
			app.prefs = app.profile.prefs
			app.new_run(true)
		fast.g = app.game
		check(fast.g.challenge and fast.g.wave == wave and fast.g.mode == mode and fast.g.stop == stop,
			label + " / restore before wave %d" % wave)
		app.action("speed")
		base.prepare()
		fast.prepare()
		base.g.start_wave()
		app.action("launch")
		# Both drivers make a decision every quarter of a simulation second.
		while fast.g.phase == "wave" and fast.clock < 150.:
			base.act()
			fast.act()
			base.g.step(FRAME)
			base.g.step(FRAME)
			base.g.events.clear()
			app._process(FRAME)
			for driver in [base, fast]:
				driver.clock += 2 * FRAME
				driver.elapsed += 2 * FRAME
		var equal: bool = app.speed == 2 and fast.g.phase == base.g.phase and fast.g.phase != "wave" \
			and snapshot(base.g) == snapshot(fast.g)
		check(equal, label + " / divergent save or speed at wave %d" % wave)
		results.append([fast.g.water, fast.g.scrap])
		if not equal or fast.g.phase != "build":
			break
		# Let queued scene objects retire on the normal frame boundary.
		await process_frame
	var end := fast.g.phase
	print("FAST ", label, " ", end, " ", results)
	check(end in ["lost", "won"] and app.modal == end and not Profile.new(path).has_run(),
		label + " / finished result with no stale Continue")
	check(mode != 1 or end == "won", label + " / standard challenge remains winnable")


func run():
	app = preload("res://main.tscn").instantiate()
	app.profile_path = path
	root.add_child(app)
	current_scene = app
	app.set_process(false)
	app.sound.mute(true)
	var args := OS.get_cmdline_user_args()
	for stop in 4:
		if args.size() >= 1 and stop != int(args[0]):continue
		var regular := Game.new(stop)
		regular.phase = "won"
		check(app.profile.finish(regular), "Unlock the stop with a regular clear")
		for mode in 3:
			if args.size() >= 2 and mode != int(args[1]):continue
			await replay(stop, mode)
			await process_frame
	DirAccess.remove_absolute(path)
	print("Full speed: %d checks, %d failed" % [checks, failed])
	quit(int(failed > 0))
