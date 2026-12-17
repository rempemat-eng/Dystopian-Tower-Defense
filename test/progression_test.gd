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
	_rebuilt_roads()
	_records()
	_runs()
	_corruption()
	_discoveries()
	_challenges()
	_fittings()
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
	_wreck(game)
	var old := Profile._encode(game)
	for key in ["stop", "mode", "fitting", "free_spill", "fan_angle", "challenge", "repairs"]:
		old.erase(key)
	for key in ["reel", "marks", "salvage", "rescues", "braking"]:
		old.towers[0].erase(key)
	old.wrecks[0].erase("grade")
	old.pickups.erase("rebuilt")
	old.ledger.erase("repairs")
	old.sold_best = {"type": "arc", "level": 1, "branch": -1, "damage": 49, "kills": 1}
	var record := {"stars": 3, "wins": 7, "best_water": 18}
	_write({"version": 1, "record": record, "checkpoint": old, "prefs": {"effects": 29}, "tutorial_complete": true})
	var p := Profile.new(path)
	for iteration in 2:
		check(p.record == record and p.record_for(0, 1) == record, "Legacy wins belong to Standard Pass and count once")
		check(p.record_for(0, 0) == Profile.EMPTY_RECORD and p.record_for(0, 2) == Profile.EMPTY_RECORD, "Other modes start empty")
		check(p.total_stars() == 3 and p.can_fit(1) and not p.can_fit(2), "Old progress counts towards fittings")
		check(p.prefs.effects == 29 and not p.tutorial_complete and not p.kiln_complete, "Keep preferences and offer the new drills")
		check(p.stop == 0 and p.mode == 1 and p.fitting == 0, "Missing choices default to Standard Pass")
		check(p.restore() == null and (not p.checkpoint_notice.is_empty()) == (iteration == 0), "Reset the displaced v1 checkpoint once")
		check(p.save(), "Save migrated profile")
		p = Profile.new(path)


func _rebuilt_roads() -> void:
	_migrate_pass()
	_rules_history()
	for stop in Profile.playable_count():
		var g := Game.new(stop, 1)
		var id: String = g.map.id
		var save := {"version": 4, "records": [[null, {"wins": 2, "best_water": 16, "stars": 3}]],
			"stop": 0, "stop_ids": [id], "lessons": {id: true}, "prefs": {"effects": 41, "scale": 115, "graphics": 0},
			"seen_intro": true, "seen_ending": true, "challenge_wins": {id: 2}, "met": ["axle"], "fitting": 1}
		_write(save)
		check(Profile.new(path).checkpoint_notice.is_empty(), "No reset message without a board")
		save.checkpoint = Profile._encode(g)
		save.checkpoint.stop = 0
		_write(save)
		var p := Profile.new(path)
		check(p.stop == stop and p.fitting == 1 and not p.lesson_complete(stop), "Reopen drills and keep equipment")
		check(p.prefs.scale == 115 and p.prefs.effects == 41 and p.prefs.graphics == 0, "Keep graphics, audio and scale")
		check(p.seen_intro and p.seen_ending and p.knows("axle"), "Keep story and discoveries")
		check(p.challenge_wins(stop) == 2 and p.record_for(stop).stars == 3, "Keep challenge and star records")
		check(p.restore() == null and "Roads" in p.checkpoint_notice, "Warn even if the old board looks valid")
		p.set_lesson_complete(stop)
		check(p.save_run(g) and p.checkpoint_notice.is_empty(), "A new board clears the notice")
		check(p.reload() and p.lesson_complete(stop) and p.restore().stop == stop, "Retain new boards and drills")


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
	check(not p.can_fit(-1) and not p.can_fit(Profile.FITTING_STARS.size()), "Unknown fitting cannot be selected")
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
	var records := []
	for route in Profile.playable_count():
		records.append([null, perfect])
	_write({"version": Profile.VERSION, "records": records})
	check(p.reload() and p.total_stars() == 3 * records.size(), "Best scores on all registered stops contribute")
	var kits := 0
	while p.can_fit(kits):
		kits += 1
	p.kiln_complete = true
	for route in Profile.playable_count():
		for difficulty in 3:
			for kit in kits:
				var game := Game.new(route, difficulty, kit)
				p.stop = Profile.playable_count() - 1 - route
				p.mode = (difficulty + 1) % 3
				p.fitting = (kit + 1) % kits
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
				check(run.spill_cost() == game.spill_cost() and run.fan.get("angle") == game.fan.get("angle"), "Spillway price and fan direction survive")
				var legacy:=Profile._encode(game)
				legacy.free_spill=true
				var restored:=Profile._decode(legacy,p.total_stars(),Profile.VERSION,true)
				check(restored!=null and not restored.free_spill and restored.spill_cost()==game.spill_cost(), "A legacy free charge never waives the scrap price")


