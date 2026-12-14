extends RefCounted
## Tower behavior shared by the live road and the combat fixtures.
## The traffic simulation owns payouts, wrecks and cable release.
const RoadMap=preload("res://src/map.gd")
const Fan = preload("res://src/rules/fan.gd")
var map: RoadMap
var rules: RoadMap.Rules
var fitting := 0
# Retain the public measurements used by the action preview and HUD.
var dust: Array[Dictionary] = []
const DUST_TIME := Fan.DUST_TIME
const DUST_RADIUS := Fan.DUST_RADIUS
const DUST_REACH := Fan.DUST_REACH

const TICK := 1.0 / 60
const VISIBLE_FROM := -RoadMap.ENTRY_LIMIT
const STANDARD_MARK := 1
const PARTS_MARK := 2
const PRIORITIES := ["first", "last", "strongest", "weakest"]
const JAM_MULTIPLIER := 1.35
const HIGH_BEAM:=2.2
const HOP := 3.0
const POINTS_PER_SECOND := 360
const POINTS_PER_MARK := 250
const POINTS_PER_RESCUE := 1000
const POINTS_PER_SCRAP := 180
const BRAKING_CAP := 3.0

const TYPES := {
	"repeater": {
		"name": "Ratchet", "cost": 70, "range": 4.0, "damage": 8, "rate": 3.5,
		"description": "Rapid single hits. Cheap coverage for a second bend."
	},
	"arc": {
		"name": "Spark gap", "cost": 90, "range": 3.8, "damage": 14, "rate": 1.25,
		"description": "Halves ground speed for 1.6 s."
	},
	"mortar": {
		"name": "Stovepipe", "cost": 120, "range": 4.7, "damage": 48, "rate": 0.65,
		"description": "Hits buried Augers. Half blast radius over cover. Misses Gliders."
	},
	"winch": {
		"name": "Tow hook", "cost": 100, "range": 4.1, "damage": 15, "rate": 1.45,
		"description": "Kill marks +1 on Bowsers, Augers and the boss. Ground speed -30% for 1 s."
	},
	"flare": {
		"name": "Burning glass", "cost": 135, "range": 4.3, "damage": 6, "rate": 5.0,
		"description": "Holds a lock. Sustained hits rise to 2x damage."
	}
}

const PRICES := {
	"repeater": [65, 105], "arc": [85, 120], "mortar": [115, 165],
	"winch": [95, 125], "flare": [110, 185]
}

# Damage per hit, cycles per second and range in metres at levels 2 and 3.
const REFITS := {
	"repeater": [[13, 4.0, 4.4], [18, 5.0, 4.8]],
	"arc": [[23, 1.4, 4.2], [33, 1.6, 4.6]],
	"mortar": [[80, 0.72, 5.0], [132, 0.75, 5.4]],
	"winch": [[24, 1.65, 4.5], [34, 2.0, 5.1]],
	"flare": [[8, 5.5, 4.7], [12, 6.0, 5.5]]
}

