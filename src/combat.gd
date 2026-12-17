extends "res://src/crew_cards.gd"
const Flight=preload("res://src/flight.gd")
## Sixty ticks per second. Aim uses plan distance. Effects check road height
## and cover independently to keep the two sides of a flyover separate.
const RoadMap=preload("res://src/map.gd")
const Fan=preload("res://src/rules/fan.gd")
const Siege=preload("res://src/regional/line/siege/duty.gd")
const Crews=preload("res://src/road_crews.gd")
const Drill=preload("res://src/auger.gd")
var auger_twice:=Drill.TWICE

const CLOSE_SIGHT:=4.
var map: RoadMap
var rules: RoadMap.Rules
# Optional per-dispatch providers. Map rules retain the final say on
# visibility and special equipment, including crews visiting another stop.
var freight
var postings
# Regional contracts own their combat rules. The classic checkpoints and
# direct replay constructors use -1 and keep their original cables.
var line_contract:=-1
const Practice=preload("res://src/practice.gd")
var _issued:=false
var _practices:={}
var _training_tips:={}
var _issued_cards:={}
var _line_cards:={}
var fitting := 0
var loadout: Array = TYPES.keys()
var dust: Array[Dictionary] = []
const DUST_TIME := Fan.DUST_TIME
const DUST_RADIUS := Fan.DUST_RADIUS
const DUST_REACH := Fan.DUST_REACH
const TICK := 1.0 / 60
const VISIBLE_FROM := -RoadMap.ENTRY_LIMIT
const Aim=preload("res://src/dispatch_aim.gd")
const PRIORITIES := ["first", "last", "strongest", "weakest","smart"]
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

func train_crews(terms:Dictionary,notes:Dictionary={},tips:Dictionary={})->bool:
	if _issued or towers.size()!=1 or towers[0].level!=1:return false
	_issued=true
	_training_tips=tips.duplicate()
	for key in terms:
		var m:Dictionary=terms[key]
		var spec:=tower_spec(key).duplicate()
		_practices[key]=m
		var base:=tower_stats(key,1)
		for field in ["rate","range","damage"]:spec[field]=base[field]
		spec.practice=m
		if notes.has(key):spec.description=notes[key]
		spec.make_read_only()
		_issued_cards[key]=spec
	# Only the free watch is already on duty. All later installations go
	# through the same tower_stats() call, including post-sale replacements.
	var watch:Dictionary=towers[0]
	if _practices.has(watch.type):
		watch.merge(field_stats(watch.type,1) if watch.has("stage") else tower_stats(watch.type,1),true)
	return true

func tower_spec(type: String) -> Dictionary:
	if _issued_cards.has(type):return _issued_cards[type]
	if line_contract>=0 and LINE_HELP.has(type):
		if not _line_cards.has(type):
			var card:Dictionary=TYPES[type].duplicate()
			card.description=LINE_HELP[type]
			card.make_read_only()
			_line_cards[type]=card
		return _line_cards[type]
	if postings and postings.specs.has(type):return postings.specs[type]
	return TYPES[type] if TYPES.has(type) else rules.tower_specs.get(type, {})

func tower_paths(type: String) -> Array:
	if type=="winch" and line_contract<0:
		return [BRANCHES.winch[0],{"name":"Second drum","description":"Release trucks sooner to salvage",
			"cap_name":"Right of way","cap_description":"With reel on, slow trucks while salvaging. Beat a Picker mid-hook."}]
	if postings and postings.specs.has(type):return postings.paths[type]
	return BRANCHES[type] if BRANCHES.has(type) else rules.paths.get(type, [])

# Q and E pairs. Entries omitted here are already distinct in their home specs.
const CHOICES:={
	"repeater":[{"rate":4.65},{"range":4.8}],
	"comb":[{"damage":40},{}],
	"mortar":[{"damage":90},{"range":6.25}],
	"winch":[{"damage":26},{"rate":1.80}],
	"sight":[{"rate":1.10},{"range":8.45}],
	"pitch":[{"rate":1.98},{"range":3.95}],
	"rack":[{"damage":136},{"range":6.5}],
	"watch":[{"rate":2.65},{}],
	"standpipe":[{"damage":61},{"range":4.6}],
	"gang":[{},{"range":5.75}],
	"bell":[{},{"range":6.65}]
}

