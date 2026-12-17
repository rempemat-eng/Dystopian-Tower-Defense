extends SceneTree
## Exercise the real input dispatcher and a throwaway on-disk profile.
## A checkpoint is the last build phase. Continue intentionally rewinds a wave.
const Game = preload("res://src/game.gd")
const Profile = preload("res://src/profile.gd")
const Map = Game.Map
var app
var checks := 0
var failed := 0
var path := "user://hostile_%d.json" % Time.get_ticks_usec()


func _initialize():
	call_deferred("run")


func check(ok: bool, reason: String):
	checks += 1
	if not ok:
		failed += 1
		push_error(reason)


func key(code: Key):
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	root.push_input(event, true)
	event.pressed = false
	root.push_input(event, true)


func mouse(p: Vector2, down: bool):
	var event := InputEventMouseButton.new()
	event.position = p
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = down
	root.push_input(event, true)


func tap(p: Vector2):
	mouse(p, true)
	mouse(p, false)


func redraw():
	app._process(0)
	await process_frame


func write_profile(contents: Dictionary):
	var out := FileAccess.open(path, FileAccess.WRITE)
	out.store_string(JSON.stringify(contents, "", true, true))
	out.close()


func corrupt():
	var g := Game.new(1, 0)
	g.free_spill = false
	g.wave = 3
	g.sweep = false
	g.aim_fan(-0.9)
	for field in ["mode", "fitting", "challenge", "free_spill", "sweep", "fan_angle", "rules", "stop"]:
		var incomplete := Profile._encode(Game.new(0, 0) if field == "stop" else g)
		incomplete.erase(field)
		write_profile({"version": Profile.VERSION, "checkpoint": incomplete, "prefs": {"music": 37}})
		var disk := Profile.new(path)
		check(not disk.has_run() and disk.prefs.music == 37, "Missing %s must not silently change a current run" % field)
	check(g.build(g.map.sites[2], "winch") and g.toggle_reel(2), "Winch order fixture")
	g._kill(g._make_enemy(g.convoy.h, 1, 1))
	var snapshot := Profile._encode(g)
	check(Profile._decode(snapshot) != null, "Active reel and lower-grade wreck unmodified")
	snapshot.towers[1].erase("reel")
	check(Profile._decode(snapshot) == null, "A dropped reel order cannot disable the winch")
	snapshot = Profile._encode(g)
	snapshot.wrecks[0].erase("grade")
	check(Profile._decode(snapshot) == null, "An unknown grade cannot silently move a wreck uphill")
	g = Game.new(3)
	g.wave = 4
	g.water -= 1
	g.rules.escaped = 1
	check(Profile._decode(Profile._encode(g)) == null, "A Tender costs two water, even after Continue")
	# Old profiles have wins but no seen_intro. The primary action is still the regional map.
	write_profile({"version": 3, "records": [[null, {"wins": 1, "stars": 2, "best_water": 17}]]})