const BRANCHES := {
	"repeater": [
		{"name": "Redline", "description": "25% faster than Sky dish",
		 "cap_name": "Double clutch", "cap_description": "Every fourth shot hits again if the target survives."},
		{"name": "Sky dish", "description": "Gliders first, double damage",
		 "cap_name": "Downwash", "cap_description": "Glider kills hit surface traffic within 2.4 m."}
	],
	"arc": [
		{"name": "Twin posts", "description": "One 3 m jump. Slow drops to 30%",
		 "cap_name": "Bus bar", "cap_description": "Jumps again to a third vehicle within 3 m."},
		{"name": "Cold start", "description": "Ground speed -65% for 2.6 s",
		 "cap_name": "Black ice", "cap_description": "Hitting a jam spreads a 50% slow for 1 s within 2.4 m."}
	],
	"mortar": [
		{"name": "Bell mouth", "description": "Blast radius 2.4 to 3.6 m",
		 "cap_name": "Rumble strip", "cap_description": "Slow 30% for 1 s, or 0.4 s on heavy splash."},
		{"name": "Peep sight", "description": "2x direct hit, half splash",
		 "cap_name": "Core drill", "cap_description": "Blast reveals buried Augers to all towers for 1.5 s."}
	],
	"winch": [
		{"name": "Parts bin", "description": "Marks pay 2 instead of 1",
		 "cap_name": "Sorting tray", "cap_description": "Tagged Bowsers drop wrecks with two passes prepaid."},
		{"name": "Vice grip", "description": "Ground speed -60% for 2 s",
		 "cap_name": "Cable shear", "cap_description": "Prioritizes and cuts active Picker hooks and tows."}
	],
	"flare": [
		{"name": "Petal array", "description": "1x, then +0.5x per hit to 3.5x",
		 "cap_name": "Split lens", "cap_description": "At full heat a half-strength ray forks up to 3 m."},
		{"name": "First light", "description": "Air first, 3x. Ground 3x then 1.5x",
		 "cap_name": "Flashbulb", "cap_description": "60% ground slow on first hit for 0.8 s. Also lights a second Glider within 3 m."}
	]
}

var towers: Array[Dictionary] = []
var enemies: Array[Dictionary] = []
var events: Array[Dictionary] = []


# The static tables remain the baseline for existing fixtures. A map can
# supply additional equipment without modifying a shared table or save.
func tower_types() -> Array:
	return TYPES.keys() + rules.tower_specs.keys()


func tower_spec(type: String) -> Dictionary:
	return TYPES[type] if TYPES.has(type) else rules.tower_specs.get(type, {})


func tower_paths(type: String) -> Array:
	return BRANCHES[type] if BRANCHES.has(type) else rules.paths.get(type, [])


func tower_stats(type: String, level: int, branch := 0) -> Dictionary:
	if TYPES.has(type):
		return stats(type, level, branch)
	if not rules.tower_specs.has(type):return {}
	return rules.tower_stats(type, level, branch)


static func stats(type: String, level: int, branch := 0) -> Dictionary:
	var base: Dictionary = TYPES[type]
	var second: int = PRICES[type][0]
	var third: int = PRICES[type][1]
	var invested: int = base.cost + (second if level >= 2 else 0) + (third if level >= 3 else 0)
	var lineup: Array = [base.damage, base.rate, base.range] if level == 1 else REFITS[type][level - 2]
	var result := {
		"range": lineup[2], "rate": lineup[1],
		"radius": 3.6 if level > 1 and branch == 0 and type == "mortar" else 2.4,
		"base_damage": lineup[0], "damage": lineup[0], "shots": 0,
		"upgrade_cost": [second, third, 0][level - 1],
		"refund": floori(invested * 0.65)
	}
	# damage is the opening direct hit on open ground. The bounds are direct
	# hits before armor, including conditional air, jam and heat bonuses.
	if level > 1:
		if type == "repeater":
			if branch == 0:
				result.rate *= 1.25
			else:
				result.range += 1.4
		elif type == "mortar" and branch == 1:
			result.damage *= 2
		elif type == "flare" and branch == 1:
			result.damage *= 3
	result.min_damage = result.damage
	result.max_damage = result.damage
	if type == "mortar":
		result.max_damage = roundi(result.damage * JAM_MULTIPLIER)
	elif type == "repeater" and level > 1 and branch == 1:
		result.max_damage *= 2
	elif type == "flare":
		if level > 1 and branch == 1:
			result.min_damage = roundi(result.base_damage * 1.5)
		else:
			result.max_damage = roundi(result.base_damage * (2.0 if level == 1 else 3.5))
	return result


static func _in_range(a: Dictionary, b: Dictionary, radius: float) -> bool:
	# Do the comparison in scalar precision. Narrowing through Vector2
	# rounded points on a displayed decimal radius out of the firing arc.
	var dx: float = a.x - b.x
	var dz: float = a.z - b.z
	return dx * dx + dz * dz <= radius * radius + 0.000001