const FieldRefits=preload("res://src/field_refits.gd")

func stage_label(stage:int,branch:int)->String:
	return FieldRefits.label(stage,branch)

func field_stats(type:String,stage:int,branch:int=0)->Dictionary:
	return _trained(type,FieldRefits.panel(self,type,stage,branch))

func issue_field_tiers():
	for post in towers:
		if not post.has("stage") and post.level==1:
			post.merge(field_stats(post.type,1),true)

func tower_stats(type: String, level: int, branch := 0) -> Dictionary:
	return _trained(type,_stock_stats(type,level,branch))

func _trained(type:String,s:Dictionary)->Dictionary:
	if s.is_empty():return s
	if _practices.has(type):s=Practice.panel(s,type,_practices[type])
	if _training_tips.has(type):s.training=int(_training_tips[type])%3+1
	if s.has("stage"):
		s.summary=preload("res://src/field_perks.gd").figures(s)
	elif type in ["blade","nest"] or type in Siege.BASE:
		s.summary=("%d × %d   /   %s m"%[s.hands,s.damage,String.num(s.range,2)]) if type=="nest" else "%d hit   /   %s m"%[s.damage,String.num(s.range,2)]
	elif postings and not TYPES.has(type):
		# Visiting crews are paid for holds, calls and recoveries. They
		# have no opening hit to quote on a campaign workshop card.
		s.summary="%.2f/s   /   %s m"%[s.rate,String.num(s.range,2)]
	return s

func _stock_stats(type:String,level:int,branch:int)->Dictionary:
	var s:=_base_stats(type,level,branch)
	# First refit only. The final refit still uses the fully equipped post's
	# numbers. Keep archival orders outside the Regional Line reproducible.
	if postings and level==2 and CHOICES.has(type) and not s.is_empty():
		var tuning:Dictionary=CHOICES[type][branch]
		s.merge(tuning,true)
		if tuning.has("damage"):
			s.base_damage=s.damage
			s.min_damage=s.damage
			s.max_damage=roundi(s.damage*JAM_MULTIPLIER) if type=="mortar" else s.damage
	return s

func _base_stats(type:String,level:int,branch:int)->Dictionary:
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


static func airborne(e:Dictionary)->bool:return Flight.airborne(e)

# A target may survive in a pending event or a copy of the queue after
# the truck itself has been removed. Never spend another shot on it.
static func present(e:Dictionary)->bool:
	return e.get("hp",1)>0 and not e.get("departed",false)

static func _targetable(type:String, e:Dictionary, live:=false) -> bool:
	if absf(e.x)>-VISIBLE_FROM or not present(e):return false
	if airborne(e):return type in ["repeater","flak","watch"] or (type=="bell" and e.get("windborne",false))
	if type=="flak":return false
	if live:return type!="comb" or not (e.burrowed or e.get("afloat",false))
	if e.get("afloat",false) and type in ["winch","pitch","standpipe","sight","comb"]:return false
	return not e.burrowed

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

func _deck_shields(e:Dictionary)->bool:
	return e.get("height",0.)<.35 and rules.has_method("under_deck") and rules.under_deck(self,e)

# A sentry calls a dray for everyone. A working lamp can also find
# it beyond the sentry radius. Neither lets a shot go through a wall.
func concealed(e:Dictionary)->bool:
	if e.type!="dray" or line_contract<0:return false
	if e.get("lamp_until",0.)>e.get("age",0.):return false
	for post in towers:
		if _in_range(post,e,CLOSE_SIGHT) and map.line_clear(_point(post),_point(e)):return false
	return true

func obscured(t: Dictionary, e: Dictionary) -> bool:
	if line_contract>=0:return t.type!="watch" and concealed(e)
	return t.type!="watch" and e.get("spot",0.)<=0. and rules.obscured(self,t,e) and not (postings and postings.clear_sight(t,e))

