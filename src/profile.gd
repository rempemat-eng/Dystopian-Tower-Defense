extends RefCounted
## Build-phase saves contain decisions, counters and balances. Stats and road
## coordinates are re-derived from the game, never deserialized as objects.
const Game = preload("res://src/game.gd")
const VERSION := 1
const MAX_BYTES := 256 * 1024
const SCALES := [90, 100, 115]
const DEFAULTS := {
	"music": 65, "effects": 85, "scale": 100, "fullscreen": false,
	"colorblind": false, "shadows": true, "muted": false
}
const RECORD_LIMITS := {"stars": 3, "wins": 999999, "best_water": 20}
const EMPTY_RECORD := {"stars": 0, "wins": 0, "best_water": 0}

var prefs := DEFAULTS.duplicate()
var record := EMPTY_RECORD.duplicate()
var tutorial_complete := false
var checkpoint := {}
var path: String
var _finished: WeakRef


func _init(filename := "user://profile.json") -> void:
	path = filename
	if not path.is_empty():
		reload()


func _valid_path() -> bool:
	# Keep even a caller-supplied path inside the game's private folder.
	var name := path.trim_prefix("user://")
	if name in ["", ".", ".."] or not name.is_valid_filename() or path != "user://" + name:
		return false
	var folder := DirAccess.open("user://")
	return folder != null and not folder.is_link(name) and not folder.is_link(name + ".tmp")


