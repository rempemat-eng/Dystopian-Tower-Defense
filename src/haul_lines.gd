extends MultiMeshInstance3D
## The cable is part of the traffic scene. Everything, including the
## shackle, shares deck heights, depth tests and the site's sun.
const Depot=preload("res://src/depots.gd")
const Map=preload("res://src/map.gd")
const Kit=preload("res://src/quarry_mesh.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const WIRE=Color("504944")
const SWAGE=Color("978875")
const PAINT=Color("b67e37")
const RUB=Color("38322b")
const STEPS=14
var spans:=0
var origin:=Vector3.INF
var count:=0
var shade:=false
var strokes:={}

func _init():
	name="Working lines"
	var kit:=Kit.new()
	kit.pipe(Vector3.ZERO,Z,1.,Color.WHITE,8)
	var piece:=kit.finish("Swage")
	var batch:=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.use_colors=true
	batch.mesh=piece.mesh
	piece.free()
	var iron:=StandardMaterial3D.new()
	iron.vertex_color_use_as_albedo=true
	iron.roughness=.74
	material_override=iron
	multimesh=batch
	begin(4)

func begin(capacity:int,contact:=false):
	count=0
	spans=0
	shade=contact
	var need:=maxi(1,capacity)*44
	if multimesh.instance_count<need:multimesh.instance_count=need
	multimesh.visible_instance_count=0

func end():
	multimesh.visible_instance_count=count
	visible=count>0

func _strand(a:Vector3,b:Vector3,r:float,c:Color):
	var delta:=b-a
	var span:=delta.length()
	if span<.0002:return
	var dir:=delta/span
	var shape:=Basis(Quaternion(Z,dir)).scaled_local(Vector3(r,r,span+.003))
	multimesh.set_instance_transform(count,Transform3D(shape,a-.0015*dir))
	multimesh.set_instance_color(count,c.srgb_to_linear())
	count+=1

# Same sheave coordinates as the baked winch. Right of way has two
# physical drums, wound independently on opposite sides of the yoke.
static func exit_at(t:Dictionary,reel:bool,unit:=1.)->Vector3:
	var twin:bool=t.branch==1 and t.level==3
	var outlet:=Depot.origin("winch",t.level,t.branch,t.get("angle",0.))
	var k:int=0 if t.level==1 else t.level-1+2*maxi(0,t.branch)
	var size:float=Depot.LIBRARY.get_meta("assemblies")["winch"+str(k)].Head.size
	var side:=(-.38 if reel else .38) if twin else 0.
	var lip:=Vector3(.19,.0,side).rotated(Y,Depot.SETTING)*size
	return Vector3(t.x,0,t.z)+(outlet+lip)*unit

static func bow(a:Vector3,b:Vector3,load:float,f:float,floor_a:float,floor_b:float)->Vector3:
	var slack:=minf(.38,a.distance_to(b)*.127)*lerpf(1.,.15,smoothstep(.12,.82,load))
	var v:=a.lerp(b,f)
	v.y=maxf(lerpf(floor_a,floor_b,f)+.077,v.y-4.*slack*f*(1.-f))
	return v

func pay(a:Vector3,b:Vector3,extension:float,load:float,floor_a:=.0,floor_b:=.0):
	if extension<.005 or a.distance_squared_to(b)<.003:return
	origin=a
	var last:=a
	var shoe:=Vector3(a.x,floor_a+.061,a.z)
	var stop:=a.lerp(b,extension)
	var base:=lerpf(floor_a,floor_b,extension)
	for i in range(1,STEPS+1):
		var f:=float(i)/STEPS
		var next:=bow(a,stop,load,f,floor_a,base)
		_strand(last,next,.022,SWAGE.darkened(.22) if i%5==2 else WIRE)
		if shade:
			# Low has no directional shadow atlas. Keep the foot of the
			# line on this deck, even as a trailer climbs an incline.
			var trace:=Vector3(next.x,lerpf(floor_a,base,f)+.061,next.z)
			_strand(shoe,trace,.012,RUB)
			shoe=trace
		last=next
	var dir:=stop.direction_to(bow(a,stop,load,.91,floor_a,base))
	var pin:=dir.cross(Y).normalized()
	if pin.length_squared()<.01:pin=X
	var hook:=pin.cross(dir)
	_strand(stop+dir*.089,stop+dir*.18,.04,PAINT)
	_strand(stop+dir*.076,stop+dir*.111,.044,SWAGE)
	var crown:=stop+dir*.083
	for side in [-1.,1.]:
		var shoulder:Vector3=stop+dir*.055+pin*side*.05
		_strand(crown,shoulder,.02,SWAGE)
		_strand(shoulder,stop+pin*side*.05,.019,WIRE)
	_strand(stop-pin*.073,stop+pin*.073,.024,PAINT)
	_strand(stop+pin*.072,stop+pin*.072+hook*.03,.018,SWAGE)
	spans+=1

# Intersect the incoming line with the near face of the body in local
# space. Never attach to the centre of a roof or the far side of a tank.
static func hitch(e:Dictionary,from:Vector3,fallen:bool)->Vector3:
	var p:=Map.anchor(e)
	var local:=(Vector2(from.x,from.z)-p).rotated(-e.angle)
	var long:float=.64 if fallen else clampf(e.get("length",1.6)*.38,.26,.86)
	var wide:float=.336 if fallen else clampf(e.get("length",1.6)*.217,.147,.377)
	var lift:=.317 if fallen else clampf(wide*1.185,.28,.495)
	var ratio:=maxf(1.,maxf(absf(local.x)/long,absf(local.y)/wide))
	var joint:=p+(local/ratio).rotated(e.angle)
	return Vector3(joint.x,e.get("height",0.)+e.get("axle_rise",0.)+e.get("deck_rise",0.)+lift,joint.y)

# A portable post has no UI stroke. Resolve the linked driver's current
# bumper every frame, and let go if either actor disappears or turns away.
func released(event:Dictionary,time:float):
	if event.kind=="act" and event.type in ["gang","capstan"]:
		strokes[event.tower_id]=[event.target_id,time]
		# One movement and sound, but a twin pull reaches both couplings.
		if event.has("second_id"):strokes[-event.tower_id]=[event.second_id,time]
		else:strokes.erase(-event.tower_id)

static func _port_yaw(map,point:Vector2)->float:
	var near:=Vector2.INF
	for road in [map.road,map.lower,map.third]:
		for v in road:
			if point.distance_squared_to(v)<point.distance_squared_to(near):near=v
	return -point.angle_to_point(near)

static func mooring_eye(branch:int)->Vector3:
	return Vector3(.471,1.919,.365) if branch==1 else Vector3(.245,1.528,.365)

static func pull_time(kind:String)->float:
	return .53 if kind=="gang" else .81

func pull(eye:Vector3,bite:Vector3,f:float,deck:=0.):
	if 0.<=f and f<1.:
		pay(eye,bite,smoothstep(0.,.13,f)*(1.-smoothstep(.83,1.,f)),sin(PI*f),.0,deck)

func _visiting(host,g,t:Dictionary,now:float,key:int):
	if not strokes.has(key):return
	var call:Array=strokes[key]
	var f:float=(now-call[1])/pull_time(t.type)
	if f<0. or f>=1.:
		strokes.erase(key)
		return
	var pos:=Vector2(t.x,t.z)
	var foot:=Vector3(t.x,.02,t.z)
	var eye:=Vector3.INF
	if t.type=="capstan":
		var port:=mooring_eye(t.branch)
		var turn:=_port_yaw(g.map,pos)
		eye=foot+port.rotated(Y,turn)
	elif host.has_method("travelling_eye"):
		eye=host.travelling_eye(t.id)
	if not eye.is_finite():return
	for e in g.enemies:
		if e.id!=call[0]:continue
		if e.type=="chain" and g.map.id=="canal":break # local scenery handles the cut cart
		if not g._valid_side(t,e):break
		pull(eye,hitch(e,eye,false),f,e.get("height",0.))
		return
	strokes.erase(key)

func sync(host,g,now:float):
	begin(2*g.towers.size()+g.wrecks.size(),not host.sun.shadow_enabled)
	for t in g.towers:
		if t.type in ["capstan","gang"]:
			_visiting(host,g,t,now,t.id)
			if t.type=="gang":_visiting(host,g,t,now,-t.id)
		if t.type!="winch" or t.get("latch",-1)<0:continue
		for cab in g.enemies:
			if cab.id!=t.latch:continue
			var start:=exit_at(t,false,host.instances[-t.id].scale.x)
			pay(start,hitch(cab,start,false),1.,smoothstep(0.,.18,t.line_time),.0,cab.get("height",0.))
			break
	for w in g.wrecks:
		var id:int=w.get("reeling",-1)
		if id>=0 and w.owner<0:
			var t:Dictionary=g.tower_at(id)
			if not t or not host.instances.has(-id):continue
			var start:=exit_at(t,true,host.instances[-id].scale.x)
			var f:float=w.wound/g.reel_seconds()
			pay(start,hitch(w,start,true),smoothstep(0.,.14,f),f,.0,w.get("height",0.))
		elif w.owner>=0:
			for cab in g.enemies:
				if cab.id!=w.owner or cab.type!="scrapper":continue
				var eye:Vector3=host.socket_world(cab.id,cab.get("trial","scrapper"))
				if not eye.is_finite():
					eye=Vector3(cab.x,cab.get("height",0.)+.52,cab.z)
				var f:float=1. if w.hooked else clampf(cab.hook_time/cab.get("hook_seconds",g.HOOK_SECONDS),0.,1.)
				pay(eye,hitch(w,eye,true),smoothstep(0.,.36,f),f,cab.get("height",0.),w.get("height",0.))
				break
	end()
