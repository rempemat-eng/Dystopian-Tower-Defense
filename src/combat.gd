extends "res://src/crew_cards.gd"
## Sixty ticks per second. Aim uses plan distance. Effects check road height
## and cover independently to keep the two sides of a flyover separate.
const RoadMap=preload("res://src/map.gd")
const Fan=preload("res://src/rules/fan.gd")
const Crews=preload("res://src/road_crews.gd")
var map: RoadMap
var rules: RoadMap.Rules
# Optional per-dispatch providers. Map rules retain the final say on
# visibility and special equipment, including crews visiting another stop.
var freight
var postings
var fitting := 0
var loadout: Array = TYPES.keys()
var dust: Array[Dictionary] = []
const DUST_TIME := Fan.DUST_TIME
const DUST_RADIUS := Fan.DUST_RADIUS
const DUST_REACH := Fan.DUST_REACH
const TICK := 1.0 / 60
const VISIBLE_FROM := -RoadMap.ENTRY_LIMIT
const PRIORITIES := ["first", "last", "strongest", "weakest"]
const JAM_MULTIPLIER := 1.35
const BLIND := 1.65
const LOB_TIME := .42
const POINTS_PER_SECOND := 360
const POINTS_PER_MARK := 250
const POINTS_PER_RESCUE := 1000
const POINTS_PER_SCRAP := 180
const BRAKING_CAP := 3.0
var towers: Array[Dictionary] = []
var enemies: Array[Dictionary] = []
var events: Array[Dictionary] = []
# Delayed effects remember a position and a deadline, never a guaranteed hit.
var pending: Array[Dictionary] = []
var _burning: Array[Dictionary] = []
var _interrupt_spent := false

func tower_types() -> Array:
	return loadout if postings or rules.tower_specs.is_empty() else loadout + rules.tower_specs.keys()

func tower_spec(type: String) -> Dictionary:
	if postings and postings.specs.has(type):return postings.specs[type]
	return TYPES[type] if TYPES.has(type) else rules.tower_specs.get(type, {})

func tower_paths(type: String) -> Array:
	if postings and postings.specs.has(type):return postings.paths[type]
	return BRANCHES[type] if BRANCHES.has(type) else rules.paths.get(type, [])

func tower_stats(type: String, level: int, branch := 0) -> Dictionary:
	if TYPES.has(type):
		return stats(type, level, branch)
	if postings and postings.specs.has(type):return postings.stats(type,level,branch)
	if not rules.tower_specs.has(type):return {}
	return rules.tower_stats(type, level, branch)

static func stats(type: String, level: int, branch := 0) -> Dictionary:
	var base: Dictionary = TYPES[type]
	var second: int = PRICES[type][0]
	var third: int = PRICES[type][1]
	var invested: int = base.cost + (second if level >= 2 else 0) + (third if level >= 3 else 0)
	var lineup: Array = [base.damage, base.rate, base.range] if level == 1 else REFITS[type][level - 2]
	var result := {
		"range": lineup[2], "rate": lineup[1], "radius":2.4,
		"base_damage": lineup[0], "damage": lineup[0], "shots": 0,
		"upgrade_cost": [second, third, 0][level - 1], "refund": floori(invested * 0.65)
	}
	result.min_damage = result.damage
	result.max_damage = result.damage
	match type:
		"comb":
			result.detector = true
			result.crossings = 1 if level==3 and branch==1 else level+2
			var use:="1 heavy" if result.crossings==1 else "%d crossings"%result.crossings
			result.summary = "%s  /  %.1f m"%[use,result.range]
		"mortar":
			result.max_damage = roundi(result.damage * JAM_MULTIPLIER)
			if level>1 and branch==0:result.radius=2.7
		"sight": result.max_damage *= 2
		"flak":
			if level>1 and branch==1:result.range+=1.25
		"watch": result.summary = "Mark +30%%   /   %.2f m"%result.range
	return result

static func _in_range(a: Dictionary, b: Dictionary, radius: float) -> bool:
	# Do the comparison in scalar precision. Narrowing through Vector2
	# rounded points on a displayed decimal radius out of the firing arc.
	var dx: float = a.x - b.x
	var dz: float = a.z - b.z
	return dx * dx + dz * dz <= radius * radius + 0.000001


