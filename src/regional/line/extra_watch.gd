extends RefCounted
const Flight=preload("res://src/flight.gd")
## Commissioned on the Regional Line only. One simulation clock per hand.
## Timers belong to the installed post and survive a mid-wave refit.
const BASE:={
	"blade":{"name":"Blade crew","cost":116,"range":3.36,"damage":92,"rate":.68},
	"nest":{"name":"Gun nest","cost":96,"range":4.58,"damage":7,"rate":2.83}}
const HELP:={
	"blade":"Wind up at the verge. Cut three plates or hit one cab. Misses aircraft.",
	"nest":"Three hands track separate light vehicles. Fire bounces off plate."}
const REFITS:={
	"blade":[
		{"name":"Twin kerf","description":"Take five plates from one truck.","cap_name":"Through cut","cap_description":"If the last plate comes off, deal the full hit as well."},
		{"name":"Long bar","description":"Reaches farther and drops faster.","cap_name":"Back stroke","cap_description":"Clip one nearby ground cab for half damage on the return."}],
	"nest":[
		{"name":"Fourth chair","description":"Watch four different cabs at once.","cap_name":"Full gallery","cap_description":"Five hands. Spare hands can cover aircraft."},
		{"name":"Long shift","description":"Keep three seats. Harder, slower hits.","cap_name":"Night relief","cap_description":"Every third hit per seat can knock off one plate."}]}
const PRICES:={"nest":[81,118],"blade":[93,141]}
const WIND:=.53
const BLADE_HITS:=[92,138,186,109,148]
const NEST_HITS:=[7,10,14,18,26]

static func terms(job:String,level:int,branch:int)->Dictionary:
	var nest:=job=="nest"
	var q:=branch==0
	var index:=0 if level==1 else level-1+(0 if q else 2)
	var charge:Array=PRICES[job]
	var cost:int=BASE[job].cost
	for i in level-1:cost+=charge[i]
	var damage:int=(NEST_HITS if nest else BLADE_HITS)[index]
	var s:={"range":BASE[job].range,"rate":BASE[job].rate,"radius":0.,
		"base_damage":damage,"damage":damage,"shots":0,"min_damage":damage,"max_damage":damage,
		"upgrade_cost":charge[level-1] if level<3 else 0,"refund":floori(cost*.65)}
	if nest:
		s.hands=2+level if q else 3
		if index>=3:s.rate=2.21
		if level==3:s.range+=.29
	else:
		s.wind=WIND if index<3 else .34
		if index>=3:s.range+=.55
		s.teeth=5 if index in [1,2] else 3
	return s

static func step(g,t:Dictionary):
	if t.type=="nest":_nest(g,t)
	else:_blade(g,t)

static func _blade(g,t:Dictionary):
	t.cooldown=maxf(0.,t.cooldown-g.TICK)
	if t.cooldown>0.:return
	if t.lock<0:
		var next:Dictionary=g._target(t)
		if not next:return
		t.lock=next.id
		t.drop=t.wind
		t.wind_span=t.wind
		t.angle=atan2(next.z-t.z,next.x-t.x)
		t.throw=minf(g._point(next).distance_to(g._point(t)),t.range)
		return
	var victim:={}
	for e in g.enemies:
		if e.id==t.lock:
			victim=e
			break
	if victim:
		t.angle=atan2(victim.z-t.z,victim.x-t.x)
		t.throw=minf(g._point(victim).distance_to(g._point(t)),t.range)
	t.drop-=g.TICK
	if t.drop>.00001:return
	t.lock=-1
	t.cooldown=maxf(.31,1./t.rate-t.wind_span)
	t.drop=0.
	if not victim or not g._can_assign(t,victim):return
	t.shots+=1
	var centre:Vector2=g._point(victim)
	var id:int=victim.id
	var prior:int=victim.armor
	if prior:
		victim.armor=maxi(0,prior-t.teeth)
		g.events.append({"kind":"plate","height":victim.get("height",0.),"x":victim.x,"z":victim.z})
	g._trace(t,victim,{},"drop",0.)
	if not prior or (not victim.armor and t.level==3 and t.branch==0):
		g._hit(t,victim,t.damage,false)
	if t.level==3 and t.branch==1:
		var closest:=1.44
		var other:={}
		for cab in g.enemies:
			if cab.id==id or not g._can_assign(t,cab):continue
			var d:float=g._point(cab).distance_squared_to(centre)
			if d<closest:
				closest=d
				other=cab
		if other:g._hit(t,other,roundi(t.damage*.5),true,{},"sweep")

