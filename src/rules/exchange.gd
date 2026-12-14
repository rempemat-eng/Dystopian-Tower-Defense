extends "res://src/rules/road.gd"
## Eleven concrete islands on a salt bed. A passing chassis closes the
## detector once, regardless of braking, rebuilds or the number of ticks.
const Recovery=preload("res://src/rules/recovery.gd")
const AXLE={"name":"Axle counter","cost":110,"range":4.35,"damage":74,"rate":1.,
	"accent":Color("57df9c"),"through":true,"tip":"Count","hint":"Every third crossing",
	"description":"Every third ground arrival pulses the whole pad. Misses buried traffic and Gliders."}
const BRANCHES=[
	{"name":"Double treadle","description":"Heavy axles count twice.",
	"cap_name":"Weigh ticket","cap_description":"Strip up to four plates before each hit."},
	{"name":"Return line","description":"Pulse runs back 3 m.",
	"cap_name":"Track circuit","cap_description":"Buried Augers now count and take the pulse."}
]
var closed:=Vector2.INF
var rebuilds:=0
var last_lift:=0

func setup(g)->void:
	if g.restriction=="pad":closed=g.map.sites[1]
	tower_specs.axle=AXLE
	paths.axle=BRANCHES
	if g.mode==2:
		for i in range(5,g.waves.size()):g.waves[i].scale*=g.map.equipment.late_hp

func tower_stats(_type:String,level:int,_branch:int)->Dictionary:
	var i:=level-1
	var reach:float=[4.35,4.8,5.15][i]
	var hit:int=[74,125,196][i]
	return {"range":reach,"rate":1.,"radius":reach,"base_damage":hit,"damage":hit,"max_damage":hit,"min_damage":hit,
		"summary":"%d pulse   /   %.2f m"%[hit,reach],"upgrade_cost":[105,155,0][i],
		"refund":floori([110,215,370][i]*.65),"detector":true}

func snap(map,point:Vector2)->Vector2:
	for pad in map.sites:
		if point.distance_squared_to(pad)<=1.44*1.44:return pad
	return point

func build_reason(map,point:Vector2)->String:
	if point==closed:return "Pad 02 closed for maintenance"
	return "" if point in map.sites else "Choose an open concrete pad"

func tool_status(g)->String:
	return "SPENT" if last_lift==g.wave else ("READY" if g.phase=="wave" else "ON CALL")

func bank(g,id:int)->bool:
	if g.phase!="wave" or g.wave==last_lift:return false
	var w:Dictionary=g._wreck(id)
	if w.is_empty() or w.owner>=0 or w.hooked or not can_collect(g,w):return false
	var old:int=w.value
	w.value=g.WRECK_CAP
	if not g.collect(id):
		w.value=old
		return false
	last_lift=g.wave
	g._signal("crane",w,w.value)
	return true

func can_collect(g,w:Dictionary)->bool:
	return not Recovery.reserved(g,w)

func challenge_met(game)->bool:
	return rebuilds<=game.map.equipment.rebuild_limit

func encode(_g)->Dictionary:
	# The crane is recharged and the detector lamps go dark at the bell.
	return {"rebuilds":rebuilds}

func decode(g,state:Dictionary)->bool:
	var n=state.get("rebuilds",0)
	if typeof(n) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(n) or n<0 or n!=g.pickups.rebuilt or n!=int(n):return false
	rebuilds=int(n)
	return true

func step(g)->void:
	g.map.traffic.tick(g)
	rebuilds+=Recovery.step(g)

func remove(g,e:Dictionary)->void:
	Recovery.remove(g,e)

func finish_wave(g)->void:
	g.map.traffic.reset()
	for t in g.towers:
		if t.type=="axle":t.ticks=0

static func senses(t:Dictionary,e:Dictionary)->bool:
	return e.type!="kite" and (not e.burrowed or (t.branch==1 and t.level==3))

func after_move(g)->void:
	for t in g.towers:
		if t.type!="axle":continue
		# Take a snapshot of crossings before a discharge removes any driver.
		var entered:=[]
		for e in g.enemies:
			if not senses(t,e) or not g._in_range(t,e,t.range):continue
			if not e.has("counted"):e.counted={}
			if e.counted.has(t.id):continue
			e.counted[t.id]=true
			if t.get("armed",false):entered.append(e)
		t.armed=true
		for e in entered:
			var credit:=2 if t.branch==0 and e.type in g.HEAVIES else 1
			t.ticks=t.get("ticks",0)+credit
			if t.ticks>=3:
				t.ticks-=3
				pulse(g,t,e.distance)

func pulse(g,t:Dictionary,at:float)->void:
	t.shots=t.get("shots",0)+1
	var links:=[]
	for e in g.enemies.duplicate():
		if not senses(t,e):continue
		var echo:bool=t.branch==1 and e.distance<=at and e.distance>=at-3.
		if not echo and not g._in_range(t,e,t.range):continue
		if t.level==3 and t.branch==0:e.armor=maxi(0,e.armor-4)
		links.append(Vector2(e.x,e.z))
		g._hit(t,e,t.damage,false)
	g._signal("pulse",t,t.level)
	g.events.back().links=links
	g.events.back().branch=t.branch


func windup(g,e:Dictionary)->bool:
	var reach:=14.
	e.erase("claim")
	for w in g.wrecks:
		var gap:float=w.distance-e.distance
		if w.owner<0 and not w.hooked and gap>1.5 and gap<=reach:
			e.claim=w.id
			reach=gap
	return e.has("claim")


func resolve(g,e:Dictionary)->bool:
	if e.get("machine","")!="jack":return false
	var w:Dictionary=g._wreck(e.get("claim",-1))
	e.erase("claim")
	if w and w.owner<0 and not w.hooked:
		g.wrecks.erase(w)
		g.pickups.stolen+=1
		g._signal("theft",w,w.value)
		e.armor+=8
	return true