static func _targetable(type:String, e:Dictionary) -> bool:
	if absf(e.x)>-VISIBLE_FROM:return false
	if e.type=="kite":return type in ["repeater","flak","watch"]
	if type=="flak":return false
	if e.get("afloat",false) and type in ["winch","pitch","standpipe","sight","comb"]:return false
	return not e.burrowed or e.get("exposed",0.)>0. or type=="watch"

static func _markable(e:Dictionary) -> bool:
	return e.type in ["hauler","crawler","boss"]

static func _outranks(priority: String, candidate: Dictionary, incumbent: Dictionary) -> bool:
	# Enemies are kept in descending route order. Ties go to the leader.
	match priority:
		"last":return candidate.distance<incumbent.distance
		"strongest":return candidate.hp>incumbent.hp
		"weakest":return candidate.hp<incumbent.hp
	return false

static func _point(u:Dictionary)->Vector2:
	return Vector2(u.x,u.z)

func _open_cut(e:Dictionary)->bool:
	# A gallery has a short inspection opening beside its exit. An exposure
	# here leads directly to the open road, never through an intact roof.
	for zone in map.SOFT_ZONES:
		if e.segment>=zone.y-5 and e.segment<zone.y:return true
	return false

func _deck_shields(e:Dictionary)->bool:
	return e.get("height",0.)<.35 and rules.has_method("under_deck") and rules.under_deck(self,e)

func obscured(t: Dictionary, e: Dictionary) -> bool:
	return t.type!="watch" and e.get("spot",0.)<=0. and rules.obscured(self,t,e) and not (postings and postings.clear_sight(t,e))

func _valid(t:Dictionary,e:Dictionary)->bool:
	if not _valid_side(t,e):return false
	return not postings or not postings.specs.has(t.type) or postings.can_target(self,t,e)

# Secondary effects keep the same road, sight lines and outreach.
# A freight brake may also catch a light cab it would never weigh.
func _valid_side(t:Dictionary,e:Dictionary)->bool:
	if not _in_range(t,e,t.range):return false
	if not _targetable(t.type,e):
		if absf(e.x)>-VISIBLE_FROM:return false
		if t.type=="flak":
			if t.level!=3 or t.branch!=1 or e.type!="bike" or absf(e.weave)<.55:return false
		elif t.type!="mortar" or t.branch!=1 or t.level!=3 or not e.burrowed or not _open_cut(e):
			return false
	if t.type=="mortar":
		if _in_range(t,e,BLIND) or _deck_shields(e):return false
	elif e.type!="kite" and not map.line_clear(_point(t),_point(e)):
		return false
	if freight and not freight.can_target(self,t,e):return false
	return rules.can_target(self,t,e) and not obscured(t,e)

func _aligned(t:Dictionary,lead:Dictionary)->Dictionary:
	var origin:=_point(t)
	var dir:=origin.direction_to(_point(lead))
	var distance:=origin.distance_to(_point(lead))
	var best:=INF
	var next:={}
	for e in enemies:
		if e.id==lead.id or absf(e.get("height",0.)-lead.get("height",0.))>.8:continue
		var offset:=_point(e)-origin
		var along:=offset.dot(dir)
		if along>distance and along<best and absf(offset.cross(dir))<.5 and _valid(t,e):
			next=e
			best=along
	return next

func _specialty(t:Dictionary,e:Dictionary)->int:
	if postings and postings.specs.has(t.type):return postings.priority(t,e)
	match t.type:
		"sight":
			if e.id==t.lock:return 2
			if t.branch==1 and _aligned(t,e):return 1
		"winch":
			if t.branch==1 and t.level==3 and e.hook>=0:return 2
			return int(_markable(e) and e.marked==0)
		"rack":
			if t.branch==1 and e.warning>0:return 2
			return int(_markable(e))
		"flak":return int(e.type=="kite")
		"mortar":return int(e.burrowed)
		"watch":
			if t.branch==0 and t.level==3 and e.burrowed and _open_cut(e):return 3
			if t.branch==1 and e.hook>=0:return 2
			return int(e.id==t.lock)
	return 0

func _target(t:Dictionary,exclude:=-1,filter:="")->Dictionary:
	if t.get("detector",false):return {}
	var best:={}
	var rank:=-1
	var priority:String=t.get("priority","first")
	for e in enemies:
		if e.id==exclude:continue
		match filter:
			"ground":
				if e.type=="kite":continue
			"sky":
				if e.type!="kite":continue
			"heavy":
				if not _markable(e):continue
		if not _valid(t,e):continue
		var candidate:=int(e.type=="kite") if filter=="second" else _specialty(t,e)
		if candidate>rank or (candidate==rank and _outranks(priority,e,best)):
			best=e
			rank=candidate
	return best

