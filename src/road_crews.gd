extends RefCounted
const Flight=preload("res://src/flight.gd")
## Interactions with a particular stretch of tarmac. A device at the crossing
## has one chainage and one height, even if two centre lines coincide in plan.

static func wet(g,u:Dictionary)->bool:
	if g._wet(u):
		return true
	return flooded(g,u)

static func flooded(g,u:Dictionary)->bool:
	if not g.rules.has_method("pocket"):return false
	var pocket:int=g.rules.pocket(g,u)
	return pocket>=0 and g.rules.flooded(pocket)

static func comb_site(g,pos:Vector2,reach:float)->Dictionary:
	var best:={}
	var limit:=reach*reach+.000001
	for grade in (2 if g.map.merge>=0. else 1):
		var road:Array=g.map.route(grade)
		var lengths:Array=g.map.lengths(grade)
		for i:int in g.map.road_contact(pos,reach,grade):
			var at:=Geometry2D.get_closest_point_to_segment(pos,road[i],road[i+1])
			var d:=pos.distance_squared_to(at)
			if d>=limit or absf(at.x)>g.map.ENTRY_LIMIT:continue
			var distance:float=lengths[i]+at.distance_to(road[i])
			if not g.map.line_clear(pos,at):continue
			var h:float=g.rules.elevation(g.map,distance)
			if h>.35:continue
			best={"distance":distance,"x":at.x,"z":at.y,"height":h,
				"segment":i,"grade":grade,"angle":road[i].angle_to_point(road[i+1]),"width":.75}
			limit=d
	return best

static func prepare(g,t:Dictionary):
	match t.type:
		"comb":
			t.strip=comb_site(g,Vector2(t.x,t.z),t.range)
			t.teeth=t.level+2
			t.gate=-1
			t.deploy=1. if g.phase=="build" else 0.
			t.retracted=false
			if t.strip:
				t.angle=atan2(t.strip.z-t.z,t.strip.x-t.x)
				if t.level==3 and t.branch==0:t.strip.width=1.35
		"winch":
			t.latch=-1
			t.winding=false
			t.line_time=0.
		"standpipe": t.valve=0.
		"rack":
			t.rack=2
			t.held=-1
			t.reserve=false

static func strip(g,t:Dictionary):
	var mark:Dictionary=t.strip
	if not mark or t.get("sold",false):return
	t.retracted=flooded(g,mark)
	t.gate=-1
	if t.retracted:
		t.deploy=maxf(0.,t.deploy-g.TICK/.24)
		return
	var gap:=true
	var hold:bool=t.level==3 and t.branch==1
	var best:=INF
	# Collect contacts first, resolve after traffic so a killed lead
	# cannot invalidate an advancing iterator or leave a trailer attached.
	var touched:Array
	for e in g.enemies:
		if not g.present(e) or Flight.airborne(e) or e.burrowed or e.get("dug_step",false) or e.get("afloat",false):continue
		if not g._shares_road(e,mark):continue
		var remain:float=mark.distance-e.distance
		if remain>5.:break
		if absf(remain)<1.2:gap=false
		if absf(e.weave)>mark.width or hold and e.type not in g.HEAVIES:continue
		if t.branch==1 and remain>0. and remain<best:
			best=remain
			t.gate=e.id
		if remain>0. or e.get("prior",e.distance)>=mark.distance:continue
		if t.teeth<=0 or t.deploy<.999:continue
		touched.append(e)
		t.teeth=0 if hold else t.teeth-1
	var m:Dictionary=t.get("practice",g.Practice.STOCK)
	for e in touched:
		t.shots+=1
		if not e.armor:
			var hold_time:float=m.get("hold",1.8)
			if m.has("weighted"):hold_time+=.7 if g.Practice.matches(e,"heavy") else -.4
			g._slow(e,m.get("brake",.45),hold_time,t)
			if hold:e.no_shunt=true
			if g.line_contract>=0 and t.branch==0 and e.type=="pinch":
				# A crossing before the lock prevents the sprint. A crossing
				# after the lock also arrests one already under way.
				e.checked=true
				e.bolt=0.
				e.speed=4.56
			if mark.width>1. and e.type=="bike":e.lane_lock=mark.distance+3.2
		var last:bool=m.has("last") and not t.teeth and e.id==touched.back().id
		g._hit(t,e,t.damage*2 if last else t.damage,true,{},"comb")
	if gap and (t.teeth==0 or t.branch==0 and t.teeth<t.level+2):
		t.idle+=g.TICK
		if t.idle>=1./t.rate:
			t.teeth=t.level+2
			t.idle=0.
	else:
		t.idle=0.
	t.deploy=move_toward(t.deploy,1. if t.teeth>0 else 0.,g.TICK/.24)

