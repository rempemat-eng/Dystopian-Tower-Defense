extends RefCounted
## Build-phase saves contain decisions, counters and balances. Stats and road
## coordinates are re-derived from the game, never deserialized as objects.
const Game = preload("res://src/game.gd")
const VERSION := 10
const APPROACH_VERSION := 10
const DUTY_VERSION := 9
# A return belongs to a cleared site. Its stars are local to that ticket.
const RETURN_DUTY:={"coast":"fuel"}
const OVERTIME_VERSION := 8
const ROSTER_VERSION := 8
const MAX_OVERTIME_WAVE := 999999
# v1.3 moved every pad, lane and spill site. Board coordinates and drill
# completion refer to the old roads. Route records still follow stop IDs.
const NEW_ROADS := 7
# The first two file formats identified stops by position only.
const LEGACY_STOPS := ["deadwater", "limekiln"]
const FITTING_STARS := [0, 2, 4, 6, 8, 10, 6]
const MAX_BYTES := 256 * 1024
const SCALES := [80, 90, 100, 115, 150]
const DEFAULTS := {
	"bindings":{},
	"music": 65, "effects": 85, "scale": 100, "fullscreen": false,
	"text_size":0, "shake":false, "story_captions":0,
	"colorblind": false, "shadows": true, "muted": false,
	"zoom":100,"line_stop":0,"line_mode":1,
	"tag_mode": 0, "graphics": 2, "auto_graphics": true, "tilt": 0, "dry_road": false, "fade_hud": false
}
const RECORD_LIMITS := {"stars": 3, "wins": 999999, "best_water": 20}
const EMPTY_RECORD := {"stars": 0, "wins": 0, "best_water": 0}

var prefs := DEFAULTS.duplicate(true)
var stop := 0
var mode := 1
var fitting := 0
var _stop_ids: Array[String] = []
var _lessons := {}
var _met := {}
var _challenge_wins := {}
var _overtime_records := {}
var _return_records:={}
var reserve_id:="water"
# Day retains the v7 and v8 save key. Night is a one-time copy, never an alias.
var _shifts:={}
var _night:={}
var _active:={}
const Stock=Game.Stock

func pool(route:int)->Array:
	var keys:=Stock.available(route)
	if can_challenge(route):
		# A team can travel only after clearing both its own duty and
		# the receiving stop. Visiting a title card alone earns nothing.
		var all:=Game.TYPES.keys()
		for idx in all.size():
			var origin:int=Stock.ISSUE_STOP[idx]
			if origin>route and can_challenge(origin):keys.append(all[idx])
	return keys

func eligible(route:int,keys:Variant)->bool:
	if not Stock.valid(route,keys,true):return false
	var valid:=pool(route)
	for key in keys:
		if key not in valid:return false
	return true

func shift_index(route:int)->int:
	if route<0 or route>=_stop_ids.size():return 0
	return _active.get(_stop_ids[route],0)

func shift(route:int)->Array:
	if route<0 or route>=_stop_ids.size():return []
	var book:=_night if shift_index(route)==1 else _shifts
	var row:Variant=book.get(_stop_ids[route])
	return row.duplicate() if eligible(route,row) else Stock.defaults(route)

func assign(route:int,keys:Array)->bool:
	if not eligible(route,keys):return false
	var book:=_night if shift_index(route)==1 else _shifts
	book[_stop_ids[route]]=keys.duplicate()
	return true

func choose_shift(route:int,index:int)->bool:
	if route<0 or route>=_stop_ids.size() or index not in [0,1]:return false
	var id:=_stop_ids[route]
	var previous:=shift_index(route)
	var copy_day:=index==1 and not _night.has(id)
	if copy_day:_night[id]=shift(route)
	_active[id]=index
	if save():return true
	_active[id]=previous
	if copy_day:_night.erase(id)
	return false

func _load_shifts(data:Dictionary)->void:
	_shifts.clear()
	_night.clear()
	_active.clear()
	for i in _stop_ids.size():
		var id:=_stop_ids[i]
		if data.version>=7 and data.get("shifts") is Dictionary:
			var day:Variant=data.shifts.get(id)
			if eligible(i,day):_shifts[id]=day.duplicate()
		if data.version>=ROSTER_VERSION and data.get("night_shifts") is Dictionary:
			var night:Variant=data.night_shifts.get(id)
			if not eligible(i,night):continue
			_night[id]=night.duplicate()
			if data.get("active_shifts") is Dictionary and _whole(data.active_shifts.get(id),1,1):
				_active[id]=1

