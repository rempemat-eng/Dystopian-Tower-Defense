extends RefCounted

const Map = preload("res://src/map.gd")
const TICK := 1.0 / 60
const START_SCRAP := 160
const CLEAR_BONUS := 50
const STANDARD_MARK := 2
const PARTS_MARK := 4
const WRECK_BASE := 24
const WRECK_STEP := 4
const WRECK_CAP := 44
const AUTO_SALVAGE := 12
const WRECK_TIMEOUT := 8.0
const TOWER_SPACING := 2.05
const VISIBLE_FROM := -19.25
const TYPES := {
	"repeater": {
		"name": "Ratchet", "cost": 70, "range": 4.0, "damage": 8, "rate": 3.5,
		"description": "Tracks the lead vehicle. Also hits gliders."
	},
	"arc": {
		"name": "Spark gap", "cost": 90, "range": 3.8, "damage": 14, "rate": 1.25,
		"description": "Halves ground speed for 1.6 s."
	},
	"mortar": {
		"name": "Stovepipe", "cost": 120, "range": 4.7, "damage": 48, "rate": 0.65,
		"description": "Blast hits buried Augers within 2.4 m. Misses gliders."
	},
	"winch": {
		"name": "Tow hook", "cost": 100, "range": 4.1, "damage": 15, "rate": 1.45,
		"description": "Marks pay +2 on a kill. Slows ground traffic 30% for 1 s."
	},
	"flare": {
		"name": "Burning glass", "cost": 135, "range": 4.3, "damage": 6, "rate": 5.0,
		"description": "Stays on one target. Each hit adds heat up to 3x damage."
	}
}

# Specialist and overhaul costs reflect what each installation earns or
# controls. Avoid rounding every chassis to the same investment ratio.
const PRICES := {
	"repeater": [65, 105], "arc": [85, 120], "mortar": [115, 165],
	"winch": [95, 125], "flare": [110, 185]
}

# Damage per hit, cycles per second and radius in metres for levels 2 and 3.
# Ratchet leans into cadence, Stovepipe into damage per volley, and the
# glass gains a long sight line to hold a lock through a bend.
const REFITS := {
	"repeater": [[13,4.0,4.4],[18,5.0,4.8]],
	"arc": [[23,1.4,4.2],[33,1.6,4.6]],
	"mortar": [[80,0.72,5.0],[132,0.75,5.4]],
	"winch": [[24,1.65,4.5],[34,2.0,5.1]],
	"flare": [[10,5.5,4.7],[15,6.0,5.5]]
}

const BRANCHES := {
	"repeater": [
		{"name": "Redline", "description": "25% faster than Sky dish"},
		{"name": "Sky dish", "description": "Gliders first, double damage"}
	],
	"arc": [
		{"name": "Twin posts", "description": "Jumps 3 m from the first hit"},
		{"name": "Cold start", "description": "Ground speed -65% for 2.6 s"}
	],
	"mortar": [
		{"name": "Bell mouth", "description": "Blast radius 2.4 to 3.6 m"},
		{"name": "Peep sight", "description": "Double damage on direct hits"}
	],
	"winch": [
		{"name": "Parts bin", "description": "Marks pay 4 instead of 2"},
		{"name": "Vice grip", "description": "Cuts ground speed 60% for 2 s"}
	],
	"flare": [
		{"name": "Petal array", "description": "Sustained hits climb to 5x damage"},
		{"name": "First light", "description": "Opens at 2x, climbs to 3x"}
	]
}

const CONVOY := {
	"b": {"type": "bike", "hp": 48, "speed": 4.3, "length": 1.2, "reward": 4, "damage": 1},
	"r": {"type": "buggy", "hp": 84, "speed": 3.2, "length": 1.45, "reward": 6, "damage": 2},
	"h": {"type": "hauler", "hp": 160, "speed": 2.55, "length": 2.0, "reward": 0, "damage": 3},
	"s": {"type": "scrapper", "hp": 78, "speed": 3.8, "length": 1.4, "reward": 8, "damage": 2},
	"k": {"type": "kite", "hp": 44, "speed": 4.6, "length": 1.4, "reward": 6, "damage": 1},
	"c": {"type": "crawler", "hp": 122, "speed": 2.9, "length": 2.0, "reward": 9, "damage": 3},
	"X": {"type": "boss", "hp": 300, "speed": 2.2, "length": 2.6, "reward": 50, "damage": 20}
}