const Rank=preload("res://src/regional/line/nest_aim.gd")

# Shared by the painted profile, short flash, and the field tracer.
static func silhouette(heavy:bool)->float:
	return .501 if heavy else .439

static func seat(k:int,n:int)->Vector3:
	return Rank.seat(k,n)

static func _nest(g,t:Dictionary):
	if not t.has("chairs"):t.chairs=[]
	var chairs:Array=t.chairs
	while chairs.size()<t.hands:
		var i:=chairs.size()
		chairs.append({"lock":-1,"rest":.084*i,"yaw":TAU*i/t.hands+.236,"fired":0,"pulse":0.})
	# Lease a different cab to every ready hand. A lone survivor can
	# take the entire burst. Resolve each hit before assigning the next.
	var options:=[]
	var nearest:float=(t.range+3.2)*(t.range+3.2)
	t.incoming=Vector3.INF
	for e in g.enemies:
		if g._can_assign(t,e):options.append(e)
		# Look beyond the firing line during quiet spells. This visual
		# cue never claims an enemy or permits a shot out of range.
		var bearing:=Vector2(e.x-t.x,e.z-t.z)
		var d:=bearing.length_squared()
		if d>=t.range*t.range and d<nearest:
			nearest=d
			t.incoming=Rank.raised(Rank.contact(e,g.airborne(e),t),g.airborne(e))
	var claimed:={}
	t.cooldown=0.
	t.lock=-1
	for i in chairs.size():
		var hand:Dictionary=chairs[i]
		hand.rest=maxf(0.,hand.rest-g.TICK)
		hand.pulse=maxf(0.,hand.pulse-g.TICK)
		var picked:={}
		for e in options:
			if e.hp<=0 or (options.size()>1 and claimed.has(e.id)):continue
			if not picked:picked=e
			elif t.priority=="smart":
				if e.hp<picked.hp or (e.hp==picked.hp and g.Aim.breaks_tie(e,picked)):picked=e
			elif g._outranks(t.priority,e,picked):picked=e
		if not picked:
			hand.lock=-1
			continue
		hand.lock=picked.id
		claimed[hand.lock]=true
		hand.air=g.airborne(picked)
		hand.aim=Rank.contact(picked,hand.air,t)
		var offset:=seat(i,t.hands)
		hand.yaw=atan2(picked.z-t.z-offset.z,picked.x-t.x-offset.x)
		if t.lock<0:
			t.lock=hand.lock
			t.angle=hand.yaw
		if hand.rest<=.00001:
			hand.rest=1./t.rate
			hand.pulse=hand.rest
			hand.fired+=1
			t.shots+=1
			g._trace(t,picked,{},"seat",0.)
			g.events.back().seat=i
			g.events.back().hands=t.hands
			# A seat may acquire its next cab before the after-flash.
			# Keep the point of contact fixed for this release.
			hand.released=hand.aim
			hand.air_release=hand.air
			g.events.back().cab_point=Vector2(t.x+hand.aim.x,t.z+hand.aim.z)
			g.events.back().target_height=hand.aim.y-(Rank.Map.glider_height(picked.get("flight",1.)) if hand.air else 0.)
			if picked.armor<=0 or (t.branch==1 and t.level==3 and hand.fired%3==0):
				g._hit(t,picked,t.damage,false)
		t.cooldown=maxf(t.cooldown,hand.rest)
