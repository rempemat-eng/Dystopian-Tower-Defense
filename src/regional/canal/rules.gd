extends "res://src/rules/road.gd"
## Old rope makers work the upper bollards. One stroke per passing tractor.
const GANG:="gang"
# Centre advances by half the severed drawbar span. Neither front axle nor
# bumper moves on a cut, and the next queued truck sees the remaining mass.
const SPAN:=1.69
const OPEN:=5.44
const CAB:=OPEN-2.*SPAN
# The pump control and both cable drops are surveyed with the poles.
# The third segment runs down the riser, outside the live highway.
const FEED:=[Vector2(-24.84,-2.277),Vector2(-21.,-2.439),Vector2(-19.4,-7.897)]
const PANEL:=Vector2(-24.777,-3.711)
const STORE:=Vector2(-20.113,-8.392)
const FENCES:=[[Vector2(-12.1,3.38),Vector2(-11.8,8.14)],[Vector2(12.618,8.18),Vector2(12.511,11.266)]]
# The two air decks share the road portals. Keep their landings clear for
# the glider winch and leave the full carriageway free beneath the steel.
const DECK:=2.82
const LAUNCH:=Rect2(-30.64,4.76,5.08,4.12)
const RECOVERY:=Rect2(21.86,-10.04,3.54,3.89)
static func posts(bed:Rect2)->Array[Vector2]:
	var result:Array[Vector2]=[]
	for x:float in [bed.position.x+.38,bed.end.x-.38]:
		for z:float in [bed.position.y,bed.end.y]:
			result.append(Vector2(x,z))
	return result

var lifted:=0
var call_wave:=0
var calls:=0
var returned:=0
var ropes:Array=[]
var tow:={}

func setup(g)->void:
	g.loadout=["repeater","mortar","sight","winch","rack"]
	tower_specs[GANG]={"name":"Line gang","cost":78,"rate":.58,"range":5.11,"damage":0,
		"description":"West only. Drops a tractor cart and saves 2 water. Ignores trucks."}
	paths[GANG]=[
		{"name":"Slack rope","cap_name":"Last trolley","description":"Slow the truck and save its cart once.",
			"cap_description":"Hold the truck at the bollards for longer."},
		{"name":"Twin sheave","cap_name":"Empty return","description":"Take both light carts with one pull.",
			"cap_description":"Bank one loose load as the trolley returns."}]

func tower_stats(_type:String,level:int,_branch:int)->Dictionary:
	return {"range":[5.11,5.55,5.81][level-1],"rate":.58,"damage":0,"base_damage":0,"min_damage":0,
		"max_damage":0,"radius":0.,"shots":0,"upgrade_cost":[56,87,0][level-1],"refund":[50,87,143][level-1]}

func build_reason(_map,p:Vector2)->String:
	for bed:Rect2 in [LAUNCH,RECOVERY]:
		if bed.grow(1.17).has_point(p):return "Glider strip"
	if absf(p.x)<4.29:return "Transfer pit"
	if absf(p.y)>9.1:return "Lock apron"
	if p.x>=23.94 and absf(p.y+8.05)<2.09:return "Unloading apron"
	for i in range(1,FEED.size()):
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p,FEED[i-1],FEED[i]))<1.34:return "Pan feeder overhead"
	if p.distance_to(PANEL)<1.36 or p.distance_to(STORE)<1.53:return "Pump controls"
	for rail in FENCES:
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p,rail[0],rail[1]))<1.03:return "Lock fence"
	return ""

func challenge_met(g)->bool:return lifted>=g.map.goal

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

func working_shore(map,p:Vector2,reach:float=-1.)->bool:
	if p.x>=0:return false
	if reach<0.:reach=tower_specs[GANG].range
	# A west-bank plot must see a dry, actionable piece of the approach.
	for i in range(0,map.traffic.opening,2):
		var at:=Geometry2D.get_closest_point_to_segment(p,map.road[i],map.road[i+2])
		if at.x< -24. or at.x> -3.31 or p.distance_to(at)>reach:continue
		if map.line_clear(p,at):return true
	return false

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
	var front:float=e.distance+e.length*.5
	e.cut=true
	if t.has("practice") and t.practice.has("brake"):g._slow(e,0.,.6,t)
	if t.branch==0:
		g._slow(e,.29,1.8,t)
		if t.level==3:e.bank_hold=true
	e.carts-=n
	e.length=OPEN-SPAN*n
	e.distance=front-e.length*.5
	g._position(e)
	e.damage=maxi(1,e.damage-2*n)
	e.armor=maxi(0,e.armor-4*n)
	lifted+=n
	for j in n:
		var distance:float=front-OPEN+SPAN*(.5+j)
		var w:=_load(g,distance)
		w.tail=j==0
		if t.branch==1:w.value=11
		if t.branch==0:
			w.protected=true
			w.value=23
		if t.has("practice"):w.value+=t.practice.get("cart",0)
		_west_load(g,w)
		ropes.append({"post":t.id,"load":w.id,"age":0.})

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
	if not g.collect(w.id,false):
		w.value=old
		return false
	tow={"id":w.id,"at":Vector2(w.x,w.z),"age":0.,"cart":w.get("cart",false)}
	return true