static func release_line(g,t:Dictionary):
	if t.get("latch",-1)<0:return
	for e in g.enemies:
		if e.id!=t.latch:continue
		for factor in e.get("brakes",{}).keys():
			if e.brakes[factor].get("id",-1)==t.id:
				e.slows.erase(factor)
				e.brakes.erase(factor)
		e.slow=0.
		e.drag=1.
		for factor in e.slows:
			if factor<e.drag:
				e.drag=factor
				e.slow=e.slows[factor]
		break
	t.latch=-1
	t.line_time=0.

static func line(g,t:Dictionary):
	t.winding=false
	if g.line_contract<0 and t.reel:
		for w in g.wrecks:
			if w.get("reeling",-1)==t.id and w.owner<0 and not w.hooked and g.rules.can_collect(g,w):
				t.winding=true
				break
	if t.latch<0:return
	t.line_time=maxf(0.,t.line_time-g.TICK)
	for e in g.enemies:
		if e.id==t.latch:
			# Use the same lane and line of sight as the original shot.
			# A visible cab need not release a valid line as it starts
			# drilling or floating in the Regional Line campaign.
			var visible:bool=g._valid(t,e) if g.line_contract>=0 else (
				not e.burrowed and not e.get("afloat",false) and g._in_range(t,e,t.range) and g.map.line_clear(g._point(t),g._point(e)))
			if not t.line_time or not visible:
				release_line(g,t)
			return
	t.latch=-1
	t.line_time=0.

# The Picker can be in reach while the wreck sits outside the arc.
# Use the same test for the selected crew's stencil and the actual rescue.
static func reachable_hook(g,t:Dictionary,e:Dictionary)->Dictionary:
	if g.line_contract>=0 or not t.reel or g.restriction=="manual":return {}
	var w:Dictionary=g._wreck(e.hook)
	if not w or w.hooked or w.owner!=e.id:return {}
	if not g._in_range(t,w,t.range) or not g.map.line_clear(g._point(t),g._point(w)):return {}
	return w if g.rules.can_collect(g,w) else {}

static func bank_hook(g,t:Dictionary,e:Dictionary)->void:
	var w:=reachable_hook(g,t,e)
	if w:
		g._credit_rescue(t,e)
		g._collect(w.id,t)

# Reverse through empty road only. Respect the same road's arrival pocket,
# gates and tow buffers. Never bypass a stop or erase spent delay.
static func displace(g,e:Dictionary,metres:float)->bool:
	if Flight.airborne(e) or e.type=="boss" or e.tow>=0 or e.hook>=0 or e.get("working",false) or e.get("afloat",false) or e.burrowed:
		return false
	var lengths:Array=g.map.lengths(e.grade)
	var to:=maxf(lengths[0],e.distance-minf(metres,(g.DELAY_LIMIT-e.delay)*e.speed))
	if to>=e.distance-.02:return false
	to=maxf(to,g.map.traffic.reverse_limit(g.map,e.distance))
	if to>=e.distance-.02:return false
	for other in g.enemies:
		if e.id==other.id or Flight.airborne(other) or other.get("afloat",false):continue
		if other.distance>e.distance or not g._shares_road(e,other):continue
		to=maxf(to,other.distance+g._gap(e,other))
	for w in g.wrecks:
		if not g._shares_road(e,w):continue
		var at:float=g.map.traffic.wreck_distance(e,w)
		if at<=e.distance:to=maxf(to,at+e.length*.5+.65)
	if to>=e.distance-.02:return false
	if absf(e.get("height",0.)-g.rules.elevation(g.map,to))>.04:return false
	# Never roll a model back through the end of the visible play area.
	var destination:=maxi(0,lengths.bsearch(to)-1)
	var point:Vector2=g.map.route(e.grade)[destination].lerp(g.map.route(e.grade)[destination+1],inverse_lerp(lengths[destination],lengths[destination+1],to))
	if absf(point.x)>g.map.ENTRY_LIMIT:return false
	e.delay=minf(g.DELAY_LIMIT,e.delay+(e.distance-to)/e.speed)
	e.distance=to
	e.segment=destination
	g._position(e)
	g.enemies.sort_custom(g._ahead)
	return true

