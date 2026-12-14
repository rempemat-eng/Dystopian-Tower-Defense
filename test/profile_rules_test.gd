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
	_registrations()
	_local()
	_exchange()
	for file in [path, path + ".tmp"]:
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
	var continued := p.restore()
	check(p.total_stars() == 2 and p.lesson_complete(0) and not p.lesson_complete(1), "v2 records and lessons")
	check(continued != null and continued.sweep and not continued.free_spill, "Missing sweep uses the mode default and preserves a spent charge")
	check(continued.fan.angle == -0.8, "Legacy bearing survives")
	continued.sweep = false
	check(p.save_run(continued) and not Profile.new(path).restore().sweep, "Relief can save sweep off")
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
		check(g.build(pad + Vector2(0.5, 0), "axle"), "Install a counter by snapping to an empty pad")
		g._earn("waves", 300)
		check(g.upgrade(2, 1) and g.upgrade(2), "Refit the counter before saving")
		g.wave = 4
		g.last_leak = g.convoy.d.name
		g.pickups.stolen = 1
		g.rules.rebuilds = 1
		check(p.save_run(g), "Save the Exchange after a rebuild")
		var resumed := Profile.new(path).restore()
		check(resumed != null and resumed.stop == stop and resumed.last_leak == g.last_leak, "Resume on the Exchange with a local leak")
		check(resumed.rules.rebuilds == 1 and not resumed.rules.challenge_met(resumed), "Continue cannot undo a rebuild")
		var tower := resumed.tower_at(2)
		check(Vector2(tower.x, tower.z) == pad and tower.type == "axle" and tower.level == 3 and tower.branch == 1,
			"Restore the counter on the snapped pad with its capstone")
		var data := Profile._encode(g)
		data.rules.rebuilds = 2
		check(Profile._decode(data) == null, "Rebuild count cannot exceed lost loads")
		data.rules.rebuilds = 1
		data.towers[1].x += 0.5
		check(Profile._decode(data) == null, "Checkpoint coordinates must already lie on the pad")