# Spaces leave a brief gap between groups in each formation.
const WAVES := [
	{"scale": 0.83, "spacing": 0.85, "formation": "bbb rbb rbb"},
	{"scale": 1.10, "spacing": 0.92, "formation": "rbbb hbbb rrr"},
	{"scale": 1.40, "spacing": 0.68, "formation": "bbbbbb hsrr hsbb"},
	{"scale": 1.95, "spacing": 0.63, "formation": "rkkbb hrkrr hsrkb"},
	{"scale": 2.5, "spacing": 0.58, "formation": "crrbb hsrckk hbbbrc"},
	{"scale": 3.4, "spacing": 0.52, "formation": "rkkhssr hcrrrrk cbbbkbb"},
	{"scale": 4.5, "spacing": 0.49, "formation": "bbbbkk hrrhsrr hcrrrk hsbbbk"},
	{"scale": 5.6, "spacing": 0.48, "formation": "hhsrr ccrkkb hrrcrrhs kkbbrb"},
	{"scale": 6.8, "spacing": 0.43, "formation": "kkkkbbb hsccrrk ccrrhhhss kkbbbr"},
	{"scale": 8.0, "spacing": 0.42, "formation": "hhscrr kkkbbb hsrrXrrh ccckksr"}
]

var phase := "build"
var wave := 1
var scrap := START_SCRAP
var ledger := {"bounty": 0, "tags": 0, "salvage": 0, "waves": 0, "sales": 0, "spent": 0}
var water := 20
var towers: Array[Dictionary] = []
var enemies: Array[Dictionary] = []
var wrecks: Array[Dictionary] = []
var events: Array[Dictionary] = []
var charged := true
var overdrive := 0.0
var remaining: int:
	get:
		var formation: String = WAVES[wave - 1].formation
		return enemies.size() + formation.substr(_cursor).replace(" ", "").length()

var _distances: Array[float] = [0.0]
var _next_id := 1
var _next_tower := 1
var _cursor := 0
var _elapsed := 0.0
var _spawn_in := 0.0


func _init() -> void:
	# Movement follows arc length, independent of the spline's sample density.
	for i in range(1, Map.road.size()):
		_distances.append(_distances.back() + Map.road[i - 1].distance_to(Map.road[i]))
	_place(Map.start_site, "repeater")


static func stats(type: String, level: int, branch := 0) -> Dictionary:
	var base: Dictionary = TYPES[type]
	var second:int = PRICES[type][0]
	var third:int = PRICES[type][1]
	var invested: int = base.cost + (second if level >= 2 else 0) + (third if level >= 3 else 0)
	var lineup: Array = [base.damage,base.rate,base.range] if level == 1 else REFITS[type][level - 2]
	var base_damage: int = lineup[0]
	var result := {
		"range": lineup[2],
		"radius": 3.6 if branch==0 and level>1 else 2.4,
		"base_damage": base_damage, "damage": base_damage, "max_damage": base_damage,
		"rate": lineup[1],
		"upgrade_cost": [second, third, 0][level - 1],
		"refund": floori(invested * 0.65)
	}
	# Damage is the first direct hit against a ground target. Base damage is
	# the unmodified splash or beam amount, and max damage includes bonuses.
	if level > 1 and type == "repeater":
		if branch == 0:
			result.rate *= 1.25
		else:
			result.range += 1.4
			result.max_damage *= 2
	if level > 1 and type == "mortar" and branch == 1:
		result.damage *= 2
		result.max_damage = result.damage
	if type == "flare":
		if level > 1 and branch == 1:
			result.damage *= 2
		result.max_damage *= 5 if level > 1 and branch == 0 else 3
	return result


func _place(pos: Vector2, type: String) -> void:
	var tower := {
		"id": _next_tower, "x": pos.x, "z": pos.y, "type": type,
		"level": 1, "branch": -1, "angle": PI, "cooldown": 0.0, "focus": 0, "lock": -1
	}
	tower.merge(stats(type, 1))
	towers.append(tower)
	_next_tower += 1