func rapid_input():
	check(app.profile.total_stars() == 2 and not app.has_save, "Migrate stars without a checkpoint")
	app.profile_path = "" # The line must not open the player's production book.
	key(KEY_ENTER)
	await process_frame
	await process_frame
	check(app.regional and not app.regional.direct and app.regional.desk.visible, "Enter opens the regional map for a returning player")
	app.regional.desk.request.emit("classic")
	app.profile_path = path
	check(app.modal == "route", "A migrated player can still access the Classic campaign")
	app.new_run()
	await redraw()
	mouse(app.overlay.controls.repeater.get_center(), true)
	mouse(app.tutor.skip_rect().get_center(), false)
	check(app.lesson == "place" and not app.profile.lesson_complete(0), "Dropping a card over Skip cannot dismiss a lesson")
	for stop in 4:
		app.profile.set_lesson_complete(stop)
	app.new_run()
	await redraw()
	var g: Game = app.game
	var site := Map.screen(app.game.map.sites[2])
	mouse(app.overlay.controls.repeater.get_center(), true)
	key(KEY_3)
	mouse(site, false)
	check(g.towers.size() == 1 and app.chosen == "mortar", "Releasing a drag cannot purchase a different card")
	app.new_run()
	g = app.game
	g.wave = 7
	g.water -= 1
	key(KEY_3)
	key(KEY_J)
	check(g.repairs == 1 and app.chosen.is_empty(), "Paying for water cancels an unaffordable placement")
	g._earn("bounty", 500)
	key(KEY_3)
	key(KEY_J)
	check(app.chosen == "mortar", "An unsuccessful repair leaves a valid placement active")
	app.cancel()
	g.water -= 2
	await redraw()
	var patch: Vector2 = app.overlay.controls.repair.get_center()
	tap(patch)
	tap(patch)
	check(g.repairs == 2 and g.ledger.repairs == 205, "Repeated clicks before redraw cannot buy water at an unseen price")
	key(KEY_F)
	key(KEY_SPACE)
	key(KEY_SPACE)
	check(g.phase == "wave" and app.speed == 2, "Launch cannot dispatch twice")
	tap(Map.screen(g.map.start_site))
	await redraw()
	var plus: Vector2 = app.overlay.controls.upgrade.get_center()
	var charge: int = g.towers[0].upgrade_cost
	var before := g.scrap
	tap(plus)
	tap(plus)
	check(g.towers[0].level == 2 and g.scrap == before - charge, "Two inputs on one price cannot buy the unseen capstone")
	await redraw()
	var sell: Vector2 = app.overlay.controls.sell.get_center()
	before = g.scrap + g.towers[0].refund
	tap(sell)
	tap(sell)
	check(g.towers.is_empty() and g.scrap == before, "Repeated sell refunds once")
	key(KEY_1)
	tap(Map.screen(g.map.start_site))
	check(g.towers.size() == 1 and g.towers[0].id == 2 and g.scrap == before - g.TYPES.repeater.cost,
		"Rebuild mid-wave pays in full and has a new identity")
	var saved := Profile.new(path).restore()
	check(saved.towers[0].id == 1 and saved.towers[0].level == 1 and saved.ledger.sales == 0,
		"Mid-wave transactions never overwrite the deployment")
	await redraw()
	mouse(app.overlay.controls.comb.get_center(), true)
	app._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	key(KEY_P)
	mouse(site, false)
	check(g.towers.size() == 1 and not app.dragging and app.modal.is_empty(), "Focus loss and resume cannot complete a stale drag")


func leave_and_resume(where: String):
	var g: Game = app.game
	var before := Profile.new(path).restore()
	var expected := Profile._encode(before)
	var state := JSON.stringify([g.enemies, g.wrecks, g.spill, g.water, g.scrap, app.tutor.age, app.clock])
	key(KEY_P)
	app._process(.15)
	app.checkpoint()
	app.action("settings")
	app.action("effects_down")
	app._process(.15)
	var disk := Profile.new(path)
	check(disk.prefs.effects == app.prefs.effects and Profile._encode(disk.restore()) == expected,
		where + " / save preferences without writing over Continue")
	check(app.modal == "settings" and state == JSON.stringify([g.enemies, g.wrecks, g.spill, g.water, g.scrap, app.tutor.age, app.clock]),
		where + " / pause freezes the board")
	key(KEY_ESCAPE)
	var direct := where in ["tow", "tide"] or g.challenge
	app.action("route" if direct else "menu")
	check(app.modal=="leave" and app.has_save,where+" / exit needs confirmation")
	app.action("leave_now")
	if not direct:app.action("route")
	check(app.modal=="route" and app.has_save, where + " / campaign reached with checkpoint")
	app.action("stop%d" % ((g.stop + 1) % 4))
	app.action("mode%d" % ((g.mode + 1) % 3))
	if direct:
		app.action("continue")
	else:
		key(KEY_ESCAPE)
		key(KEY_ENTER)
	var restored: Game = app.tutor.live if app.tutor.practicing() else app.game
	check(app.modal.is_empty() and restored.phase == "build" and Profile._encode(restored) == expected,
		where + " / route edits cannot redirect Continue or leak live state")