func save() -> bool:
	if path.is_empty():
		return true
	if not _valid_path():
		return false
	var data := JSON.stringify({
		"version": VERSION, "prefs": prefs, "record": record,
		"tutorial_complete": tutorial_complete, "checkpoint": checkpoint
	}, "", true, true)
	if data.to_utf8_buffer().size() > MAX_BYTES:
		return false
	# Never truncate the last working save if the new write fails.
	var tmp := path + ".tmp"
	var file := FileAccess.open(tmp, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(data)
	file.flush()
	var wrote := file.get_error() == OK
	file.close()
	if wrote and DirAccess.rename_absolute(tmp, path) == OK:
		return true
	DirAccess.remove_absolute(tmp)
	return false


func reload() -> bool:
	if path.is_empty() or not _valid_path() or not FileAccess.file_exists(path):
		return false
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() > MAX_BYTES:
		return false
	var parser := JSON.new()
	if parser.parse(file.get_as_text()) != OK or not parser.data is Dictionary:
		return false
	var data: Dictionary = parser.data
	if not _whole(data.get("version"), VERSION, VERSION):
		return false
	prefs = DEFAULTS.duplicate()
	if data.get("prefs") is Dictionary:
		for key in prefs:
			var value = data.prefs.get(key)
			if prefs[key] is bool:
				if value is bool:
					prefs[key] = value
			elif key == "scale":
				if _whole(value, 90, 115) and int(value) in SCALES:
					prefs.scale = int(value)
			elif _whole(value, 0, 100):
				prefs[key] = int(value)
	tutorial_complete = data.get("tutorial_complete") is bool and data.tutorial_complete
	record = EMPTY_RECORD.duplicate()
	if data.get("record") is Dictionary:
		for key in RECORD_LIMITS:
			if _whole(data.record.get(key), 0, RECORD_LIMITS[key]):
				record[key] = int(data.record[key])
	# A broken run should not erase preferences, tutorial progress or wins.
	checkpoint = {}
	if data.get("checkpoint") is Dictionary and not data.checkpoint.is_empty():
		var game := _decode(data.checkpoint)
		if game != null:
			checkpoint = _encode(game)
	return true


func has_run() -> bool:
	return not checkpoint.is_empty()


func restore() -> Game:
	return _decode(checkpoint) if has_run() else null


func save_run(game: Game) -> bool:
	if game == null or game.phase != "build" or not game.enemies.is_empty():
		return false
	checkpoint = _encode(game)
	return save()


func clear_run() -> bool:
	checkpoint = {}
	return save()


func finish(game: Game) -> bool:
	if game == null or game.phase not in ["won", "lost"]:
		return false
	if _finished != null and _finished.get_ref() == game:
		return save()
	_finished = weakref(game)
	if game.phase == "won":
		record.wins += 1
		record.stars = maxi(record.stars, game.run_summary().stars)
		record.best_water = maxi(record.best_water, game.water)
	return clear_run()


static func _encode(game: Game) -> Dictionary:
	var result := {
		"wave": game.wave, "water": game.water, "scrap": game.scrap,
		"ledger": game.ledger.duplicate(), "pickups": game.pickups.duplicate(),
		"last_leak": game.last_leak, "sold_best": game.sold_best.duplicate(),
		"next_tower": game._next_tower, "next_enemy": game._next_id,
		"towers": [], "wrecks": []
	}
	for t in game.towers:
		result.towers.append({
			"id": t.id, "type": t.type, "level": t.level, "branch": t.branch,
			"priority": t.priority, "x": t.x, "z": t.z, "angle": t.angle,
			"dealt": t.dealt, "kills": t.kills, "reel": t.get("reel", false),
			"braking": t.braking, "marks": t.marks, "rescues": t.rescues, "salvage": t.salvage
		})
	for w in game.wrecks:
		# The road is empty until the next launch clears uncollected wrecks.
		result.wrecks.append({"id": w.id, "distance": w.distance, "value": w.value})
	return result


static func _number(value: Variant, low: float, high: float) -> bool:
	return (value is int or value is float) and is_finite(value) and value >= low and value <= high


static func _whole(value: Variant, low: int, high: int) -> bool:
	return _number(value, low, high) and int(value) == value


static func _loadout(t: Dictionary) -> bool:
	if not t.get("type") is String or not Game.TYPES.has(t.type) or not _whole(t.get("level"), 1, 3):
		return false
	return _whole(t.get("branch"), -1, -1) if t.level == 1 else _whole(t.get("branch"), 0, 1)


static func _support(row: Dictionary, target: Dictionary) -> bool:
	# Version-one saves before the support award omit these counters.
	if not _number(row.get("braking", 0.0), 0.0, 9999.0):
		return false
	target.braking = float(row.get("braking", 0.0))
	for key in ["marks", "rescues", "salvage"]:
		if not _whole(row.get(key, 0), 0, 99999):
			return false
		target[key] = int(row.get(key, 0))
	return target.type == "winch" or (target.marks == 0 and target.salvage == 0)


static func _decode(data: Dictionary) -> Game:
	if not _whole(data.get("wave"), 1, Game.WAVES.size()) or not _whole(data.get("water"), 1, 20):
		return null
	if not _whole(data.get("scrap"), 0, 99999):
		return null
	if not _whole(data.get("next_tower"), 2, 9999) or not _whole(data.get("next_enemy"), 1, 9999):
		return null
	if not data.get("towers") is Array or data.towers.size() > 128:
		return null
	if not data.get("wrecks") is Array or data.wrecks.size() > 64:
		return null
	var game := Game.new()
	game.wave = int(data.wave)
	game.water = int(data.water)
	game.scrap = int(data.scrap)
	for section in ["ledger", "pickups"]:
		if not data.get(section) is Dictionary:
			return null
		for key in game[section]:
			if not _whole(data[section].get(key), 0, 99999):
				return null
			game[section][key] = int(data[section][key])
	var accounts := game.ledger
	if game.scrap != Game.START_SCRAP + accounts.bounty + accounts.tags + accounts.salvage + accounts.waves + accounts.sales - accounts.spent:
		return null
	if not data.get("last_leak") is String or (data.last_leak != "" and data.last_leak not in Game.LEAK_NAMES.values()):
		return null
	game.last_leak = data.last_leak
	if not data.get("sold_best") is Dictionary:
		return null
	var sold: Dictionary = data.sold_best
	if not sold.is_empty():
		if not _loadout(sold) or not _whole(sold.get("damage"), 0, 9999999) or not _whole(sold.get("kills"), 0, 9999):
			return null
		game.sold_best = {"type": sold.type, "level": int(sold.level), "branch": int(sold.branch),
			"kills": int(sold.kills), "damage": int(sold.damage)}
		if not _support(sold, game.sold_best):
			return null
		game.sold_best.score = Game.award_score(game.sold_best)
		if game.sold_best.score == 0:
			return null
	game.towers.clear()
	for row in data.towers:
		if not row is Dictionary or not _loadout(row) or not _whole(row.get("id"), 1, int(data.next_tower) - 1):
			return null
		if not _number(row.get("x"), -20, 20) or not _number(row.get("z"), -10, 10) or not _number(row.get("angle"), -TAU, TAU):
			return null
		if not _whole(row.get("kills"), 0, 9999) or not _whole(row.get("dealt"), 0, 9999999):
			return null
		var point := Vector2(row.x, row.z)
		if not row.get("priority") is String or row.priority not in Game.PRIORITIES or not game.can_build(point):
			return null
		if not game.tower_at(int(row.id)).is_empty():
			return null
		game._place(point, row.type)
		var t := game.towers.back() as Dictionary
		t.id = int(row.id)
		t.level = int(row.level)
		t.branch = int(row.branch)
		t.priority = row.priority
		t.angle = float(row.angle)
		t.kills = int(row.kills)
		t.dealt = int(row.dealt)
		if not _support(row, t) or not row.get("reel", false) is bool:
			return null
		t.reel = row.get("reel", false)
		if t.reel and t.type != "winch":
			return null
		t.merge(Game.stats(t.type, t.level, t.branch), true)
	game._next_tower = int(data.next_tower)
	game._next_id = int(data.next_enemy)
	for row in data.wrecks:
		if not row is Dictionary or not _whole(row.get("id"), 1, game._next_id - 1) or not game._wreck(int(row.id)).is_empty():
			return null
		if not _whole(row.get("value"), Game.WRECK_BASE, Game.WRECK_CAP) or not _number(row.get("distance"), 0, game._distances.back()):
			return null
		var wreck := {"id": int(row.id), "distance": float(row.distance), "segment": 0,
			"value": int(row.value), "owner": -1, "hooked": false, "passed": {}}
		game._position(wreck)
		game.wrecks.append(wreck)
	return game
