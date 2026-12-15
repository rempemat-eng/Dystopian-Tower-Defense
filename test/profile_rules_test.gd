extends SceneTree
## Registration order, old checkpoints and map-local state all share this
## throwaway slot. The local rules fixture reuses the existing Pass geometry.
const Profile = preload("res://src/profile.gd")
const Game = preload("res://src/game.gd")
var path := "user://profile-rules-%d-%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]
var checks := 0
var failed := 0


class LocalRules extends "res://src/rules/road.gd":
	var state := {"operator": 2, "loads": [5, 7]}

	func setup(_game) -> void:
		tower_specs["test_post"] = {"name": "Test post", "cost": 10}

	func tower_stats(_type: String, level: int, branch: int) -> Dictionary:
		var derived := Game.stats("repeater", level, branch)
		derived.range = 6.0 + level
		return derived

	func encode(_game) -> Dictionary:
		return state

	func decode(game, data: Dictionary) -> bool:
		if not Profile._whole(data.get("operator"), 1, 99) or not data.get("loads") is Array:
			return false
		if game.tower_at(int(data.operator)).get("type") != "test_post":
			return false
		state = data
		return true


func _initialize() -> void:
	quit(1)
	_legacy()
	_landing_threshold()
	_registrations()
	_local()
	_exchange()
	_repairs()
	_challenge_checkpoints()
	_coast_migration()
	for file in [path, path + ".tmp",path+".v9.bak"]:
		if FileAccess.file_exists(file):
			DirAccess.remove_absolute(file)
	print("Profile rules: %d checks, %d failed" % [checks, failed])
	quit(1 if failed else 0)


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		push_error(label)


func _write(data: Dictionary) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(data, "", true, true))
	file.close()


func _legacy() -> void:
	var game := Game.new(1, 0)
	game.fan.angle = -0.8
	game.free_spill = false
	var old := Profile._encode(game)
	old.erase("rules")
	old.erase("sweep")
	_write({"version": 2, "records": [[], [null, {"stars": 2, "wins": 1, "best_water": 17}]],
		"tutorial_complete": true, "kiln_complete": false, "checkpoint": old})
	var p := Profile.new(path)
	check(p.total_stars() == 2 and not p.lesson_complete(0) and not p.lesson_complete(1), "Keep v2 records and reset drills")
	check(p.restore() == null and "Roads" in p.checkpoint_notice, "Do not restore the v2 fan bearing on the new grades")
	game.sweep = false
	check(p.save_run(game), "Save a replacement Relief board")
	var continued := Profile.new(path).restore()
	check(not continued.sweep and not continued.free_spill and continued.fan.angle == -0.8, "Keep sweep off, spent charge and fan angle")
	game = Game.new()
	game.sweep = true
	check(p.save_run(game) and Profile.new(path).restore().sweep, "Standard can save sweep on")
	var invalid := Profile._encode(game)
	invalid.sweep = 1
	check(Profile._decode(invalid) == null, "Reject a malformed sweep flag")


func _registrations() -> void:
	var p := Profile.new("")
	p.path = path
	check(Profile.playable_count() == Game.Map.MAPS.size(), "All registered stops are playable")
	for index in Profile.playable_count():
		check(Profile.stop_name(index) == Game.Map.MAPS[index].definition().title, "Display the registered title")
		p.set_lesson_complete(index, index % 2 == 0)
	p.set_lesson_complete(-1)
	p.set_lesson_complete(Profile.playable_count())
	check(p.save() and p.reload(), "Round trip map lessons")
	for index in Profile.playable_count():
		check(p.lesson_complete(index) == (index % 2 == 0), "Keep lesson flags independent")
	check(not p.lesson_complete(-1) and Profile.stop_name(Profile.playable_count()) == "", "Unknown stops have no lesson or title")
	p.tutorial_complete = false
	p.kiln_complete = true
	check(not p.lesson_complete(0) and p.lesson_complete(1), "Old lesson fields write the current flags")
	var other := Game.new()
	other.map.id = "absent"
	check(not p.save_run(other), "Do not save an unregistered map under a different ID")
	# A save made when a retired map preceded the original two stops.
	var run := Profile._encode(Game.new(0))
	run.stop = 2
	var old := {"version": Profile.VERSION, "stop_ids": ["absent", "limekiln", "deadwater"],
		"records": [[], [], [null, {"stars": 2, "wins": 3, "best_water": 19}]],
		"stop": 1, "lessons": {"absent": true, "deadwater": true, "limekiln": "yes"}, "checkpoint": run}
	_write(old)
	check(p.reload() and p.stop == 1 and p.restore().map.id == "deadwater", "Map IDs remap Continue separately from the menu")
	check(p.record_for(0).wins == 3 and p.total_stars() == 2, "Records follow the original registration")
	check(p.tutorial_complete and not p.kiln_complete, "Read only valid flags from the current registry")
	old.checkpoint.stop = 0
	_write(old)
	check(p.reload() and not p.has_run() and p.total_stars() == 2, "A retired map cannot load a different road")
	old.checkpoint.stop = 2
	old.checkpoint.rules = []
	_write(old)
	check(p.reload() and not p.has_run() and p.record.wins == 3, "Malformed rule state invalidates only Continue")


