extends "res://src/combat.gd"
## Convoy simulation. Movement, transactions and combat all share a fixed 60 Hz clock.
const Map = preload("res://src/map.gd")
const GradeTraffic=preload("res://src/grade_traffic.gd")
const FAN_HALF:=.48
const FAN_RANGE:=9.5
var final_leaks:=0
const START_SCRAP := 160
const STAR_WATER := 10
const STAR_WRECKS := 20
const CLEAR_BONUS := 27
const WRECK_BASE := 18
const WRECK_STEP := 6
const WRECK_CAP := 42
const TOWER_SPACING := 2.05
const SWEEP_SECONDS:=3.0
const APPROACH:=5.0
var sweep:=false
const REEL_SECONDS := 2.25
const HOOK_SECONDS := 2.0
const WARNING_SECONDS := 2.0
const SPILL_SECONDS := 5.0
const SPILL_RADIUS := 4.0
const VALVE_RADIUS := 5.5
const VALVE_SECONDS := 10.0
const SHOULDER_SPEED := 1.40
const DELAY_LIMIT := 12.0
const HEAVIES := ["hauler", "crawler", "boss"]
# Public aliases keep the original replay fixtures pinned to the Pass.
const CONVOY=Map.Pass.CONVOY
const WAVES=Map.Pass.WAVES
var waves:Array
var convoy:Dictionary
const MODES=["Relief","Standard","Drought"]
var stop:=0
var mode:=1
var free_spill:=false
var fan:Dictionary={}
var hook_seconds:=HOOK_SECONDS
const LEAK_NAMES := {
	"bike": "Runner", "buggy": "Buggy", "hauler": "Bowser", "scrapper": "Picker",
	"kite": "Glider", "crawler": "Auger", "boss": "Toll collector","tipper":"Lime tipper"
}
var pickups := {"saved": 0, "stolen": 0, "crushed": 0, "discarded": 0}
var last_leak := ""
var sold_best := {}
var phase := "build"
var wave := 1
var scrap := START_SCRAP
var ledger := {"bounty": 0, "tags": 0, "salvage": 0, "waves": 0, "sales": 0, "spent": 0}
var water := 20
var wrecks: Array[Dictionary] = []
var charged := true
var spill := {}
var remaining: int:
	get:
		var formation: String = waves[wave - 1].formation
		return enemies.size() + formation.substr(_cursor).replace(" ", "").length()

var _distances: Array[float] = [0.0]
var _next_id := 1
var _next_tower := 1
var _cursor := 0
var _elapsed := 0.0
var _spawn_in := 0.0


func _init(index:=0, difficulty:=1, kit:=0, custom:Dictionary={}) -> void:
	stop=index
	mode=difficulty
	fitting=kit
	map=Map.new(index,custom)
	waves=map.waves
	convoy=map.convoy
	fan=map.equipment.get("fan",{}).duplicate()
	if mode==0:
		free_spill=true
		sweep=true
		for row in waves:row.scale*=.53
		hook_seconds=3.
	elif mode==2:
		water=15
		for row in waves:
			var at:int=row.formation.find("h")
			if at>=0:
				# A second Bowser follows the first before the trailer can be picked clean.
				row.formation=row.formation.insert(at+1,"h")
				if row.has("grades"):row.grades=row.grades.insert(at+1,row.grades[at])
	_distances=map.distances
	_place(map.start_site, "repeater")

