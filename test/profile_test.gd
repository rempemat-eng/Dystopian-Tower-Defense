extends SceneTree
## Use a dedicated, disposable path. Never touch the player's real profile.
const Profile = preload("res://src/profile.gd")
const Game = preload("res://src/game.gd")
var Map := preload("res://src/map.gd").new()
var path := "user://dustline-test-%d-%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]
var checks := 0
var failed := 0


func _initialize() -> void:
	quit(1)
	_summary()
	_wrecks()
	_settings()
	_checkpoint()
	_finish()
	_malformed()
	for file in [path, path + ".tmp"]:
		if FileAccess.file_exists(file):
			DirAccess.remove_absolute(file)
	print("Profile: %d checks, %d failed" % [checks, failed])
	quit(1 if failed else 0)


func check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		push_error(what)


func _summary() -> void:
	var g := Game.new()
	check(g.run_summary().best.is_empty() and g.run_summary().last_leak == "", "Fresh run has no leader or leak")
	var starter := g.tower_at(1)
	var boss := g._make_enemy(Game.CONVOY.X, 30)
	boss.armor = 1
	g._hit(starter, boss, 60)
	check(g.run_summary().best.is_empty(), "A broken plate is not HP damage")
	g._hit(starter, boss, 10)
	check(g.run_summary().best.damage == 10 and g.run_summary().best.kills == 0, "Record partial damage")
	g.build(Map.sites[2], "comb")
	var coil := g.tower_at(2)
	g._hit(coil, g._make_enemy(Game.CONVOY.b, 10), 30)
	check(g.run_summary().best.type == "comb" and g.run_summary().best.damage == 10, "Tie goes to higher kills without overkill credit")
	g._hit(starter, boss, 1)
	check(g.run_summary().best.type == "repeater", "Damage outranks kills")
	g.upgrade(1, 1)
	check(g.run_summary().best.level == 2 and g.run_summary().best.branch == 1, "A refit keeps the tower's contribution")
	g.sell(1)
	var summary := g.run_summary()
	check(summary.best.type == "repeater" and summary.best.damage == 11, "Sold tower can still win")
	summary.best.damage = 12345
	check(g.run_summary().best.damage == 11, "Summary is an independent snapshot")
	for result in [[9, 32, 1], [10, 32, 2], [9, 33, 2], [10, 33, 3]]:
		g.water = result[0]
		g.pickups.saved = result[1]
		g.phase = "won"
		check(g.run_summary().stars == result[2], "Clear stars respect each threshold independently")
		g.phase = "lost"
		check(g.run_summary().stars == 0, "No stars on defeat")


func _wreck(g: Game, at: float) -> Dictionary:
	var bowser := g._make_enemy(Game.CONVOY.h, 1)
	bowser.distance = at
	g._position(bowser)
	g._kill(bowser)
	return g.wrecks.back()


func _wrecks() -> void:
	var g := Game.new()
	var w := _wreck(g, 10.0)
	check(g.collect(w.id) and not g.collect(w.id) and g.run_summary().saved == 1, "Each physical pickup counts once")
	_wreck(g, 11.0)
	var auger := g._make_enemy(Game.CONVOY.c, 8)
	g._cross(auger, 12.0)
	g._kill(auger)
	check(g.run_summary().crushed == 1, "Heavy ram counts a crushed wreck")
	w = _wreck(g, 12.0)
	var picker := g._make_enemy(Game.CONVOY.s, 10)
	w.hooked = true
	w.owner = picker.id
	picker.tow = w.id
	picker.distance = g._distances.back() - 0.001
	g._move()
	check(g.run_summary().stolen == 1 and g.run_summary().last_leak == "Picker", "Escaping tow counts a theft and records a named leak")
	_wreck(g, 13.0)
	g.start_wave()
	check(g.run_summary().lost == 3 and g.pickups.discarded == 1, "Launching forfeits loose wrecks")
	_wreck(g, 14.0)
	g.wave = Game.WAVES.size()
	g._finish_wave()
	check(g.run_summary().lost == 4 and g.pickups.discarded == 2, "Terminal cleanup counts as a loss without double counting")
	for unit in Game.CONVOY.values():
		var road := Game.new()
		var e := road._make_enemy(unit, 1)
		e.distance = road._distances.back() - 0.001
		road._move()
		check(road.run_summary().last_leak == Game.LEAK_NAMES[unit.type], "Readable leak name for " + unit.type)


