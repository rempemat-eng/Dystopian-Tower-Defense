extends "res://src/rules/road.gd"
## Keep one roll of felt in the drying house. The other two rows share
## the open louvres. Every work order belongs to a vehicle or a bell.
const WINDOWS:=[Vector3(-14.,5.5,-3.12),Vector3(-11.1,5.,2.46),Vector3(-14.6,5.7,-9.14)]
const TRANSFER:=4.2
const RESET:=8.
const PATCH:=1.92
var automatic:=false
var open:=0
var lock:=0.
var saved:=0
var patches:=0
var signals:=0
var handoffs:=0
var alarm:=0.
var latest:=""
var warning:=0.
var turns:=0
var denied:=0
var press_approach:=false
var wrapped:=0

func _init():
	tower_specs.bell={"name":"Shift bell","cost":61,"damage":0,"range":5.7,"rate":1.3,
		"description":"Call a cab through closed blinds for one nearby crew. Needs a partner."}
	paths.bell=[
		{"name":"Day porter","description":"Hold a cab through the next blind.",
		 "cap_name":"Hand stamp","cap_description":"Pass one call to the following cab."},
		{"name":"Night porter","description":"Call out a hovering balloon for a partner.",
		 "cap_name":"Knock off","cap_description":"Stop a repair once every eight seconds."}]

func tower_stats(_kind:String,level:int,_branch:int)->Dictionary:
	return {"rate":1.3,"damage":0,"base_damage":0,"range":[5.7,6.4,6.8][level-1],
		"shots":0,"upgrade_cost":[54,83,0][level-1],"refund":[39,74,128][level-1]}

func build_reason(_map,p:Vector2)->String:
	if p.x>15.04 and p.y>7.96:return "Evaporation pond"
	if p.x> -24.21 and p.x< -20.4 and p.y>7.:return "Leave the pulper entrance clear"
	if p.x>20.86 and p.y< -.43:return "Leave the loading court clear"
	if p.y< -11. and p.x<17.:return "Sandstone cut"
	if p.x>18.07 and p.y< -10.47:return "Mill boundary fence"
	for w in WINDOWS:
		# The drive housing is wider at the head of the blind. Preserve
		# the open island alongside the central roller spans.
		var gap:=2.66 if p.x<w.x+.6 else 2.55
		if p.x>w.x-1.6 and p.x<w.y+1.05 and absf(p.y-w.z)<gap:return "Leave the shutters clear"
	return ""

func commission_cycle(_g):
	automatic=true
	open=0
	lock=TRANSFER

func tool_status(_g)->String:
	return "Blinds   /   %s to %s   %.1f s"%["Court" if open else "Returns","Returns" if open else "Court",ceilf(lock*10.)/10.]

func transfer()->bool:
	if automatic or lock>0.:return false
	open=1-open
	lock=TRANSFER
	return true

static func bay(e:Dictionary)->int:
	for i in WINDOWS.size():
		var w:Vector3=WINDOWS[i]
		if e.x>=w.x and e.x<=w.y and absf(e.z-w.z)<1.64:return i
	return -1

func closed(e:Dictionary)->bool:
	if e.has("concealed"):return e.concealed
	if e.get("windborne",false):return false
	if e.type=="dray" and (e.get("stripped",false) or e.get("rinsed",false)):return false
	return e.get("wrapped",false) or e.grade!=open and bay(e)>=0

func can_target(_g,t:Dictionary,e:Dictionary)->bool:
	if _g.line_contract>=0:return not _g.obscured(t,e)
	if t.type=="bell":
		if e.type=="dray" and closed(e):return false
		return e.get("called",0.)<=0.
	if not closed(e) or e.get("called",0.)>0. and e.get("partner",-1)==t.id:return true
	# A tarped dray disappears into the handling line entirely.
	# Other traffic is still exposed to a post on its own side.
	if e.type=="dray":return false
	var index:=bay(e)
	var shutter:float=WINDOWS[index].z+(1.55 if index==2 else -1.55)
	return (t.z-shutter)*(e.z-shutter)>=0.

func _admit(_g,t:Dictionary,e:Dictionary,partner:int,copy:bool):
	e.partner=partner
	e.called=.84
	e.porter=t.id
	e.keep_through=t.branch==0 and t.level>1
	e.stamp=not copy and t.branch==0 and t.level==3
	if e.keep_through:e.called=2.72
	if t.has("practice"):e.called=_g.Practice.duration(t,e,e.called)
	signals+=1
	t.sounded=.43
	if copy:handoffs+=1

func fire(g,t:Dictionary,e:Dictionary):
	var partner:=-1
	var distance:=INF
	for post in g.towers:
		if post.type in ["bell","comb"]:continue
		var gap:float=g._point(t).distance_to(g._point(post))
		if gap>t.range or gap>=distance:continue
		if g._point(e).distance_to(g._point(post))>post.range+2.5:continue
		partner=post.id
		distance=gap
	if partner>0:_admit(g,t,e,partner,false)

func _call_forward(g,e:Dictionary):
	if not e.get("stamp",false):return
	e.stamp=false
	var bell:Dictionary=g.tower_at(e.porter)
	if not bell or not g.tower_at(e.partner):return
	var best:Dictionary={}
	var gap:=4.8
	for cab in g.enemies:
		var ahead:float=e.distance-cab.distance
		if cab.grade!=e.grade or ahead<=0. or ahead>=gap or cab.get("called",0.)>0.:continue
		best=cab
		gap=ahead
	if best:_admit(g,bell,best,e.partner,true)