func _valid(t:Dictionary,e:Dictionary)->bool:
	if not _valid_side(t,e):return false
	return not postings or not postings.specs.has(t.type) or postings.can_target(self,t,e)

# Secondary effects keep the same road, sight lines and outreach.
# A freight brake may also catch a light cab it would never weigh.
func _valid_side(t:Dictionary,e:Dictionary)->bool:
	if not _in_range(t,e,t.range) or t.get("sold",false):return false
	if not _targetable(t.type,e,line_contract>=0):
		if absf(e.x)>-VISIBLE_FROM or not present(e):return false
		if t.type=="nest":
			if t.level!=3 or t.branch!=0 or not airborne(e):return false
		elif t.type=="flak":
			if t.level!=3 or t.branch!=1 or e.type!="bike" or absf(e.weave)<.55:return false
		elif t.type!="mortar" or t.branch!=1 or not e.burrowed:
			return false
	if t.type=="mortar":
		var dead:float=BLIND+t.practice.get("blind",0.) if t.has("practice") else BLIND
		if _in_range(t,e,dead) or _deck_shields(e):return false
	elif not airborne(e) and not map.line_clear(_point(t),_point(e)):
		return false
	# Portable posts own their local work orders. Closed shutters, steam,
	# felt, floats and lift cabins no longer revoke otherwise valid shots.
	if line_contract>=0 and postings:return not obscured(t,e)
	if freight and not freight.can_target(self,t,e):return false
	return rules.can_target(self,t,e) and not obscured(t,e)

# A dedicated second target follows the same rule as a first target.
# Splash and automatic strips still act on every actual contact.
func _can_assign(t:Dictionary,e:Dictionary)->bool:
	return _valid(t,e) and (not pending or Aim.remaining(self,e)>0)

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
		if along>distance and along<best and absf(offset.cross(dir))<.5 and _can_assign(t,e):
			next=e
			best=along
	return next

func _specialty(t:Dictionary,e:Dictionary)->int:
	if t.has("practice") and t.practice.has("prefer") and Practice.matches(e,t.practice.prefer):return 4
	if postings and postings.specs.has(t.type):return postings.priority(t,e)
	match t.type:
		"sight":
			if e.id==t.lock:return 2
			if t.branch==1 and _aligned(t,e):return 1
		"winch":
			if line_contract>=0:return 0
			if t.branch==1 and t.level==3 and e.hook>=0:return 2
			return int(_markable(e) and e.marked==0)
		"rack":
			if t.branch==1 and e.warning>0:return 2
			return int(_markable(e))
		"flak":return int(airborne(e))
		"mortar":return int(e.burrowed)
		"watch":
			if t.branch==1 and e.hook>=0:return 2
			return int(e.id==t.lock)
	return 0

func _target(t:Dictionary,exclude:=-1,filter:="")->Dictionary:
	if t.get("detector",false):return {}
	var best:={}
	var rank:=-INF
	var priority:String="smart" if line_contract>=0 and t.type=="winch" else t.get("priority","smart")
	var smart:=priority=="smart" and filter!="second"
	for e in enemies:
		if e.id==exclude:continue
		match filter:
			"ground":
				if airborne(e):continue
			"sky":
				if not airborne(e):continue
			"heavy":
				if not _markable(e):continue
		if not _can_assign(t,e):continue
		# A charging toll cab takes precedence for smart direct fire.
		# Keep real reach, sight, dead zones and player overrides intact.
		if smart and e.get("presented",false) and e.warning>0 and t.type in ["repeater","mortar","sight","rack"]:return e
		var candidate:=Aim.score(self,t,e) if smart else float(int(airborne(e)) if filter=="second" else _specialty(t,e))
		if smart and t.has("practice") and t.practice.has("prefer") and Practice.matches(e,t.practice.prefer):candidate+=2e7
		if candidate>rank or (candidate==rank and (Aim.breaks_tie(e,best) if smart else _outranks(priority,e,best))):
			best=e
			rank=candidate
	return best