static func _targetable(type: String, enemy: Dictionary) -> bool:
	if absf(enemy.x) > -VISIBLE_FROM:
		return false
	if type == "mortar":
		return enemy.type != "kite"
	return not enemy.burrowed or enemy.get("exposed", 0.0) > 0.0


static func _markable(enemy: Dictionary) -> bool:
	return enemy.type in ["hauler", "crawler", "boss"]


static func _specialty(tower: Dictionary, enemy: Dictionary) -> int:
	if tower.type == "flare":
		if tower.branch==1 and enemy.type=="kite":return 2+int(enemy.id==tower.lock)
		return int(enemy.id == tower.lock)
	if tower.type == "winch":
		if tower.branch == 1 and tower.level == 3 and _has_cable(enemy):
			return 2
		return int(_markable(enemy) and enemy.marked < (PARTS_MARK if tower.branch == 0 else STANDARD_MARK))
	if tower.type == "repeater" and tower.branch == 1:
		return int(enemy.type == "kite")
	return 0


static func _outranks(priority: String, candidate: Dictionary, incumbent: Dictionary) -> bool:
	# Enemy order is descending distance. Ties always keep the lead vehicle.
	match priority:
		"last": return candidate.distance < incumbent.distance
		"strongest": return candidate.hp > incumbent.hp
		"weakest": return candidate.hp < incumbent.hp
	return false


func obscured(tower: Dictionary, enemy: Dictionary) -> bool:
	return rules.obscured(self, tower, enemy)


func _target(tower: Dictionary) -> Dictionary:
	if tower.get("detector",false):return {}
	var best := {}
	var rank := -1
	var priority: String = tower.get("priority", "first")
	for enemy in enemies:
		var high:bool=tower.type=="flare" and tower.branch==1 and enemy.type=="kite"
		if not _targetable(tower.type, enemy) or not _in_range(tower, enemy, tower.range+(HIGH_BEAM if high else 0.)):
			continue
		if tower.type!="mortar" and enemy.type!="kite" and not map.line_clear(Vector2(tower.x,tower.z),Vector2(enemy.x,enemy.z)):
			continue
		if not rules.can_target(self, tower, enemy) or obscured(tower, enemy):
			continue
		var candidate := _specialty(tower, enemy)
		if candidate > rank or (candidate == rank and _outranks(priority, enemy, best)):
			best = enemy
			rank = candidate
	return best


func _shoot(tower: Dictionary) -> void:
	if tower.cooldown > 0:
		tower.cooldown -= TICK
		if tower.cooldown > 0.000001:
			return
	var target := _target(tower)
	if target.is_empty():
		tower.cooldown = 0.0
		tower.focus = 0
		tower.lock = -1
		return
	tower.angle = atan2(target.z - tower.z, target.x - tower.x)
	tower.cooldown += 1.0 / tower.rate
	tower.shots += 1
	match tower.type:
		"repeater": _ratchet(tower, target)
		"arc": _spark(tower, target)
		"mortar": _blast(tower, target)
		"winch": _hook(tower, target)
		"flare": _glass(tower, target)
		_: rules.fire(self, tower, target)


func _ratchet(tower: Dictionary, target: Dictionary) -> void:
	var air: bool = target.type == "kite" and tower.branch == 1
	_hit(tower, target, tower.max_damage if air else tower.damage)
	if tower.level < 3:
		return
	if tower.branch == 0 and tower.shots % 4 == 0 and target.hp > 0:
		_hit(tower, target, tower.damage, true, {}, "repeat")
	elif air and target.hp <= 0:
		for unit in enemies.duplicate():
			if unit.type != "kite" and _targetable("repeater", unit) and _in_range(unit, target, 2.4):
				_hit(tower, unit, tower.damage, true, target, "downwash")


