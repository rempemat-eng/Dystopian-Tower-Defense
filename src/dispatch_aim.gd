extends RefCounted
## Smart fire orders. Keep physical eligibility in Combat so neither
## a preference nor a training pick grants sight through a wall.
const NOTES={
	"ball":"Swings at the front of a packed ground queue.",
	"bore":"Threads a shaft through the longest line of visible cabs.",
	"ferry_hand":"Holds one landing until its road clears, then crosses.",
	"repeater":"Follows the fastest light raider until it leaves range.",
	"mortar":"Leads heavy vehicles and aims into packed traffic.",
	"comb":"Catches the next ground vehicle crossing the strip.",
	"winch":"Holds the biggest load, then the one nearest the depot.",
	"sight":"Stays on the toughest heavy vehicle in sight.",
	"rack":"Picks the vehicle with the most plates left.",
	"flak":"Picks repairing balloons, then tight groups in the air.",
	"watch":"Finds Covered drays first, then marks a busy target.",
	"pitch":"Picks exposed riders before enclosed cabs.",
	"standpipe":"Pushes shoulder riders and light cabs first.",
	"gang":"Cuts Chain tractor carts and towing lines first.",
	"block":"Stops a Pinch cab before other traffic.",
	"bell":"Calls exposed drays and felt loads first.",
	"sorter":"Strips working felt rolls and covered cabs first.",
	"decant":"Weighs whoever would take the most at the gate.",
	"scale":"Checks the workshop and loaded slings first.",
	"capstan":"Catches a Pontoon van before other riders.",
	"condenser":"Rinses steam workers first.",
	"grit":"Catches Ice runners before other fast cabs.",
	"blade":"Cuts the most plated ground vehicle in reach.",
	"nest":"Splits fire by lowest health. All hands can hit one cab."}

static func breaks_tie(e:Dictionary,other:Dictionary)->bool:
	var take:int=e.get("damage",0)
	var previous:int=other.get("damage",0)
	if take!=previous:return take>previous
	return e.distance>other.distance or (e.distance==other.distance and e.id<other.id)

static func point(g,e:Dictionary,seconds:float)->Vector2:
	var here:=Vector2(e.x,e.z)
	if e.get("velocity",0.)<=0. or e.has("tank") or g.airborne(e) or e.get("afloat",false):return here
	var grade:int=e.get("grade",0)
	var path:Array=g.map.route(grade)
	var meters:Array=g.map.lengths(grade)
	var i:int=clampi(e.segment,0,path.size()-2)
	if here.distance_squared_to(Geometry2D.get_closest_point_to_segment(here,path[i],path[i+1]))>1.44:return here
	var end:=minf(e.distance+seconds*e.velocity,meters[-1])
	if end<=e.distance:return here
	var start:Vector2=path[i].lerp(path[i+1],inverse_lerp(meters[i],meters[i+1],e.distance))
	var j:=clampi(meters.bsearch(end)-1,i,path.size()-2)
	return path[j].lerp(path[j+1],inverse_lerp(meters[j],meters[j+1],end))+here-start

# Direct hits debit HP on release. Only committed area hits have time in
# flight. Re-evaluate with current speed after braking, shunting or rescue.
static func remaining(g,e:Dictionary)->int:
	var hp:int=e.hp
	if not g.pending or g.airborne(e) or (e.burrowed and g.line_contract<0) or g._deck_shields(e):return hp
	# Fences consume incoming mortar shells before any ordinary plate.
	# A large hit never carries over a coupler into the next bogie.
	var plates:int=e.armor+e.get("fences",0)
	var joints:int=2-e.stage if e.get("machine","")=="mainhead" else 0
	# Simultaneous landings are resolved from the back of the queue.
	# One plate absorbs whichever lands first, even if its load is lighter.
	var impacts:Array=g.pending
	if impacts.size()>1 and (plates or joints):
		impacts=impacts.duplicate()
		# Each shell shares a fixed flight time. Visit earlier releases
		# first and keep reverse order only within a release tick.
		var a:=0
		while a<impacts.size():
			var b:=a+1
			while b<impacts.size() and impacts[b].time==impacts[a].time:b+=1
			for i in (b-a)/2:
				var tmp=impacts[a+i]
				impacts[a+i]=impacts[b-1-i]
				impacts[b-1-i]=tmp
			a=b
	for p in impacts:
		if p.kind not in ["lob","after"] or p.sound or p.tower.get("sold",false):continue
		if absf(p.height-e.get("height",0.))>.85:continue
		if point(g,e,p.time).distance_squared_to(Vector2(p.x,p.z))>p.radius*p.radius:continue
		if plates>0:
			plates-=1
			continue
		var d:int=p.damage
		var mode:Dictionary=p.tower.get("practice",{})
		if mode:d=roundi(d*mode.get("primary" if p.target==e.id else "secondary",1.))
		if e.jammed:d=roundi(d*(1.15 if p.target!=e.id and g._markable(e) else g.JAM_MULTIPLIER))
		if mode.has("victim"):d=roundi(d*g.Practice.factor(mode,mode.victim,e))
		var take:float=ceilf(p.time/g.TICK-.000001)*g.TICK
		var active:bool=e.get("spot",0.)>take
		var hit:int=g.guarded_hit(g.shell_kit(p),e,d,hp)
		if active:
			var extra:float=g.Practice.mark(e.get("observer",{}),e)
			if g.line_contract>=0 and (e.type=="dray" or e.get("cover",0.)>take) and e.get("lamp_until",0.)>e.age+take and e.get("lamp",{}):
				extra=maxf(extra,maxf(.4,g.Practice.mark(e.lamp,e)))
			hit+=roundi(hit*extra)
		hp-=hit
		if joints>0:
			var floor_hp:=ceili(e.max_hp*joints/3.)
			if hp<=floor_hp:
				# Breaking the coupler changes the next aim point, so
				# a later shell is no longer a committed kill.
				return floor_hp
		if hp<=0:return hp
	return hp