static func ratchet_burst(branch:int,practice:Dictionary)->int:
	return (14 if branch==0 else 7)+practice.get("burst",0)

static func swap_delay(branch:int,air:bool,practice:Dictionary)->float:
	return (.035 if air and branch==1 else .11)*practice.get("change",1.)+practice.get("pause",0.)

const REPEAT_RELOAD:=.83
const SUSTAINED_RELOAD:=.88
func _shoot(t:Dictionary)->void:
	if t.type=="comb" or t.get("sold",false):return
	if t.type in Siege.BASE:
		Siege.step(self,t)
		return
	if t.type in ["nest","blade"]:
		preload("res://src/regional/line/extra_watch.gd").step(self,t)
		return
	# Idle towers still store a pulse or reserve in empty intervals. Avoid
	# all targeting scans until the first arrival enters the simulation.
	if enemies.is_empty() and t.cooldown<=0. and t.lock<0:
		t.idle=t.get("idle",0.)+TICK
		if t.type=="rack":t.rack=3 if t.branch==0 and t.idle>.85 else 2
		return
	if line_contract<0 and t.type=="mortar" and t.branch==1 and t.cooldown<=TICK:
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
			if boss.type=="boss" and boss.warning>0 and _can_assign(t,boss) and _reserve_ready(t,boss):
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
	var rate:float=t.rate
	if t.has("practice") and t.practice.has("cadence"):
		rate*=Practice.factor(t.practice,t.practice.cadence,target)
	if t.has("practice") and t.practice.has("after_lull") and t.idle>=2.:rate*=1.45
	if line_contract>=0 and dust and t.type!="watch" and not (t.type=="sight" and t.branch==0) and Fan.obscured(self,t,target):
		rate*=.75
	t.cooldown+=1./rate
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
			# One mechanical cue per release, even on two-cab refits.
			events.append({"kind":"act","type":t.type,"x":t.x,"z":t.z,"tower_id":t.id,"target_id":target.id,"height":0.,
				"tx":target.x,"tz":target.z,"target_height":target.get("height",0.)+target.get("deck_rise",0.),
				"flying":airborne(target),"flight":target.get("flight",1.)})
			if target.get("sightline",0.):events.back().cab_point=RoadMap.anchor(target)
			if postings and postings.specs.has(t.type):postings.fire(self,t,target)
			else:rules.fire(self,t,target)
	t.idle=0.

func _ratchet(t:Dictionary,target:Dictionary)->void:
	var split:bool=t.level==3 and t.branch==1
	var air:bool=airborne(target)
	var handoff:bool=t.lock>=0 and t.lock!=target.id
	var carry:bool=handoff and t.level==3 and t.branch==0 and target.jammed and t.has("last_cab") and _in_range(t.last_cab,target,3.)
	var m:Dictionary=t.get("practice",Practice.STOCK)
	if handoff and not carry:
		t.cooldown+=swap_delay(t.branch,air,m)
		t.focus=0
	if air and t.branch!=1:t.cooldown+=.065
	t.lock=target.id
	t.focus+=1
	# A live refit can reach Double clutch between any two shots.
	if target.jammed:
		t.last_cab={"x":target.x,"z":target.z}
	else:
		t.erase("last_cab")
	if t.branch==0 and t.focus>=3:t.cooldown*=SUSTAINED_RELOAD
	var power:int=t.damage
	if m.has("opening"):
		if t.focus==1:power=roundi(power*m.opening)
		elif t.focus>=3:power=roundi(power*m.steady)
	if t.focus>=ratchet_burst(t.branch,m):
		t.cooldown+=.28
		t.focus=0
	_hit(t,target,power)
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
	var power:float=t.damage*(1.+.5*t.focus)
	if t.has("practice"):
		if t.practice.has("fresh"):t.cooldown/=1.25 if t.focus==0 else .85
		if t.practice.has("focus"):power*=t.practice.focus[t.focus]
	_hit(t,target,roundi(power))
	if next:_hit(t,next,t.damage,true,target,"through")