func _spark(tower: Dictionary, target: Dictionary) -> void:
	_hit(tower, target, tower.damage)
	if tower.branch == 0:
		# Each hop starts at the last hit. One vehicle can never receive the
		# same chain twice, even after a middle link dies.
		var struck: Array[int] = [target.id]
		var origin := target
		for hop in tower.level - 1:
			var next := {}
			for unit in enemies:
				if unit.id not in struck and _targetable("arc", unit) and _in_range(unit, origin, HOP):
					next = unit
					break
			if next.is_empty():
				break
			_hit(tower, next, tower.damage, true, origin)
			struck.append(next.id)
			origin = next
	elif tower.level == 3 and target.jammed:
		for unit in enemies:
			if unit.id != target.id and unit.type != "kite" and _targetable("arc", unit) and _in_range(unit, target, 2.4):
				_trace(tower, unit, target, "ice", tower.radius)
				_slow(unit, 0.5, 1.0, tower)


# A blind lob still lands at the aim point. Its smaller footprint applies
# to collateral damage, Rumble strip and Core drill equally. Dust does not
# count as solid cover. Compute once per shell, never per potential target.
func blast_radius(tower: Dictionary, target: Dictionary) -> float:
	var clear := map.line_clear(Vector2(tower.x,tower.z), Vector2(target.x,target.z))
	return tower.radius if clear else tower.radius * 0.5


func _blast(tower: Dictionary, target: Dictionary) -> void:
	var reach := blast_radius(tower, target)
	_hit(tower, target, tower.damage, true, {}, "", reach)
	for unit in enemies.duplicate():
		if unit.id != target.id and _targetable("mortar", unit) and _in_range(unit, target, reach):
			_hit(tower, unit, roundi(tower.base_damage * 0.5) if tower.branch == 1 else tower.base_damage, false)


static func _has_cable(enemy: Dictionary) -> bool:
	return enemy.type == "scrapper" and (enemy.hook >= 0 or enemy.tow >= 0)


func _hook(tower: Dictionary, target: Dictionary) -> void:
	var sorting:bool=fitting!=2 and tower.level==3 and tower.branch==0 and target.type=="hauler"
	if sorting: target.sorted_load=true
	_hit(tower,target,tower.damage,true,{},"tray" if sorting else "")


func _glass(tower: Dictionary, target: Dictionary) -> void:
	tower.focus = tower.focus + 1 if tower.lock == target.id else 0
	tower.lock = target.id
	var damage: int
	if tower.branch == 1:
		# A new lock alone is not enough. Switching priorities or waiting
		# out a dive cannot repeatedly claim this tower's opening bonus.
		if not target.has("flashes"):
			target.flashes = {}
		var fresh: bool = not target.flashes.has(tower.id)
		target.flashes[tower.id] = true
		damage = tower.damage if fresh or target.type=="kite" else tower.min_damage
		if fresh and tower.level == 3 and target.armor <= 0:
			_slow(target, 0.4, 0.8, tower)
	else:
		var ramp := 0.5 if tower.branch == 0 else 0.25
		damage = mini(tower.max_damage, roundi(tower.base_damage * (1 + ramp * tower.focus)))
	_hit(tower, target, damage)
	if tower.level==3 and tower.branch==1 and target.type=="kite":
		for unit in enemies:
			if unit.type=="kite" and unit.id!=target.id and _targetable("flare",unit) and _in_range(unit,target,HOP) and _in_range(tower,unit,tower.range+HIGH_BEAM):
				_hit(tower,unit,damage,true,target,"fork")
				break
	if tower.level == 3 and tower.branch == 0 and damage == tower.max_damage:
		for unit in enemies:
			if unit.id != target.id and _targetable("flare", unit) and _in_range(unit, target, HOP):
				_hit(tower, unit, roundi(damage * 0.5), true, target, "fork")
				break


static func _slow(enemy: Dictionary, factor: float, seconds: float, source := {}) -> void:
	if enemy.type == "kite":
		return
	# Each strength has an independent expiry. A short strong effect must
	# never erase the remainder of a longer one. The strongest wins.
	var expiry := maxf(seconds, enemy.slows.get(factor, 0.0))
	# One source per strength, just as there is only one active timer per
	# strength. A refresh never earns points until traffic really slows.
	if not enemy.has("brakes"):
		enemy.brakes = {}
	if seconds >= expiry:
		enemy.brakes[factor] = source
	enemy.slows[factor] = expiry
	if factor <= enemy.drag:
		enemy.drag = factor
		enemy.slow = expiry