func _shoot(t:Dictionary)->void:
	if t.type=="comb":return
	# Idle towers still store a pulse or reserve in empty intervals. Avoid
	# all targeting scans until the first arrival enters the simulation.
	if enemies.is_empty() and t.cooldown<=0. and t.lock<0:
		t.idle=t.get("idle",0.)+TICK
		if t.type=="rack":t.rack=3 if t.branch==0 and t.idle>.85 else 2
		return
	if t.type=="mortar" and t.branch==1 and t.cooldown<=TICK:
		for auger in enemies:
			if auger.burrowed and _in_range(t,auger,t.range):
				auger.inspected=true
	if t.type=="sight" and t.cooldown>0. and t.lock>=0:
		for e in enemies:
			if e.id!=t.lock:continue
			if not _valid(t,e):
				if t.branch==0 and _in_range(t,e,t.range) and _targetable("sight",e) and obscured(t,e) and map.line_clear(_point(t),_point(e)):
					t.mist=t.get("mist",0.)+TICK
					if t.mist<=.52:
						t.focus=mini(1,t.focus)
						break
				t.lock=-1
				t.focus=0
			break
	if t.type=="rack" and t.branch==0 and t.level==3 and t.cooldown>TICK and t.get("held",-1)>=0:
		var escort:=_target(t,t.held,"heavy")
		if escort:
			t.held=-1
			t.rack=0
			_hit(t,escort,t.damage,true,{},"reserve")
	if t.type=="rack" and t.branch==1 and t.get("reserve",false):
		# The call box listens even while the lower bank is reloading.
		for boss in enemies:
			if boss.type=="boss" and boss.warning>0 and _valid(t,boss) and boss.get("call_spent",false)==false:
				_call(t,boss)
				break
	if t.cooldown>0:
		t.cooldown-=TICK
		if t.cooldown>.000001:return
	if t.type=="winch" and t.get("winding",false) and not (t.level==3 and t.branch==1):
		return
	var target:=_target(t)
	if target.is_empty():
		t.cooldown=0.
		t.idle=t.get("idle",0.)+TICK
		if t.type=="sight" and t.branch==0 and t.lock>=0 and t.idle<.52:
			for e in enemies:
				if e.id==t.lock and _in_range(t,e,t.range) and _targetable(t.type,e) and obscured(t,e):
					t.focus=mini(1,t.focus)
					return
		if t.type=="rack":t.rack=3 if t.branch==0 and t.idle>.85 else 2
		t.focus=0
		t.lock=-1
		return
	t.angle=atan2(target.z-t.z,target.x-t.x)
	t.cooldown+=1./t.rate
	t.shots+=1
	match t.type:
		"repeater":_ratchet(t,target)
		"mortar":_blast(t,target)
		"winch":_hook(t,target)
		"sight":_focus(t,target)
		"pitch":_pitch(t,target)
		"rack":_rack(t,target)
		"flak":_flak(t,target)
		"standpipe":Crews.pulse(self,t,target)
		"watch":_watch(t,target)
		_:
			if postings and postings.specs.has(t.type):postings.fire(self,t,target)
			else:rules.fire(self,t,target)
	t.idle=0.

func _ratchet(t:Dictionary,target:Dictionary)->void:
	var split:bool=t.level==3 and t.branch==1
	var air:bool=target.type=="kite"
	var handoff:bool=t.lock>=0 and t.lock!=target.id
	var carry:bool=handoff and t.level==3 and t.branch==0 and target.jammed and t.has("last_cab") and _in_range(t.last_cab,target,3.)
	if handoff and not carry:
		t.cooldown+=.035 if air and t.branch==1 else .11
		t.focus=0
	if air and t.branch!=1:t.cooldown+=.065
	t.lock=target.id
	t.focus+=1
	# A live refit can reach Double clutch between any two shots.
	if target.jammed:
		t.last_cab={"x":target.x,"z":target.z}
	else:
		t.erase("last_cab")
	if t.branch==0 and t.focus>=3:t.cooldown*=.88
	if t.focus>=(14 if t.branch==0 else 7):
		t.cooldown+=.28
		t.focus=0
	_hit(t,target,t.damage)
	if split:
		var other:=_target(t,target.id,"second")
		if other:_hit(t,other,t.damage,true,{},"second")

