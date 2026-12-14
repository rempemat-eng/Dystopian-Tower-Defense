extends Node3D
## The yard winch pulls a loose wreck to the scrap hopper. The carriage,
## cable and overturned Bowser are built once and follow the same phase.
const Batch:=preload("res://src/quarry_mesh.gd")
const MapDef:=preload("res://src/map.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const INK:=Color("1c2432")
const PLATE:=Color("5f5560")
const GOLD:=Color("ffbf30")
const RUST:=Color("a54428")
const CAP:=Color("f7e8c1")
const TEAL:=Color("1b7878")
const JOINT:=Vector3(0,1.52,-.71)
const TIP:=Vector3(3.51,1.494,0)
const REST:=-2.876
var map: MapDef
var arm:MeshInstance3D
var wire:MeshInstance3D
var magnet:MeshInstance3D
var wreck:Node3D
var _last:=Vector2.INF
var _road_angle:=0.
var _active:=false
var _time:=0.

func _init(layout:MapDef):
	map=layout

func _ready():
	_platform()
	_jib()
	_hook()
	# Match the overturned hauler in Rigs, including its vertex paint.
	wreck=preload("res://art/hauler.glb").instantiate()
	wreck.scale=Vector3(.68,.52,.80)
	for part in wreck.find_children("*","MeshInstance3D",true,false):
		for i in part.mesh.get_surface_count():
			var mat=part.get_active_material(i)
			if mat is StandardMaterial3D:
				mat.vertex_color_use_as_albedo=true
				mat.vertex_color_is_srgb=false
	add_child(wreck)
	hoist(Vector2.ZERO,-1.)

func _platform():
	var b:=Batch.new()
	b.block(-Y*.568,Vector3(3.85,.41,3.08),.231,INK)
	for side in [-1.,1.]:
		var track:Vector3=X*1.41*side-Y*.365
		b.beam(track-Z*1.461,track+Z*1.461,.302,.153,PLATE)
		b.beam(track-Z*1.431+Y*.09,track+Z*1.431+Y*.09,.123,.095,CAP)
		b.beam(track-Z*1.211+Y*.26,track+Z*1.194+Y*.26,.437,.249,INK)
		b.beam(track-Z*1.188+Y*.38,track+Z*1.171+Y*.38,.406,.102,RUST)
	var foot:=-Z*.71
	b.block(foot+Y*.086,Vector3(3.34,.33,1.2),.076,GOLD)
	b.pipe(foot+Y*.16,foot+Y*1.316,.651,PLATE,12,.452)
	for h in [.33,.761,1.271]:
		var p:Vector3=foot+Y*h
		b.pipe(p,p+Y*.123,.685,INK,12)
	b.pipe(foot+Y*1.321,foot+Y*1.433,.742,GOLD,12)
	# Low-sided skip in front of the turntable.
	var skip:=Z*.517
	var low:=b.rim(skip-Y*.376,1.036,.473,.133,0.)
	var rim:=b.rim(skip+Y*.51,1.253,.873,.139,0.)
	b.band(low,rim,RUST)
	b.cap(rim,INK)
	for j in 3:
		var p:=skip+Z*(.64+.102*j)+Y*(.19+.144*j)
		b.beam(p-X*1.12,p+X*1.12,.133,.141,PLATE if j<2 else GOLD)
	for i in 6:
		var p:=skip+Y*.28+Z*1.01+X*(i-2.5)*.354
		b.beam(p-X*.08-Y*.104,p+X*.08+Y*.104,.111,.139,INK)
	for s in [-1.,1.]:
		var near:Vector3=skip+X*1.217*s+Y*.503
		b.beam(near-Z*.73,near+Z*.753,.131,.116,GOLD)
		b.pipe(near+Z*.698,near+Z*.698+Y*.247,.086,CAP)
	add_child(b.finish("ScrapHopper"))

func _jib():
	var b:=Batch.new()
	b.block(-X*.363,Vector3(2.04,.222,1.061),.122,INK)
	b.block(-X*.934+Y*.298,Vector3(.828,.642,1.12),.087,RUST)
	b.block(-X*.365+Y*.495,Vector3(.857,1.029,.965),.11,GOLD)
	b.block(-X*.314+Y*.658,Vector3(.862,.43,.989),.044,INK)
	b.block(-X*.307+Y*.69,Vector3(.871,.294,1.002),.056,TEAL)
	b.block(-X*.341+Y*1.061,Vector3(1.107,.161,1.118),.065,GOLD)
	for s in [-1.,1.]:
		var side:Vector3=Z*.319*s
		var heel:=X*.218+Y*.034+side
		var end:=TIP+side*.68
		var chord:=Y*.339-X*.095
		b.beam(heel,end,.116,.142,GOLD)
		b.beam(heel+chord,end+chord,.087,.11,GOLD)
		for i in 9:
			var a:=heel.lerp(end,i/9.)
			var z:=heel.lerp(end,(i+1)/9.)
			b.beam(a,z+chord,.067,.069,GOLD)
			b.beam(a+chord,z,.045,.071,RUST)
		var apex:=side-X*.323+Y*1.926
		b.beam(apex,side-X*.591+Y*1.072,.079,.125,GOLD)
		b.pipe(apex,side-X*1.243+Y*.351,.036,INK)
		b.pipe(apex,end+chord,.033,INK)
		for j in 4:
			b.box(side*1.80-X*(.769+.129*j)+Y*.315,Vector3(.063,.42,.056),INK)
	b.pipe(TIP-Z*.316,TIP+Z*.316,.241,INK)
	b.pipe(TIP-Z*.34,TIP+Z*.34,.148,GOLD)
	b.pipe(TIP-Z*.355,TIP+Z*.355,.066,PLATE)
	arm=b.finish("RecoveryJib")
	arm.position=JOINT
	add_child(arm)

func _hook():
	var b:=Batch.new()
	b.pipe(Vector3.ZERO,X,.031,INK,5)
	wire=b.finish("Cable")
	wire.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(wire)
	b=Batch.new()
	b.pipe(-Y*.174,Y*.11,.416,INK,10,.316)
	b.pipe(-Y*.111,Y*.037,.433,GOLD,10,.392)
	b.pipe(Y*.08,Y*.203,.161,INK)
	for i in 6:
		var dir:=X.rotated(Y,i*TAU/6.)
		b.beam(dir*.418-Y*.103,dir*.406+Y*.021+dir.cross(Y)*.127,.067,.092,INK)
	magnet=b.finish("LiftingMagnet")
	add_child(magnet)

func _connect():
	var from:=arm.transform*TIP
	var to:=magnet.position+Y*.194
	var axis:=to-from
	var side:=axis.cross(Y if absf(axis.normalized().y)<.95 else Z).normalized()
	wire.transform=Transform3D(Basis(axis,side,axis.normalized().cross(side)),from)

func _parked() -> Vector3:
	var tip:=JOINT+TIP.rotated(Y,REST+.049*sin(_time*.35))
	return tip-Y*(2.139+.147*sin(_time*.61))+Z*.058*sin(_time*1.21)

func advance(time:float):
	_time=time
	if not _active:
		arm.rotation.y=REST+.049*sin(time*.35)
		magnet.position=_parked()
		_connect()

func _tangent(source:Vector2) -> float:
	var best:=INF
	var result:=0.
	for i in map.road.size()-1:
		var a:=map.road[i]
		var z:=map.road[i+1]
		var distance:=Geometry2D.get_closest_point_to_segment(source,a,z).distance_squared_to(source)
		if distance<best:
			best=distance
			result=(z-a).angle()
	return -result-.35

func hoist(source:Vector2,phase:float):
	_active=phase>=0. and phase<=1.
	wreck.visible=_active
	if not _active:
		advance(_time)
		return
	if _last!=source:
		_road_angle=_tangent(source)
		_last=source
	var start:=Vector3(source.x,.54,source.y)-position
	var shift:=smoothstep(.128,.88,phase)
	var lift:=smoothstep(.086,.268,phase)*(1.-smoothstep(.739,.91,phase))
	var swing:=sin(phase*TAU)*lift
	# A taut first lift, short lateral swing under load and a last drop
	# below the striped lip. The same transform works after a seek.
	wreck.position=start.lerp(Y*.11,shift)+Y*(lift*1.86)+X*.21*swing
	wreck.rotation=Vector3(.25+.217*swing,lerp_angle(_road_angle,0.,shift),PI-.084*swing)
	magnet.position=wreck.position+Y*.661
	arm.rotation.y=-atan2(start.z-JOINT.z,start.x)
	var reach:=smoothstep(0.,.188,phase)*(1.-smoothstep(.849,1.,phase))
	if reach<1.:
		arm.rotation.y=lerp_angle(REST+.049*sin(_time*.35),arm.rotation.y,reach)
	var contact:=smoothstep(0.,.086,phase)*(1.-smoothstep(.91,1.,phase))
	if contact<1.: magnet.position=_parked().lerp(magnet.position,contact)
	_connect()
