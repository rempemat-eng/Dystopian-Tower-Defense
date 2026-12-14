extends SceneTree
## Campaign saves use their own throwaway slot, including the v1 migration.
const Profile = preload("res://src/profile.gd")
const Game = preload("res://src/game.gd")
var path := "user://progress-test-%d-%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]
var checks := 0
var failed := 0


func _initialize() -> void:
	quit(1)
	_migration()
	_records()
	_runs()
	_corruption()
	for file in [path, path + ".tmp"]:
		if FileAccess.file_exists(file):
			DirAccess.remove_absolute(file)
	print("Progression: %d checks, %d failed" % [checks, failed])
	quit(1 if failed else 0)


func check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		push_error(what)


func _write(data: Dictionary) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(data, "", true, true))
	file.close()


func _new_profile() -> Profile:
	var profile := Profile.new("")
	profile.path = path
	return profile


func _wreck(game: Game) -> Dictionary:
	var bowser := game._make_enemy(game.convoy.h, 1)
	bowser.distance = 7.25
	game._position(bowser)
	game._kill(bowser)
	return game.wrecks.back()


func _migration() -> void:
	var game := Game.new()
	game.wave = 4
	game.water = 17
	game.upgrade(1, 1)
	var w := _wreck(game)
	var old := Profile._encode(game)
	for key in ["stop", "mode", "fitting", "free_spill", "fan_angle"]:
		old.erase(key)
	for key in ["reel", "marks", "salvage", "rescues", "braking"]:
		old.towers[0].erase(key)
	old.wrecks[0].erase("grade")
	old.sold_best = {"type": "arc", "level": 1, "branch": -1, "damage": 49, "kills": 1}
	var record := {"stars": 3, "wins": 7, "best_water": 18}
	_write({"version": 1, "record": record, "checkpoint": old, "prefs": {"effects": 29}, "tutorial_complete": true})
	var p := Profile.new(path)
	for iteration in 2:
		check(p.record == record and p.record_for(0, 1) == record, "Legacy wins belong to Standard Pass and count once")
		check(p.record_for(0, 0) == Profile.EMPTY_RECORD and p.record_for(0, 2) == Profile.EMPTY_RECORD, "Other modes start empty")
		check(p.total_stars() == 3 and p.can_fit(1) and not p.can_fit(2), "Old progress counts towards fittings")
		check(p.prefs.effects == 29 and p.tutorial_complete and not p.kiln_complete, "Distinct drill flags and legacy preferences")
		check(p.stop == 0 and p.mode == 1 and p.fitting == 0, "Missing choices default to Standard Pass")
		var run := p.restore()
		check(run != null and run.stop == 0 and run.mode == 1 and run.fitting == 0, "Restore old run on Standard Pass")
		check(run.wave == 4 and run.water == 17 and run.scrap == game.scrap and run.ledger == game.ledger, "No currency or wave reset on migration")
		check(run.tower_at(1).branch == 1 and not run.tower_at(1).reel, "Load old refit without adding new automation")
		check(run.sold_best.damage == 49 and run.sold_best.score == 49 and run.sold_best.braking == 0.0, "Recompute old sold tower score without inventing support")
		check(run.wrecks[0].grade == 0 and run.collect(w.id) and run.scrap == game.scrap + w.value, "Old wreck defaults to ordinary and pays once")
		check(p.save(), "Save migrated profile")
		p = Profile.new(path)


func _win(p: Profile, route: int, difficulty: int, water: int, saved := 0) -> void:
	var game := Game.new(route, difficulty, 0)
	game.phase = "won"
	game.water = water
	game.pickups.saved = saved
	check(p.finish(game) and p.finish(game), "Record one completion even on a repeated callback")


func _records() -> void:
	var p := _new_profile()
	for route in Profile.playable_count():
		check(p.best_for(route) == {"stars": 0, "water": 0, "wins": 0, "mode": 1}, "Empty route starts on Standard")
		for difficulty in 3:
			check(p.save_run(Game.new(route, difficulty, 0)), "All stops support all modes at zero stars")
	check(p.can_fit(0) and not p.can_fit(1) and not p.can_fit(2), "Only the stock fitting is available at zero")
	check(not p.can_fit(-1) and not p.can_fit(3), "Unknown fitting cannot be selected")
	check(not p.save_run(Game.new(0, 1, 1)) and p.restore().stop == Profile.playable_count() - 1, "Locked fitting cannot replace Continue")
	_win(p, 0, 0, 6)
	_win(p, 0, 0, 7)
	check(p.total_stars() == 1 and not p.can_fit(1) and p.best_for(0).mode == 0, "Two one-star Relief victories earn one star")
	_win(p, 0, 1, 19)
	check(p.total_stars() == 2 and p.can_fit(1) and not p.can_fit(2), "Two stars unlock the first fitting")
	_win(p, 0, 2, 12, 50)
	_win(p, 0, 2, 14)
	check(p.total_stars() == 3 and not p.can_fit(2), "Separate difficulty scores cannot farm stars")
	check(p.best_for(0) == {"stars": 3, "water": 19, "wins": 5, "mode": 2}, "Report best water and hardest clear independently")
	check(p.record_for(0, 2) == {"stars": 3, "best_water": 14, "wins": 2}, "Each mode retains best water, stars and total wins")
	if Profile.playable_count() < 2:
		check(Profile.new(path).record.wins == 5, "The Pass still records every mode before Kiln opens")
		return
	_win(p, 1, 1, 5)
	check(p.total_stars() == 4 and p.can_fit(2), "One star on the other stop unlocks the second fitting")
	var loss := Game.new(1, 2, 2)
	loss.phase = "lost"
	loss.water = 0
	check(p.finish(loss) and p.best_for(1).wins == 1 and p.best_for(1).mode == 1, "A loss does not update the best mode or wins")
	check(p.record_for(1, 1).stars == 1 and p.record.wins == 5, "Separate stops preserve independent progress")
	p = Profile.new(path)
	check(p.record_for(0, 0).wins == 2 and p.record_for(1).wins == 1 and p.total_stars() == 4, "Restart preserves each difficulty")
	var copy := p.record_for(0, 0)
	copy.wins = 99
	check(p.record_for(0, 0).wins == 2, "Records are snapshots")
	check(p.record_for(-1) == Profile.EMPTY_RECORD and p.best_for(Profile.playable_count()).wins == 0, "Out-of-range route has no progress")


