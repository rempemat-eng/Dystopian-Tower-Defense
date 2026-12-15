extends RefCounted
## Union auxiliary fittings, issued only to Second call shifts. One shared
## workshop book. Bodies use road coordinates and the actual posted level.
const Fleet=preload("res://src/trial_fleet.gd")
const PACK:="res://test/frontier/relief/art/rigs.res"
const POSTS:=["decant","grit","capstan"]
const ROAD:={"bladder":1.52,"sled":1.22,"raft":1.67}
const UNIT:=.406
var fixtures:={}
var stock:Resource

func reset():
	for body in fixtures.values():body.free()
	fixtures.clear()

func post_model(job:String)->Node3D:
	return model(job)

func post_yaw(map,foot:Vector2)->float:
	var near:=Vector2.INF
	for road in [map.road,map.lower]:
		for v in road:
			if foot.distance_squared_to(v)<foot.distance_squared_to(near):near=v
	return -foot.angle_to_point(near)

func model(job:String,level:=1,branch:=-1)->Node3D:
	var body:=Node3D.new()
	var code:=job if level<=1 else job+str(level)+str(branch)
	body.name=code
	# Model data are loaded only on the first auxiliary hire or arrival.
	if not stock:stock=load(PACK)
	var bed:=Fleet.Bed.new()
	bed.name="Bed"
	bed.assemble(stock.get_meta("kit")[code])
	body.add_child(bed)
	var v:float=ROAD[job]/bed.limits.size.x if job in ROAD else UNIT
	var at:=bed.limits.get_center() if job in ROAD else Vector3.ZERO
	at.y=-bed.limits.position.y
	bed.transform=Transform3D(Fleet.FACE.scaled(Vector3.ONE*v),at*v)
	bed.finish(2,0.,0.)
	return body

func sync(host,g,now:float,tier:int):
	var visible:={}
	for a in g.towers+g.enemies:
		if a.type not in POSTS and a.type not in ROAD:continue
		var post:bool=a.type in POSTS
		var level:int=a.level if post else 0
		var id:int=-a.id if post else a.id
		if fixtures.has(id) and fixtures[id].get_meta("revision")!=level:
			fixtures[id].free()
			fixtures.erase(id)
		if not fixtures.has(id):
			var frame:=model(a.type,level,a.get("branch",-1))
			frame.set_meta("revision",level)
			host.add_child(frame)
			fixtures[id]=frame
			if post:frame.rotation.y=post_yaw(g.map,Vector2(a.x,a.z))
		visible[id]=true
		var body:Node3D=fixtures[id]
		body.position=Vector3(a.x,.02 if post else a.get("height",0.)+.041,a.z)
		if not post:body.rotation.y=-a.angle
		var bed:=body.get_node_or_null("Bed") as Fleet.Bed
		var action:=0.
		if post:
			var age:float=1./a.rate-maxf(0.,a.cooldown)
			action=smoothstep(0.,.085,age)*(1.-smoothstep(.085,.54,age))
		var triggered:bool=a.get("purged",false) or a.get("gritted",false) or a.get("moored",false)
		if a.get("unfolded",false) and not body.has_meta("opened"):body.set_meta("opened",now)
		if a.get("shielded",false):
			if not body.has_meta("raised"):body.set_meta("raised",now)
		elif body.has_meta("raised") and not body.has_meta("stowed"):body.set_meta("stowed",now)
		if triggered and not body.has_meta("tripped"):body.set_meta("tripped",now)
		var eased:=smoothstep(0.,.36,now-body.get_meta("tripped",now))
		var open:=smoothstep(0.,.38,now-body.get_meta("opened",now))
		var shield:=smoothstep(0.,.31,now-body.get_meta("raised",now))*(1.-smoothstep(0.,.29,now-body.get_meta("stowed",now)))
		bed.finish(tier,0.,0. if post else 1.-float(a.hp)/a.max_hp)
		for j in bed.joints:
			match j.kind:
				"wheel":j.swing(Basis(Vector3.BACK,a.distance/(bed.transform.basis.x.length()*j.radius)))
				"scale":j.swing(Basis(Vector3.BACK,action*.24))
				"auger":j.swing(Basis(Vector3.BACK,action*2.26))
				"drum":j.swing(Basis(Vector3.UP,action*2.1))
				"hook":j.position=Vector3.UP*(action*.284)
				"look":j.swing(Basis(Vector3.UP,.118*sin(now*1.846+id)+.04*cos(now*4.31)))
				"cover":j.swing(Basis(Vector3.RIGHT,shield*1.148*j.radius))
				"grip":j.swing(Basis(Vector3.BACK,-eased*.661))
				"pouch":
					# Bows expand from the suspension lugs. When bled, both
					# skins collapse against the sling instead of clipping the tray.
					var loaded:=lerpf(.63,1.,open)*(1.-eased)
					j.swing(Basis.from_scale(Vector3(1.,.203+.797*loaded,.56+.44*loaded)))
	for id in fixtures.keys():
		if visible.has(id):continue
		fixtures[id].free()
		fixtures.erase(id)