func _focus(t:Dictionary,target:Dictionary)->void:
	t.mist=0.
	t.focus=mini(2,t.focus+1) if t.lock==target.id else 0
	t.lock=target.id
	var full:bool=t.focus==2 and t.level==3
	var next:=_aligned(t,target) if full and t.branch==1 else {}
	if full and t.branch==0:
		if target.type=="boss" and target.armor>1:target.armor-=1
		elif target.type!="boss" and _markable(target) and not target.armor:_slow(target,0.,.55,t)
	_hit(t,target,roundi(t.damage*(1.+.5*t.focus)))
	if next:_hit(t,next,t.damage,true,target,"through")

func _rack(t:Dictionary,target:Dictionary)->void:
	var upper:bool=t.branch==0 and t.get("idle",0.)>=.85
	var second:=_target(t,target.id,"heavy") if t.level==3 and t.branch==0 else {}
	t.rack=0
	_hit(t,target,t.damage)
	if t.branch==1:
		t.reserve=true
		t.rack=1
		if target.hp>0 and target.warning>0 and not target.get("call_spent",false):
			_call(t,target)
	elif target.hp>0:
		_hit(t,target,t.damage,true,{},"repeat")
	if second:
		_hit(t,second,t.damage,true,{},"second")
	elif t.level==3 and t.branch==0:
		t.held=target.id
		t.rack=1
	elif upper and target.hp>0 and t.level<3:
		_hit(t,target,t.damage,true,{},"reserve")

func _call(t:Dictionary,target:Dictionary):
	t.reserve=false
	t.rack=0
	target.call_spent=true
	if t.level==3 and not _interrupt_spent:
		_interrupt_spent=true
		target.warning=0.
		target.rest=6.
		target.erase("drought_line")
		target.erase("claim")
	_hit(t,target,t.damage,true,{},"notice")

func _flak(t:Dictionary,wing:Dictionary)->void:
	_hit(t,wing,t.damage)
	if wing.type!="kite":return
	var slots:=2 if t.branch==0 else 1
	var used:=[wing.id]
	for e in enemies.duplicate():
		if e.id==wing.id or e.type!="kite" or not _targetable("flak",e) or not _in_range(e,wing,2.25):continue
		_hit(t,e,t.damage,true,wing,"second")
		used.append(e.id)
		slots-=1
		if not slots:break
	if t.level==3 and t.branch==0:
		pending.append({"tower":t,"kind":"sky","time":1.15,"x":wing.x,"z":wing.z,"used":used})

func _watch(t:Dictionary,target:Dictionary)->void:
	var cross:bool=t.level==3 and t.branch==0
	if cross:
		var second:=_target(t,target.id,"ground" if target.type=="kite" else "sky")
		if second:_spot(t,second)
	_spot(t,target)
	t.lock=target.id

func _spot(t:Dictionary,e:Dictionary)->void:
	var linger:=.58
	if t.branch==1:linger=2.5 if t.level==3 else 1.5
	elif t.branch==0:linger=.97
	if linger>=e.get("spot",0.):
		e.spot=linger
		e.observer=t
	if t.branch==1 and t.level==3:
		e.roll_call=linger
		e.dispatch=t
	if e.burrowed:
		e.inspected=true
		if t.branch==0 and t.level==3 and _open_cut(e):e.exposed=.85
	_trace(t,e,{},"spot",0.)

func blast_radius(t:Dictionary,target:Dictionary)->float:
	return t.radius if map.line_clear(_point(t),_point(target)) else t.radius*.5

func _blast(t:Dictionary,e:Dictionary):
	var radius:=blast_radius(t,e)
	if radius<t.radius:t.cooldown+=.32
	if t.branch==0 and t.get("idle",0.)<.5 and t.has("plot") and _in_range(t.plot,e,1.):
		t.cooldown*=.83
	t.plot={"x":e.x,"z":e.z}
	var packet:={"tower":t,"kind":"lob","time":LOB_TIME,"x":e.x,"z":e.z,"height":e.get("height",0.),
		"radius":radius,"target":e.id,"damage":t.damage,"level":t.level,"branch":t.branch,
		"sound":e.burrowed,"jam":e.jammed}
	pending.append(packet)
	_trace(t,e,{},"lob",radius)