func _fixture() -> Game:
	var definition: Dictionary = Game.Map.Pass.definition().duplicate(true)
	definition.rules = LocalRules
	definition.convoy.b.name = "Test driver"
	return Game.new(0, 1, 0, definition)


func _local() -> void:
	var g := _fixture()
	check(g.build(g.map.sites[2], "test_post") and g.upgrade(2, 1), "Install and refit a local tower")
	g.last_leak = "Test driver"
	var saved := Profile._encode(g)
	g.rules.state.loads[0] = 90
	check(saved.rules.loads[0] == 5, "Rule state snapshots do not alias live arrays")
	saved.towers[1].range = 999
	var disk: Dictionary = JSON.parse_string(JSON.stringify(saved, "", true, true))
	var resumed := Profile._restore_build(_fixture(), disk)
	check(resumed != null and resumed.last_leak == "Test driver", "Accept local convoy names")
	check(resumed.tower_at(2).range == 8.0 and resumed.tower_at(2).branch == 1, "Recompute local stats without trusting the file")
	resumed.rules.state.loads[0] = 0
	check(disk.rules.loads[0] == 5, "The restored simulation cannot mutate a checkpoint")
	saved.last_leak = ""
	check(Profile._decode(saved) == null, "An unregistered tower cannot resume on another map")
	disk.rules.operator = 3
	check(Profile._restore_build(_fixture(), disk) == null, "Rules validate links against restored towers")
	g.tower_at(2).dealt = 45
	check(g.sell(2), "Sell a local tower")
	check(g.build(g.map.sites[2], "test_post"), "Replace the sold operator")
	g.rules.state.operator = 3
	saved = Profile._encode(g)
	saved.sold_best.score = 999
	resumed = Profile._restore_build(_fixture(), saved)
	check(resumed != null and resumed.sold_best.type == "test_post" and resumed.sold_best.score == 45, "Derive sold local tower awards")


func _exchange() -> void:
	for stop in Profile.playable_count():
		var g := Game.new(stop)
		if g.map.id != "salt":
			continue
		var p := Profile.new("")
		p.path = path
		var pad: Vector2 = g.map.sites[1]
		check(g.build(pad + Vector2(0.5, 0), "comb"), "Install a road comb by snapping to an empty pad")
		g._earn("waves", 300)
		check(g.upgrade(2, 1) and g.upgrade(2), "Refit the comb before saving")
		g.wave = 4
		g.last_leak = g.convoy.d.name
		g.pickups.rebuilt = 1
		g.rules.rebuilds = 1
		check(p.save_run(g), "Save the Exchange after a rebuild")
		var resumed := Profile.new(path).restore()
		check(resumed != null and resumed.stop == stop and resumed.last_leak == g.last_leak, "Resume on the Exchange with a local leak")
		check(resumed.pickups.rebuilt == 1 and not resumed.pickups.stolen and resumed.rules.rebuilds==1 and resumed.rules.challenge_met(resumed), "Continue cannot undo a rebuild")
		var tower := resumed.tower_at(2)
		check(Vector2(tower.x, tower.z) == pad and tower.type == "comb" and tower.level == 3 and tower.branch == 1,
			"Restore the comb on the snapped pad with its capstone")
		var data := Profile._encode(g)
		data.rules.rebuilds = 2
		check(Profile._decode(data) == null, "Rebuild count must match the pickup counter")
		data.rules.rebuilds = 1
		data.towers[1].x += 0.5
		check(Profile._decode(data) == null, "Checkpoint coordinates must already lie on the pad")

		var old := Profile._encode(g)
		old.erase("repairs")
		old.ledger.erase("repairs")
		old.pickups.erase("rebuilt")
		old.pickups.stolen = 3
		old.rules.rebuilds = 2
		_write({"version": 3, "checkpoint": old})
		for iteration in 2:
			var disk := Profile.new(path)
			check(disk.restore() == null and (not disk.checkpoint_notice.is_empty()) == (iteration == 0), "Discard the old Exchange once")
			check(disk.save(), "Persist the migrated profile")
		var current := Profile._encode(g)
		for bad in [-1, 1.5, 4, "2", null]:
			current.rules.rebuilds = bad
			check(Profile._decode(current) == null, "Reject invalid rebuild counts in a current save")
		current.rules.rebuilds = 1
		current.pickups.erase("rebuilt")
		check(Profile._decode(current) == null, "Never infer rebuild counts from a theft total")