func _settings() -> void:
	var memory := Profile.new("")
	check(memory.save_run(Game.new()) and memory.restore() != null and memory.clear_run(), "Empty path runs entirely in memory")
	for bad in ["res://outside.json", "user://../escape.json", "user://.\\escape", "/tmp/no.json", "user://", "user://.", "user://.."]:
		check(not Profile.new(bad)._valid_path(), "Reject path outside the profile directory")
	var p := Profile.new(path)
	check(p.prefs == Profile.DEFAULTS and p.record == Profile.EMPTY_RECORD and not p.tutorial_complete, "First boot defaults")
	check(not p.has_run() and p.restore() == null, "No phantom continue slot")
	p.prefs = {"bindings":{"speed":KEY_W},"story_captions":1,"text_size":2,"shake":true,"zoom":165,"line_stop":6,"line_mode":2,"music": 0, "effects": 100, "scale": 115, "fullscreen": true, "colorblind": true, "muted": true, "shadows": false, "tag_mode": 1, "graphics": 1, "auto_graphics": false, "tilt": 2, "dry_road": true, "fade_hud": true}
	p.tutorial_complete = true
	check(p.save() and not FileAccess.file_exists(path + ".tmp"), "Atomic settings write leaves no temporary file")
	var restored := Profile.new(path)
	check(restored.prefs == p.prefs and restored.tutorial_complete, "All preferences and tutorial state survive restart")
	p.prefs.erase("dry_road")
	p.prefs.erase("fade_hud")
	p.prefs.erase("tag_mode")
	for tag in ["text_size","shake","bindings","story_captions"]:p.prefs.erase(tag)
	check(p.save(), "Write a profile from before the trial toggle")
	restored = Profile.new(path)
	check(restored.prefs.tag_mode==0,"Old profiles show every stage plate")
	check(not restored.prefs.shake and restored.prefs.text_size==0 and restored.prefs.story_captions==0 and restored.prefs.bindings.is_empty(),"Older players get steady camera, timed subtitles and stock keys")
	check(restored.prefs.colorblind and restored.prefs.scale==115,"Keep earlier display preferences")
	check(not restored.prefs.dry_road and not restored.prefs.fade_hud and restored.prefs.tilt==2 and restored.tutorial_complete, "Old profiles keep the trial disabled")
	for invalid in ["true", 1, [], null]:
		p.prefs.dry_road=invalid
		check(p.save() and not Profile.new(path).prefs.dry_road, "Only a boolean can enable the proving shift")
	p.prefs.dry_road=false
	for scale in Profile.SCALES:
		p.prefs.scale = scale
		check(p.save() and Profile.new(path).prefs.scale == scale, "UI scale %d round-trips" % scale)
	for tilt in 3:
		p.prefs.tilt = tilt
		check(p.save() and Profile.new(path).prefs.tilt == tilt, "Camera tilt %d round-trips" % tilt)
	for bad in [-1, 3, 1.5, true, "1"]:
		p.prefs.tilt = bad
		check(p.save(), "Write damaged preference fixture")
		restored = Profile.new(path)
		check(restored.prefs.tilt == 0 and restored.prefs.graphics == 1 and restored.tutorial_complete, "Only malformed tilt resets to Standard")
	p.prefs.scale=115 # Keep a genuine pre-1.4.8 scale in the migration fixture.
	p.prefs.erase("tilt")
	check(p.save_run(Game.new()), "Write a current checkpoint without a camera preference")
	restored = Profile.new(path)
	check(restored.prefs.tilt == 0 and restored.has_run() and restored.prefs.scale == 115, "Existing profiles keep their run and open at Standard")


func _checkpoint() -> void:
	var p := Profile.new(path)
	var g := Game.new()
	check(p.save_run(g) and Profile.new(path).restore().wave == 1, "Save opening stock")
	check(g.build(g.map.sites[2], "mortar"), "Build beside the crossing")
	g.start_wave()
	check(not p.save_run(g) and p.restore().phase == "build", "Combat cannot replace the last safe checkpoint")
	g.step(180)
	check(g.phase == "build" and g.wave == 2, "A complete real wave reaches a checkpoint")
	check(p.save_run(g), "Save an earned checkpoint")
	var original := p.checkpoint.duplicate(true)
	g.upgrade(1, 0)
	g.sell(1)
	g.sell(2)
	var position := Vector2(-2.621, 2.673)
	g.build(position, "sight")
	g._earn("bounty", 300)
	g.upgrade(3, 1)
	g.upgrade(3)
	g.set_priority(3, "weakest")
	var w := _wreck(g, 8.75)
	w.value = Game.WRECK_CAP
	check(p.checkpoint == original, "Later buying and selling do not mutate the earlier checkpoint")
	check(p.save_run(g), "Overwrite the build checkpoint after spending")
	var disk := Profile.new(path)
	check(disk.has_run() and disk.checkpoint.wave is int, "Reload has an integer wave for Continue")
	var restored := disk.restore()
	check(restored.towers.size() == 1 and restored.tower_at(1).is_empty(), "Sold starter stays sold")
	var t := restored.tower_at(3)
	check(t.type == "sight" and t.level == 3 and t.branch == 1 and t.priority == "weakest", "Model, capstone and targeting restored")
	check(t.x == position.x and t.z == position.y and t.range == g.tower_at(3).range, "Unsnapped coordinates and derived stats are intact")
	check(restored.water == g.water and restored.ledger == g.ledger and restored.scrap == g.scrap, "Balance reconciles after restart")
	check(restored.run_summary() == g.run_summary() and restored.sold_best == g.sold_best, "Run contributions and last leak restored")
	check(restored._next_tower == g._next_tower and restored._next_id == g._next_id, "Identity counters are stable")
	check(restored.wrecks.size() == 1 and restored.wrecks[0].x == w.x and restored.wrecks[0].z == w.z, "Wreck location is recomputed from the road")
	var before := restored.scrap
	check(restored.collect(w.id) and restored.scrap == before + Game.WRECK_CAP, "Restored loose wreck can be collected at its earned value")
	check(disk.restore().wrecks.size() == 1, "Restores do not mutate the checkpoint")
	check(disk.save_run(restored) and Profile.new(path).restore().wrecks.is_empty(), "Saving a pickup prevents a duplicate payment")
	var resumed := Profile.new(path).restore()
	restored.events.clear()
	resumed.start_wave()
	restored.start_wave()
	restored.step(2.5)
	resumed.step(2.5)
	check(restored.enemies == resumed.enemies and restored.events == resumed.events, "Replayed departures and strikes are deterministic")
	check(disk.clear_run() and not Profile.new(path).has_run(), "Abandoning clears only the run")
	check(Profile.new(path).tutorial_complete, "Abandoning does not reset the tutorial")