func _impact(p:Dictionary):
	events.append({"kind":"impact","type":p.tower.type,"x":p.x,"z":p.z,"height":p.height,"radius":p.radius})
	var t:Dictionary=p.tower
	var tail:={}
	var best:=INF
	for e in enemies.duplicate():
		if e.type=="kite" or absf(e.get("height",0.)-p.height)>.85 or not _in_range(p,e,p.radius):continue
		if p.sound:
			if e.id==p.target and _open_cut(e):
				e.exposed=1.5
				e.burrowed=false
			continue
		if not _targetable("mortar",e) or _deck_shields(e):continue
		if e.jammed and e.distance<best and _in_range(t,e,t.range):
			best=e.distance
			tail=e
		_hit(t,e,p.damage,false,{},"direct" if e.id==p.target else "")
	if p.kind=="lob" and p.jam and p.level==3 and p.branch==0 and tail:
		var after:=p.duplicate()
		after.kind="after"
		after.x=tail.x
		after.z=tail.z
		after.time=LOB_TIME
		after.target=tail.id
		pending.append(after)
		_trace(t,tail,{},"lob",p.radius)

func _delayed():
	for i in range(pending.size()-1,-1,-1):
		var p:=pending[i]
		p.time-=TICK
		if p.tower.get("sold",false):
			pending.remove_at(i)
			continue
		if p.kind=="sky":
			for e in enemies:
				if e.type=="kite" and e.id not in p.used and _in_range(p,e,1.45) and _targetable("flak",e):
					_hit(p.tower,e,p.tower.damage,true,{},"ceiling")
					p.time=0.
					break
		if p.time>.000001:continue
		pending.remove_at(i)
		if p.kind=="return":Crews.return_pulse(self,p)
		elif p.kind!="sky":_impact(p)

func _hook(t:Dictionary,target:Dictionary)->void:
	_trace(t,target,{},"",0.)
	if t.level==3 and t.branch==0 and not _markable(target) and not target.armor:
		if not Crews.displace(self,target,2.15):_slow(target,0.,.46)
	_hit(t,target,t.damage,false)

func _cable(t:Dictionary,e:Dictionary):
	# A contact refreshes only this operator's line. Other sources keep
	# their independent slow timers when this one is cut or sold.
	if _markable(e):
		var value:=2 if t.branch==0 and fitting!=2 else 1
		if value>e.marked:
			if not e.has("markers"):e.markers=[]
			for point in value-e.marked:e.markers.append(t)
			e.marked=value
	if t.get("latch",-1)!=e.id:Crews.release_line(self,t)
	t.latch=e.id
	t.line_time=1.4 if t.branch==0 else (.43 if t.branch==1 else .7)
	_slow(e,.44 if t.branch==0 else .58,t.line_time,t)
	if t.level==3 and t.branch==1 and e.hook>=0:Crews.bank_hook(self,t,e)

func _pitch(t:Dictionary,primary:Dictionary)->void:
	var reach:float=t.range
	var swing:float=(.15 if t.shots%2 else -.15) if t.branch==0 and t.level==3 else 0.
	var dir:=Vector2.from_angle(t.angle+swing)
	var min_cos:=cos(.62 if t.branch==0 else (.235 if t.branch==1 else .41))
	var clean:bool=t.level==3 and t.branch==1
	var origin:=_point(t)
	if t.branch==1:
		for w in get("wrecks"):
			var offset:=_point(w)-origin
			if w.owner<0 and offset.normalized().dot(dir)>=min_cos and absf(w.get("height",0.)-primary.get("height",0.))<.85:
				reach=minf(reach,offset.length()-(.02 if clean else .35))
	_trace(t,primary,{},"heat",maxf(0.,reach))
	events[-1].swing=swing
	for e in enemies.duplicate():
		if reach<=0. or not _in_range(t,e,reach) or not _valid(t,e) or absf(e.get("height",0.)-primary.get("height",0.))>.85:continue
		if origin.direction_to(_point(e)).dot(dir)<min_cos:continue
		var blocked:bool=e.armor>0
		_hit(t,e,t.damage,false)
		if e.hp>0 and not blocked and not Crews.wet(self,e):
			_ignite(t,e,t.branch==0 and t.level==3)
	if clean:return
	for w in get("wrecks"):
		if w.owner>=0 or w.hooked or w.get("scorched",false) or w.get("cooled",false) or Crews.wet(self,w):continue
		if absf(w.get("height",0.)-primary.get("height",0.))>.85:continue
		if reach>0. and _in_range(t,w,reach) and origin.direction_to(_point(w)).dot(dir)>=min_cos and map.line_clear(origin,_point(w)):
			w.gross=w.value
			w.value=scorched_price(w.gross)
			w.scorched=true