func _active() -> bool:
	return phase == "build" or phase == "wave"


func tower_at(id: int) -> Dictionary:
	for tower in towers:
		if tower.id == id:
			return tower
	return {}


func can_build(pos: Vector2) -> bool:
	if not _active() or not pos.is_finite() or not Map.buildable(pos):
		return false
	for tower in towers:
		if pos.distance_to(Vector2(tower.x, tower.z)) < TOWER_SPACING - 0.000001:
			return false
	return true


func _earn(category: String, amount: int) -> void:
	ledger[category] += amount
	scrap += amount


func _spend(amount: int) -> void:
	ledger.spent += amount
	scrap -= amount


func build(pos: Vector2, type: String) -> bool:
	if not can_build(pos) or not TYPES.has(type) or scrap < TYPES[type].cost:
		return false
	_spend(TYPES[type].cost)
	_place(pos, type)
	return true


func upgrade(id: int, branch := 0) -> bool:
	var tower := tower_at(id)
	if not _active() or tower.is_empty() or not tower.upgrade_cost or scrap < tower.upgrade_cost:
		return false
	if branch not in [0, 1]:
		return false
	_spend(tower.upgrade_cost)
	var progress: float = tower.cooldown * tower.rate
	if tower.level == 1:
		tower.branch = branch
	tower.level += 1
	tower.merge(stats(tower.type, tower.level, tower.branch), true)
	tower.cooldown = progress / tower.rate
	return true


func sell(id: int) -> bool:
	var tower := tower_at(id)
	if not _active() or tower.is_empty():
		return false
	_earn("sales", tower.refund)
	towers.erase(tower)
	return true


func start_wave() -> bool:
	if phase != "build":
		return false
	phase = "wave"
	_spawn_in = 0
	for tower in towers:
		tower.cooldown = 0.0
		tower.lock = -1
		tower.focus = 0
	return true


func boost() -> bool:
	if not charged or phase != "wave":
		return false
	charged = false
	overdrive = 5.0
	return true


func collect(id: int) -> bool:
	if _active():
		for i in wrecks.size():
			if wrecks[i].id == id:
				_salvage(i, wrecks[i].value)
				return true
	return false


func _salvage(index: int, value: int) -> void:
	var wreck: Dictionary = wrecks.pop_at(index)
	_earn("salvage", value)
	events.append({"kind": "salvage", "x": wreck.x, "z": wreck.z, "value": value})


func _position(enemy: Dictionary) -> void:
	while _distances[enemy.segment + 1] < enemy.distance:
		enemy.segment += 1
	var road := Map.road
	var i: int = enemy.segment
	var t: float = (enemy.distance - _distances[i]) / (_distances[i + 1] - _distances[i])
	var point: Vector2 = road[i].lerp(road[i + 1], t)
	enemy.x = point.x
	enemy.z = point.y
	enemy.angle = road[i].angle_to_point(road[i + 1])


static func _gap(a: Dictionary, b: Dictionary) -> float:
	return (a.length + b.length) / 2 + 0.12


func _spawn() -> void:
	var config: Dictionary = WAVES[wave - 1]
	var formation: String = config.formation
	if _cursor == formation.length():
		return
	_spawn_in -= TICK
	if _spawn_in > 0:
		return
	var unit: Dictionary = CONVOY[formation[_cursor]]
	if not enemies.is_empty() and enemies.back().distance < _gap(enemies.back(), unit):
		return
	var hp := roundi(unit.hp * config.scale)
	var enemy := unit.duplicate()
	enemy.merge({
		"id": _next_id, "hp": hp, "max_hp": hp, "segment": 0, "distance": 0.0,
		"slow": 0.0, "drag": 1.0, "slows": {}, "marked": 0,
		"burrowed": false, "age": 0.0
	}, true)
	_next_id += 1
	_position(enemy)
	enemies.append(enemy)
	_cursor += 1
	_spawn_in = config.spacing
	if _cursor < formation.length() and formation[_cursor] == " ":
		_cursor += 1
		_spawn_in += 0.8