func _place(pos: Vector2, type: String) -> void:
	var tower := {
		"id": _next_tower, "reel": false, "x": pos.x, "z": pos.y, "type": type,
		"dealt": 0, "kills": 0,
		"braking": 0.0, "marks": 0, "rescues": 0, "salvage": 0,
		"level": 1, "priority": "first", "branch": -1, "angle": PI, "cooldown": 0.0, "focus": 0, "lock": -1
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
	if not _active() or not pos.is_finite() or not map.buildable(pos):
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
	tower.sold = true
	sold_best = _leading_tower(sold_best, tower)
	_earn("sales", tower.refund)
	_cut_reels(tower.id)
	towers.erase(tower)
	return true


func start_wave() -> bool:
	if phase != "build":
		return false
	# Road crews clear anything still unclaimed when the new train departs.
	pickups.discarded += wrecks.size()
	for w in wrecks: _signal("discard",w,w.value)
	wrecks.clear()
	phase = "wave"
	_spawn_in = 0
	for tower in towers:
		tower.cooldown = 0.0
		tower.shots = 0
		tower.lock = -1
		tower.focus = 0
	return true


func set_priority(id: int, choice: String) -> bool:
	var t := tower_at(id)
	if not _active() or t.is_empty() or choice not in PRIORITIES:
		return false
	if choice != t.priority:
		t.priority = choice
		t.focus = 0
		t.lock = -1
	return true


func preview_train() -> String:
	if mode!=0 or wave>waves.size():return ""
	return waves[wave-1].formation.substr(_cursor).strip_edges().get_slice(" ",0)

func spill_radius(valve:bool) -> float:
	return (VALVE_RADIUS if valve else SPILL_RADIUS)*(1.5 if fitting==1 else 1.)

func spill_seconds(valve:bool) -> float:
	return (VALVE_SECONDS if valve else SPILL_SECONDS)*(.5 if fitting==1 else 1.)

func use_spill(point: Vector2) -> bool:
	if phase != "wave" or (water <= 1 and not free_spill) or not charged or not map.spill_site(point):
		return false
	charged = false
	var cost:=0 if free_spill else 1
	free_spill=false
	water-=cost
	var site:=map.valve(point)
	var duration:=spill_seconds(site>=0)
	if site>=0: point=map.road[site]
	spill = {"x":point.x,"z":point.y,"time":duration,"duration":duration,
		"radius":spill_radius(site>=0)}
	_signal("spill",spill,cost)
	for e in enemies:
		if _wet(e): _wash(e)
	return true


func _wet(e: Dictionary) -> bool:
	return not spill.is_empty() and e.type != "kite" and _in_range(e,spill,spill.get("radius",SPILL_RADIUS))


func _wash(e: Dictionary) -> void:
	if e.hook >= 0 or e.tow >= 0: _release(e)
	if e.type == "boss":
		e.rush = 0.0
		e.warning = 0.0
		e.rest = maxf(e.rest,3.0)


func _signal(kind: String, item: Dictionary, value := 0) -> void:
	events.append({"kind":kind,"x":item.x,"z":item.z,"value":value})


func _wreck(id: int) -> Dictionary:
	for w in wrecks:
		if w.id == id: return w
	return {}


func _start_hook(e: Dictionary, w: Dictionary) -> void:
	e.hook_seconds=hook_seconds
	if fitting==2:
		for t in towers:
			if t.type=="winch" and t.level==3 and t.branch==0 and _in_range(t,w,t.range):
				e.hook_seconds+=1.5
				break
	e.hook = w.id
	e.hook_time = 0.0
	e.attempted = true
	w.reeling=-1
	w.wound=0.
	w.owner = e.id
	_signal("hook",w,w.value)


func _release(e: Dictionary) -> void:
	var w := _wreck(maxi(e.hook,e.tow))
	if w:
		w.owner = -1
		w.hooked = false
		w.weave = 0.0
		_position(w)
		_signal("drop",w,w.value)
	e.hook = -1
	e.tow = -1
	e.hook_time = 0.0


func toggle_reel(id:int) -> bool:
	var tower:=tower_at(id)
	if not _active() or not tower or tower.type!="winch":return false
	tower.reel=not tower.reel
	if not tower.reel:_cut_reels(id)
	return true

func _cut_reels(id:int):
	for w in wrecks:
		if w.get("reeling",-1)==id:
			w.reeling=-1
			w.wound=0.

func _reel():
	# Newest eligible wreck gets one line. Cables never stack or displace
	# a Picker, and a new operator must wind from scratch.
	var busy:={}
	for i in range(wrecks.size()-1,-1,-1):
		var w:=wrecks[i]
		if w.owner>=0 or w.hooked:continue
		var operator:Dictionary={}
		for t in towers:
			if t.get("reel",false) and not busy.has(t.id) and _in_range(t,w,t.range):
				operator=t
				break
		if not operator:
			w.reeling=-1
			w.wound=0.
			continue
		busy[operator.id]=true
		if w.get("reeling",-1)!=operator.id:
			w.reeling=operator.id
			w.wound=0.
		w.wound+=TICK
		if w.wound+.000001>=REEL_SECONDS and collect(w.id):
			_credit_salvage(operator,w.value)
			events.back().reel=operator.id

# The crew never wins a contested pickup. A local reel goes first.
func toggle_sweep() -> bool:
	if not _active():return false
	sweep=not sweep
	for w in wrecks:w.erase("safe_time")
	return true

func contested(w:Dictionary)->bool:
	if w.owner>=0 or w.hooked:return true
	for e in enemies:
		if e.type!="scrapper" and e.type not in HEAVIES:continue
		if e.distance<w.distance and e.distance>=w.distance-APPROACH and _shares_road(e,w):return true
	return false

func _sweep():
	for w in wrecks.duplicate():
		if w.get("reeling",-1)>=0 or contested(w):
			w.erase("safe_time")
			continue
		w.safe_time=w.get("safe_time",0.)+TICK
		if w.safe_time+.000001>=SWEEP_SECONDS and collect(w.id):
			events.back().sweep=true

func collect(id: int) -> bool:
	if not _active(): return false
	var wreck := _wreck(id)
	if not wreck or wreck.hooked: return false
	if wreck.owner != -1:
		for e in enemies:
			if e.id == wreck.owner:
				_release(e)
				break
	wrecks.erase(wreck)
	pickups.saved += 1
	_earn("salvage",wreck.value)
	_signal("salvage",wreck,wreck.value)
	return true


func _position(enemy: Dictionary) -> void:
	if enemy.get("type","")=="kite":
		var d:float=enemy.distance/map.glide_ratio(wave)
		var distances:=map.ridge_distances if wave>=map.high_from else map.sky_distances
		var path:=map.ridge if wave>=map.high_from else map.sky
		var i:=clampi(distances.bsearch(d)-1,0,path.size()-2)
		var p:=path[i].lerp(path[i+1],inverse_lerp(distances[i],distances[i+1],d))
		enemy.x=p.x
		enemy.z=p.y
		enemy.angle=path[i].angle_to_point(path[i+1])
		return
	var lower:bool=enemy.get("grade",0)==1
	var lengths:=map.lower_distances if lower else _distances
	while enemy.segment+1<lengths.size()-1 and lengths[enemy.segment+1] < enemy.distance:
		enemy.segment += 1
	var road := map.lower if lower else map.road
	var i: int = enemy.segment
	var t: float = (enemy.distance - lengths[i]) / (lengths[i + 1] - lengths[i])
	var point: Vector2 = road[i].lerp(road[i + 1], t)
	var bearing:=road[i].angle_to_point(road[i+1])
	if map.merge>=0 and absf(enemy.distance-map.merge)<1.25:
		# Keep the shoulder continuous around the sharp rail approach.
		# Average incoming and outgoing tangents across one bike length.
		var seam:=lengths.bsearch(map.merge)
		var approach:=road[seam-1].angle_to_point(road[seam])
		var exit_angle:=road[seam].angle_to_point(road[seam+1])
		bearing=lerp_angle(approach,exit_angle,smoothstep(-1.25,1.25,enemy.distance-map.merge))
	if enemy.get("weave",0.0) > 0.0:
		var tangent:=Vector2.from_angle(bearing) if map.merge>=0 else road[i].direction_to(road[i+1])
		point += tangent.orthogonal()*enemy.weave
	enemy.x = point.x
	enemy.z = point.y
	enemy.angle = bearing


static func _gap(a: Dictionary, b: Dictionary) -> float:
	return (a.length + b.length) / 2 + 0.12


func _spawn() -> void:
	var config: Dictionary = waves[wave - 1]
	var formation: String = config.formation
	if _cursor == formation.length():
		return
	_spawn_in -= TICK
	if _spawn_in > 0:
		return
	var unit: Dictionary = convoy[formation[_cursor]]
	var grade:=int(config.grades[_cursor]) if map.merge>=0 else 0
	var origin:float=map.lower_distances[0] if grade else 0.
	# The newest arrival may have overtaken a larger, slower unit at the gate.
	for i in range(enemies.size()-1,-1,-1):
		var rear := enemies[i]
		if rear.distance-origin > 5.0: break
		if rear.grade!=grade:continue
		if (unit.type=="kite") != (rear.type=="kite"): continue
		if unit.type=="kite" and rear.distance<_gap(rear,unit)*map.glide_ratio(wave): return
		if rear.distance-origin < GradeTraffic.gap(self,unit,rear): return
	var hp := maxi(1,roundi(unit.hp * config.scale))
	_make_enemy(unit,hp,grade)
	_cursor += 1
	_spawn_in = config.spacing
	if _cursor < formation.length() and formation[_cursor] == " ":
		_cursor += 1
		_spawn_in += config.gap


func _make_enemy(unit: Dictionary,hp:int,grade:=0) -> Dictionary:
	var enemy := unit.duplicate()
	enemy.merge({
		"id": _next_id, "hp": hp, "max_hp": hp, "segment": 0, "grade": grade, "distance": map.lower_distances[0] if grade else 0.,
		"slow": 0.0, "drag": 1.0, "slows": {}, "marked": 0,
		"burrowed": false, "age": 0.0, "exposed":0.0,
		"jammed":false, "weave":0.0, "hook":-1, "hook_time":0.0, "tow":-1,
		"chute":0.0,"chute_used":false,"attempted":false, "armor":0, "warning":0.0, "rush":0.0, "rest":0.0,
		"velocity":unit.speed,"delay":0.0,"pushing":false,"horn":0.0
	}, true)
	_next_id += 1
	_position(enemy)
	enemies.append(enemy)
	if map.merge>=0:enemies.sort_custom(_ahead)
	return enemy


static func _ahead(a:Dictionary,b:Dictionary) -> bool:
	return a.distance>b.distance or (a.distance==b.distance and a.id<b.id)

func _shares_road(e:Dictionary,w:Dictionary) -> bool:
	return map.merge<0 or w.distance>=map.merge or e.get("grade",0)==w.get("grade",0)

func _boss(e: Dictionary) -> void:
	# Never spend the telegraph off screen, even behind a gate queue.
	if e.x < VISIBLE_FROM: return
	if e.rest > 0:
		e.rest = maxf(0.0,e.rest-TICK)
	elif e.warning > 0:
		e.warning -= TICK
		if e.warning < 0.000001:
			e.warning = 0.0
			e.rush = 3.0
			_signal("rush",e)
	elif e.rush > 0:
		e.rush = maxf(0.0,e.rush-TICK)
		if not e.rush: e.rest = 8.0
	else:
		for w in wrecks:
			if _shares_road(e,w) and w.owner == -1 and w.distance > e.distance and w.distance <= e.distance+7.0:
				e.warning = WARNING_SECONDS
				break
		if not e.warning:
			for lead in enemies:
				if _shares_road(e,lead) and lead.jammed and lead.distance > e.distance and lead.distance <= e.distance+7.0:
					e.warning = WARNING_SECONDS
					break
		if e.warning: _signal("warning",e)


func _drive(e: Dictionary) -> float:
	e.erase("brake_owner")
	if e.type == "kite": return e.speed
	var wet := _wet(e)
	if wet: _wash(e)
	if e.type == "boss": _boss(e)
	if e.hook != -1:
		e.hook_time += TICK
		if e.hook_time + 0.000001 < e.get("hook_seconds",hook_seconds): return 0.0
		var load := _wreck(e.hook)
		load.hooked = true
		e.tow = e.hook
		e.hook = -1
		_signal("tow",e,load.value)
	if e.rush > 0: return 5.8
	# Control effects have a finite budget per chassis. Queue spacing remains
	# physical, but an exhausted front vehicle cannot be slowed again.
	var pace:float=e.speed
	if wave>=map.shoulder_run and e.type=="bike" and e.weave>.6 and (not fan or not fan_covers(Vector2(e.x,e.z),fan.angle)): pace*=SHOULDER_SPEED
	if e.delay >= DELAY_LIMIT and e.type != "scrapper":
		return pace
	var factor:float = 0.30 if wet else 1.0
	if e.warning > 0: factor = minf(factor,0.2)
	if e.tow >= 0: factor = minf(factor,0.45)
	for w in wrecks:
		if w.hooked or not _shares_road(e,w): continue
		var gap:float = w.distance-e.distance
		if gap > 0 and gap <= 1.7 and e.type == "scrapper" and not wet and not e.attempted and w.owner == -1:
			_start_hook(e,w)
			return 0.0
		if absf(gap) <= 2.1 and e.delay<DELAY_LIMIT and e.type != "bike" and e.type not in HEAVIES:
			factor = minf(0.48,factor)
	if e.delay >= DELAY_LIMIT:
		return 2.2 if e.tow >= 0 else e.speed
	# Store the pace without tower interference, including the Buggy's
	# own brake sail. Queue constraints are only known after shunting.
	var free_factor := minf(factor, 0.55) if e.chute > 0 else factor
	if e.drag < free_factor and e.has("brakes") and e.brakes.get(e.drag):
		e.brake_owner = e.brakes[e.drag]
		e.brake_pace = pace
		e.free_speed = pace * free_factor
	return pace * minf(factor, e.drag)


func _cross(e: Dictionary, next: float) -> void:
	# A crossing, never mere proximity, changes the payout. A hook reserves
	# its wreck and a second Picker cannot claim it until released.
	for i in range(wrecks.size()-1,-1,-1):
		var w := wrecks[i]
		if not _shares_road(e,w) or w.owner != -1 or e.distance >= w.distance or next < w.distance: continue
		if e.type in HEAVIES:
			wrecks.remove_at(i)
			pickups.crushed += 1
			_signal("crush",w,w.value)
			if e.type == "boss": e.armor = 4
		elif w.value < WRECK_CAP and not w.passed.has(e.id):
			w.passed[e.id] = true
			w.value = mini(WRECK_CAP,w.value+WRECK_STEP)
			_signal("strip",w,w.value)


func _jam(e: Dictionary) -> void:
	if not e.was_jammed and not e.jammed and e.horn <= 0 and e.x >= VISIBLE_FROM:
		_signal("jam",e)
		e.horn = 2.5
	# A single brake sail opens on first contact. Momentum from a
	# heavy can still push the Buggy, and immunity suppresses braking.
	if wave>=3 and e.type=="buggy" and not e.chute_used and e.delay<DELAY_LIMIT and e.x>=VISIBLE_FROM:
		e.chute=1.5
		e.chute_used=true
		_slow(e,.55,1.5)
	e.jammed = true


func _move() -> void:
	# Plan engine speeds first. Resolve the force from a following heavy
	# upstream through touching vehicles, then enforce spacing front to back.
	for e in enemies:
		e.age += TICK
		e.velocity = _drive(e)
		if e.slow > 0: _decay_slows(e)
		if e.chute>0: e.chute=maxf(0.,e.chute-TICK)
		if e.exposed > 0: e.exposed = maxf(0,e.exposed-TICK)
		if e.horn > 0: e.horn = maxf(0,e.horn-TICK)
	if map.merge>=0:
		GradeTraffic.advance(self)
		enemies.sort_custom(_ahead)
		_dust_step()
	else:
		_single_lane()
	_departures()

func _single_lane():
	for e in enemies:
		e.was_jammed = e.jammed
		e.jammed = false
	var behind := {}
	var push := 0.0
	for i in range(enemies.size()-1,-1,-1):
		var e := enemies[i]
		if e.type in ["kite","bike"]: continue
		var pushing := false
		if behind and e.distance-behind.distance <= _gap(e,behind)+0.21:
			_jam(e)
			_jam(behind)
			if push > e.velocity and e.hook == -1 and not e.warning and not _wet(e):
				e.velocity = push
				pushing = true
				if not e.pushing: _signal("shunt",e)
		if not pushing: push = 0.0
		e.pushing = pushing
		if e.type in HEAVIES and not e.warning and e.velocity >= 2.0:
			push = maxf(push,e.velocity)
		behind = e
	var ahead := {}
	var bike := {}
	var previous := INF
	var overtaken := false
	for e in enemies:
		var next: float = e.distance + e.velocity*TICK
		if e.has("brake_owner"):
			_credit_braking(e, bike if e.type == "bike" else ahead)
		if e.type=="kite": next=e.distance+e.velocity*map.glide_ratio(wave)*TICK
		if e.type == "bike":
			# Riders can pass trucks, but share one narrow shoulder with other riders.
			if bike: next = clampf(bike.distance-_gap(e,bike),e.distance,next)
			bike = e
			var lane := 0.0
			for other in enemies:
				if other.type not in ["bike","kite"] and absf(e.distance-other.distance)<2.7:
					lane = map.shoulder
					break
			e.weave = move_toward(e.weave,lane,4.2*TICK)
		elif e.type != "kite":
			if ahead: next = clampf(ahead.distance-_gap(e,ahead),e.distance,next)
			ahead = e
		_advance_vehicle(e,next)
		if next > previous: overtaken = true
		previous = next
	if overtaken: enemies.sort_custom(_ahead)

func _advance_vehicle(e:Dictionary,next:float):
	if e.type=="tipper":e.velocity=(next-e.distance)/TICK
	if e.type != "kite":
		if wrecks: _cross(e,next)
		e.delay = minf(DELAY_LIMIT,e.delay+maxf(0.0,TICK-(next-e.distance)/e.speed))
	e.distance = next
	if next < _distances.back():
		_position(e)
		if e.type=="crawler":
			e.burrowed = e.exposed <= 0 and map.soft(e.segment)
		if e.tow >= 0:
			var w := _wreck(e.tow)
			# Reel the wreck past one side of the Picker and keep its badge
			# in reach even when an early tow starts right at the entrance.
			var origin:float=map.lower_distances[0] if e.grade else 0.
			var trailing := maxf(origin+3.,next-GradeTraffic.TRAILER)
			w.distance = move_toward(w.distance,trailing,TICK*4.0)
			w.weave = maxf(0.0,1.0-absf(w.distance-next)/1.72)*0.9
			if map.merge>=0:
				w.distance=maxf(w.distance,next-GradeTraffic.TRAILER)
				w.grade=e.grade
			var path:=map.lower_distances if w.get("grade",0) else _distances
			w.segment = maxi(0,path.bsearch(w.distance)-1)
			_position(w)

func _departures():
	while enemies and enemies.front().distance >= _distances.back():
		var escaped:Dictionary = enemies.pop_front()
		if escaped.tow >= 0:
			var w := _wreck(escaped.tow)
			wrecks.erase(w)
			pickups.stolen += 1
			_signal("theft",w,w.value)
		if wave==waves.size():final_leaks+=1
		last_leak = LEAK_NAMES[escaped.type]
		water = maxi(0,water-escaped.damage)
		var end:Vector2 = map.road.back()
		_signal("leak",{"x":end.x,"z":end.y},escaped.damage)
		events.back().type = escaped.type


func _kill(enemy: Dictionary) -> void:
	if enemy.hook >= 0 or enemy.tow >= 0: _release(enemy)
	enemies.erase(enemy)
	_earn("bounty",enemy.reward)
	_earn("tags",enemy.marked)
	for source in enemy.get("markers", []):
		source.marks = source.get("marks", 0) + 1
		_update_sold(source)
	events.append({"kind":"kill","tag_bonus":enemy.marked,"flying":enemy.type=="kite",
		"x":enemy.x,"z":enemy.z,"value":enemy.reward+enemy.marked})
	if enemy.type == "hauler":
		var payout:=WRECK_BASE + (2*WRECK_STEP if enemy.get("sorted_load",false) else 0)
		wrecks.append({"id":enemy.id,"x":enemy.x,"z":enemy.z,"distance":enemy.distance,
			"segment":enemy.segment,"grade":enemy.grade,"angle":enemy.angle,"value":payout,"owner":-1,"hooked":false,"passed":{}})


func _finish_wave() -> void:
	# Between trains the player may still click loose wrecks. Terminal
	# states never sell them, even if a stale tow is still attached.
	if not water or wave == waves.size():
		pickups.discarded += wrecks.size()
		wrecks.clear()
	else:
		# Release any orphaned link in one bounded pass. No payout
		# callbacks and no dependence on an array shrinking.
		for w in wrecks:
			w.reeling=-1
			w.wound=0.
			w.owner=-1
			w.hooked=false
	spill.clear()
	dust.clear()
	_elapsed = 0.0
	if not water:
		phase = "lost"
	elif wave == waves.size():
		phase = "won"
	else:
		phase = "build"
		charged = true
		wave += 1
		_cursor = 0
		_earn("waves", CLEAR_BONUS)


func step(dt: float) -> void:
	if phase != "wave" or not is_finite(dt) or dt <= 0: return
	_elapsed += dt
	while _elapsed+0.00000001 >= TICK and phase == "wave":
		_elapsed -= TICK
		_spawn()
		_move()
		if spill:
			spill.time -= TICK
			if spill.time <= 0.000001: spill.clear()
		if not water:
			_finish_wave()
			break
		for tower in towers: _shoot(tower)
		if wrecks: _reel()
		if sweep and wrecks:_sweep()
		if enemies.is_empty() and _cursor == waves[wave-1].formation.length():
			_finish_wave()


func _credit_braking(e: Dictionary, leader: Dictionary) -> void:
	# Compare travel in this tick with and without the strongest active
	# tower slow. A jam, spill or shunt may leave that difference at zero.
	var room: float = _distances.back() - e.distance
	if leader:
		room = minf(room, leader.distance - _gap(e, leader) - e.distance)
	var held: float = minf(room, e.free_speed * TICK) - minf(room, e.velocity * TICK)
	var used: float = e.get("credited_delay", 0.0)
	var seconds := minf(BRAKING_CAP - used, held / float(e.brake_pace))
	if seconds > 0:
		e.credited_delay = used + seconds
		e.brake_owner.braking = e.brake_owner.get("braking", 0.0) + seconds
		_update_sold(e.brake_owner)


func _credit_rescue(tower: Dictionary, enemy: Dictionary) -> void:
	var w := _wreck(maxi(enemy.hook, enemy.tow))
	if w and w.owner == enemy.id and not w.get("rescued", false):
		w.rescued = true
		tower.rescues = tower.get("rescues", 0) + 1


func _credit_salvage(tower: Dictionary, value: int) -> void:
	# Called once following a successful automatic collection.
	tower.salvage += clampi(value, 0, WRECK_CAP)


func _update_sold(tower: Dictionary) -> void:
	# Marks and slows may pay out after the tower itself has been sold.
	if tower.get("sold", false):
		sold_best = _leading_tower(sold_best, tower)


static func award_score(t: Dictionary) -> int:
	return (int(t.get("dealt", t.get("damage", 0))) + roundi(t.braking * POINTS_PER_SECOND)
		+ t.marks * POINTS_PER_MARK + t.rescues * POINTS_PER_RESCUE + t.salvage * POINTS_PER_SCRAP)


static func _leading_tower(best: Dictionary, tower: Dictionary) -> Dictionary:
	var score := award_score(tower)
	if score <= 0 or (best and best.score > score):
		return best
	if best and best.score == score:
		if best.damage > tower.dealt or (best.damage == tower.dealt and best.kills >= tower.kills):
			return best
	return {"type": tower.type, "level": tower.level, "branch": tower.branch, "score": score,
		"kills": tower.kills, "damage": tower.dealt, "braking": tower.braking,
		"marks": tower.marks, "rescues": tower.rescues, "salvage": tower.salvage}


func run_summary() -> Dictionary:
	var best := sold_best.duplicate()
	for tower in towers:
		best = _leading_tower(best, tower)
	var stars := 0
	if phase == "won":
		stars = 1 + int(water >= map.star_water) + int(challenge_met())
	return {
		"stars": stars, "saved": pickups.saved, "stolen": pickups.stolen, "crushed": pickups.crushed,
		"lost": pickups.stolen + pickups.crushed + pickups.discarded, "last_leak": last_leak, "best": best
	}


func challenge_met() -> bool:
	if map.challenge=="clean_merge":return wave==waves.size() and final_leaks==0
	return map.challenge=="salvage" and pickups.saved>=map.goal

func aim_fan(angle:float) -> bool:
	if not fan or phase!="build" or not is_finite(angle):return false
	fan.angle=wrapf(angle,-PI,PI)
	return true

func fan_covers(p:Vector2,angle:float) -> bool:
	if not fan:return false
	var dir:=p-Vector2(fan.x,fan.z)
	return dir.length_squared()<=FAN_RANGE*FAN_RANGE and absf(angle_difference(angle,dir.angle()))<=FAN_HALF

func _dust_step():
	for i in range(dust.size()-1,-1,-1):
		dust[i].time-=TICK
		if dust[i].time<.00001:dust.remove_at(i)
	for e in enemies:
		if e.type!="tipper" or e.x<VISIBLE_FROM or e.velocity<.01: continue
		e.emit_time=e.get("emit_time",0.)-TICK
		if e.emit_time>.00001:continue
		e.emit_time=.60
		var p:=Vector2(e.x,e.z)-Vector2.from_angle(e.angle)*.85
		if fan_covers(p,fan.angle):
			events.append({"kind":"scour","x":p.x,"z":p.y})
		else:
			dust.append({"x":p.x,"z":p.y,"time":DUST_TIME})