var seen_intro := false
var seen_ending := false
# The original lesson scenes still use these accessors.
var tutorial_complete: bool:
	get: return lesson_complete(_stop_ids.find("deadwater"))
	set(value): set_lesson_complete(_stop_ids.find("deadwater"), value)
var kiln_complete: bool:
	get: return lesson_complete(_stop_ids.find("limekiln"))
	set(value): set_lesson_complete(_stop_ids.find("limekiln"), value)
# The original title screen reads the all-time Deadwater Pass totals.
var record: Dictionary:
	get: return record_for(_stop_ids.find("deadwater"))
var _records: Array[Array] = []
var checkpoint := {}
var checkpoint_notice := ""
var _legacy_version := 0
# Keep the provenance of earlier personal bests without changing the
# numeric record format used for workshop unlocks.
var earlier:={}
func prior_best(route:int)->bool:
	return route>=0 and route<_stop_ids.size() and earlier.has(_stop_ids[route])

var path: String
var _finished: WeakRef


# Keep the tagged app's save independent of return-shift play. Read the
# earlier file once when the development profile has not been created.
const PATH:="user://return.json"
const ORIGINAL:="user://profile.json"

func _init(filename := PATH, inherit_from := "") -> void:
	path = filename
	for registration in Game.Map.MAPS:
		_stop_ids.append(registration.definition().id)
	if reload():return
	if not inherit_from.is_empty() and _valid_path() and not FileAccess.file_exists(filename):
		path=inherit_from
		var inherited:=reload()
		path=filename
		_legacy_version=0 # the source file itself stays untouched
		if inherited:
			if not save():push_warning("Could not save the return shift")
			return
	_load_progress({}, _stop_ids)


static func playable_count() -> int:
	return Game.Map.MAPS.size()


static func stop_name(route: int) -> String:
	if route < 0 or route >= playable_count():
		return ""
	return Game.Map.MAPS[route].definition().title


func first_launch() -> bool:
	# Earlier profiles recorded stars before they recorded the intro.
	return not seen_intro and total_stars() == 0


func lesson_complete(route: int) -> bool:
	return route >= 0 and route < _stop_ids.size() and _lessons.get(_stop_ids[route], false)


func set_lesson_complete(route: int, complete := true) -> void:
	if route >= 0 and route < _stop_ids.size():
		_lessons[_stop_ids[route]] = complete


func knows(key: String) -> bool:
	return _met.has(key)


func discover(key: String) -> bool:
	if key.is_empty() or knows(key):
		return false
	_met[key] = true
	return true


func can_challenge(route: int) -> bool:
	return record_for(route).wins > 0


func can_reserve(route:int,kind:Variant)->bool:
	if route<0 or route>=_stop_ids.size() or not kind is String:return false
	return kind=="water" or (kind==RETURN_DUTY.get(_stop_ids[route]) and can_challenge(route))


func reserve_record(route:int,kind:String,difficulty:=-1)->Dictionary:
	if kind=="water":return record_for(route,difficulty)
	if not can_reserve(route,kind):return EMPTY_RECORD.duplicate()
	return _tally(_return_records.get(_stop_ids[route]+"/"+kind,[]),difficulty)


func challenge_wins(route: int) -> int:
	if route < 0 or route >= _stop_ids.size():
		return 0
	return _challenge_wins.get(_stop_ids[route], 0)


# One high-water mark per stop and difficulty. A receipt catches a copied,
# mistyped or partially overwritten score. Local saves are not tamper-proof.
static func _receipt(id:String, difficulty:int, score:int) -> String:
	return ("Main 06/%s/%d/%d"%[id,difficulty,score]).sha256_text().left(16)


func overtime_best(route:int, difficulty:int) -> int:
	if route<0 or route>=_stop_ids.size() or difficulty<0 or difficulty>=Game.MODES.size():
		return 0
	var id:=_stop_ids[route]
	return int(_overtime_records[id][difficulty].get("score",0)) if id in _overtime_records else 0


# Infinite keeps one high score per stop. Only carry completed waves
# from a cleared stop through the existing verified Overtime receipts.
func best_held(route:int) -> int:
	if not can_challenge(route):return 0
	var best:=0
	for difficulty in Game.MODES.size():
		best=maxi(best,overtime_best(route,difficulty))
	return best


func _load_overtime(id:String, saved:Variant) -> void:
	if not saved is Dictionary or not saved.get(id) is Array or saved[id].size()!=Game.MODES.size():
		return
	var row:=[]
	for i in Game.MODES.size():
		var entry:Variant=saved[id][i]
		var valid:={}
		if entry is Dictionary and _whole(entry.get("score"),1,MAX_OVERTIME_WAVE-1):
			var score:=int(entry.score)
			var receipt:=_receipt(id,i,score)
			if entry.get("receipt") is String and entry.receipt==receipt:
				valid={"score":score,"receipt":receipt}
		row.append(valid)
	_overtime_records[id]=row