func _rack(t:Dictionary,target:Dictionary)->void:
	var upper:bool=t.branch==0 and t.get("idle",0.)>=.85
	var second:=_target(t,target.id,"heavy") if t.level==3 and t.branch==0 else {}
	t.rack=0
	_hit(t,target,t.damage)
	if t.branch==1:
		t.reserve=true
		t.rack=1
		if target.type=="boss" and target.hp>0 and target.warning>0 and _reserve_ready(t,target):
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

func _reserve_ready(t:Dictionary,target:Dictionary)->bool:
	# A half-built call box must not use up another rack's interruption.
	return not target.get("call_spent",false) or (t.level==3 and not _interrupt_spent)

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

# Historic pre-Line orders used an airburst's radius to pick up a
# second wing beyond the gun circle. Preserve those archived outcomes.
func _flak_contact(t:Dictionary,e:Dictionary)->bool:
	return _can_assign(t,e) if line_contract>=0 else _targetable("flak",e)

func _flak(t:Dictionary,wing:Dictionary)->void:
	var m:Dictionary=t.get("practice",Practice.STOCK)
	_hit(t,wing,roundi(t.damage*m.get("primary",1.)))
	if not airborne(wing):return
	var slots:int=(2 if t.branch==0 else 1)+m.get("slots",0)-int(m.has("single"))
	var used:=[wing.id]
	var alone:=true
	for e in enemies.duplicate():
		if not slots and not (alone and m.has("lone")):break
		if e.id==wing.id or not airborne(e) or not _in_range(e,wing,m.get("flock",2.25)):continue
		if not _flak_contact(t,e):continue
		alone=false
		if not slots:break
		_hit(t,e,roundi(t.damage*m.get("secondary",1.)),true,wing,"second")
		used.append(e.id)
		slots-=1
	if m.has("lone"):t.cooldown/=1.30 if alone else .8
	if t.level==3 and t.branch==0:
		pending.append({"tower":t,"kind":"sky","time":1.15,"x":wing.x,"z":wing.z,"used":used})

func _watch(t:Dictionary,target:Dictionary)->void:
	var cross:bool=t.level==3 and t.branch==0
	if cross:
		var second:=_target(t,target.id,"ground" if airborne(target) else "sky")
		if second:
			_spot(t,second)
			events.back().mate=true
	_spot(t,target)
	t.lock=target.id

func _spot(t:Dictionary,e:Dictionary)->void:
	var linger:=.58
	if t.branch==1:linger=2.5 if t.level==3 else 1.5
	elif t.branch==0:linger=.97
	if t.has("practice"):linger+=t.practice.get("linger",0.)
	# Another crew's longer damage mark cannot suppress a lamp reveal.
	if line_contract>=0:
		if e.get("lamp_until",0.)<=e.get("age",0.)+linger:
			e.lamp_until=e.get("age",0.)+linger
			e.lamp=t
		if e.type=="dray":e.concealed=false
	if linger>=e.get("spot",0.):
		e.spot=linger
		e.observer=t
	if t.branch==1 and t.level==3:
		e.roll_call=linger
		e.dispatch=t
	_trace(t,e,{},"spot",0.)

func blast_radius(t:Dictionary,target:Dictionary)->float:
	if t.has("practice") and t.practice.has("open"):return t.radius
	return t.radius if map.line_clear(_point(t),_point(target)) else t.radius*.5

func _blast(t:Dictionary,e:Dictionary):
	var radius:=blast_radius(t,e)
	if radius<t.radius or (t.has("practice") and t.practice.has("open") and not map.line_clear(_point(t),_point(e))):t.cooldown+=.32
	if t.branch==0 and t.get("idle",0.)<.5 and t.has("plot") and _in_range(t.plot,e,1.):
		t.cooldown*=REPEAT_RELOAD
	var lead:=Aim.point(self,e,LOB_TIME) if t.get("priority","smart")=="smart" and (line_contract>=0 or not e.burrowed) else _point(e)
	var delta:=lead-_point(t)
	if delta.length()>t.range:lead=_point(t)+delta.limit_length(t.range)
	t.angle=_point(t).angle_to_point(lead)
	t.plot={"x":lead.x,"z":lead.y}
	var packet:={"tower":t,"kind":"lob","time":LOB_TIME,"x":lead.x,"z":lead.y,"height":e.get("height",0.),
		"radius":radius,"target":e.id,"damage":t.damage,"level":t.level,"branch":t.branch,
		"sound":e.burrowed and line_contract<0,"jam":e.jammed}
	pending.append(packet)
	_trace(t,e,{},"lob",radius)
	events.back().erase("cab_point") # The ground marker belongs to the predicted landing point.
	events.back().tx=lead.x
	events.back().tz=lead.y