# No speculative empty crossings. Time the loaded stroke, unloading
# and empty return separately, including an accelerated dredger tow.
func _deck_status(g)->String:
	var deck=g.map.traffic
	if deck.held>0.:return "Shore brake  %.1f s"%(ceilf(deck.held*10.)/10.)
	if deck.taking<0:
		if deck.fraction>0.:return "West in  %.1f s"%(ceilf(deck.fraction*deck.EMPTY_TIME*10.)/10.)
		return "Table ready  /  %.1f s crossing"%deck.LOADED_TIME
	if deck.fraction>=1.:return "Table unloading"
	for cab in g.enemies:
		if cab.id!=deck.taking:continue
		if cab.distance<deck.near:return "Boarding  /  West bank"
		var seconds:float=(1.-deck.fraction)*(1.02 if cab.get("clutched",false) else deck.LOADED_TIME)
		return "East in  %.1f s"%(ceilf(seconds*10.)/10.)
	return "Table returning"

func tool_status(g)->String:
	if g.line_contract>=0:return _deck_status(g)
	if g.map.traffic.held>0.:return "Brake • %.1f s"%g.map.traffic.held
	if g.map.traffic.order:return "Hold next trolley"
	if call_wave==g.wave:return "Capstan spent"
	if prize(g):return "Haul load • +12"
	return "Hold trolley • 3.5 s"

func wind(g)->bool:
	if g.line_contract>=0:return false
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

# The first west-side recovery each wave still earns the capstan
# allowance. Stamp the price on that one load while it is on the road
# so waiting for a jam can actually cost the player the marked scrap.
func _west_load(g,w:Dictionary):
	if g.line_contract<0 or call_wave==g.wave:return
	var gap:float=g.map.traffic.near-w.distance
	if gap<=0. or gap>=16.:return
	w.value=mini(g.WRECK_CAP,w.value+12)
	call_wave=g.wave

func kill(g,_e:Dictionary,w:Dictionary)->void:
	if not w:return
	var line=g.map.traffic
	# A load stranded on the transfer table goes to the nearest safety siding.
	if w.distance>line.near-3.5 and w.distance<line.far+3.5:
		w.distance=line.near-4.35 if line.fraction<.5 else line.far+4.35
		g._position(w)
	_west_load(g,w)

func remove(g,e:Dictionary)->void:
	g.map.traffic.release(g,e)

func finish_wave(g)->void:
	g.map.traffic.reset()
	ropes.clear()
	tow={}

# The dredger snags one abandoned load in the last stretch of towpath.
# The skipper can use the jammed rope to drive the transfer in 1.02 s.
# A click, capstan or automatic recovery breaks its claim. Wash does too.
func _reachable(g,e:Dictionary,w:Dictionary)->bool:
	if not w or w.hooked or w.owner!=-1:return false
	var gap:float=w.distance-e.distance
	if gap<1.98 or gap>8.2:return false
	if w.distance<g.map.traffic.near-16. or w.distance>=g.map.traffic.near:return false
	for other in g.enemies:
		if other.type!="kite" and other.distance>e.distance and other.distance<w.distance:return false
	return true

func windup(g,e:Dictionary)->bool:
	if e.attempted or e.distance>=g.map.traffic.near-5.4:return false
	for w in g.wrecks:
		if not _reachable(g,e,w):continue
		e.attempted=true
		e.claim=w.id
		return true
	return false

func collect(g,w:Dictionary)->void:
	for e in g.enemies:
		if e.type=="boss" and e.get("claim",-1)==w.id:
			e.erase("claim")
			e.warning=0.
			e.rest=3.

func resolve(g,e:Dictionary)->bool:
	var w:Dictionary=g._wreck(e.get("claim",-1))
	e.erase("claim")
	if _reachable(g,e,w):
		g.wrecks.erase(w)
		g.pickups.stolen+=1
		g._signal("theft",w,w.value)
		e.clutched=true
	return true