func _finish() -> void:
	var p := Profile.new(path)
	var g := Game.new()
	p.save_run(g)
	check(not p.finish(g) and p.has_run(), "Ignore a nonterminal finish")
	g.phase = "won"
	g.water = 12
	g.pickups.saved = g.map.goal
	check(p.finish(g) and p.finish(g) and p.record.wins == 1, "One victory is recorded only once")
	var saved := Profile.new(path)
	check(saved.record.stars == 3 and saved.record.best_water == 12 and not saved.has_run(), "Victory persists bests and removes Continue")
	g = Game.new()
	g.phase = "won"
	g.water = 18
	saved.finish(g)
	check(saved.record.stars == 3 and saved.record.best_water == 18 and saved.record.wins == 2, "Distinct records improve independently")
	g = Game.new()
	saved.save_run(g)
	g.phase = "lost"
	g.water = 0
	check(saved.finish(g) and not Profile.new(path).has_run() and Profile.new(path).record.wins == 2, "Loss clears Continue without adding a victory")


func _write(text: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()


func _malformed() -> void:
	# An unsuccessful write must leave the previous complete file intact.
	var writing := Profile.new(path)
	var original := FileAccess.get_file_as_string(path)
	writing.checkpoint = {"oversized": "x".repeat(Profile.MAX_BYTES)}
	check(not writing.save() and FileAccess.get_file_as_string(path) == original, "Reject oversized write without losing the last good save")
	for data in ["broken", "null", "[]", '{"version":2}', '{"version":1.5}', "x".repeat(Profile.MAX_BYTES + 1)]:
		_write(data)
		var p := Profile.new(path)
		check(not p.has_run() and p.prefs == Profile.DEFAULTS, "Invalid input cannot start a run")
	_write('{"version":1,"tutorial_complete":"yes","prefs":{"music":-5,"muted":1,"scale":95,"shadows":false},"record":{"stars":45,"best_water":19}}')
	var p := Profile.new(path)
	check(not p.tutorial_complete and p.prefs.music == 65 and p.prefs.muted == false and p.prefs.scale == 100,
		"Bad or unsupported preference fields fall back independently")
	check(not p.prefs.shadows and p.record.stars == 0 and p.record.best_water == 19, "Valid fields survive a malformed neighbor")
	var snapshot := Profile._encode(Game.new())
	for bad in [{"wave": 0}, {"wave": 2.5}, {"ledger": []}, {"scrap": 9999}, {"last_leak": "bogus"}, {"sold_best": {"type": "sight"}},
		{"pickups": null}, {"towers": [null]}, {"towers": [snapshot.towers[0], snapshot.towers[0]]}, {"wrecks": [{}]}]:
		var modified := snapshot.duplicate(true)
		modified.merge(bad, true)
		check(Profile._decode(modified) == null, "Reject inconsistent checkpoint")
	for bad in [{"level": 4}, {"branch": 1}, {"priority": "evil"}, {"x": 2.0, "z": 2.0}, {"type": "broken"}, {"x": INF}]:
		var modified := snapshot.duplicate(true)
		modified.towers[0].merge(bad, true)
		check(Profile._decode(modified) == null, "Reject impossible tower")
	snapshot.towers[0].damage = 999999
	check(Profile._decode(snapshot).tower_at(1).damage == Game.TYPES.repeater.damage, "Combat values are derived, never trusted")
	snapshot.wave = -1
	_write(JSON.stringify({"version": Profile.VERSION, "checkpoint": snapshot, "prefs": {"effects": 37}}))
	p = Profile.new(path)
	check(not p.has_run() and p.prefs.effects == 37 and "damaged" in p.checkpoint_notice, "Corrupt checkpoint does not erase unrelated settings")