func _record_overtime(game:Game) -> void:
	var score:=game.wave-1
	if score<=overtime_best(game.stop,game.mode):
		return
	var id:=_stop_ids[game.stop]
	if id not in _overtime_records:
		var row:=[]
		for i in Game.MODES.size():row.append({})
		_overtime_records[id]=row
	_overtime_records[id][game.mode]={"score":score,"receipt":_receipt(id,game.mode,score)}


func _current_stop(index: Variant, saved_ids: Array) -> int:
	if not _whole(index, 0, saved_ids.size() - 1) or not saved_ids[int(index)] is String:
		return -1
	return _stop_ids.find(saved_ids[int(index)])


static func _read_record(saved: Variant, difficulty: int) -> Dictionary:
	var entry := EMPTY_RECORD.duplicate()
	if saved is Dictionary:
		for key in RECORD_LIMITS:
			var limit: int = RECORD_LIMITS[key]
			if key == "best_water" and difficulty == 2:
				limit = 15
			if _whole(saved.get(key), 0, limit):
				entry[key] = int(saved[key])
	return entry


static func _read_modes(modes:Variant)->Array:
	var row:=[]
	for difficulty in Game.MODES.size():
		var saved:Variant=modes[difficulty] if modes is Array and modes.size()>difficulty else null
		row.append(_read_record(saved,difficulty))
	return row


func _load_progress(data: Dictionary, saved_ids: Array) -> void:
	var records: Variant = data.get("records")
	if data.get("version") == 1:
		# All pre-campaign wins were Pass, Standard.
		records = [[null, data.get("record")]]
	var current: bool = data.get("version", 0) >= 4
	seen_intro = current and data.get("seen_intro") is bool and data.seen_intro
	seen_ending = current and data.get("seen_ending") is bool and data.seen_ending
	_met.clear()
	if current and data.get("met") is Array:
		for key in data.met:
			if key is String:
				discover(key)
	_challenge_wins.clear()
	_overtime_records.clear()
	_return_records.clear()
	var challenges: Variant = data.get("challenge_wins") if current else null
	_lessons.clear()
	_records.clear()
	earlier.clear()
	var lessons: Variant = data.get("lessons") if data.get("version", 0) >= NEW_ROADS else null
	for id in _stop_ids:
		_lessons[id] = lessons is Dictionary and lessons.get(id) is bool and lessons[id]
		var route := saved_ids.find(id)
		var modes: Variant = records[route] if route >= 0 and records is Array and records.size() > route else null
		_records.append(_read_modes(modes))
		if data.get("version",0)>=OVERTIME_VERSION and can_challenge(_records.size()-1):
			_load_overtime(id,data.get("overtime_records"))
		if id in RETURN_DUTY and can_challenge(_records.size()-1):
			var key:String=id+"/"+RETURN_DUTY[id]
			var returns:Variant=data.get("return_records") if data.get("version",0)>=DUTY_VERSION else null
			_return_records[key]=_read_modes(returns.get(key) if returns is Dictionary else null)
		var old:Variant=data.get("earlier",{})
		if can_challenge(_records.size()-1) and (data.get("version",VERSION)<NEW_ROADS or (old is Dictionary and old.get(id)==true)):
			earlier[id]=true
		if challenges is Dictionary and _whole(challenges.get(id), 1, RECORD_LIMITS.wins) and can_challenge(_records.size() - 1):
			_challenge_wins[id] = int(challenges[id])


func record_for(route: int, difficulty := -1) -> Dictionary:
	if route<0 or route>=_records.size():return EMPTY_RECORD.duplicate()
	return _tally(_records[route],difficulty)


static func _tally(row:Array,difficulty:int)->Dictionary:
	var result:=EMPTY_RECORD.duplicate()
	if row.is_empty() or difficulty < -1 or difficulty>=row.size():return result
	if difficulty!=-1:return row[difficulty].duplicate()
	for entry in row:
		result.wins += entry.wins
		result.stars = maxi(result.stars, entry.stars)
		result.best_water = maxi(result.best_water, entry.best_water)
	return result


func best_for(route: int) -> Dictionary:
	# Stars and water are independent personal bests. The badge shows the
	# toughest mode cleared even when a gentler run scored more stars.
	var totals := record_for(route)
	var hardest := 1
	if totals.wins:
		for difficulty in Game.MODES.size():
			if _records[route][difficulty].wins:
				hardest = difficulty
	return {"stars": totals.stars, "water": totals.best_water, "wins": totals.wins, "mode": hardest}