func _corruption() -> void:
	var data := Profile._encode(Game.new(1, 2, 0))
	for bad in [{"stop": -1}, {"stop": Profile.playable_count()}, {"mode": 1.2}, {"mode": 3}, {"fitting": -1}, {"fitting": 3},
			{"fitting": 1}, {"fitting": 2}, {"water": 16}, {"free_spill": "yes"}, {"free_spill": 1},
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


func _discoveries() -> void:
	var p := _new_profile()
	check(not p.seen_intro and not p.seen_ending and not p.knows("flatbed"), "A fresh profile starts with no discoveries")
	check(p.discover("flatbed") and not p.discover("flatbed") and not p.discover(""), "Record each discovery once")
	p.seen_intro = true
	check(p.save() and p.reload() and p.knows("flatbed") and p.seen_intro and not p.seen_ending, "Discovery and introduction survive a restart")
	p.seen_ending = true
	check(p.save_run(Game.new()) and Profile.new(path).seen_ending, "Checkpoints preserve the ending flag")
	_write({"version": 4, "met": ["", null, 5, "axle", "axle"], "seen_intro": 1, "seen_ending": "yes"})
	check(p.reload() and p.knows("axle") and not p.knows("flatbed") and not p.knows(""), "Reload replaces discoveries and ignores malformed entries")
	check(not p.seen_intro and not p.seen_ending, "Reject nonboolean story flags")
	_write({"version": 3, "records": [[null, {"wins": 1, "stars": 1, "best_water": 7}]]})
	check(p.reload() and p.can_challenge(0) and not p.challenge_wins(0) and not p.knows("axle"),
		"An existing v3 clear unlocks a challenge without inventing discoveries")


func _challenges() -> void:
	var p := _new_profile()
	var locked := Game.new(0, 1, 0, {}, true)
	check(not p.can_challenge(0) and not p.save_run(locked), "No challenge checkpoint before a regular clear")
	locked.phase = "won"
	check(not p.finish(locked) and not p.can_challenge(0), "A locked challenge cannot unlock itself")
	_win(p, 0, 0, 6)
	check(p.can_challenge(0) and not p.can_challenge(1), "A regular clear unlocks only that stop")
	var before := p.record_for(0)
	var challenge := Game.new(0, 1, 0, {}, true)
	p.stop = 1
	check(p.save_run(challenge) and p.reload(), "Save an unlocked challenge with another stop selected")
	var run := p.restore()
	check(run != null and run.challenge and run.stop == 0, "Continue checks the saved stop's unlock")
	run.phase = "won"
	check(p.finish(run) and p.finish(run) and p.challenge_wins(0) == 1, "Credit one win per challenge")
	check(not p.has_run() and p.record_for(0) == before and p.total_stars() == before.stars, "Challenge wins leave regular scores alone")
	challenge.phase = "lost"
	check(p.finish(challenge) and p.reload() and p.challenge_wins(0) == 1, "A loss preserves the challenge record")
	check(not p.can_challenge(-1) and not p.challenge_wins(Profile.playable_count()), "Unknown stops have no challenges")
	var old := Profile._encode(Game.new(0, 1, 0, {}, true))
	old.stop = 1
	var save := {"version": Profile.VERSION, "stop_ids": ["limekiln", "deadwater"], "stop": 0,
		"records": [[], [before]], "challenge_wins": {"deadwater": 9, "limekiln": 4}, "checkpoint": old}
	_write(save)
	check(p.reload() and p.challenge_wins(0) == 9 and not p.challenge_wins(1) and p.restore().challenge,
		"Challenge totals and unlocks follow map IDs, ignoring totals on locked roads")
	save.records.clear()
	_write(save)
	check(p.reload() and not p.has_run() and not p.can_challenge(0), "A forged Continue cannot bypass an unlock")
	save.records = [[], [before]]
	old.challenge = 1
	_write(save)
	check(p.reload() and not p.has_run() and p.challenge_wins(0) == 9, "Malformed challenge flags invalidate only the checkpoint")


func _fittings() -> void:
	check(Profile.FITTING_STARS == [0, 2, 4, 6, 8, 10, 6], "Workshop prices")
	for kit in Profile.FITTING_STARS.size():
		var needed: int = Profile.FITTING_STARS[kit]
		var saved := Profile._encode(Game.new(0, 1, kit))
		if needed > 0:
			check(Profile._decode(saved, needed - 1) == null, "A locked fitting cannot be resumed early")
		var resumed := Profile._decode(saved, needed)
		check(resumed != null and resumed.fitting == kit, "Unlock each fitting at its exact price")
	var tank := Game.new(0, 1, 5)
	tank.wave = Game.REPAIR_WAVE
	tank.water -= 2
	check(tank.repair() and tank.ledger.repairs == 40, "Buy the reserve tank's single repair")
	var saved_tank := Profile._encode(tank)
	var spent := Profile._decode(saved_tank, 10)
	check(spent != null and spent.repairs == 1 and not spent.can_repair(), "Continue does not refill a spent reserve tank")
	saved_tank.repairs = 2
	check(Profile._decode(saved_tank, 10) == null, "No second repair at zero cost after the reserve tank runs dry")

func _migrate_pass():
	var old:=Profile._encode(Game.new())
	var backup:=path+".v5.bak"
	if FileAccess.file_exists(backup):DirAccess.remove_absolute(backup)
	_write({"version":5,"checkpoint":old,"prefs":{"music":32},"lessons":{"deadwater":true}})
	var contents:=FileAccess.get_file_as_bytes(path)
	var now:=Profile.new(path)
	check(not now.has_run() and "Roads" in now.checkpoint_notice,"A v5 tower must never drop onto the new service track")
	check(now.prefs.music==32 and not now.tutorial_complete,"Keep options, reopen the new drill")
	check(now.save() and FileAccess.get_file_as_bytes(backup)==contents,"Archive v5 before the first write")
	check(now.save() and FileAccess.get_file_as_bytes(backup)==contents,"A later save cannot replace the original")
	if FileAccess.file_exists(backup):DirAccess.remove_absolute(backup)


func _rules_history():
	var older:={"version":5,"records":[[null,{"wins":4,"stars":2,"best_water":14}]],"stop_ids":["deadwater"],"met":["t:arc","t:mortar","v:kite"],"fitting":1}
	_write(older)
	var p:=Profile.new(path)
	check(p.prior_best(0) and not p.prior_best(1),"Label records earned on different roads")
	check(p.fitting==1 and p.total_stars()==2 and p.knows("t:mortar") and not p.knows("t:comb"),"Keep fittings, no free replacement discovery")
	check(p.save() and Profile.new(path).prior_best(0),"History marker survives a second launch")
	var backup:=path+".v5.bak"
	if FileAccess.file_exists(backup):DirAccess.remove_absolute(backup)