static func scorched_price(price:int)->int:
	return price-floori(price*.25)

func _ignite(t:Dictionary,e:Dictionary,spread:bool):
	if not e.has("burn"):
		e.ember=.6 if t.branch==0 else .4
		_burning.append(e)
	e.burn=1.75
	e.burn_damage=roundi(t.damage*.5)
	e.hot_source=t
	if spread and not e.has("radiated"):e.radiated=false

func _heat_step():
	for i in range(_burning.size()-1,-1,-1):
		var e:=_burning[i]
		e.burn-=TICK
		if e.hp<=0 or e.burn<=0. or e.get("departed",false) or e.burrowed or Crews.wet(self,e):
			e.erase("burn")
			e.erase("hot_source")
			e.erase("radiated")
			_burning.remove_at(i)
			continue
		var t:Dictionary=e.hot_source
		if e.jammed and not e.get("radiated",true):
			for other in enemies:
				if other.id==e.id or other.has("burn") or not other.jammed or not _targetable("pitch",other):continue
				if not _in_range(e,other,(e.length+other.length)*.5+.33) or absf(e.height-other.height)>.35 or Crews.wet(self,other):continue
				_ignite(t,other,false)
				e.radiated=true
				break
		e.ember-=TICK
		if e.ember<=.000001:
			e.ember+=.4
			_hit(t,e,e.burn_damage,false)

func comb_site(pos:Vector2,reach:=3.6)->Dictionary:
	return Crews.comb_site(self,pos,reach)

func _effects_step():
	if postings:postings.advance(self)
	if pending:_delayed()
	if _burning:_heat_step()

func _clear_effects():
	pending.clear()
	_burning.clear()
	_interrupt_spent=false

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
		"origin_flight":origin.get("flight",1.),"flight":enemy.get("flight",1.),
		"height":origin.get("height",0.)+origin.get("deck_rise",0.),
		"target_height":enemy.get("height",0.)+enemy.get("deck_rise",0.),
		"tx": enemy.x, "tz": enemy.z, "flying": enemy.type == "kite"
	})


func _hit(tower: Dictionary, enemy: Dictionary, damage: int, show_shot := true, source := {}, extra := "", radius := -1.0) -> void:
	if enemy.hp<=0:return
	if show_shot:
		_trace(tower,enemy,source,extra,tower.radius if radius<0. else radius)
	if enemy.armor>0:
		enemy.armor=maxi(0,enemy.armor-(4 if tower.type=="rack" else 1))
		events.append({"kind":"plate","height":enemy.get("height",0.),"x":enemy.x,"z":enemy.z})
		return
	if tower.type=="mortar":
		var splash:=not show_shot and extra!="direct" and _markable(enemy)
		if enemy.jammed:damage=roundi(damage*(1.15 if splash else JAM_MULTIPLIER))
		if tower.level==3 and tower.branch==0:_slow(enemy,.7,.4 if splash else 1.,tower)
	elif tower.type=="winch":
		_cable(tower,enemy)
	if postings:postings.assist(self,tower,enemy,damage)
	if enemy.get("spot",0.)>0.:
		# Credit the lookout with actual additional damage, excluding overkill.
		var extra_hit:=mini(maxi(0,enemy.hp-damage),roundi(damage*.3))
		enemy.observer.dealt+=extra_hit
		enemy.hp-=extra_hit
	if _has_cable(enemy):
		if enemy.get("roll_call",0.)>0.:
			_credit_rescue(enemy.dispatch,enemy)
			_release(enemy)
		elif damage>=enemy.hp:
			_credit_rescue(tower,enemy)
	tower.dealt=tower.get("dealt",0)+mini(enemy.hp,damage)
	enemy.hp-=damage
	if enemy.hp<=0:
		tower.kills=tower.get("kills",0)+1
		_kill(enemy)

static func _has_cable(e:Dictionary)->bool:
	return e.type=="scrapper" and (e.hook>=0 or e.tow>=0)

func _release(_enemy:Dictionary)->void:
	pass

func _credit_rescue(_tower:Dictionary,_enemy:Dictionary)->void:
	pass

func _kill(enemy:Dictionary)->void:
	enemies.erase(enemy)
