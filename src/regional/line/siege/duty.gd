extends RefCounted
## Extra line posts. The workshop issues them only for a commissioned loadout.
## Store movement on the post, so pausing, rendering and retry cannot advance
## a shot or award a second hit during a return stroke.
const Road=preload("res://src/road_crews.gd")
const BASE:={
	"bore":{"name":"Bore gun","cost":154,"range":5.85,"damage":67,"rate":.61},
	"ball":{"name":"Wrecking ball","cost":148,"range":2.56,"damage":51,"rate":.44},
	"ferry_hand":{"name":"Quay runner","cost":123,"range":4.95,"damage":32,"rate":1.94}}
const HELP:={
	"bore":"Drive a shaft through a line of cabs. Misses aircraft and buried drills.",
	"ball":"Shove a queue. The next cab takes half damage.",
	"ferry_hand":"Cover two bends. Reload on the cable, fire on landing."}
const REFITS:={
	"bore":[
		{"name":"Long throw","description":"Longer, slower shot.","cap_name":"Deep seam","cap_description":"Carry the shot through five cabs."},
		{"name":"Double track","description":"Two short lines.","cap_name":"Crosscut","cap_description":"Hit three cabs in each line."}],
	"ball":[
		{"name":"Tooth drum","description":"Hit harder but shove a shorter distance.","cap_name":"Split seam","cap_description":"Break two plates on the lead cab in one swing."},
		{"name":"Long reach","description":"Reach farther and catch a third cab.","cap_name":"Chain gang","cap_description":"Pass the shove down four cabs. Hit each for half damage."}],
	"ferry_hand":[
		{"name":"Quick sling","description":"A lighter cradle crosses faster.","cap_name":"First ashore","cap_description":"Fire a double load on arrival."},
		{"name":"Landing party","description":"A second hand loads heavier shot. Slower crossing.","cap_name":"Buck and ball","cap_description":"Half the blast also hits a second cab at this landing."}]}
const PRICES:={"bore":[113,144],"ball":[108,136],"ferry_hand":[92,122]}
const SWING:=.67
const PARKED:=1.70
const END:=1.14

static func terms(job:String,level:int,branch:int)->Dictionary:
	var q:=level>1 and branch==0
	var wide:=level>1 and branch==1
	var cap:=level==3
	var i:=0 if level==1 else level-1+(2 if wide else 0)
	var cost:int=BASE[job].cost
	for n in level-1:cost+=PRICES[job][n]
	var s:={"range":BASE[job].range,"radius":0.,"rate":BASE[job].rate,"shots":0,
		"upgrade_cost":PRICES[job][level-1] if level<3 else 0,"refund":floori(cost*.65)}
	if job=="ball":
		s.damage=[51,83,112,65,77][i]
		s.force=1.04 if q else (1.96 if cap else 1.75)
		s.cabs=level+1 if wide else 2
		if wide:s.range=3.05
	elif job=="bore":
		s.damage=[67,99,132,78,92][i]
		s.rate=[.61,.53,.56,.64,.72][i]
		s.range=[5.85,6.65,7.15,5.85,6.05][i]
		s.lines=2 if wide else 1
		s.pierce=[3,4,5,2,3][i]
	else:
		s.damage=[32,37,43,50,62][i]
		s.arrival_double=q and cap
		s.cross=[1.37,.87,.72,1.72,1.60][i]
		if wide:s.rate=1.69
	s.base_damage=s.damage
	s.min_damage=s.damage
	s.max_damage=s.damage*(2 if job=="ferry_hand" and q and cap else 1)
	return s

static func can_target(g,t:Dictionary,e:Dictionary)->bool:
	if g.airborne(e) or e.burrowed:return false
	if t.type=="bore":
		return not e.get("afloat",false)
	if t.type=="ball":
		return not e.has("tank") and not e.get("afloat",false) and e.get("height",0.)<=.35
	return true

# Search for a quay with room for both shore frames. Prefer two different
# traffic faces, otherwise run the cable along the road between two corners.
static func alignment(ground,at:Vector2)->float:
	var best:=-INF
	var bearing:=INF
	for i in 8:
		var yaw:=i*PI/8.
		var forward:=Vector2.from_angle(-yaw)
		var across:=Vector2(forward.y*-1.,forward.x)
		var valid:=true
		for s in [-1.,1.]:
			for h in [-1.,1.]:
				var bank:Vector2=at+across*(s*END)+forward*(h*.58)
				if not ground.reason(bank).is_empty():
					valid=false
					break
			if not valid:break
		if not valid:continue
		var near:float=ground.distance_to_road(at+across*END)
		var far:float=ground.distance_to_road(at-across*END)
		var score:float=-maxf(near,far)-.2*(near+far)
		if score>best:
			best=score
			bearing=yaw
	return bearing