# Refitting during a shell's flight changes the next shell. Damage,
# slow, shield bypass and forecast all use the rig that sent this one.
# The shooter itself stays live for sale cancellation and damage credit.
static func shell_kit(p:Dictionary)->Dictionary:
	var t:Dictionary=p.tower
	if p.get("level",t.get("level",1))==t.get("level",1) and p.get("branch",t.get("branch",-1))==t.get("branch",-1):return t
	var terms:=t.duplicate()
	terms.level=p.level
	terms.branch=p.branch
	return terms

func _impact(p:Dictionary):
	events.append({"kind":"impact","type":p.tower.type,"x":p.x,"z":p.z,"height":p.height,"radius":p.radius})
	var t:Dictionary=p.tower
	var kit:=shell_kit(p)
	var tail:={}
	var best:=INF
	for e in enemies.duplicate():
		if not present(e) or airborne(e) or absf(e.get("height",0.)-p.height)>.85 or not _in_range(p,e,p.radius) or _deck_shields(e):continue
		if p.sound:
			# A listening round is aimed at one vibration. No reveal
			# or splash damage for a second drill under the same shell.
			if e.id==p.target:
				_hit(t,e,roundi(p.damage*(1.25 if p.level==3 and e.burrowed else 1.)),false,{},"direct",-1.,kit)
			continue
		if not _targetable("mortar",e,line_contract>=0):continue
		if e.jammed and e.distance<best and _in_range(t,e,t.range):
			best=e.distance
			tail=e
		if line_contract>=0 and p.level==3 and p.branch==1 and e.burrowed:
			e.drill_echo=1.25
		var damage:int=p.damage
		if t.has("practice"):
			damage=roundi(damage*t.practice.get("primary" if e.id==p.target else "secondary",1.))
		_hit(t,e,damage,false,{},"direct" if e.id==p.target else "",-1.,kit)
	if p.kind=="lob" and p.jam and p.level==3 and p.branch==0 and tail:
		var after:=p.duplicate()
		after.kind="after"
		after.x=tail.x
		after.z=tail.z
		after.time=LOB_TIME
		after.target=tail.id
		pending.append(after)
		_trace(t,tail,{},"lob",p.radius)
		events.back().erase("cab_point")

func _delayed():
	for i in range(pending.size()-1,-1,-1):
		var p:=pending[i]
		p.time-=TICK
		if p.tower.get("sold",false):
			pending.remove_at(i)
			continue
		if p.kind=="sky":
			for e in enemies:
				if airborne(e) and e.id not in p.used and _in_range(p,e,1.45) and _flak_contact(p.tower,e):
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
	t.line_time=Practice.duration(t,e,1.4 if t.branch==0 else (.43 if t.branch==1 else .7))
	var drag:=.44 if t.branch==0 else .58
	if t.has("practice"):drag+=t.practice.get("drag",0.)
	_slow(e,drag,t.line_time,t)
	if t.level==3 and t.branch==1:
		if line_contract>=0:
			# Right of way catches the Picker's cab. The broken tow drops
			# at its real position, still open to passing trucks.
			if _has_cable(e):
				_credit_rescue(t,e)
				_release(e)
		elif e.hook>=0:Crews.bank_hook(self,t,e)

