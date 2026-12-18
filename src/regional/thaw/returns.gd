extends "res://src/rules/road.gd"
## A timed diverter alternates warm road surfaces. A Service van may
## open both vents. Its timer does not interrupt the underlying cycle.
const PONDS:=[Vector2(5.,-4.9),Vector2(-6.,4.7)]
const CHANGE:=4.6
const RUN:=1.8
const THRUST:=1.17
const PURGE:=2.2
const WARM:=3.2
var hot:=0
var surge:=0.
var lock:=0.
var thaw:=false
var stopped:=0
var purges:=0
var melted:=0
var clears:=0
var checks:=0
var diverted:=0
var tickets:=0
var past_boiler:=false

func _init():
	tower_specs.condenser={"name":"Condenser","cost":69,"damage":0,"range":6.2,"rate":.84,
		"description":"Clear steam around one cab. Pair with a crew that can stop it."}
	paths.condenser=[
		{"name":"Rain barrel","description":"Rinse one cab for longer and brake it.",
		"cap_name":"Backwash","cap_description":"Spend a full tank to stop the next valve in reach."},
		{"name":"Cold return","description":"Brake an entire knot of cabs behind a jam.",
		"cap_name":"Drip tray","cap_description":"Earn 12 scrap for pulling a hooked load here."}]

func tower_stats(_kind:String,level:int,branch:int)->Dictionary:
	return {"range":[6.2,6.65,7.05][level-1],"damage":0,"base_damage":0,"rate":1.05 if branch==1 else .84,
		"shots":0,"radius":0.,"upgrade_cost":[57,83,0][level-1],"refund":[44,81,135][level-1]}

func build_reason(_map,p:Vector2)->String:
	if p.x< -24.21 and absf(p.y+8.66)<2.79:return "Keep the railhead arch clear"
	if p.x>22.75 and p.y>=-1. and p.y<8.5:return "Keep the loading hoses clear"
	for at in PONDS:
		if ((p-at)/Vector2(5.2,3.1)).length()<=1.:return "Keep clear of the hot return"
	if p.x>=-13. and p.x<16. and p.y>=7.:return "Reserved for the thaw lane"
	return ""

func commission_cycle(_g):
	hot=0
	lock=CHANGE

func tool_status(_g)->String:
	if surge>0.:return "Both vents  %.1f s"%(ceilf(surge*10.)/10.)
	return "Steam   /   %s to %s   %.1f s"%["South" if hot else "North","North" if hot else "South",ceilf(lock*10.)/10.]

func divert(g)->bool:
	if g.line_contract>=0 or lock>0. or g.phase not in ["build","wave"]:return false
	hot=1-hot
	lock=CHANGE if g.phase=="wave" else 0.
	diverted+=1
	return true

static func bank(e:Dictionary)->int:
	if e.x>=-1. and e.z<1.:return 0
	if e.x< -1. and e.z> -1.:return 1
	return -1

func fogged(e:Dictionary)->bool:
	var n:=bank(e)
	return n>=0 and (n==hot or surge>0.) and e.get("rinse",0.)<=0.

func obscured(g,t:Dictionary,e:Dictionary)->bool:
	return g.line_contract<0 and t.type not in ["condenser","mortar","comb"] and fogged(e) and not g._wet(e)

func can_target(_g,t:Dictionary,e:Dictionary)->bool:
	if t.type!="condenser":return true
	return fogged(e) or (t.branch==1 and e.jammed and e.get("rinse",0.)<=0.)

func fire(g,t:Dictionary,e:Dictionary):
	t.stroke=.45
	t.marks+=1
	t.water=minf(1.,t.get("water",0.)+.34)
	e.rinse=g.Practice.duration(t,e,3.25 if t.branch==0 else 1.95)
	g._signal("strip",e)
	clears+=1
	if t.branch==0:g._slow(e,.58,1.32,t)
	elif t.branch==1 and e.jammed:
		for cab in g.enemies:
			if e.distance>=cab.distance and e.distance-cab.distance<4.4:
				g._slow(cab,.53,1.35,t)
				cab.rinse=maxf(cab.get("rinse",0.),g.Practice.duration(t,cab,1.95))

func drip(g,w:Dictionary):
	if g.postings:return # Regional Line pays once on a rinsed wreck
	for t in g.towers:
		if t.type=="condenser" and t.level==3 and t.branch==1 and g._in_range(t,w,t.range):
			g._earn("salvage",12)
			t.salvage+=12
			t.stroke=.45
			g.events.back().value+=12
			tickets+=1
			return

func _stop(e:Dictionary):
	e.working=false
	e.used=true
	e.valve=0.
	e.warning=0.
	if e.type=="flush":stopped+=1

func spill_ready(g)->bool:
	return not g.challenge and g.spell_ready("spill")