static func group(g,e:Dictionary,radius:float,sky:bool)->int:
	var number:=0
	for other in g.enemies:
		if other.id==e.id or not g.present(other) or g.airborne(other)!=sky:continue
		if not sky and ((other.burrowed and g.line_contract<0) or absf(e.get("height",0.)-other.get("height",0.))>.85):continue
		if g._in_range(e,other,radius):number+=1
	return number

static func score(g,t:Dictionary,e:Dictionary)->float:
	var light:bool=e.type in ["bike","buggy","pinch","sled"]
	var heavy:bool=g._markable(e) or e.get("length",0.)>=1.9 or e.armor>0
	match t.type:
		"repeater":
			if e.id==t.lock:return 1e6
			return (100. if light or g.airborne(e) else 0.)+float(e.get("speed",0.))
		"mortar":
			if e.burrowed:return 99.
			return (4. if heavy else 0.)+group(g,e,g.blast_radius(t,e),false)+int(e.jammed)
		"sight":
			if e.id==t.lock:return 1e7
			# Keep a lock and prefer heavies. Low rest lines up an extra cab
			# before consulting HP among free targets of the same class.
			var line:bool=g.line_contract>=0 and t.branch==1 and not g._aligned(t,e).is_empty()
			return (1e6 if heavy else 0.)+(1e5 if line else 0.)+e.hp
		"ball":
			var trucks:=0
			for other in g.enemies:
				if other.id==e.id or g.airborne(other) or other.burrowed or other.distance>=e.distance:continue
				if g._shares_road(e,other) and e.distance-other.distance<=g._gap(other,e)+.46:
					trucks+=1
					break
			return trucks*10.+int(heavy)
		"ferry_hand":return float(preload("res://src/regional/line/siege/duty.gd").side(t,e)==t.side)
		"rack","blade":return e.armor
		"winch":
			if g.line_contract<0 and t.level==3 and t.branch==1 and e.hook>=0:return 1000.
			return e.get("damage",0)
		"pitch":return 2. if e.type in ["bike","pinch","sled"] else float(e.type=="buggy")
		"flak":
			if not g.airborne(e):return 0.
			if e.get("service_left",0.)>0.:return 100.
			return 1.+group(g,e,t.get("practice",{}).get("flock",2.25),true)
		"watch":
			if g.concealed(e):return 100.
			var n:=0
			for post in g.towers:
				if post.type in ["watch","comb","bell"] or not g._in_range(post,e,post.range):continue
				if g._valid(post,e):n+=1
			return n
		"standpipe":return 2. if e.type=="bike" else float(light)
		"bell":
			var cloth:bool=e.get("wrapped",false) or e.get("cover",0.)>0. or e.type=="dray"
			return 2.*float(cloth)+float(g.line_contract>=0 and t.branch==1 and e.jammed)
		"block":return float(e.type=="pinch")
		"condenser":return float(e.get("working",false) or e.type in ["flush","boiler"])
		"scale":return 3. if e.type=="shop" else (2. if e.type=="sling" else float(e.type=="hauler"))
		"decant":return float(e.get("damage",0))+int(e.type=="bladder" and e.damage>1)*.5
		"gang":return 2. if e.type=="chain" and e.get("carts",2)>0 else float(g._specialty(t,e)>0)
		"grit":return 2. if e.type=="sled" else float(light)
		"sorter":return float(e.get("rolls",false) or e.get("cover",0.)>0. or e.type in ["dray","carrier","press"])
		"nest":return 1e7-e.hp
	return g._specialty(t,e)