func total_stars() -> int:
	var stars := 0
	for route in playable_count():
		stars += record_for(route).stars
	return stars


func can_fit(index: int) -> bool:
	return index >= 0 and index < FITTING_STARS.size() and total_stars() >= FITTING_STARS[index]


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
	if _legacy_version>0:
		# Preserve the original before the first write, including exports of
		# settings on the title screen. Never overwrite an older backup.
		var backup:=path+".v%d.bak"%_legacy_version
		var dir:=DirAccess.open("user://")
		if dir.is_link(backup.get_file()):return false
		if not FileAccess.file_exists(backup) and dir.copy(path,backup)!=OK:return false
		_legacy_version=0
	var data := JSON.stringify({
		"version": VERSION, "prefs": prefs, "records": _records,
		"stop": stop, "mode": mode, "fitting": fitting,
		"reserve_id":reserve_id,"return_records":_return_records,
		"stop_ids": _stop_ids, "lessons": _lessons,
		"seen_intro": seen_intro, "seen_ending": seen_ending,
		"night_shifts":_night, "active_shifts":_active,
		"earlier":earlier,"shifts": _shifts, "met": _met.keys(), "challenge_wins": _challenge_wins,
		"overtime_records": _overtime_records, "checkpoint": checkpoint
	}, "", true, true)
	var size:=data.to_utf8_buffer().size()
	if size > MAX_BYTES:
		return false
	# Never truncate the last working save if the new write fails.
	var tmp := path + ".tmp"
	var file := FileAccess.open(tmp, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(data)
	file.flush()
	var wrote := file.get_error() == OK and file.get_position()==size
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
	if not _whole(data.get("version"), 1, VERSION):
		return false
	_legacy_version = int(data.version) if data.version < NEW_ROADS else 0
	prefs = DEFAULTS.duplicate(true)
	if data.get("prefs") is Dictionary:
		for key in prefs:
			var value = data.prefs.get(key)
			if prefs[key] is bool:
				if value is bool:
					prefs[key] = value
			elif key=="bindings":
				prefs.bindings=preload("res://src/access/bindings.gd").clean(value)
			elif key=="zoom":
				if _whole(value,100,300):prefs.zoom=int(value)
			elif key=="line_stop":
				if _whole(value,0,load("res://src/regional/line/book.gd").IDS.size()):prefs.line_stop=int(value)
			elif key in ["graphics", "tilt","line_mode","tag_mode","text_size","story_captions"]:
				# Missing tilt on an older profile keeps the standard view.
				if _whole(value, 0, 2):prefs[key]=int(value)
			elif key == "scale":
				if _whole(value, SCALES.front(), SCALES.back()) and int(value) in SCALES:
					prefs.scale = int(value)
			elif _whole(value, 0, 100):
				prefs[key] = int(value)
	# Registration order may change between releases. Resolve both selectors
	# independently since the campaign menu need not point to the saved run.
	var saved_ids: Array = LEGACY_STOPS if data.version < 3 else _stop_ids
	if data.version >= 3 and data.get("stop_ids") is Array:
		saved_ids = data.stop_ids
	_load_progress(data, saved_ids)
	_load_shifts(data)
	stop = maxi(0, _current_stop(data.get("stop", 0), saved_ids))
	reserve_id=data.reserve_id if data.version>=DUTY_VERSION and can_reserve(stop,data.get("reserve_id")) else "water"
	mode = int(data.mode) if _whole(data.get("mode"), 0, Game.MODES.size() - 1) else 1
	fitting = 0
	if _whole(data.get("fitting"), 0, FITTING_STARS.size() - 1) and can_fit(int(data.fitting)):
		if data.fitting!=Game.CREW_VAN or (data.version>=ROSTER_VERSION and pool(stop).size()>Stock.SLOTS[stop]):
			fitting = int(data.fitting)
	# A broken run should not erase preferences, tutorial progress or wins.
	checkpoint = {}
	checkpoint_notice = ""
	if data.get("checkpoint") is Dictionary and not data.checkpoint.is_empty():
		if data.version < NEW_ROADS:
			checkpoint_notice = "Roads rebuilt. Old shift archived on save. Restart via Campaign."
			return true
		var run: Dictionary = data.checkpoint
		if run.has("stop"):
			run.stop = _current_stop(run.get("stop", 0), saved_ids)
		var reports:=[]
		var game := _resume(run, int(data.version),reports)
		if game != null:
			checkpoint = _encode(game)
		else:
			checkpoint_notice = "Checkpoint damaged. Records and settings kept."
		if reports:
			checkpoint_notice=reports[0]
			_legacy_version=int(data.version)
	return true


func has_run() -> bool:
	return not checkpoint.is_empty()


func _resume(data: Dictionary, version: int, reports:=[]) -> Game:
	var route: Variant = data.get("stop", 0)
	var unlocked := _whole(route, 0, playable_count() - 1) and can_challenge(int(route))
	if not _whole(route,0,playable_count()-1) or not eligible(int(route),data.get("loadout")):return null
	var game:=_decode(data, total_stars(), version, unlocked,reports)
	if game!=null and (not _van_allowed(game) or (game.overtime and game.wave-1>overtime_best(game.stop,game.mode))):
		reports.clear()
		return null
	return game


# Transfer permissions belong to this profile, not the checkpoint.
func _van_allowed(game:Game)->bool:
	if game.fitting!=Game.CREW_VAN:return true
	var allowed:=pool(game.stop)
	return allowed.size()>game.loadout.size() and (game.sold_best.is_empty() or game.sold_best.type in allowed)

func restore() -> Game:
	return _resume(checkpoint, VERSION) if has_run() else null


# Live controls enforce these restrictions when the player issues an order.
# Loading writes those orders directly, so check the resulting setup too.
static func _valid_restriction(game: Game) -> bool:
	if game.relieved and (game.fitting!=Game.CREW_VAN or game.wave<Game.RELIEF_WAVE):return false
	if game.fitting==Game.CREW_VAN and (game.repairs!=0 or game.ledger.repairs!=0):return false
	if game.overtime and game.challenge:
		return false
	if not game.challenge:
		return game.restriction.is_empty()
	if game.restriction.is_empty() or game.restriction != game.map.equipment.get("restriction"):
		return false
	match game.restriction:
		"manual":
			if game.sweep or game.sold_best.get("salvage", 0) > 0:
				return false
			var saved: int = game.pickups.saved
			if game.ledger.salvage < saved * Game.scorched_price(Game.WRECK_BASE) or game.ledger.salvage > saved * Game.WRECK_CAP:
				return false
			for tower in game.towers:
				if tower.reel or tower.salvage > 0:
					return false
		"fixed":
			return game.fan.angle == game.map.equipment.fan.angle
	return true


func _playable(game: Game) -> bool:
	return game != null and not game.has_method("is_field_trial") and game.stop >= 0 and game.stop < playable_count() \
		and game.map.id == _stop_ids[game.stop] and game.mode >= 0 \
		and game.mode < Game.MODES.size() and can_fit(game.fitting) and _van_allowed(game) \
		and game.wave>=1 and game.wave<=(MAX_OVERTIME_WAVE if game.overtime else game.waves.size()) \
		and can_reserve(game.stop,game.reserve_id) \
		and (not (game.challenge or game.overtime) or (game.reserve_id=="water" and can_challenge(game.stop))) and _valid_restriction(game)


func save_run(game: Game) -> bool:
	if not _playable(game) or not eligible(game.stop,game.loadout) or game.phase != "build" or not game.enemies.is_empty():
		return false
	# Settings and shift selection save this same object. Keep the last
	# committed Continue and its receipt together if staging fails.
	var prior:=checkpoint
	var prior_notice:=checkpoint_notice
	var receipts:=_overtime_records
	if game.overtime:
		_overtime_records=receipts.duplicate(true)
		_record_overtime(game)
	checkpoint = _encode(game)
	checkpoint_notice = ""
	if save():return true
	checkpoint=prior
	checkpoint_notice=prior_notice
	_overtime_records=receipts
	return false


func clear_run() -> bool:
	checkpoint = {}
	checkpoint_notice = ""
	return save()


func finish(game: Game) -> bool:
	if not _playable(game) or game.phase not in ["won", "lost"]:
		return false
	if game.overtime and game.phase=="won" and (game.wave<2 or game.water<=0):
		return false
	if game.reserve_id!="water" and game.phase=="won" and (game.wave!=game.waves.size() or game.water<=0):
		return false
	if _finished != null and _finished.get_ref() == game:
		return save()
	_finished = weakref(game)
	if game.overtime:
		_record_overtime(game)
	elif game.phase == "won" and game.challenge:
		_challenge_wins[game.map.id] = mini(challenge_wins(game.stop) + 1, RECORD_LIMITS.wins)
	elif game.phase == "won":
		var row:Array=_records[game.stop]
		if game.reserve_id!="water":
			var key:String=game.map.id+"/"+game.reserve_id
			if key not in _return_records:_return_records[key]=_read_modes(null)
			row=_return_records[key]
		var result:Dictionary=row[game.mode]
		result.wins = mini(result.wins + 1, RECORD_LIMITS.wins)
		result.stars = maxi(result.stars, game.run_summary().stars)
		result.best_water = maxi(result.best_water, game.water)
	return clear_run()


static func _encode(game: Game) -> Dictionary:
	var result := {
		"loadout":game.loadout.duplicate(), "stop": game.stop, "mode": game.mode, "fitting": game.fitting, "challenge": game.challenge,
		"reserve_id":game.reserve_id,"free_spill": game.free_spill, "sweep": game.sweep,
		"rules": game.rules.encode(game).duplicate(true),
		"wave": game.wave, "scrap": game.scrap, "repairs": game.repairs,
		"ledger": game.ledger.duplicate(), "pickups": game.pickups.duplicate(),
		"last_leak": game.last_leak, "sold_best": game.sold_best.duplicate(),
		"next_tower": game._next_tower, "next_enemy": game._next_id,
		"towers": [], "wrecks": []
	}
	# The quantity carries its own unit. Flipping a ticket label alone
	# cannot convert a return shift to a campaign score or the reverse.
	result[game.reserve_id]=game.water
	if game.fitting==Game.CREW_VAN:result.relieved=game.relieved
	result.overtime=game.overtime
	if game.overtime:
		result.generator=Game.Overtime.REVISION
		result.completed=game.wave-1
	if game.challenge:
		result.restriction = game.restriction
	if game.fan.has("angle"):
		result.fan_angle = game.fan.angle
	for t in game.towers:
		# The idle bearing survives a wave with no target. Store it to
		# nanoradians so a JSON read/write cannot drift by a single ULP.
		result.towers.append({
			"id": t.id, "type": t.type, "level": t.level, "branch": t.branch,
			"priority": t.priority, "x": t.x, "z": t.z, "angle": snappedf(t.angle,1e-9),
			"dealt": t.dealt, "kills": t.kills, "reel": t.get("reel", false),
			"braking": t.braking, "marks": t.marks, "rescues": t.rescues, "salvage": t.salvage
		})
	for w in game.wrecks:
		# The road is empty until the next launch clears uncollected wrecks.
		result.wrecks.append({"scorched":w.get("scorched",false),"id": w.id, "distance": w.distance, "value": w.value, "grade": w.get("grade", 0)})
	return result


static func _number(value: Variant, low: float, high: float) -> bool:
	return (value is int or value is float) and is_finite(value) and value >= low and value <= high


static func _whole(value: Variant, low: int, high: int) -> bool:
	return _number(value, low, high) and int(value) == value


static func _loadout(game: Game, t: Dictionary, sold:=false) -> bool:
	if not t.get("type") is String or (t.type not in game.tower_types() and t.type!="repeater" and not (sold and game.relieved)):
		return false
	if game.tower_spec(t.type).is_empty() or not _whole(t.get("level"), 1, 3):
		return false
	return _whole(t.get("branch"), -1, -1) if t.level == 1 else _whole(t.get("branch"), 0, 1)


static func _support(row: Dictionary, target: Dictionary, blocks: int) -> bool:
	if not _number(row.get("braking"), 0.0, 9999.0*blocks):
		return false
	target.braking = float(row.get("braking"))
	for key in ["marks", "rescues", "salvage"]:
		if not _whole(row.get(key), 0, 99999*blocks):
			return false
		target[key] = int(row.get(key))
	return target.type == "winch" or (target.marks == 0 and target.salvage == 0)


static func _known_leak(game: Game, name: Variant) -> bool:
	if not name is String:
		return false
	if name.is_empty():
		return true
	for unit in game.convoy.values():
		if name == unit.get("name", Game.LEAK_NAMES.get(unit.type, unit.type)):
			return true
	return false


static func _decode(data: Dictionary, stars := 0, version := VERSION, unlocked := false, reports:=[]) -> Game:
	if version < NEW_ROADS or version > VERSION or not data.has_all(["stop", "mode", "fitting", "challenge", "free_spill", "sweep", "rules"]):
		return null
	if not _whole(data.get("stop", 0), 0, playable_count() - 1) or not _whole(data.get("mode", 1), 0, Game.MODES.size() - 1):
		return null
	if not _whole(data.get("fitting", 0), 0, FITTING_STARS.size() - 1):
		return null
	var kit := int(data.get("fitting", 0))
	if kit==Game.CREW_VAN and version<ROSTER_VERSION:return null
	if stars < FITTING_STARS[kit]:
		return null
	var challenge: Variant = data.get("challenge", false)
	if not challenge is bool or (challenge and not unlocked):
		return null
	var overtime:Variant=data.get("overtime",false)
	if not overtime is bool or (version>=OVERTIME_VERSION and not data.has("overtime")):
		return null
	if overtime:
		if version<OVERTIME_VERSION or not unlocked or challenge:
			return null
		if not _whole(data.get("generator"),Game.Overtime.REVISION,Game.Overtime.REVISION):
			return null
		if not _whole(data.get("completed"),0,MAX_OVERTIME_WAVE-1) or not _whole(data.get("wave"),1,MAX_OVERTIME_WAVE):
			return null
		if int(data.completed)+1!=int(data.wave):
			return null
	elif data.has("generator") or data.has("completed"):
		return null
	var game := Game.new(int(data.get("stop", 0)), int(data.get("mode", 1)), kit, {}, challenge, overtime)
	# Old tickets always defended water. A damaged current ticket must not
	# quietly change resource, stop or variant on Continue.
	var kind:Variant=data.get("reserve_id","water" if version<DUTY_VERSION else null)
	if not kind is String:return null
	if kind!="water":
		if version<DUTY_VERSION or not unlocked or challenge or overtime or kind!=RETURN_DUTY.get(game.map.id):return null
	game.reserve_id=kind
	# Use the map's own restriction. A flipped flag must not relabel a run.
	if not data.get("restriction", "") is String or data.get("restriction", "") != game.restriction:
		return null
	if version<APPROACH_VERSION and game.rules.has_method("restore_approach"):
		return game.rules.restore_approach(game,data,_restore_build,reports)
	return _restore_build(game, data)


# The quarry survey moved a sign and a switch house. A previously legal
# checkpoint keeps its crew, investment and orders. Nudge just that footing
# to the nearest free quarter mark, accounting for the later rows too.
static func _survey_repair(game:Game,p:Vector2,job:String,rows:Array)->Vector2:
	var nearest:=Vector2.INF
	var distance:=INF
	for x in range(-7,8):
		for z in range(-7,8):
			var q:=p+Vector2(x,z)*.25
			var step:=q.distance_squared_to(p)
			if step>=distance or game.rules.snap(game.map,q)!=q or game.site_reason(q,job)!="":continue
			var clear:=true
			for other in rows:
				if not other is Dictionary or not _number(other.get("x"),-INF,INF) or not _number(other.get("z"),-INF,INF):return Vector2.INF
				var future:=Vector2(other.x,other.z)
				if future!=p and q.distance_to(future)<2.1:clear=false
			if clear:
				nearest=q
				distance=step
	return nearest

static func _restore_build(game: Game, data: Dictionary) -> Game:
	if game.fitting==Game.CREW_VAN:
		if not data.get("relieved") is bool:return null
		game.relieved=data.relieved
	elif data.has("relieved"):return null
	if not Stock.valid(game.stop,data.get("loadout"),true) or not game.set_loadout(data.loadout,true):return null
	var limit:=MAX_OVERTIME_WAVE if game.overtime else game.waves.size()
	if data.has("water")==data.has("fuel"):return null
	if not _whole(data.get("wave"), 1, limit) or not _whole(data.get(game.reserve_id), 1, game.water):
		return null
	if not data.get("free_spill") is bool:
		return null
	if not data.get("sweep") is bool:
		return null
	game.free_spill = false
	game.sweep = data.sweep
	if game.fan.has("angle") and not data.has("fan_angle"):
		return null
	if data.has("fan_angle"):
		if not game.fan.has("angle") or not _number(data.fan_angle, -PI, PI):
			return null
		game.fan.angle = float(data.fan_angle)
	# Extend lifetime counter bounds in ten-wave blocks. The board, crew
	# count and loose-load limits stay fixed regardless of run length.
	var blocks:=ceili(float(data.wave)/10.0) if game.overtime else 1
	if not _whole(data.get("scrap"), 0, 99999*blocks):
		return null
	if not _whole(data.get("next_tower"), 2, 9999*blocks) or not _whole(data.get("next_enemy"), 1, 9999*blocks):
		return null
	if not data.get("towers") is Array or data.towers.size() > 128:
		return null
	if not data.get("wrecks") is Array or data.wrecks.size() > 64:
		return null
	game.wave = int(data.wave)
	game.water = int(data[game.reserve_id])
	game.scrap = int(data.scrap)
	for section in ["ledger", "pickups"]:
		if not data.get(section) is Dictionary:
			return null
		for key in game[section]:
			if not _whole(data[section].get(key), 0, 99999*blocks):
				return null
			game[section][key] = int(data[section][key])
	var accounts := game.ledger
	var count: Variant = data.get("repairs", 0)
	if data.has("repairs") != data.ledger.has("repairs") or not _whole(count, 0, game.repair_limit()):
		return null
	if count > 0 and game.wave < Game.REPAIR_WAVE:
		return null
	var paid := 0
	for i in mini(int(count), Game.REPAIR_PRICES.size()):
		var cost := game.repair_cost()
		if cost <= 0:
			return null
		paid += cost
		game.repairs += 1
	paid+=(int(count)-game.repairs)*Game.RETURN_REPAIR
	game.repairs=int(count)
	if accounts.repairs != paid:
		return null
	var income: int = accounts.bounty + accounts.tags + accounts.salvage + accounts.waves + accounts.sales
	if game.scrap != Game.START_SCRAP + income - accounts.spent - accounts.repairs:
		return null
	if not _known_leak(game, data.get("last_leak")):
		return null
	game.last_leak = data.last_leak
	if not data.get("sold_best") is Dictionary:
		return null
	var sold: Dictionary = data.sold_best
	if not sold.is_empty():
		if not _loadout(game, sold, true) or not _whole(sold.get("damage"), 0, 9999999*blocks) or not _whole(sold.get("kills"), 0, 9999*blocks):
			return null
		game.sold_best = {"type": sold.type, "level": int(sold.level), "branch": int(sold.branch),
			"kills": int(sold.kills), "damage": int(sold.damage)}
		if not _support(sold, game.sold_best, blocks):
			return null
		game.sold_best.score = Game.award_score(game.sold_best)
		if game.sold_best.score == 0:
			return null
	game.towers.clear()
	for row in data.towers:
		if not row is Dictionary or not _loadout(game, row) or not _whole(row.get("id"), 1, int(data.next_tower) - 1):
			return null
		if not _number(row.get("x"), -INF, INF) or not _number(row.get("z"), -INF, INF) or not _number(row.get("angle"), -TAU, TAU):
			return null
		if not _whole(row.get("kills"), 0, 9999*blocks) or not _whole(row.get("dealt"), 0, 9999999*blocks):
			return null
		var point := Vector2(row.x, row.z)
		if game.rules.snap(game.map, point) != point or not game.site_reason(point,row.type,true).is_empty():return null
		if game.map.equipment.has("former_centres") and game.map.reason(point)=="Blocked by machinery":
			point=_survey_repair(game,point,row.type,data.towers)
			if not point.is_finite():return null
		if row.type not in game.tower_types() and (row.id!=1 or point!=game.map.start_site):return null
		if row.id==1 and (row.type!="repeater" or point!=game.map.start_site):return null
		if row.type=="comb" and row.get("priority")!="first":return null
		if not row.get("priority") is String or row.priority not in Game.PRIORITIES:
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
		if not _support(row, t, blocks) or not row.get("reel") is bool:
			return null
		t.reel = row.reel
		if t.reel and t.type != "winch":
			return null
		var spec := game.tower_stats(t.type, t.level, t.branch)
		if spec.is_empty():
			return null
		t.merge(spec, true)
		Game.Crews.prepare(game,t)
	game._next_tower = int(data.next_tower)
	game._next_id = int(data.next_enemy)
	for row in data.wrecks:
		if not row is Dictionary or not _whole(row.get("id"), 1, game._next_id - 1) or not game._wreck(int(row.id)).is_empty():
			return null
		if not row.get("scorched",false) is bool:return null
		var scorched:bool=row.get("scorched",false)
		var minimum:=Game.scorched_price(Game.WRECK_BASE) if scorched else Game.WRECK_BASE
		var maximum:=Game.scorched_price(Game.WRECK_CAP) if scorched else Game.WRECK_CAP
		if not _whole(row.get("value"), minimum, maximum) or not _whole(row.get("grade"), 0, game.map.grade_count()-1):
			return null
		var grade := int(row.grade)
		var first: float = game.map.lengths(grade)[0]
		if not _number(row.get("distance"), first, game._distances.back()):
			return null
		var wreck := {"grade": grade, "id": int(row.id), "distance": float(row.distance), "segment": 0,
			"value": int(row.value), "owner": -1, "hooked": false, "passed": {}}
		if scorched:wreck.scorched=true
		game._position(wreck)
		game.wrecks.append(wreck)
	# Local rules may reference a restored tower or wreck. Never let them
	# retain a mutable reference to the Continue slot.
	var state: Variant = data.get("rules", {})
	if not state is Dictionary:
		return null
	if not game.rules.decode(game, state.duplicate(true)) or not _valid_restriction(game):
		return null
	return game