func warning_text(g)->String:
	var lead:={}
	var spent:=false
	for e in g.enemies:
		if e.type=="boiler" and e.get("used",false):spent=true
		if not e.get("working",false):continue
		if lead.is_empty() or e.type=="boiler" or (lead.type!="boiler" and e.valve<lead.valve):lead=e
	if lead.is_empty():
		if spent and not thaw:return "The south lane stayed frozen. Stop the boiler before it reaches the oil tanks."
		if past_boiler and not thaw:return "The boiler is off the road. Keep the remaining cabs away from the tanks."
		return ""
	var job:="Boiler opening the fast lane" if lead.type=="boiler" else "Van opening the return"
	var call:="Stop the cab"
	if g.phase=="wave" and spill_ready(g) and g.map.spill_site(g._point(lead)):
		call="Stop it or wash the cab with B"
	return "%s   /   %.1f s   /   %s"%[job,lead.valve,call]

func worker(g,e:Dictionary):
	if e.get("used",false):return
	var van:bool=e.type=="flush"
	# Crews stop beside the north pond and on the return straight.
	# Only water reaching the cab interrupts the job.
	var stop:int=g.map.equipment.service_stops[0 if van else 1]
	if e.distance<g.map.distances[stop]:return
	if not e.get("working",false):
		e.working=true
		e.valve=PURGE if van else WARM
		e.warning_seconds=e.valve
	if g._wet(e):
		_stop(e)
		return
	for t in g.towers:
		if t.type!="condenser" or t.level<3 or t.branch!=0 or t.get("water",0.)<1.:continue
		# A full tank may interrupt even a recently rinsed worker, but
		# the discharge must still clear the same obstruction as a rinse.
		# The rinse rule itself (fogged and unrinsed only) does not apply.
		if t.get("sold",false) or not g._in_range(t,e,t.range):continue
		if not g.map.line_clear(g._point(t),g._point(e)):continue
		t.stroke=.45
		t.water=0.
		_stop(e)
		checks+=1
		g._signal("strip",e)
		return
	e.valve=maxf(0.,e.valve-g.TICK)
	e.warning=e.valve
	if e.valve<=.000001:
		e.valve=0.
		e.working=false
		e.warning=0.
		e.used=true
		if van:
			surge=maxf(6.4,surge)
			purges+=1
		else:
			thaw=true
			melted+=1
			surge=9.
		g._signal("rush",e)

# A short run on first entering each active bank. No stacking if
# a van opens both vents, no speed left behind by a rinse or a thaw.
func _warm_enter(g,e:Dictionary):
	var n:=bank(e)
	if e.has("cold_speed"):
		e.speed=e.cold_speed
		e.erase("cold_speed")
	e.steam_time=maxf(0.,e.get("steam_time",0.)-g.TICK)
	if n<0 or g._wet(e) or e.get("rinse",0.)>0. or e.get("gritted",false) or e.get("working",false):
		e.steam_time=0.
		return
	if fogged(e) and e.get("hot_bank",-1)!=n:
		e.hot_bank=n
		e.steam_time=RUN
	# Ice runners have their own gear ratio at the ski rig.
	if e.type!="sled" and e.steam_time>.000001:
		e.cold_speed=e.speed
		e.speed*=THRUST

func step(g):
	lock=maxf(0.,lock-g.TICK)
	if lock<.000001:
		lock=0.
		if g.line_contract>=0:
			hot=1-hot
			lock=CHANGE
	surge=maxf(0.,surge-g.TICK)
	for t in g.towers:
		if t.type=="condenser":t.stroke=maxf(0.,t.get("stroke",0.)-g.TICK)
	for e in g.enemies:
		if e.get("rinse",0.)>0.:e.rinse=maxf(0.,e.rinse-g.TICK)
		if e.type in ["flush","boiler"]:worker(g,e)
		if g.line_contract>=0:_warm_enter(g,e)
		if thaw and e.type=="bike" and e.segment>=17*18 and e.weave<=0.:
			var lane:=side(e)
			if lane>.01:e.weave=move_toward(e.weave,-1.62*lane,11.*g.TICK)
			e.speed=lerpf(4.3,6.95,lane)

static func side(e:Dictionary)->float:
	if e.segment<17*18:return 0.
	return smoothstep(-12.,-8.,e.x)*(1.-smoothstep(11.,15.,e.x))

func rider_lane(g,e:Dictionary)->float:
	if thaw and e.segment>=17*18 and e.weave<=0.:return -lerpf(1.03,1.62,side(e))
	return g.map.shoulder

func shoulder_clear(_g,e:Dictionary)->bool:
	return e.segment<17*18

func kill(_g,e:Dictionary,_wreck:Dictionary):
	if e.type=="flush" and not e.get("used",false):stopped+=1

func remove(_g,e:Dictionary):
	if e.type=="boiler":past_boiler=true

func finish_wave(g):
	past_boiler=false
	surge=0.
	lock=0.
	if g.line_contract>=0:commission_cycle(g)
	thaw=false

func challenge_met(g)->bool:return stopped>=g.map.goal