func _pitch(t:Dictionary,primary:Dictionary)->void:
	var reach:float=t.range
	var swing:float=(.15 if t.shots%2 else -.15) if t.branch==0 and t.level==3 else 0.
	var dir:=Vector2.from_angle(t.angle+swing)
	var m:Dictionary=t.get("practice",Practice.STOCK)
	var arc:=.62 if t.branch==0 else (.235 if t.branch==1 else .41)
	arc*=m.get("sweep",1.)
	if primary.jammed and m.has("packed"):arc*=1.15
	var min_cos:=cos(arc)
	var clean:bool=t.level==3 and t.branch==1
	var origin:=_point(t)
	if t.branch==1:
		for w in get("wrecks"):
			var offset:=_point(w)-origin
			if w.owner<0 and offset.normalized().dot(dir)>=min_cos and absf(w.get("height",0.)-primary.get("height",0.))<.85:
				reach=minf(reach,offset.length()-(.02 if clean else .35))
	_trace(t,primary,{},"heat",maxf(0.,reach))
	events[-1].swing=swing
	events[-1].spread=arc
	for e in enemies.duplicate():
		if reach<=0. or not _in_range(t,e,reach) or not _valid(t,e) or absf(e.get("height",0.)-primary.get("height",0.))>.85:continue
		if origin.direction_to(_point(e)).dot(dir)<min_cos:continue
		var blocked:bool=e.armor>0
		_hit(t,e,roundi(t.damage*m.get("direct",1.)),false)
		if e.hp>0 and not blocked and not e.burrowed and not Crews.wet(self,e):
			_ignite(t,e,t.branch==0 and t.level==3)
	if clean or m.has("clean"):return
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
	e.burn=t.practice.get("burn",1.75) if t.has("practice") else 1.75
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
	if airborne(enemy):
		return
	if enemy.get("screen",false) and factor<1. and seconds>0. and source and source.get("type","")!="mortar":
		enemy.screen_open=true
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
		"jump": not source.is_empty(), "origin_flying": airborne(origin),
		"origin_flight":origin.get("flight",1.),"flight":enemy.get("flight",1.),
		"height":origin.get("height",0.)+origin.get("deck_rise",0.),
		"target_height":enemy.get("height",0.)+enemy.get("deck_rise",0.),
		"tx": enemy.x, "tz": enemy.z, "flying": airborne(enemy)
	})
	# A monitor or replay reads the legal combat coordinates. Only the
	# rendered copy follows the vehicle's slight sideways movement.
	if enemy.get("sightline",0.):events.back().cab_point=RoadMap.anchor(enemy)
	if source.get("sightline",0.):events.back().source_point=RoadMap.anchor(source)
	if tower.type=="repeater" and extra=="second":events.back().mate=true


# Felt, raised floats and the drill plate all use the same shield.
# The benefit never stacks. Ordinary breakaway plates still absorb a hit.
static func guarded(e:Dictionary)->bool:
	return e.get("shielded",false) or e.get("cover",0.)>0. or e.get("burrowed",false)

static func screened(job:String,vehicle:String)->bool:
	return job in ["repeater","nest"] if vehicle=="hauler" else job in ["mortar","sight","rack"]

static func protected_core(e:Dictionary)->bool:
	return e.get("screen",false) and not e.get("screen_open",false) and e.get("spot",0.)<=0.

func guarded_hit(t:Dictionary,e:Dictionary,hit:int,projected_hp:=-1)->int:
	if line_contract<0:return hit
	# Late traffic carries armoured tanks and dispatch riders.
	# Outer panels take ordinary fire, the reinforced inner shell needs
	# a hit from the right weapon. A mark or brake opens it to any hit.
	if protected_core(e) and screened(t.type,e.type) and e.get("screen_hit",t.type)==t.type:
		# Protect only the core, even if one shell crosses the seam.
		var hp:int=e.hp if projected_hp<0 else projected_hp
		var bare:=maxi(0,hp-ceili(e.max_hp*.25))
		if hit>bare:hit=bare+1
	if not guarded(e):return hit
	if e.get("burrowed",false) and t.type=="mortar" and t.branch==1:
		return roundi(hit*1.25) if t.level==3 else hit
	if e.get("drill_echo",0.)>0. and e.burrowed:return hit
	return ceili(hit*.5)

