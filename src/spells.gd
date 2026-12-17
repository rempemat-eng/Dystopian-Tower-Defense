extends RefCounted
const IDS:=["spill","charge","blockade"]
const NAMES:=["Spillway","Blasting charge","Roadblock"]
const STOPS:=[1,3,5]
const COSTS:=[60,80,70]
const KEYS:=["B","A","Z"]
const COOLDOWNS:=[28.,32.,30.]
const FUSE:=1.2
const RADII:=[4.5,2.7,1.1]
const SECONDS:=[6.,1.2,5.]
const DAMAGE:=215
const STRENGTH:=16

# Spell fittings are independent, refundable purchases in Training.
static func fitted(g,id:String,bit:int)->bool:
	return bool(int(g.spell_levels.get(id,0))&bit)

static func site(g,p:Vector2,height:float)->Dictionary:
	# Find the nearest lane on this level, keeping separate chainage at
	# the double crossing. The Arm's length is measured along that lane.
	var best:=INF
	var result:={}
	for grade in (2 if g.map.lower else 1):
		var path:Array=g.map.route(grade)
		var ds:Array=g.map.lengths(grade)
		for i in path.size()-1:
			if grade and ds[i]>=g.map.merge:break
			var a:Vector2=path[i]
			var b:Vector2=path[i+1]
			var at:=Geometry2D.get_closest_point_to_segment(p,a,b)
			var gap:=p.distance_squared_to(at)
			if gap>=best or gap>1.18*1.18:continue
			var d:float=ds[i]+at.distance_to(a)
			if g.map.id=="coast" and absf(g.rules.elevation(g.map,d)-height)>.4:continue
			best=gap
			result={"x":at.x,"z":at.y,"distance":d,"grade":grade,"angle":a.angle_to_point(b),"height":height}
	return result

static func spend(g,id:String,at:Dictionary):
	var cost:int=g.spell_cost(id)
	g._spend(cost)
	g.spell_timers[id]=COOLDOWNS[IDS.find(id)]
	g.spell_casts[id]=1+int(g.spell_casts.get(id,0))
	at.duration=g.spell_seconds(id)
	at.time=at.duration
	at.radius=g.spell_radius(id)
	emit(g,id,at,cost)

static func emit(g,id:String,at:Dictionary,value:=0):
	g._signal(id,at,value)
	g.events.back().angle=at.get("angle",0.)
	g.events.back().duration=at.duration
	g.events.back().radius=at.radius

# A truck already straddling the placement line clears it first. Never
# rewind a cab, a trailer or a tow. Queue resolution still owns spacing.
static func arrest(g,e:Dictionary,next:float)->float:
	var bar:Dictionary=g.blockade
	if g.airborne(e) or e.burrowed or e.get("afloat",false):return next
	if e.grade!=bar.grade and minf(e.distance,bar.distance)<g.map.merge:return next
	var lip:float=bar.distance-e.length*.5-.27
	if e.distance>lip+.00001 or next<lip:return next
	g._jam(e)
	bar.strength-=g.TICK*(8. if e.type in g.HEAVIES else 4.)
	return maxf(e.distance,lip)

static func step(g):
	for id in g.spell_timers.keys():
		g.spell_timers[id]-=g.TICK
		if g.spell_timers[id]<=.000001:
			g.spell_timers.erase(id)
			if id=="spill":g.charged=true
	if g.blockade:
		var bar:Dictionary=g.blockade
		bar.time-=g.TICK
		if bar.time<.000001 or bar.strength<=0.:
			emit(g,"breach",bar)
			g.blockade={}
	if not g.charge:return
	var packet:Dictionary=g.charge
	packet.time-=g.TICK
	if packet.time>.000001:return
	g.charge={}
	emit(g,"detonate",packet)
	var source:={"type":"charge","id":-1,"radius":packet.radius,"level":1,"branch":-1}
	# Use the normal kill path for income, towing, the boss and salvage.
	for e in g.enemies.duplicate():
		if g.airborne(e) or (e.burrowed and g.line_contract<0) or absf(e.height-packet.height)>.82:continue
		if e.get("tanks",0)>0 or not g._in_range(e,packet,packet.radius):continue
		g._hit(source,e,g.spell_damage(),false)