func _repairs() -> void:
	var g := Game.new()
	g.wave = Game.REPAIR_WAVE
	g.water = 12
	g._earn("bounty", 500)
	var p := Profile.new("")
	p.path = path
	for cost in [80, 125, 180]:
		check(g.repair_cost() == cost and g.repair(), "Buy a repair at the scheduled price")
		check(p.save_run(g), "Save after a repair")
		var restored := Profile.new(path).restore()
		check(restored != null and restored.repairs == g.repairs and restored.ledger == g.ledger,
			"Continue retains the repair count and expense separately from tower spending")
		check(restored.scrap == g.scrap and restored.water == g.water, "Repairs are charged exactly once")
	for bad in [-1, 1, 2.5, 4, "3", null]:
		var data := Profile._encode(g)
		data.repairs = bad
		check(Profile._decode(data) == null, "Reject invalid or underreported repair counts")
	var tampered := Profile._encode(g)
	tampered.wave = Game.REPAIR_WAVE - 1
	check(Profile._decode(tampered) == null, "No repair before the crew becomes available")
	tampered = Profile._encode(g)
	tampered.ledger.repairs -= 1
	tampered.scrap += 1
	check(Profile._decode(tampered) == null, "A reconciled balance cannot hide an incorrect repair price")
	tampered = Profile._encode(g)
	tampered.scrap += g.ledger.repairs
	check(Profile._decode(tampered) == null, "Reject uncharged repairs")
	for bad in [-1, 0.25, "1", null]:
		tampered = Profile._encode(g)
		tampered.pickups.rebuilt = bad
		check(Profile._decode(tampered) == null, "Reject invalid rebuilt totals")


func _challenge_checkpoints() -> void:
	var p := Profile.new("")
	p.path = path
	for stop in Profile.playable_count():
		var regular := Game.new(stop)
		regular.phase = "won"
		check(p.finish(regular), "Unlock a challenge with a regular clear")
		var best := p.record_for(stop)
		var g := Game.new(stop, 0, 0, {}, true)
		if g.map.id == "deadwater":
			check(g.build(g.map.sites[2], "winch"), "Manual challenges still allow a winch")
			g._kill(g._make_enemy(g.convoy.h, 1))
			check(g.collect(g.wrecks[0].id), "Save legitimate manual salvage")
		elif g.map.id == "coast":
			g.rules.escaped = 1
			g.water -= g.convoy.t.damage
		g.wave = 3
		check(p.save_run(g) and p.reload(), "Round-trip a challenge checkpoint through JSON")
		var run := p.restore()
		check(run != null and run.challenge and run.restriction == g.map.equipment.restriction,
			"Continue derives restrictions from the selected map")
		var clean := p.checkpoint.duplicate(true)
		p.checkpoint.challenge = false
		check(p.restore() == null, "A flipped challenge flag cannot turn a challenge into a regular clear")
		p.checkpoint = Profile._encode(regular)
		p.checkpoint.challenge = true
		check(p.restore() == null, "A flipped flag cannot promote regular play to a challenge")
		p.checkpoint = clean
		match g.map.id:
			"deadwater":
				check(not run.toggle_sweep() and not run.toggle_reel(2) and run.pickups.saved == 1, "Manual orders survive Relief")
				p.checkpoint.sweep = true
				check(p.restore() == null, "Reject a forged sweep order")
				p.checkpoint.sweep = false
				p.checkpoint.towers[1].reel = true
				check(p.restore() == null, "Reject a forged reel order")
				p.checkpoint.towers[1].reel = false
				p.checkpoint.towers[1].salvage = 18
				check(p.restore() == null, "A manual winch cannot claim a reel award")
				p.checkpoint.towers[1].salvage = 0
				p.checkpoint.pickups.saved = g.map.equipment.quota
				check(p.restore() == null, "The manual quota requires corresponding scrap income")
			"limekiln":
				check(not run.aim_fan(0.0) and run.fan.angle == g.fan.angle, "The default fan bearing remains locked")
				p.checkpoint.fan_angle = 0.5
				check(p.restore() == null, "Reject an edited bearing even inside the normal range")
			"salt":
				var pad: Vector2 = g.map.sites[1]
				check(not run.can_build(pad) and regular.map.buildable(pad), "Pad 02 closes only for this challenge")
				p.checkpoint.towers[0].x = pad.x
				p.checkpoint.towers[0].z = pad.y
				check(p.restore() == null, "Continue cannot smuggle a tower onto the closed pad")
			"coast":
				check(run.rules.escaped == 1 and not run.challenge_met(), "Restore the Tender loss")
				run.start_wave()
				check(not run.rules.pump(run, 0) and run.rules.pumped < 0, "Restarting the wave cannot restore the pump")
				p.checkpoint.rules.escaped = 99
				check(p.restore() == null, "Tender escapes remain bounded by lost water")
		check(p.save() and p.reload() and not p.has_run(), "Drop invalid orders from Continue")
		check(p.record_for(stop) == best and p.challenge_wins(stop) == 0, "Discarding an invalid run preserves regular credit and grants no challenge win")