func _speed_factor(enemy: Dictionary) -> float:
	if enemy.type == "kite":
		return 1.0
	var factor: float = enemy.drag if enemy.slow > 0 else 1.0
	for wreck in wrecks:
		if absf(wreck.distance - enemy.distance) <= 2.4:
			return minf(0.4, factor)
	return factor


func _pass_wrecks(enemy: Dictionary, next: float) -> void:
	for i in range(wrecks.size() - 1, -1, -1):
		var wreck := wrecks[i]
		if enemy.type == "scrapper" and absf(wreck.distance - next) <= 1.1:
			wrecks.remove_at(i)
			events.append({"kind": "theft", "x": wreck.x, "z": wreck.z, "value": wreck.value})
		# Vehicles move monotonically. Counting only the exact crossing means
		# waiting nearby, or already being ahead at the time of death, pays nothing.
		elif enemy.distance < wreck.distance and next >= wreck.distance and wreck.value < WRECK_CAP:
			wreck.value = mini(WRECK_CAP, wreck.value + WRECK_STEP)
			events.append({"kind": "strip", "x": wreck.x, "z": wreck.z, "value": wreck.value})


func _move() -> void:
	# Ground traffic queues behind slow vehicles. Gliders can pass overhead.
	var ahead := {}
	var previous := INF
	var overtaken := false
	for enemy in enemies:
		enemy.age += TICK
		if enemy.type == "crawler":
			enemy.burrowed = fmod(enemy.age, 4.5) >= 3.0
		var next: float = enemy.distance + enemy.speed * _speed_factor(enemy) * TICK
		if enemy.slow > 0: _decay_slows(enemy)
		if enemy.type != "kite":
			if not ahead.is_empty():
				next = clampf(ahead.distance - _gap(enemy, ahead), enemy.distance, next)
			if not wrecks.is_empty():
				_pass_wrecks(enemy, next)
			ahead = enemy
		enemy.distance = next
		overtaken = overtaken or next > previous
		previous = next
		if next < _distances.back():
			_position(enemy)
	if overtaken:
		enemies.sort_custom(func(a, b): return a.distance > b.distance)
	while not enemies.is_empty() and enemies.front().distance >= _distances.back():
		var escaped: Dictionary = enemies.pop_front()
		water = maxi(0, water - escaped.damage)
		var end: Vector2 = Map.road.back()
		events.append({"kind": "leak", "x": end.x, "z": end.y, "value": escaped.damage})


static func _in_range(a: Dictionary, b: Dictionary, radius: float) -> bool:
	return Vector2(a.x, a.z).distance_squared_to(Vector2(b.x, b.z)) <= radius * radius


static func _targetable(type: String, enemy: Dictionary) -> bool:
	if enemy.x < VISIBLE_FROM:
		return false
	return enemy.type != "kite" if type == "mortar" else not enemy.burrowed


func _target(tower: Dictionary) -> Dictionary:
	var first := {}
	for enemy in enemies:
		if not _targetable(tower.type, enemy) or not _in_range(tower, enemy, tower.range):
			continue
		if first.is_empty():
			first = enemy
		# Priority targets still have to be in range and visible.
		if tower.type == "flare":
			if enemy.id == tower.lock:
				return enemy
		elif tower.type == "winch":
			if enemy.marked < (PARTS_MARK if tower.branch == 0 else STANDARD_MARK):
				return enemy
		elif tower.type == "repeater" and tower.branch == 1:
			if enemy.type == "kite":
				return enemy
		else:
			return first
	return first


func _shoot(tower: Dictionary) -> void:
	if tower.cooldown > 0:
		tower.cooldown -= TICK * (2 if overdrive > 0 else 1)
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
	var damage: int = tower.damage
	if tower.type == "flare":
		tower.focus = tower.focus + 1 if tower.lock == target.id else 0
		tower.lock = target.id
		damage = mini(tower.max_damage, roundi(damage + tower.base_damage * tower.focus * 0.25))
	_hit(tower, target, damage)
	if tower.type == "mortar":
		var radius:float = tower.radius
		for enemy in enemies.duplicate():
			if enemy.id != target.id and _targetable("mortar", enemy) and _in_range(enemy, target, radius):
				_hit(tower, enemy, tower.base_damage, false)
	elif tower.type == "arc" and tower.branch == 0:
		var chain := {}
		for enemy in enemies:
			if enemy.id != target.id and _targetable("arc", enemy) and _in_range(enemy, target, 3.0):
				chain = enemy
				break
		if not chain.is_empty():
			_hit(tower, chain, damage, true, target)


