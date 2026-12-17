extends "res://src/rules/road.gd"
## The ferry lands 1.64 m up on piles. Only trucks with no trailer can
## pass the lift stop. The towable traffic takes the long pump road.
const MID:=26. # 26 m from the ferry mouth
const EDGE:=2.5
const RISE:=1.64
const DESCENT:=1.65
const RETURN_TIME:=1.11
const HOLD:=3.2
const FLAG:=2.
var fraction:=0.
var occupant:=-1
var loading:=-1
var held:=0.
var queued:=false
var last_call:=0
var inspected:=0
var tickets:=0
var latch:=0.
var canceled:=0
var fitted:=0

func _init():
	tower_specs.scale={"name":"Checkweigher","cost":79,"range":4.65,"damage":0,"rate":.64,
		"description":"Strip slings. Strongest also blocks workshop plates. Deals no damage."}
	paths.scale=[
		{"name":"Tare","description":"Ignore light cabs. Brake freight for 2.2 seconds.",
		 "cap_name":"Overweight","cap_description":"Stop the lift for two seconds after weighing freight."},
		{"name":"Duplicate","description":"Pay 3 extra per stopped sling or recovered tank.",
		 "cap_name":"Goods received","cap_description":"Pay 10 extra on recovery. Lost tanks pay nothing."}]

func tower_stats(_type:String,level:int,branch:int)->Dictionary:
	return {"range":[4.65,5.1,5.86][level-1],"rate":.88 if level>1 and branch==0 else .64,
		"damage":0,"base_damage":0,"min_damage":0,"max_damage":0,"shots":0,"radius":0.,
		"upgrade_cost":[62,90,0][level-1],"refund":[51,91,150][level-1]}

func build_reason(map,p:Vector2)->String:
	if map.equipment.has("free_ground"):return preload("res://src/hardstanding.gd").dock(p)
	for plot in map.sites:
		if p.is_equal_approx(plot):return ""
	return "Use a numbered quay footing"

func snap(map,p:Vector2)->Vector2:
	if map.equipment.has("free_ground"):return p
	for plot in map.sites:
		if p.distance_to(plot)<=1.26:return plot
	return p

func challenge_met(g)->bool:return inspected>=g.map.goal

func rise(e:Dictionary)->float:
	if e.id==occupant:return RISE*(1.-fraction)
	return RISE if e.distance<MID else 0.

func admit(g,e:Dictionary,next:float)->float:
	if e.id==occupant:
		# Block all movement, including a push from the inbound queue.
		if fraction<1.:return MID
		if next>=MID+EDGE+.5*e.length+.12:
			if e.get("reserve",false):latch=2.
			occupant=-1
		return next
	if e.distance>=MID:return next
	var line:float=MID-EDGE-.5*e.length-.12
	if occupant>=0 or fraction>0. or latch>0. or (loading!=-1 and loading!=e.id):
		if next>line:
			g._jam(e)
			return maxf(e.distance,line)
	elif next>line:
		loading=e.id
		if next<MID:return next
		loading=-1
		occupant=e.id
		if queued:
			held=HOLD
			queued=false
		return MID
	return next

func passenger(g)->Dictionary:
	if occupant!=-1:
		for e in g.enemies:
			if e.id==occupant:return e
	return {}

func _strip(e:Dictionary):
	if e.get("secured",false):
		e.secured=false
		e.damage=maxi(1,e.damage-2)
		inspected+=1

func _interrupt(e:Dictionary):
	e.warning=0.
	e.passed=true
	canceled+=1

func call_lift(g)->bool:
	if g.phase!="wave" or last_call==g.wave:return false
	var cab:=passenger(g)
	if cab and cab.warning>0.:
		_interrupt(cab)
	elif cab and fraction<1.:
		held=HOLD
		if cab.type=="sling":_strip(cab)
	else:
		# Do not spend the one call after the last ferry load.
		var due:=false
		for e in g.enemies:
			if e.grade==0 and e.distance<MID:due=true
		if not due and not g.dispatch().grades.substr(g._cursor).contains("0"):return false
		queued=true
	last_call=g.wave
	return true

func tool_status(g)->String:
	if held>0.:return "Brake    %.1f s"%held
	var cab:=passenger(g)
	if cab and cab.warning>0.:
		return ("Cut plates  " if last_call!=g.wave else "Fitting  ")+"%.1f s"%cab.warning
	if queued:return "Next cage held"
	if last_call==g.wave:return "Brake spent"
	return "Hold lift   3.2 s"

func step(g):
	for t in g.towers:
		if t.type=="scale":t.stroke=maxf(0.,t.get("stroke",0.)-g.TICK)
	latch=maxf(0.,latch-g.TICK)
	var cab:=passenger(g)
	if not cab:
		fraction=maxf(0.,fraction-g.TICK/RETURN_TIME)
		return
	if held>0.:
		if cab.type=="sling":_strip(cab)
		held=maxf(0.,held-g.TICK)
		return
	if fraction>=1.:return
	if cab.warning>0.:
		cab.warning=maxf(0.,cab.warning-g.TICK)
		if cab.warning<.000001:
			cab.warning=0.
			cab.armor+=12
			fitted+=1
		return
	fraction=minf(1.,fraction+g.TICK/DESCENT)
	if cab.type=="shop" and cab.halves==2 and fraction>=.5:
		fraction=.5
		cab.halves=1
		cab.warning=FLAG
		g._signal("warning",cab)
	if fraction>=.999999:
		fraction=1.
		if cab.type=="shop":cab.halves=0
		if cab.get("secured",false):cab.armor+=6

func can_target(g,t:Dictionary,e:Dictionary)->bool:
	if t.type=="scale":
		if e.type=="shop":return e.warning>0. and (g.postings!=null or t.priority=="strongest")
		if e.has("weighed"):return false
		if e.type=="sling":return e.secured and (e.distance<MID or (e.id==occupant and fraction<1.))
		return t.branch!=0 or e.type=="hauler"
	return g.line_contract>=0 or not (e.get("secured",false) and e.id==occupant and fraction<1.)

func fire(g,t:Dictionary,e:Dictionary):
	if not can_target(g,t,e):return
	e.weighed=t.id
	t.stroke=.42
	if e.type=="shop":_interrupt(e)
	elif e.type=="sling":_strip(e)
	if t.branch==1 and e.type in ["sling","hauler"]:e.ticket=10 if t.level==3 else 3
	if t.branch==0 and t.level==3 and e.type in ["sling","shop"]:e.reserve=true
	g._slow(e,g.Practice.brake(t,.23),g.Practice.duration(t,e,2.2 if t.branch==0 else 1.16),t)
	g._signal("strip",e)

func _pay(g,w:Dictionary,amount:int):
	g._earn("salvage",amount)
	g._signal("salvage",w,amount)
	var post:Dictionary=g.tower_at(w.weighed)
	if post:g._credit_salvage(post,amount)
	tickets+=amount

func kill(g,e:Dictionary,w:Dictionary):
	if not e.has("ticket"):return
	if w:
		w.ticket=e.ticket
		w.weighed=e.weighed
	# A sling sheds its ticket here, a Bowser stays on the road.
	elif g.postings:_pay(g,e,e.ticket)
	else:_pay(g,e,3)

func collect(g,w:Dictionary):
	if w.has("ticket"):_pay(g,w,w.ticket)

func remove(_g,e:Dictionary):
	if loading==e.id:loading=-1
	if occupant==e.id:
		occupant=-1
		held=0.
		if e.get("reserve",false):latch=2.

func finish_wave(_g):
	fraction=0.
	held=0.
	queued=false
	latch=0.
	occupant=-1
	loading=-1