func _coast_migration() -> void:
	var g := Game.new(3, 1)
	g.wave = 4
	g.water -= g.convoy.t.damage
	g.rules.escaped = 1
	g.last_leak = g.convoy.t.name
	var old := Profile._encode(g)
	old.erase("challenge")
	old.stop = 0
	_write({"version": 3, "stop_ids": ["coast", "deadwater"], "lessons": {"coast": true},
		"challenge_wins": {"coast": 7}, "checkpoint": old})
	for iteration in 2:
		var p := Profile.new(path)
		check(p.stop == 3 and not p.lesson_complete(3), "Coast selection follows its map ID and its drill reopens")
		check(p.restore() == null and (not p.checkpoint_notice.is_empty()) == (iteration == 0), "A pre-bridge Coast board cannot resume")
		check(not p.can_challenge(3) and not p.challenge_wins(3), "A tutorial or legacy counter grants no clear")
		check(p.save(), "Write migrated Coast progress")

func _landing_threshold():
	var g:=Game.new()
	g.rules.set("_prior_runout",true)
	g._earn("bounty",2000)
	check(g.build(Vector2(-24.5,10.75),"comb") and g.build(Vector2(-22.375,10.75),"winch"),"Both ends of the old apron were legal")
	check(g.build(Vector2(-19.25,11),"repeater") and g.upgrade(2,1) and g.upgrade(2),"Later orders and a refitted Road comb")
	var saved:=Profile._encode(g)
	var board:={"version":9,"checkpoint":saved}
	_write(board)
	var original:=FileAccess.get_sha256(path)
	var disk:=Profile.new(path)
	var resumed:=disk.restore()
	check(resumed!=null and "Glider strip" in disk.checkpoint_notice,"Move old posts with a visible notice")
	if not resumed:return
	var now:=Profile._encode(resumed)
	var equal:=saved.duplicate(true)
	for i in [1,2]:
		var p:Dictionary=now.towers[i]
		var site:=Vector2(p.x,p.z)
		check(resumed.map.buildable(site) and resumed.map.distance_to_road(site)<=3.6,"Replacement stays on a legal verge")
		equal.towers[i].x=p.x
		equal.towers[i].z=p.z
	equal.towers[1].angle=now.towers[1].angle
	check(now==equal and not resumed.tower_at(2).strip.is_empty(),"Only coordinates and the Road comb bearing change")
	check(disk.save() and FileAccess.get_sha256(path+".v9.bak")==original,"Save keeps the previous threshold ticket")
	disk=Profile.new(path)
	check(disk.checkpoint_notice.is_empty() and Profile._encode(disk.restore())==now,"No second move on reload")
	check(Profile._decode(saved)==null,"Reject a current ticket on the landing")
	var overlap:=saved.duplicate(true)
	overlap.towers[2].x=-24.
	check(Profile._decode(overlap,0,9)==null,"Never repair an overlap that was illegal before the resurvey")
	# Fill both sides of the final approach, leaving the two original
	# posts on their old plots. Never displace someone else to make room.
	g.rules.set("_prior_runout",false)
	for x in range(-103,-48):
		for z in range(15,47):
			var p:=Vector2(x,z)*.25
			if g.map.distance_to_road(p)<=3.6:g.build(p,"repeater")
	_write({"version":9,"checkpoint":Profile._encode(g)})
	disk=Profile.new(path)
	check(not disk.has_run() and "No clear verge" in disk.checkpoint_notice,"A full approach explains the obstruction")