static func _slow(enemy: Dictionary, factor: float, seconds: float) -> void:
	if enemy.type == "kite":
		return
	# Each strength has an independent expiry. A short strong effect must
	# never erase the remainder of a longer one. The strongest wins.
	var expiry := maxf(seconds, enemy.slows.get(factor, 0.0))
	enemy.slows[factor] = expiry
	if factor <= enemy.drag:
		enemy.drag = factor
		enemy.slow = expiry


static func _decay_slows(enemy: Dictionary) -> void:
	enemy.slow = 0.0
	enemy.drag = 1.0
	for factor in enemy.slows.keys():
		var left:float = enemy.slows[factor] - TICK
		if left <= 0.000001:
			enemy.slows.erase(factor)
		else:
			enemy.slows[factor] = left
			if factor < enemy.drag:
				enemy.drag = factor
				enemy.slow = left


func _hit(tower: Dictionary, enemy: Dictionary, damage: int, show_shot := true, source := {}) -> void:
	if show_shot:
		var origin: Dictionary = tower if source.is_empty() else source
		events.append({
			"kind": "shot", "type": tower.type, "x": origin.x, "z": origin.z,
			"tower_id": tower.id, "target_id": enemy.id, "branch": tower.branch, "radius": tower.radius,
			"jump": not source.is_empty(), "origin_flying": origin.type == "kite",
			"tx": enemy.x, "tz": enemy.z, "flying": enemy.type == "kite"
		})
	match tower.type:
		"repeater":
			if tower.branch == 1 and enemy.type == "kite":
				damage = tower.max_damage
		"arc":
			if tower.branch == 1:
				_slow(enemy, 0.35, 2.6)
			else:
				_slow(enemy, 0.5, 1.6)
		"winch":
			enemy.marked = maxi(enemy.marked, PARTS_MARK if tower.branch == 0 else STANDARD_MARK)
			if tower.branch == 1:
				_slow(enemy, 0.4, 2.0)
			else:
				_slow(enemy, 0.7, 1.0)
	enemy.hp -= damage
	if enemy.hp > 0:
		return
	enemies.erase(enemy)
	_earn("bounty", enemy.reward)
	_earn("tags", enemy.marked)
	var reward: int = enemy.reward + enemy.marked
	events.append({"kind": "kill", "tag_bonus": enemy.marked, "flying": enemy.type=="kite", "x": enemy.x, "z": enemy.z, "value": reward})
	if enemy.type == "hauler":
		wrecks.append({
			"id": enemy.id, "x": enemy.x, "z": enemy.z, "distance": enemy.distance,
			"angle": enemy.angle, "time": WRECK_TIMEOUT, "value": WRECK_BASE
		})


func _finish_wave() -> void:
	while not wrecks.is_empty():
		_salvage(wrecks.size() - 1, AUTO_SALVAGE)
	overdrive = 0.0
	_elapsed = 0.0
	if not water:
		phase = "lost"
	elif wave == WAVES.size():
		phase = "won"
	else:
		phase = "build"
		charged = true
		wave += 1
		_cursor = 0
		_earn("waves", CLEAR_BONUS)


func step(dt: float) -> void:
	if phase != "wave" or not is_finite(dt) or dt <= 0:
		return
	_elapsed += dt
	while _elapsed >= TICK and phase == "wave":
		_elapsed -= TICK
		for i in range(wrecks.size() - 1, -1, -1):
			wrecks[i].time -= TICK
			if wrecks[i].time <= 0.000001:
				_salvage(i, AUTO_SALVAGE)
		_spawn()
		_move()
		if not water:
			_finish_wave()
			break
		for tower in towers:
			_shoot(tower)
		overdrive = 0.0 if overdrive <= TICK + 0.000001 else overdrive - TICK
		if enemies.is_empty() and _cursor == WAVES[wave - 1].formation.length():
			_finish_wave()