static func wash(g,t:Dictionary,at:Dictionary)->void:
	for e in g.enemies:
		if e.has("burn") and absf(e.get("height",0.)-at.get("height",0.))<.85 and g._in_range(at,e,2.):e.burn=0.
	if t.level!=3:return
	for w in g.wrecks:
		if absf(w.get("height",0.)-at.get("height",0.))<.85 and g._in_range(at,w,2.) and not w.hooked:w.cooled=true
	for i in range(g.dust.size()-1,-1,-1):
		if g._in_range(at,g.dust[i],2.3):g.dust.remove_at(i)

static func pulse(g,t:Dictionary,primary:Dictionary):
	var ready:bool=t.branch==0 and t.get("idle",0.)>.9
	if t.branch==1:wash(g,t,primary)
	var distance:=.9
	if t.has("practice"):
		distance=t.practice.get("push",.9)
		if t.practice.has("riders"):distance*=1.2 if primary.type=="bike" else .8
	if g.line_contract>=0:_spray(g,t,primary)
	push(g,t,primary,distance,"")
	if ready and primary.hp>0:push(g,t,primary,distance,"second")

# The main jet pushes one cab. Water splashes back from that impact
# onto up to two light followers, never across a bend or a bridge deck.
# No extra hits, delay credit or spray chains on surge or return pulses.
static func _spray(g,t:Dictionary,primary:Dictionary):
	if primary.get("afloat",false) or primary.burrowed:return
	var left:=2
	var at:=Vector2(primary.x,primary.z)
	var back:=-Vector2.from_angle(primary.angle)
	for e in g.enemies:
		if e.type not in ["bike","buggy","pinch","sled"] or e.armor>0:continue
		if e.distance>=primary.distance or primary.distance-e.distance>3.8:continue
		if absf(e.get("height",0.)-primary.get("height",0.))>.35 or not g._shares_road(primary,e):continue
		var p:=Vector2(e.x,e.z)
		if at.direction_to(p).dot(back)<.4 or not g.map.line_clear(at,p) or not g._valid_side(t,e):continue
		if e.type=="bike":e.lane_lock=maxf(e.get("lane_lock",0.),e.distance+2.4)
		g._slow(e,.55,1.,t)
		g._trace(t,e,primary,"spray",0.)
		g.events.back().wet_source_id=primary.id
		left-=1
		if not left:break

static func push(g,t:Dictionary,e:Dictionary,d:float,event:String):
	g._trace(t,e,{},event,0.)
	var cue:Dictionary=g.events.back()
	var start:float=e.distance
	if not e.armor:
		if e.type=="bike":e.lane_lock=maxf(e.get("lane_lock",0.),e.distance+2.4)
		displace(g,e,d)
	# Only the visible reaction needs the resolved travel. Keep the shot
	# record at the original contact for rules, logs and existing replays.
	cue.wet_push=start-e.distance
	var at:=preload("res://src/map.gd").anchor(e)
	cue.wet_stop=Vector3(at.x,e.get("height",0.)+e.get("axle_rise",0.)+e.get("deck_rise",0.)+.30,at.y)
	g._hit(t,e,t.damage,false)

static func protected_load(g,t:Dictionary)->Dictionary:
	if t.level==3 and t.branch==1:
		for w in g.wrecks:
			if w.owner==-1 and not w.hooked and not w.get("protected",false) and g._in_range(t,w,t.range) and g.map.line_clear(g._point(t),g._point(w)):
				return w
	return {}

static func surge(g,t:Dictionary)->bool:
	var load_mark:=protected_load(g,t)
	if load_mark:
		load_mark.protected=true
		load_mark.cooled=true
		wash(g,t,load_mark)
		g._signal("wash",load_mark)
		return true
	var aim:Dictionary=g._target(t)
	if not aim:return false
	var packet:={"kind":"return","time":.8,"tower":t,"x":aim.x,"z":aim.z,"distance":aim.distance,"grade":aim.grade}
	t.angle=atan2(aim.z-t.z,aim.x-t.x)
	if t.branch==1:wash(g,t,aim)
	for e in g.enemies.duplicate():
		if absf(e.distance-packet.distance)<=3. and g._valid(t,e) and g._shares_road(packet,e):
			push(g,t,e,2.4,"surge")
	if t.level==3 and t.branch==0:g.pending.append(packet)
	return true

static func return_pulse(g,p:Dictionary):
	for e in g.enemies.duplicate():
		if absf(e.distance-p.distance)<=3. and g._valid(p.tower,e) and g._shares_road(p,e):
			push(g,p.tower,e,1.55,"return")