func _hit(tower: Dictionary, enemy: Dictionary, damage: int, show_shot := true, source := {}, extra := "", radius := -1.0, fired := {}) -> void:
	if not present(enemy):return
	if line_contract<0 and enemy.get("burrowed",false) and not (tower.type=="mortar" and tower.branch==1):return
	var kit:=tower if fired.is_empty() else fired
	var previous:int=enemy.hp
	if enemy.get("fences",0)>0 and tower.type=="mortar":
		enemy.fences-=1
		enemy.fold_time=enemy.age
		events.append({"kind":"plate","height":enemy.get("height",0.),"x":enemy.x,"z":enemy.z})
		return
	if show_shot:
		_trace(tower,enemy,source,extra,tower.radius if radius<0. else radius)
	if enemy.armor>0:
		var strip:=4 if tower.type=="rack" else 1
		if tower.has("practice"):strip=tower.practice.get("strip",strip)
		enemy.armor=maxi(0,enemy.armor-strip)
		events.append({"kind":"plate","height":enemy.get("height",0.),"x":enemy.x,"z":enemy.z})
		return
	if tower.type=="mortar":
		var splash:=not show_shot and extra!="direct" and _markable(enemy)
		if enemy.jammed:damage=roundi(damage*(1.15 if splash else JAM_MULTIPLIER))
		if kit.level==3 and kit.branch==0:_slow(enemy,.7,.4 if splash else 1.,tower)
	elif tower.type=="winch":
		_cable(tower,enemy)
	if tower.has("practice") and tower.practice.has("victim"):
		damage=roundi(damage*Practice.factor(tower.practice,tower.practice.victim,enemy))
	if enemy.get("screen",false) and not enemy.get("screen_open",false):
		if not screened(tower.type,enemy.type) or enemy.get("spot",0.)>0. or enemy.get("screen_hit",tower.type)!=tower.type:
			enemy.screen_open=true
		else:enemy.screen_hit=tower.type
	damage=guarded_hit(kit,enemy,damage)
	if postings:postings.assist(self,tower,enemy,damage)
	var seam:=0
	if enemy.get("machine","")=="mainhead" and enemy.stage<2:
		seam=ceili(enemy.max_hp*(2.-enemy.stage)/3.)
		damage=mini(damage,maxi(0,enemy.hp-seam))
	if enemy.get("spot",0.)>0.:
		# Credit the lookout with actual additional damage, excluding overkill.
		var source_post:Dictionary=enemy.observer
		var extra_rate:=Practice.mark(source_post,enemy)
		# A separate strip may last longer than a lamp sighting. Pay
		# only the strongest mark, only while the beam is in effect.
		if line_contract>=0 and (enemy.type=="dray" or enemy.get("cover",0.)>0.) and enemy.get("lamp_until",0.)>enemy.get("age",0.):
			var lamp:Dictionary=enemy.get("lamp",{})
			if lamp and extra_rate<.4:
				source_post=lamp
				extra_rate=maxf(.4,Practice.mark(lamp,enemy))
		var extra_hit:=mini(maxi(0,enemy.hp-damage-seam),roundi(damage*extra_rate))
		source_post.dealt+=extra_hit
		enemy.hp-=extra_hit
	if _has_cable(enemy):
		if enemy.get("roll_call",0.)>0.:
			_credit_rescue(enemy.dispatch,enemy)
			_release(enemy)
		elif damage>=enemy.hp:
			_credit_rescue(tower,enemy)
	tower.dealt=tower.get("dealt",0)+mini(enemy.hp,damage)
	enemy.hp-=damage
	if seam>0 and enemy.hp<=seam:
		enemy.stage+=1
		enemy.split=enemy.age
		enemy.length-=2.724
		enemy.distance+=1.362
		call("_position",enemy)
		events.append({"kind":"plate","height":enemy.get("height",0.),"x":enemy.x,"z":enemy.z})
	if enemy.type=="crawler":Drill.struck(self,enemy,previous)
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