func awkward_points():
	for point in ["hook", "tow", "tide", "warning"]:
		var setup := [3 if point == "tide" else 0, 2 if point == "warning" else 1, 0]
		app.new_run(false, setup)
		var g: Game = app.game
		g.wave = 10
		key(KEY_F)
		key(KEY_SPACE)
		g._spawn_in = 300.0
		for tower in g.towers:
			tower.cooldown = 300.
		match point:
			"hook", "tow":
				var truck := g._make_enemy(g.convoy.h, 1)
				truck.distance = 22.
				g._position(truck)
				g._kill(truck)
				var picker := g._make_enemy(g.convoy.s, 999)
				picker.distance = 21.5
				g._position(picker)
				for i in (3 if point == "hook" else 12):
					app._process(.1)
				check(picker[point] == truck.id and g.wrecks[0].owner == picker.id, "Pause inside an actual " + point)
			"tide":
				g.rules.ticks = g.rules.START - 1
				app._process(g.TICK / 2.)
				check(g.rules.flooded(0) and g.rules.ticks == g.rules.START, "Pause on the first flooded tick")
			"warning":
				var boss := g._make_enemy(g.convoy.X, 999)
				boss.distance = boss.drought_line
				g._position(boss)
				app._process(.1)
				check(boss.warning > 0 and boss.warning < g.WARNING_SECONDS, "Pause during the Drought telegraph")
		leave_and_resume(point)
		if point == "tide":
			check(g.rules.ticks == g.rules.START and not app.game.rules.flooded(0), "Pause and rewind keep separate tide clocks")


func lessons():
	for stop in 4:
		app.profile.set_lesson_complete(stop, false)
		app.new_run(false, [stop, 1, 0])
		app.game.wave = 2
		app.checkpoint()
		app.tutor.begin()
		if stop == 0:
			key(KEY_SPACE)
		for i in 40:
			app._process(.1)
		var point: String = ["rescue", "vent", "release", "pump"][stop]
		check(app.tutor.practicing() and app.lesson == point, "Reach the " + point + " exercise")
		leave_and_resume(point)
		if stop == 0:
			key(KEY_SPACE)
		check(app.tutor.practicing() and not Profile.new(path).lesson_complete(stop), "Practice restarts without accidental credit")
		app.tutor.finish()


func challenges():
	for stop in 4:
		var regular := Game.new(stop)
		regular.phase = "won"
		app.profile.finish(regular)
		for mode in 3:
			app.new_run(false, [stop, mode, 0, true])
			key(KEY_F)
			key(KEY_SPACE)
			app._process(.1)
			var label := "%s / %s" % [app.game.map.title, Game.MODES[mode]]
			leave_and_resume(label)
			var g: Game = app.game
			check(g.challenge and g.restriction == g.map.equipment.restriction and g.mode == mode, label + " / challenge retained")
			match stop:
				0:
					key(KEY_V)
					check(not g.sweep, label + " / Crew locked")
				1:
					key(KEY_G)
					check(not app.aiming, label + " / fixed bearing")
				2:
					check(not g.build(g.map.sites[1], "comb"), label + " / closed pad")
			key(KEY_F)
			key(KEY_SPACE)
			if stop == 3:
				key(KEY_C)
				check(not app.lifting, label + " / pump locked")
			# Full opening wave at 2x, compared against a separate 1x simulation.
			var control := Profile.new(path).restore()
			control.start_wave()
			# Allow two minutes for the longest Relief approach.
			for i in 600:
				if g.phase != "wave":break
				app._process(.1)
				control.step(.1)
				control.step(.1)
			check(app.speed == 2 and g.phase != "wave" and control.phase == g.phase and Profile._encode(g) == Profile._encode(control),
				label + " / 2x opening and 1x control agree")


func run():
	corrupt()
	app = preload("res://main.tscn").instantiate()
	app.profile_path = path
	root.add_child(app)
	current_scene = app
	app.set_process(false)
	await redraw()
	await rapid_input()
	awkward_points()
	lessons()
	challenges()
	DirAccess.remove_absolute(path)
	print("Hostile input: %d checks, %d failed" % [checks, failed])
	quit(int(failed > 0))
