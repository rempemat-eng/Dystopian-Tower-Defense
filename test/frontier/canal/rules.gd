extends "res://src/rules/road.gd"
## Old rope makers work the upper bollards. One stroke per passing tractor.
const GANG:="gang"
var lifted:=0
var call_wave:=0
var calls:=0
var returned:=0
var ropes:Array=[]
var tow:={}



func setup(g)->void:
	g.loadout=["repeater","mortar","sight","winch","rack"]
	tower_specs[GANG]={"name":"Line gang","cost":78,"rate":.58,"range":5.11,"damage":0,
		"description":"Near bank only. Cuts one cart, four plates and two water at risk."}
	paths[GANG]=[
		{"name":"Slack rope","cap_name":"Last trolley","description":"Slow 1.8 s. Spare the cart one crush.",
			"cap_description":"Pin the cab at the bollards for 2.6 s."},
		{"name":"Twin sheave","cap_name":"Empty return","description":"Take both light carts with one pull.",
			"cap_description":"Bank one loose load as the trolley returns."}]

func tower_stats(_type:String,level:int,_branch:int)->Dictionary:
	return {"range":[5.11,5.55,5.81][level-1],"rate":.58,"damage":0,"base_damage":0,"min_damage":0,
		"max_damage":0,"radius":0.,"shots":0,"upgrade_cost":[56,87,0][level-1],"refund":[50,87,143][level-1]}

func build_reason(_map,p:Vector2)->String:
	if absf(p.x)<4.29:return "Transfer pit"
	if absf(p.y)>9.1:return "Lock apron"
	return ""

func challenge_met(_g)->bool:return lifted>=6

func step(g)->void:
	for e in g.enemies:
		if e.type=="chain" and not e.has("issued"):
			e.issued=true
			e.armor=8
	for i in range(ropes.size()-1,-1,-1):
		ropes[i].age+=g.TICK
		if ropes[i].age>.58:ropes.remove_at(i)
	if tow:
		tow.age+=g.TICK
		if tow.age>.86:tow={}

func can_target(g,t:Dictionary,e:Dictionary)->bool:
	if t.type!=GANG:return true
	return e.type=="chain" and e.carts>0 and not e.has("cut") and e.distance<g.map.traffic.near-3.31 and e.distance>3.

func _load(g,at:float)->Dictionary:
	var w:={"id":g._next_id,"distance":at,"grade":0,"segment":0,"value":18,"owner":-1,"hooked":false,"passed":{},"cart":true}
	g._next_id+=1
	g._position(w)
	g.wrecks.append(w)
	return w

func fire(g,t:Dictionary,e:Dictionary)->void:
	if not can_target(g,t,e):return
	var n:=mini(e.carts,2 if t.branch==1 else 1)
	e.cut=true
	if t.branch==0:
		g._slow(e,.29,1.8,t)
		if t.level==3:e.bank_hold=true
	e.carts-=n
	e.damage-=2*n
	e.armor=maxi(0,e.armor-4*n)
	lifted+=n
	for j in n:
		var distance:float=e.distance-1.76+1.71*j
		if t.branch==0:distance=maxf(.05,e.distance-2.84)
		var w:=_load(g,distance)
		if t.branch==0:w.protected=true
		ropes.append({"at":Vector2(t.x,t.z),"end":Vector2(w.x,w.z),"age":0.})

func crew_hold(_g,w:Dictionary)->String:
	return "Lock cart" if w.get("cart",false) else ""

func prize(g,tower:Dictionary={})->Dictionary:
	for w in g.wrecks:
		if tower and not g._in_range(tower,w,tower.range):continue
		if w.owner<0 and not w.hooked and w.distance<g.map.traffic.near and w.distance>g.map.traffic.near-16.:
			return w
	return {}

func _lift(g,w:Dictionary,bonus:int)->bool:
	if not w:return false
	var old:int=w.value
	w.value=mini(g.WRECK_CAP,old+bonus)
	if not g.collect(w.id):
		w.value=old
		return false
	tow={"at":Vector2(w.x,w.z),"age":0.}
	return true

func wind(g)->bool:
	if g.phase!="wave" or call_wave==g.wave:return false
	var w:=prize(g)
	if w:
		if not _lift(g,w,12):return false
	else:g.map.traffic.order=true
	call_wave=g.wave
	calls+=1
	return true

func return_stroke(g)->void:
	for t in g.towers:
		if t.type==GANG and t.branch==1 and t.level==3:
			var w:=prize(g,t)
			if w and _lift(g,w,0):
				g._credit_salvage(t,w.value)
				returned+=1
				return

func kill(g,_e:Dictionary,w:Dictionary)->void:
	if not w:return
	var line=g.map.traffic
	# A load stranded on the transfer table goes to the nearest safety siding.
	if w.distance>line.near-3.5 and w.distance<line.far+3.5:
		w.distance=line.near-4.35 if line.fraction<.5 else line.far+4.35
		g._position(w)

func remove(g,e:Dictionary)->void:
	g.map.traffic.release(g,e)

func finish_wave(g)->void:
	g.map.traffic.reset()
	ropes.clear()
	tow={}