func _runs() -> void:
	var p := _new_profile()
	var perfect := {"stars": 3, "wins": 1, "best_water": 20}
	_write({"version": Profile.VERSION, "records": [[null, perfect], [null, perfect]]})
	check(p.reload() and p.total_stars() == 6 and p.can_fit(2), "Two perfect stops unlock every fitting")
	p.kiln_complete = true
	for route in Profile.playable_count():
		for difficulty in 3:
			for kit in 3:
				var game := Game.new(route, difficulty, kit)
				p.stop = Profile.playable_count() - 1 - route
				p.mode = (difficulty + 1) % 3
				p.fitting = (kit + 1) % 3
				game.wave = game.waves.size()
				if game.fan.has("angle"):
					game.fan.angle = [-PI, 0.5, PI][difficulty]
				var wreck := _wreck(game)
				wreck.grade = 0 if game.map.lower.is_empty() else kit % 2
				if wreck.grade:
					wreck.segment = 0
					wreck.distance = game.map.lower_distances[0] + 1.0
					game._position(wreck)
				check(p.save_run(game), "Checkpoint valid mode, stop and fitting")
				var disk := Profile.new(path)
				check(disk.stop == p.stop and disk.mode == p.mode and disk.fitting == p.fitting, "Keep menu choices separate from Continue")
				check(disk.kiln_complete and not disk.tutorial_complete, "Kiln drill does not skip the Pass tutorial")
				var run := disk.restore()
				check(run != null and run.stop == route and run.mode == difficulty and run.fitting == kit, "Continue restores setup")
				check(run.map.id == game.map.id and run.wave == game.waves.size(), "Last wave belongs to saved map")
				check(run.water == (15 if difficulty == 2 else 20) and run.scrap == game.scrap, "Continue honors Drought starting water and scrap")
				check(run.wrecks[0].grade == wreck.grade and run.wrecks[0].x == wreck.x and run.wrecks[0].z == wreck.z, "Rebuild graded wreck on its own road")
				check(run.free_spill == game.free_spill and run.fan.get("angle") == game.fan.get("angle"), "Fitting charge and fan direction survive")
				game.free_spill = false
				check(p.save_run(game) and not Profile.new(path).restore().free_spill, "Continue cannot restore a spent spill")


func _corruption() -> void:
	var data := Profile._encode(Game.new(1, 2, 0))
	for bad in [{"stop": -1}, {"stop": Profile.playable_count()}, {"mode": 1.2}, {"mode": 3}, {"fitting": -1}, {"fitting": 3},
			{"fitting": 1}, {"fitting": 2}, {"water": 16}, {"free_spill": "yes"}, {"free_spill": true},
			{"fan_angle": PI + 0.01}, {"fan_angle": -PI - 0.01}, {"fan_angle": INF}, {"fan_angle": []}]:
		var broken := data.duplicate(true)
		broken.merge(bad, true)
		check(Profile._decode(broken) == null, "Reject unsupported setup, resources, charge or angle")
	var game := Game.new(1)
	if not game.map.lower.is_empty():
		_wreck(game)
		data = Profile._encode(game)
		data.wrecks[0].grade = 1
		data.wrecks[0].distance = game.map.lower_distances[0] - 0.01
		check(Profile._decode(data) == null, "A lower-road wreck cannot precede its entry")
	game = Game.new()
	_wreck(game)
	data = Profile._encode(game)
	for grade in [-1, 0.1, 1, 2, "0", null]:
		data.wrecks[0].grade = grade
		check(Profile._decode(data) == null, "Reject malformed wreck grade")
	_write({"version": Profile.VERSION, "records": [[], [null, {"wins": 1, "stars": 1, "best_water": 7}, {"best_water": 16}]],
		"stop": Profile.playable_count(), "mode": true, "fitting": 1, "kiln_complete": "true", "checkpoint": Profile._encode(Game.new(0, 1, 1))})
	var p := Profile.new(path)
	check(p.stop == 0 and p.mode == 1 and p.fitting == 0 and not p.kiln_complete, "Ignore bad selectors and locked fitting")
	check(not p.has_run() and p.record_for(1, 1).wins == 1 and p.total_stars() == 1, "Locked checkpoint cannot bypass fitting costs or erase wins")
	check(p.record_for(1, 2).best_water == 0, "Drought record cannot exceed initial water")
