extends Node3D
## The receiving stand shares the terminal tank's bottom draw. The float and
## beacon are world geometry, so they obey the same camera, depth and pause.
const Batch:=preload("res://src/fieldworks.gd")
const Kit:=preload("res://src/sight_glass.gd")
const Map:=preload("res://src/map.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const BLACK:=Color("242625")
const IRON:=Color("41413d")
const ZINC:=Color("838982")
const BONE:=Color("d7ceb1")
const CLAY:=Color("914d34")
const COPPER:=Color("b88342")
const PIPE:=Color("375e5a")
const Reserve:=preload("res://src/reserve.gd")
const TRAVEL:=Kit.GLASS_H
const RAID:=.73

var foot:Vector3
var resource_id:String
var site:String
var sign_face:Vector3
var glass:MeshInstance3D
var needle:MeshInstance3D
var alarm:MeshInstance3D
var displayed:=1.
var _wanted:=1.
var _initial:=1.
var _changed:=-INF
var _raid:=-INF

func _init(map:Map,stock:String):
	name="ReceivingStand"
	site=map.id
	resource_id=stock
	var end:=Vector3(map.DEPOT.x,0.,map.DEPOT.y)
	var base:=Batch.new()
	match site:
		"deadwater":_scale(base,end)
		"limekiln":_silo(base,end)
		"salt":_coupling(base,end)
		"coast":_quay(base,end)
		_:assert(false,"Missing depot survey")
	_instrument(base)
	add_child(base.finish("MeterAndSupply"))

func reset(amount:int,capacity:int):
	_raid=-INF
	_changed=-INF
	_wanted=clampf(float(amount)/capacity,0.,1.)
	_initial=_wanted
	advance(0.,amount,capacity)

func raid(time:float,lost:int):
	if lost>0:_raid=time

func advance(time:float,amount:int,capacity:int):
	var target:=clampf(float(amount)/capacity,0.,1.)
	if target!=_wanted:
		_initial=displayed
		_wanted=target
		_changed=time
	# The shift can end on this tick. Never freeze a partly full gauge at zero.
	displayed=lerpf(_initial,target,smoothstep(0.,.38,time-_changed)) if amount else 0.
	glass.visible=displayed>0.
	if glass.visible:glass.scale.y=displayed
	needle.position=glass.position+Y*(TRAVEL*displayed)
	var elapsed:=time-_raid
	var flash:=elapsed>=0. and elapsed<RAID and (elapsed<.27 or elapsed>.39)
	alarm.visible=flash or not amount

func _paint(part:Batch,title:String,luminous:=false)->MeshInstance3D:
	var m:=part.finish(title)
	if luminous:
		var mat:=m.material_override as StandardMaterial3D
		mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	return m

# Reserve the actual instrument, including the lamp and both flanges.
# Its housing and the moving liquid have independent heights.
func gauge_area()->Rect2:
	var top:=alarm.position+Y*.173-Z*.08
	var bottom:=glass.position-Y*Kit.GLASS_Y+Z*.058
	var a:=Map.screen(Map.projected_foot(top-X*.241))
	var b:=Map.screen(Map.projected_foot(bottom+X*.241))
	return Rect2(a,b-a).abs().grow(4.)

func _instrument(b:Batch):
	var color:Color=Reserve.ink(resource_id)
	var seat:=foot+Y*.146
	var coat:=COPPER if resource_id=="fuel" else PIPE
	Kit.sight(b,seat,IRON)
	# Small enamel issue tag. The count and alert remain on the Ledger.
	sign_face=seat+Y*1.229+Z*.083
	Kit.plate(b,sign_face,"06",.176,.093,coat,.061)
	# Bring the two equalising pipes down behind the instrument and
	# connect them to each site's takeoff below the dial.
	var return_z:=seat-Z*.207
	for h:float in [.275,1.167]:
		b.pipe(seat+Y*h-Z*.106,return_z+Y*h,.026,coat,10)
	b.pipe(return_z+Y*.075,return_z+Y*1.183,.028,coat,10)
	b.pipe(return_z+Y*.16,return_z+Y*.199,.043,CLAY,10)
	var run:=return_z+Y*.075
	match site:
		"deadwater":
			b.pipe(run,run+X*.409,.029,coat)
			b.pipe(run+X*.409,foot+Y*.332+X*.409,.029,coat)
		"limekiln":
			var edge:=run+X*.307
			var back:=edge+Z*.438
			b.pipe(run,edge,.029,coat)
			b.pipe(edge,back,.029,coat)
			b.pipe(back,foot+Y*.323+Z*.263,.029,coat)
		"salt":
			b.pipe(run,run+X*.418,.029,coat)
			b.pipe(run+X*.418,foot+Y*.289+X*.418,.029,coat)
		"coast":
			b.pipe(run,foot+Y*.532-Z*.331,.029,coat)
	glass=_paint(Kit.level(color),"SightGlass")
	glass.position=seat+Y*Kit.GLASS_Y+Z*.1
	var bounds:=glass.mesh.get_aabb()
	needle=_paint(Kit.rider(bounds.size.x*.5,bounds.end.z),"Float")
	var hood:=seat+Y*Kit.LID
	Kit.cage(b,hood)
	alarm=_paint(Kit.light(),"RaidAlarm",true)
	alarm.position=hood

# A short branch from the existing bottom draw ends at the weigh lane.
func _scale(b:Batch,end:Vector3):
	foot=end+Vector3(-.462,0.,-1.992)
	b.block(foot,Vector3(1.087,.238,.704),.064,ZINC)
	for j in 4:
		var shoe:=foot+X*(j-1.5)*.233
		b.block(shoe+Y*.136,Vector3(.221,.055,.584),.016,Color("795d48").darkened(.025*j))
	var elbow:=Vector3(-22.128,.326,foot.z)
	# Take the gauge branch beneath the unloading door and its barrels.
	# Two entry sleeves meet the reservoir's original low outlet.
	var tap:=Vector3(elbow.x,.384,4.703)
	for point:Vector3 in [tap,elbow]:
		b.pipe(Vector3(point.x,-.32,point.z),point+Y*.037,.103,PIPE,14)
		b.pipe(Vector3(point.x,-.062,point.z),Vector3(point.x,.078,point.z),.178,ZINC,14)
		b.pipe(point-Y*.137,point-Y*.086,.123,CLAY,12)
	b.pipe(Vector3(tap.x,-.32,tap.z),Vector3(elbow.x,-.32,elbow.z),.099,PIPE,10)
	b.supply(foot+Y*.332+X*.394,elbow,.101,-.056,PIPE)
	var spindle:=foot+Y*.316+X*.409
	b.pipe(spindle,spindle+Y*.341,.057,CLAY)
	b.pipe(spindle+Y*.326,spindle+Y*.39,.132,COPPER,10)
	# Inspection bollard at the back of the crew bay.
	var post:=foot-X*.436+Z*.182
	b.pipe(post+Y*.109,post+Y*.606,.067,IRON)
	b.pipe(post+Y*.415,post+Y*.519,.071,BONE)

# The Cut has a sheltered scale office on the apron behind two existing lamps.
func _silo(b:Batch,end:Vector3):
	foot=end+Vector3(-1.994,0.,1.893)
	b.block(foot,Vector3(1.336,.248,.934),.128,Color("706e63"))
	var rear:=foot+Y*.354+Z*.263
	# Pick up the visible main that runs through the existing silo foot.
	var collar:=Vector3(rear.x,.357,13.72)
	b.pipe(collar-X*.091,collar+X*.091,.183,CLAY,12)
	b.pipe(collar+Z*.032,rear,.104,IRON,10)
	b.pipe(rear-Y*.302,rear+Y*.065,.13,CLAY)
	for s:float in [-1.,1.]:
		var post:=foot+X*.529*s-Z*.387
		b.beam(post,post+Y*1.722,.092,.092,CLAY)
		b.beam(post+Y*1.257,post+Y*1.642-Z*.379,.051,.064,ZINC)
	b.roof(foot+Y*1.728-Z*.362,-Z*.527-Y*.118,1.342,[IRON,ZINC,IRON,CLAY,IRON],false)

# A pile shoe carries the yard coupling above the brine and the bund wall.
func _coupling(b:Batch,end:Vector3):
	foot=end+Vector3(.636,0.,1.881)
	for s:float in [-1.,1.]:
		var toe:=foot+X*.367*s
		b.pipe(toe-Y*1.039,toe+Y*.076,.116,IRON,10)
		b.pipe(toe-Y*.326,toe-Y*.199,.142,CLAY,10)
		b.beam(toe-Y*.679,foot-X*.318*s,.064,.067,ZINC)
	b.block(foot+Y*.046,Vector3(1.144,.178,.711),.072,IRON)
	var joint:=foot+Y*.351+X*.419
	b.pipe(joint-Y*.26,joint+Y*.141,.125,CLAY,12)
	# Enter on the north wall, leaving the tank ladder free to the east.
	var bend:=Vector3(joint.x,.376,8.087)
	var neck:=Vector3(24.811,bend.y,bend.z)
	b.supply(joint,bend,.085,-.886,PIPE)
	b.pipe(bend+X*.061,neck-X*.038,.089,IRON)
	b.pipe(neck,neck+Z*.561,.093,PIPE)
	b.pipe(neck+Z*.152,neck+Z*.213,.121,CLAY)
	for j in 5:
		var block:=foot+X*(j-2)*.217+Z*.353+Y*.05
		b.box(block,Vector3(.189,.084,.027),COPPER if j%2 else BLACK)

# A flanged shore manifold on the end of the sea wall. The alternate
# fuel shift has its own amber transfer line and two isolated strainers.
func _quay(b:Batch,end:Vector3):
	foot=end+Vector3(.487,0.,-2.225)
	var fuel:=resource_id=="fuel"
	var coat:=COPPER if fuel else PIPE
	b.block(foot,Vector3(1.097,.317,.778),.082,IRON)
	for j in (2 if fuel else 1):
		var top:=foot+Y*(.532+.301*j)-Z*.331
		b.pipe(top-X*1.107,top+X*.421,.091,coat,12)
		var joint:=top-X*.654
		b.pipe(joint-X*.044,joint+X*.033,.138,CLAY,12)
		b.pipe(joint-X*.017,joint+X*.005,.143,ZINC,12)
		if j==0:b.pipe(top+X*.422,foot+X*.422-Z*.331,.105,IRON,10)
		else:b.pipe(top+X*.422-Y*.308,top+X*.422,.114,CLAY,10)
	var lip:=foot+Z*.292
	b.beam(lip-X*.455+Y*.156,lip+X*.457+Y*.156,.116,.109,coat)