static func prepare(g,t:Dictionary):
	if t.type=="bore":
		t.since_shot=10.
		t.shafts=[]
	elif t.type=="ball":
		t.pushes=[]
		t.wind=0.
		t.hit=false
		var strip:Dictionary=g.comb_site(g._point(t),t.range)
		t.angle=g._point(t).angle_to_point(g._point(strip)) if strip else 0.
		t.throw=PARKED
		t.swing_side=1.
	elif t.type=="ferry_hand":
		if not t.has("yaw"):
			t.yaw=alignment(g.map,g._point(t))
			if not is_finite(t.yaw):t.yaw=0.
		t.side=1
		t.haul=0.
		t.cross_time=t.cross
		t.arrived=false
		t.aim_at=Vector3(1.31,.52,2.65)
		t.since_shot=10.
		t.landing_age=10.

static func step(g,t:Dictionary):
	t.cooldown=maxf(0.,t.cooldown-g.TICK)
	if t.type=="ball":_swing(g,t)
	elif t.type=="bore":_drill(g,t)
	else:_ferry(g,t)

static func _face(g,t:Dictionary,e:Dictionary):
	var toward:=Vector2.from_angle(e.angle)
	var here:Vector2=g._point(t)
	var at:Vector2=g.map.anchor(e)
	var gap:=minf(.98,g._span(e)*.48)
	var target:=at+toward*gap
	t.angle=here.angle_to_point(target)
	t.throw=clampf(here.distance_to(target),1.20,t.range+.13)
	t.swing_side=1. if (at-here).cross(toward)<0. else -1.

static func _swing(g,t:Dictionary):
	_recoil(g,t)
	if t.cooldown>0.:return
	if t.lock<0:
		var lead:Dictionary=g._target(t)
		if not lead:return
		t.lock=lead.id
		t.wind=SWING
		t.hit=false
		t.wind_start=t.angle
		t.wind_throw=t.throw
		g._signal("winch",t)
		return
	t.wind=maxf(0.,t.wind-g.TICK)
	var target:={}
	for cab in g.enemies:
		if cab.id==t.lock:
			target=cab
			break
	if target:
		_face(g,t,target)
		var turn:=smoothstep(0.,.47,SWING-t.wind)
		t.angle=lerp_angle(t.wind_start,t.angle,turn)
		t.throw=lerpf(t.wind_throw,t.throw,turn)
	if t.wind>.00001:return
	t.lock=-1
	t.cooldown=1./t.rate-SWING
	t.wind=0.
	# A fast cab can escape. Do not move the hit to a new target by magic.
	if not target or not g._can_assign(t,target):return
	t.hit=true
	t.shots+=1
	g._trace(t,target,{},"swing",0.)
	_queue(g,t,target)
	if t.branch==0 and t.level==3 and target.armor>1:target.armor-=1
	g._hit(t,target,t.damage,false)

static func _mobile(g,e:Dictionary)->bool:
	return not e.has("tail") and not e.has("tank") and e.type!="boss" and not e.get("working",false) and e.hook<0 and e.tow<0 and e.delay<g.DELAY_LIMIT

# A descending road ledger is not a list of adjacent bumpers. Include only
# the immediate follower in actual contact, never a crossing or a second visit.
static func bumper(g,front:Dictionary)->Dictionary:
	if not _mobile(g,front):return {}
	for cab in g.enemies:
		if cab.distance>=front.distance or g.airborne(cab) or cab.burrowed or cab.get("afloat",false):continue
		if not g._shares_road(front,cab) or absf(front.get("height",0.)-cab.get("height",0.))>.25:continue
		if front.distance-cab.distance>g._gap(cab,front)+.46:break
		if absf(cab.weave-front.weave)>.69 or not _mobile(g,cab):break
		return cab
	return {}

static func _queue(g,t:Dictionary,lead:Dictionary):
	var train:=[lead]
	var payload:=[]
	while train.size()<t.cabs:
		var next:=bumper(g,train.back())
		if not next:break
		train.append(next)
	for i in train.size():
		var e:Dictionary=train[i]
		if not _mobile(g,e):break
		var heavy:bool=e.type in g.HEAVIES or e.armor>0 or g._span(e)>1.86
		var amount:float=t.force*(.53 if heavy else 1.)*pow(.88,i)
		payload.push_front({"id":e.id,"amount":amount,"tick":0})
		# The first bumper collision passes the shock to one follower.
		# Chain gang carries it through the rest, never twice on one cab.
		if i==1 or (i>1 and t.branch==1 and t.level==3):
			g._hit(t,e,ceili(t.damage*.5),false)
	t.pushes=payload
	_recoil(g,t)

# Move the rear bumper first. Each step reuses Standpipe's hard stops for
# tow eyes, wrecks, gates, other traffic, ramps and remaining delay.
static func _recoil(g,t:Dictionary):
	if not t.pushes:return
	var active:=[]
	for move in t.pushes:
		for cab in g.enemies:
			if cab.id!=move.id:continue
			if not _mobile(g,cab):break
			var u:=float(move.tick)/11.
			var dx:float=move.amount*(1.5-u)/11.
			if Road.displace(g,cab,dx):
				if move.tick==0:g._slow(cab,.03,.20,t)
				move.tick+=1
				if move.tick<11:active.append(move)
			break
	t.pushes=active

static func side(t:Dictionary,e:Dictionary)->int:
	var along:=Vector2(e.x-t.x,e.z-t.z).dot(Vector2(sin(t.yaw),cos(t.yaw)))
	return -1 if along<0. else 1