static func _decay_slows(enemy: Dictionary) -> void:
	enemy.slow = 0.0
	enemy.drag = 1.0
	for factor in enemy.slows.keys():
		var left: float = enemy.slows[factor] - TICK
		if left <= 0.000001:
			enemy.slows.erase(factor)
			if enemy.has("brakes"):
				enemy.brakes.erase(factor)
		else:
			enemy.slows[factor] = left
			if factor < enemy.drag:
				enemy.drag = factor
				enemy.slow = left


func _trace(tower: Dictionary, enemy: Dictionary, source: Dictionary, extra: String, radius: float) -> void:
	var origin := tower if source.is_empty() else source
	events.append({
		"kind": "shot", "type": tower.type, "x": origin.x, "z": origin.z, "extra": extra,
		"tower_id": tower.id, "target_id": enemy.id, "level": tower.level,
		"branch": tower.branch, "radius": radius,
		"jump": not source.is_empty(), "origin_flying": origin.type == "kite",
		"height": origin.get("height",0.), "target_height": enemy.get("height",0.),
		"tx": enemy.x, "tz": enemy.z, "flying": enemy.type == "kite"
	})


func _hit(tower: Dictionary, enemy: Dictionary, damage: int, show_shot := true, source := {}, extra := "", radius := -1.0) -> void:
	if enemy.hp <= 0:
		return
	if show_shot:
		_trace(tower, enemy, source, extra, tower.radius if radius < 0.0 else radius)
	if enemy.armor > 0:
		enemy.armor -= 1
		events.append({"kind": "plate", "height": enemy.get("height",0.), "x": enemy.x, "z": enemy.z})
		return
	match tower.type:
		"arc":
			if tower.branch == 1:
				_slow(enemy, 0.35, 2.6, tower)
			else:
				_slow(enemy, 0.7 if tower.branch == 0 else 0.5, 1.6, tower)
		"mortar":
			if enemy.jammed:
				damage = roundi(damage * (1.15 if not show_shot and _markable(enemy) else JAM_MULTIPLIER))
			if tower.level == 3:
				if tower.branch == 0:
					_slow(enemy, 0.7, 0.4 if not show_shot and _markable(enemy) else 1.0, tower)
				elif enemy.burrowed:
					enemy.exposed = 1.5
		"winch":
			if _markable(enemy):
				var value := PARTS_MARK if tower.branch == 0 else STANDARD_MARK
				if value > enemy.marked:
					if not enemy.has("markers"):
						enemy.markers = []
					# Upgrading a mark earns only the difference, on payout.
					for point in value - enemy.marked:
						enemy.markers.append(tower)
					enemy.marked = value
			if tower.branch == 1:
				_slow(enemy, 0.4, 2.0, tower)
			else:
				_slow(enemy, 0.7, 1.0, tower)
	if _has_cable(enemy):
		var shear: bool = tower.type == "winch" and tower.level == 3 and tower.branch == 1
		if shear or damage >= enemy.hp:
			_credit_rescue(tower, enemy)
		if shear:
			_release(enemy)
	# Credit only removed HP. Armor, marks, overkill and upgrades cannot
	# inflate a tower's contribution to the end-of-run report.
	tower.dealt = tower.get("dealt", 0) + mini(enemy.hp, damage)
	enemy.hp -= damage
	if enemy.hp <= 0:
		tower.kills = tower.get("kills", 0) + 1
		_kill(enemy)


func _release(_enemy: Dictionary) -> void:
	pass


func _credit_rescue(_tower: Dictionary, _enemy: Dictionary) -> void:
	pass


func _kill(enemy: Dictionary) -> void:
	enemies.erase(enemy)
