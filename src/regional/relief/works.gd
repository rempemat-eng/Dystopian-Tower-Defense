extends RefCounted
## Union auxiliary fittings shared by the contract and line duties. One
## workshop book. Bodies use road coordinates and the actual posted level.
const Snow=preload("res://src/regional/relief/duty.gd").Winter
const Fleet=preload("res://src/trial_fleet.gd")
const PACK:="res://src/regional/relief/art/rigs.res"
const POSTS:=["decant","grit","capstan"]
const ROAD:={"bladder":1.52,"sled":1.22,"raft":1.67}
const UNIT:=.406
const Pose=preload("res://src/regional/line/freight_pose.gd")
var fixtures:={}
var stock:Resource

# Depth-tested flecks. The wake stays inside a cab's length, outside the
# skis and below the rider. Keeping the arc in model space preserves the
# two distinct tracks at Low tilt, through bends and under the HUD.
class Powder extends MultiMeshInstance3D:
	const TOTAL:=28
	const INNER:=.162
	func _init():
		name="SnowKick"
		cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var ice:=SphereMesh.new()
		ice.radial_segments=5
		ice.rings=2
		ice.radius=.5
		ice.height=1.
		var mat:=StandardMaterial3D.new()
		mat.albedo_color=Color("bdced8")
		mat.roughness=1.
		mat.metallic_specular=0.
		mat.vertex_color_use_as_albedo=true
		ice.material=mat
		multimesh=MultiMesh.new()
		multimesh.transform_format=MultiMesh.TRANSFORM_3D
		multimesh.use_colors=true
		multimesh.mesh=ice
		multimesh.instance_count=TOTAL
		multimesh.custom_aabb=AABB(Vector3(-.59,-.04,-.56),Vector3(1.02,.32,1.12))
		for i in TOTAL:
			multimesh.set_instance_color(i,Color.WHITE.darkened(.15+.12*sin(i*5.34)))
		visible=false

	func spray(time:float,id:int,tier:int):
		visible=true
		var count:=14 if tier==0 else TOTAL
		multimesh.visible_instance_count=count
		for i in count:
			multimesh.set_instance_transform(i,kick(time,id,i))

	static func kick(time:float,id:int,i:int)->Transform3D:
		var seed:=float(i)*1.712+id*3.657
		var u:=fposmod(seed+time*(5.75+.75*sin(1.38*seed)),1.)
		var side:=-1. if i%2==0 else 1.
		var h:=(.128+.059*sin(seed*2.31))*4.*u*(1.-u)
		var spread:=INNER+u*(.22+.11*cos(seed))
		var pos:=Vector3(.27-u*(.717+.069*sin(.67*seed)),.016+h,side*spread)
		var d:=(.044+.008*cos(seed*1.1))*(1.-smoothstep(.48,1.,u))
		var pose:=Basis(Vector3.BACK,(u-.5)*1.56).scaled_local(Vector3(d*1.37,d*.81,d))
		return Transform3D(pose,pos)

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
	if job in ROAD:
		Fleet.Trim.fit(bed.paint,job,bed.transform)
		if job=="sled":bed.transform=bed.transform.scaled(Vector3(1.13,1.22,1.17))
		bed.enamel.set_shader_parameter("char_level",.95)
	return body

# On a single crossing the hull opens once. The banks at the Works may
# require three openings or a mid-stroke reversal when a pump is operated.
static func hinge(body:Node3D,now:float,raised:bool)->float:
	var angle:float=body.get_meta("hinge",0.)
	var dt:=maxf(0.,now-body.get_meta("clock",now))
	angle=move_toward(angle,float(raised),dt/(.31 if raised else .29))
	body.set_meta("clock",now)
	body.set_meta("hinge",angle)
	return smoothstep(0.,1.,angle)

func sync(host,g,now:float,tier:int):
	var visible:={}
	for a in g.towers+g.enemies:
		if a.type not in POSTS and a.type not in ROAD:continue
		var post:bool=a.type in POSTS
		var level:int=a.level if post else 0
		var id:int=-a.id if post else a.id
		if fixtures.has(id) and (fixtures[id].get_meta("revision")!=level or fixtures[id].get_meta("job")!=a.type):
			fixtures[id].free()
			fixtures.erase(id)
		if not fixtures.has(id):
			var frame:=model(a.type,level,a.get("branch",-1))
			frame.set_meta("revision",level)
			frame.set_meta("job",a.type)
			host.add_child(frame)
			fixtures[id]=frame
			if post:frame.rotation.y=post_yaw(g.map,Vector2(a.x,a.z))
		visible[id]=true
		var body:Node3D=fixtures[id]
		if not post:preload("res://src/haul_trim.gd").ride(body,a,now,g.map.id)
		if level:preload("res://src/shift_hands.gd").attend(body,a.type,a.level,a.branch,a,now)
		var impact:=.0
		if post:body.position=Vector3(a.x,.02,a.z)
		else:impact=Pose.seat(body,a,now)
		if a.type=="sled" and g.get("rules"):
			var wake:=body.get_node_or_null("SnowKick") as Powder
			if Snow.snow(g,a):
				if not wake:
					wake=Powder.new()
					body.add_child(wake)
				wake.spray(now,a.id,tier)
			elif wake:wake.visible=false
		var bed:=body.get_node_or_null("Bed") as Fleet.Bed
		var action:=0.
		if post:
			var age:float=1./a.rate-maxf(0.,a.cooldown)
			action=smoothstep(0.,.085,age)*(1.-smoothstep(.085,.54,age))
		var triggered:bool=a.get("purged",false) or a.get("gritted",false) or a.get("moored",false)
		if a.get("unfolded",false) and not body.has_meta("opened"):body.set_meta("opened",now)
		if triggered and not body.has_meta("tripped"):body.set_meta("tripped",now)
		var eased:=smoothstep(0.,.36,now-body.get_meta("tripped",now))
		var open:=smoothstep(0.,.38,now-body.get_meta("opened",now))
		var shield:=hinge(body,now,a.shielded) if a.type=="raft" and a.has("shielded") else 0.
		bed.finish(tier,impact,0. if post else 1.-float(a.hp)/a.max_hp)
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