# Use current road speed to avoid chasing a cab back to this landing.
# A crowded opposite bend still earns a trip even if the leader will pass.
static func _waiting(g,t:Dictionary,e:Dictionary)->bool:
	var delta:Vector2=g.Aim.point(g,e,t.cross)-g._point(t)
	if delta.length_squared()>t.range*t.range:return false
	var along:=delta.dot(Vector2(sin(t.yaw),cos(t.yaw)))
	return (-1 if along<0. else 1)!=t.side

static func _crossing_worthwhile(g,t:Dictionary,target:Dictionary)->bool:
	if t.get("priority","smart")!="smart" or _waiting(g,t,target):return true
	for other in g.enemies:
		if other.id==target.id or side(t,other)==t.side:continue
		if g._can_assign(t,other) and _waiting(g,t,other):return true
	return false

static func _ferry(g,t:Dictionary):
	t.since_shot+=g.TICK
	t.landing_age+=g.TICK
	if t.haul>0.:
		t.haul=maxf(0.,t.haul-g.TICK)
		if t.haul>.00001:return
		t.haul=0.
		t.side=-t.side
		t.arrived=true
		t.landing_age=0.
		g._signal("winch",t)
	# Wait for the muzzle flash and pellets to clear the car. The hand
	# can finish feeding the gun in transit, but still fires only on shore.
	if t.cooldown>.00001 and t.since_shot<.15:return
	var target:Dictionary=g._target(t)
	if not target:
		t.lock=-1
		return
	if side(t,target)!=t.side:
		t.lock=-1
		if not _crossing_worthwhile(g,t,target):return
		t.haul=t.cross
		t.cross_time=t.cross
		g._signal("winch",t)
		return
	if t.cooldown>.00001:return
	t.lock=target.id
	t.angle=g._point(t).angle_to_point(g._point(target))
	var to:Vector2=(g.map.anchor(target)-g._point(t)).rotated(t.yaw)
	t.aim_at=Vector3(to.x,.53+target.get("height",0.),to.y)
	t.since_shot=0.
	t.cooldown=1./t.rate
	t.shots+=1
	var damage:int=g.Practice.landing_damage(t,t.arrived)
	t.arrived=false
	g._trace(t,target,{},"landing",0.)
	g._hit(t,target,damage,false)
	if t.branch==1 and t.level==3:
		var other:Dictionary=g._target(t,target.id)
		if other and side(t,other)==t.side:g._hit(t,other,ceili(damage*.5),false)

# One contact per cab. A twin head straddles one aim line with parallel
# rails. A vehicle can only be hit by the nearer unspent shaft.
static func _drill(g,t:Dictionary):
	t.since_shot+=g.TICK
	if t.cooldown>.00001:return
	var origin:Vector2=g._point(t)
	var candidates:=[]
	for e in g.enemies:
		if g._can_assign(t,e):candidates.append(e)
	if candidates.is_empty():return
	var selected:Dictionary={} if t.get("priority","smart")=="smart" else g._target(t)
	var best:=[]
	var score:=-INF
	var bearing:=0.
	var rise:=0.
	for lead in candidates:
		if selected and lead.id!=selected.id:continue
		var aim:Vector2=g.map.anchor(lead)-origin
		if aim.length()<(1.129 if t.branch==0 else .902):continue
		var dir:=aim.normalized()
		var level:float=lead.get("height",0.)
		var contacts:=[]
		for e in candidates:
			var d:Vector2=g.map.anchor(e)-origin
			var along:=dir.dot(d)
			if along<(1.129 if t.branch==0 else .902) or absf(e.get("height",0.)-level)>.31:continue
			if e.grade!=lead.grade and not g._shares_road(e,lead):continue
			var across:=dir.cross(d)
			if absf(across)>(.36 if t.lines==1 else .54):continue
			contacts.append([along,across,e])
		contacts.sort_custom(func(a,b):return a[0]<b[0])
		var line:=[[],[]]
		var value:=0.
		var keeps:=selected.is_empty()
		for row in contacts:
			var rail:=1 if t.lines==2 and row[1]>0 else 0
			if line[rail].size()>=t.pierce:
				if t.lines<2 or absf(row[1])>.15 or line[1-rail].size()>=t.pierce:continue
				rail=1-rail
			line[rail].append(row)
			if selected and row[2].id==selected.id:keeps=true
			value+=100.+row[2].damage+row[2].distance*.002
		if value<=score or value==0. or not keeps:continue
		score=value
		best=line
		bearing=dir.angle()
		rise=atan2(level-.1,aim.length())
	if best.is_empty():return
	t.angle=bearing
	t.elevation=rise
	t.cooldown=1./t.rate
	t.since_shot=0.
	t.shots+=1
	t.shafts=[[],[]]
	var sound:=false
	for rail in t.lines:
		for row in best[rail]:
			var hit:Dictionary=row[2]
			if not g.present(hit):continue
			if not sound:
				g._trace(t,hit,{},"bore",0.)
				sound=true
			t.shafts[rail].append(row[0]/cos(rise))
			g._hit(t,hit,t.damage,false)
