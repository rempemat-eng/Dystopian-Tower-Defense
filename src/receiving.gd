extends Node3D
## The receiving stand shares the terminal tank's bottom draw. The float and
## beacon are world geometry, so they obey the same camera, depth and pause.
const Batch:=preload("res://src/fieldworks.gd")
const Yard:=preload("res://src/yard_steel.gd")
const Map:=preload("res://src/map.gd")
const Signs:=preload("res://src/soft_ground.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const FACE:=Vector3(0,.28,.96)
const RISE:=Vector3(0,.96,-.28)
const BLACK:=Color("242625")
const IRON:=Color("41413d")
const ZINC:=Color("838982")
const BONE:=Color("d7ceb1")
const CLAY:=Color("914d34")
const COPPER:=Color("b88342")
const PIPE:=Color("375e5a")
const Reserve:=preload("res://src/reserve.gd")
const TRAVEL:=1.07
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
	if glass.visible:glass.basis=Basis(X,RISE*(TRAVEL*displayed),FACE)
	needle.position=glass.position+RISE*(TRAVEL*displayed)+FACE*.019
	var elapsed:=time-_raid
	var flash:=elapsed>=0. and elapsed<RAID and (elapsed<.27 or elapsed>.39)
	alarm.visible=flash or not amount

func _paint(part:Batch,title:String)->MeshInstance3D:
	var m:=part.finish(title)
	var mat:=m.material_override as StandardMaterial3D
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	return m

# Protect the actual enamel plate, sight glass and alarm in the label
# layout. The three share an upright, even at the fuel berth.
func gauge_area()->Rect2:
	var top:=sign_face+RISE*.51
	var bottom:=glass.position-RISE*.12
	var a:=Map.screen(Map.projected_foot(top-X*.46))
	var b:=Map.screen(Map.projected_foot(bottom+X*.46))
	return Rect2(a,b-a).abs().grow(4.)

func _instrument(b:Batch):
	var color:Color=Reserve.ink(resource_id)
	var zero:=foot+Y*.505+Z*.134
	var mid:=zero+RISE*.538
	# Steel uprights carry a backward-raked gauge, bolted at both ends.
	for s:float in [-1.,1.]:
		var lower:=foot+X*.214*s
		var upper:=lower+Y*1.692-Z*.321
		b.beam(lower,upper,.082,.094,IRON)
		b.beam(lower+Y*.081-Z*.209,lower+Y*.501-Z*.09,.046,.051,ZINC)
		var bolt:=lower+Y*.146+Z*.062
		b.pipe(bolt-Z*.064,bolt+Z*.021,.032,CLAY,6)
	Yard._panel(b,mid,X*.332,RISE*.669,.159,BLACK,.096)
	Yard._panel(b,mid+FACE*.007,X*.318,RISE*.65,.011,ZINC,.09)
	Yard._panel(b,mid+FACE*.019,X*.286,RISE*.617,.017,IRON,.057)
	Yard._panel(b,mid+FACE*.028,X*.17,RISE*.571,.013,BLACK,.04)
	for j in 11:
		var tick:=zero+FACE*.036+RISE*(TRAVEL*j*.1)
		var w:=.059 if j%5==0 else .029
		var paint:=CLAY if j<3 else BONE
		for s:float in [-1.,1.]:
			Yard._face(b,tick+X*(.174+w)*s,X*w,RISE*(.017 if j%5 else .023),paint)
	var sign:=mid+RISE*.786
	sign_face=sign+FACE*.024
	Yard._panel(b,sign,X*.448,RISE*.166,.175,IRON)
	Yard._panel(b,sign+FACE*.009,X*.431,RISE*.153,.015,color.darkened(.53))
	Yard._stamp(b,sign_face,X*.343,RISE*.108,resource_id.to_upper())
	for s:float in [-1.,1.]:
		var bolt:=sign+X*.394*s+FACE*.018
		b.pipe(bolt-FACE*.011,bolt+FACE*.014,.019,BONE,6)
	var stock:=Batch.new()
	stock.quad(-X*.139,Y-X*.139,Y+X*.139,X*.139,color)
	stock.quad(X*.071+Z*.004,Y+X*.071+Z*.004,Y+X*.107+Z*.004,X*.107+Z*.004,color.lightened(.31))
	glass=_paint(stock,"SightGlass")
	glass.position=zero+FACE*.044
	var bar:=Batch.new()
	Yard._face(bar,Vector3.ZERO,X*.171,RISE*.044,BLACK)
	Yard._face(bar,FACE*.005,X*.168,RISE*.023,BONE)
	bar.triangle(-X*.138,-X*.234+RISE*.064,-X*.234-RISE*.064,Color("f4c273"))
	needle=_paint(bar,"Float")
	# A two-beat warning lens. Its cage and dark glass stay visible when idle.
	var lamp:=sign+RISE*.263-Z*.104
	b.pipe(lamp-Y*.18,lamp+Y*.031,.076,ZINC,10)
	b.pipe(lamp-Y*.061,lamp+Y*.074,.184,BLACK,12)
	b.pipe(lamp+Y*.063,lamp+Y*.242,.144,Color("703129"),12)
	b.pipe(lamp+Y*.236,lamp+Y*.279,.16,IRON,12,.116)
	for s:float in [-1.,1.]:
		var cage:=lamp+X*.131*s+Z*.091
		b.pipe(cage+Y*.059,cage+Y*.257,.016,ZINC,5)
	var lens:=Batch.new()
	lens.pipe(lamp+Y*.078,lamp+Y*.229,.152,Color("ec5037"),12)
	lens.pipe(lamp+Y*.172,lamp+Y*.211,.153,Color("ffaf79"),12)
	alarm=_paint(lens,"RaidAlarm")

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
	b.supply(foot+Y*.332,elbow,.101,-.056,PIPE)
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
	if fuel:
		# Bolt the fuel duty plate over the original tank's water seal.
		var face:=Signs.FACE
		var up:=Signs.RISE
		var panel:=end+Vector3(-.946,1.391,-1.895)+face*.107
		Yard._panel(b,panel,X*.467,up*.498,.039,BLACK)
		Yard._panel(b,panel+face*.005,X*.449,up*.478,.007,IRON)
		var can:=panel+face*.022-up*.062
		Yard._panel(b,can,X*.264,up*.289,.012,Reserve.ink("fuel"),.14)
		var boss:=can+face*.011
		for s:float in [-1.,1.]:
			var arm:=X*.181+up*.183*s
			Yard._face(b,boss,arm,X*.032-up*.031*s,CLAY)
		Yard._panel(b,boss+face*.005,X*.059,up*.076,.008,COPPER,.29)
		var handle:=can+up*.335+X*.083
		Yard._panel(b,handle,X*.153,up*.104,.012,Reserve.ink("fuel"))
		Yard._face(b,handle+face*.007,X*.092,up*.047,IRON)
		Yard._face(b,can-X*.184+up*.338,X*.082+up*.042,X*.026-up*.051,Reserve.ink("fuel"))