func _order(msg:String):
	latest=msg
	warning=1.64

func _close(v:Dictionary,h:Dictionary):
	v.used=true
	v.service_left=0.
	for member in [v,h]:
		if member:
			member.working=false
			member.warning=0.

func _repair(g,v:Dictionary):
	if v.get("used",false):return
	var lead:Dictionary={}
	for e in g.enemies:
		if e.type!="hauler" or e.grade!=v.grade or e.distance<=v.distance:continue
		if e.id==v.get("fix",-1):
			lead=e
			break
		if v.get("fix",-1)>=0 or e.get("working",false) or e.hp>e.max_hp*.87:continue
		if e.distance-v.distance>3.21 or e.get("patched",false):continue
		lead=e
		break
	if v.get("fix",-1)<0:
		if not lead or g._wet(lead):return
		v.fix=lead.id
		v.service_left=PATCH
		for member in [v,lead]:
			member.working=true
			member.warning=.01
	if not lead or g._wet(lead):
		_close(v,lead)
		saved+=1
		return
	for t in g.towers:
		if t.type!="bell" or t.branch!=1 or not g._in_range(t,v,t.range):continue
		alarm=.12
		if v.get("called",0.)<=0. and not v.get("reported",false):
			fire(g,t,v)
			v.reported=true
		if t.level==3 and t.get("reset",0.)<=0.:
			_close(v,lead)
			t.reset=RESET
			t.sounded=.65
			saved+=1
			_order("Knock off interrupted the repair")
			return
	v.service_left-=g.TICK
	if v.service_left<=.00001:
		_close(v,lead)
		lead.patched=true
		lead.hp=mini(lead.max_hp,lead.hp+roundi(lead.max_hp*.34))
		patches+=1
		_order("Bowser patched   /   stop the balloon sooner")

func step(g):
	lock=maxf(0.,lock-g.TICK)
	if lock<.000001:
		lock=0.
		if automatic:
			open=1-open
			lock=TRANSFER
	alarm=maxf(0.,alarm-g.TICK)
	warning=maxf(0.,warning-g.TICK)
	press_approach=false
	for t in g.towers:
		if t.type=="bell":
			t.reset=maxf(0.,t.get("reset",0.)-g.TICK)
			if t.reset<.000001:t.reset=0.
			t.sounded=maxf(0.,t.get("sounded",0.)-g.TICK)
	for e in g.enemies:
		if e.get("called",0.)>0.:
			e.called=maxf(0.,e.called-g.TICK)
			if e.called<.000001:e.called=0.
			if e.called==0.:_call_forward(g,e)
		if e.type=="service":_repair(g,e)
		if e.type=="press" and not e.get("turned",false):
			# The roller has one fresh pack. The Board can only load it
			# inside the first closed drying bay it passes.
			if e.x>=-25. and e.x<=5.7:press_approach=true
			if e.grade!=open and bay(e)>=0:
				e.turned=true
				e.armor=4
				turns+=1
				press_approach=false
				_order("Fresh felt on the press   /   Break four layers before the cab")
			elif e.x>5.7:
				e.turned=true
				denied+=1
				_order("Press past the loading bay   /   No spare felt")

func _docket(g,e:Dictionary,here:int,covered:bool):
	# A closed row can send out an unidentified load. A glimpse through
	# an open blind registers it for the other crews for that pass.
	if e.get("stripped",false):
		e.unseen=false
		e.wrapped=false
		return
	var prior:int=e.get("bay",-1)
	# Washing the canvas makes the cab visible immediately in this row.
	# A later blind can cover it again. Only the Rag picker strips it for good.
	var wet:bool=g._wet(e)
	e.rinsed=here>=0 and (wet or (prior==here and e.get("rinsed",false)))
	var identified:bool=wet or e.distance>=g.map.merge or e.get("called",0.)>0.
	if here>=0:
		if prior!=here:e.unseen=true
		if not covered:
			e.unseen=false
			e.wrapped=false
	elif prior>=0 and e.get("unseen",false) and not identified:
		e.wrapped=true
		wrapped+=1
		_order("Canvas drawn   /   Catch the dray at the next open blind or junction")
	if identified:
		e.unseen=false
		e.wrapped=false

func after_move(g):
	if g.line_contract>=0:
		for e in g.enemies:
			if e.type=="dray":e.concealed=g.concealed(e)
		return
	for e in g.enemies:
		var here:=-1 if e.get("windborne",false) else bay(e)
		var covered:bool=here>=0 and e.grade!=open
		if covered and (not e.get("covered",false) or here!=e.get("bay",-1)) and e.get("called",0.)>0.:
			if e.get("keep_through",false):e.keep_through=false
			else:
				e.called=0.
				_call_forward(g,e)
		if e.type=="dray":_docket(g,e,here,covered)
		e.bay=here
		e.covered=covered

func remove(g,e:Dictionary):
	if e.get("working",false):
		for cab in g.enemies:
			if e.type=="service" and e.get("fix",-1)==cab.id:_close(e,cab)
			if cab.type=="service" and cab.get("fix",-1)==e.id:_close(cab,e)
		saved+=1
		_order("Repair stopped")
	if e.get("called",0.)>0.:_call_forward(g,e)

func finish_wave(g):
	lock=0.
	if automatic:commission_cycle(g)
	press_approach=false
	warning=0.
	alarm=0.
	for t in g.towers:
		if t.type=="bell":
			t.reset=0.
			t.sounded=0.

func challenge_met(g)->bool:return saved>=g.map.goal
