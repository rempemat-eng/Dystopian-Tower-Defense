extends RefCounted
## The dispatch docket stays visible across the three vehicles on each call.
## Service changes to a donor stay on its existing animated surfaces. In
## particular the auger bit, tow sheave, tailboard and slide are not replaced.
const ENTRIES := {
	"bike":["Runner","bike",["File bags","Wash scout","Last light"]],
	"buggy":["Buggy","buggy",["Hand signals","Water detail","Head escort"]],
	"hauler":["Bowser","hauler",["Rail bumper","Hose wagon","Drinking water"]],
	"scrapper":["Picker","scrapper",["Sling crew","Tyre hoist","Roadside shop"]],
	"kite":["Glider","kite",["Long glide","Flood landing","Ridge patch"]],
	"crawler":["Auger","crawler",["Rock guard","Twin filters","Cable run"]],
	"tipper":["Lime tipper","tipper",["Face screen","Split sheet","High sides"]],
	"flatbed":["Recovery flatbed","flatbed",["Cable pull","Wheel skates","Bottle rack"]],
	"tender":["Tender","tender",["Gate launch","Pilot shelter","Rescue davit"]]
}
const P:=preload("res://src/props.gd")
const Shop:=preload("res://src/buggy.gd")
const Works:=preload("res://src/coachwork.gd")
const Fleet:=preload("res://src/fleet.gd")
const Ticket:=preload("res://src/dispatch.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const FEET:=[-1.,1.]
const TAR:=Color("272826")
const DARK:=Color("3b4140")
const ZINC:=Color("988d7d")
const EDGE:=Color("bbaf93")
const OXIDE:=Color("89412d")
const CLAY:=Color("ab5635")
const BRASS:=Color("d39b4d")
const SLATE:=Color("4b6370")
const TIN:=Color("827f6c")
const SAGE:=Color("73765b")
const MARINE:=Color("2f5657")
const CLOTH:=Color("ad8a65")
const PAPER:=Color("daceab")
var p:=P.new()
var unit:=1.
var job:=0
var coats:={}
var rig:Node3D

const Final:=preload("res://src/final_rigs.gd")
const Kiln:=preload("res://src/kiln_rigs.gd")
const Exchange:=preload("res://src/exchange_rigs.gd")
const BOOK:="res://art/haul_shift.res"
static var _issue_book:Dictionary=load(BOOK).get_meta("dispatch") if ResourceLoader.exists(BOOK) else {}
static var _bogie:Mesh

# Signed docket numbers are stable across saves and independent of frame
# timing. The first issue and the guide share the same bodies.
static func pick(docket:int)->int:
	return posmod((docket-1)+(docket-1)/7,3)

# Height of the rolled cage (including its roof load) at both limits of
# the tow articulation, to put its lowest point 35 mm above the road.
const REST:=[Vector2(.547,.596),Vector2(.576,.579),Vector2(.506,.536)]
static func wreck_rest(docket:int,loose:float)->float:
	var h:Vector2=REST[pick(docket)]
	return lerpf(h.x,h.y,loose)

static func accepts(key:String,model:Node3D)->bool:
	if model is Fleet.Drive:return key==model.kind
	match key:
		"buggy":return model is Shop
		"flatbed":return model is Exchange.Flatbed
		"tipper":return model is Kiln.Tipper
		"tender":return model is Final.Tender
	return false

class Running extends RefCounted:
	var front:MeshInstance3D
	var rear:MeshInstance3D
	var center:Vector3
	var rear_center:Vector3
	var radius:=0.
	var travel:=0.
	var steering:=0.
	var retractable:=false
	var sway:=1.

	func advance(distance:float,turn:float,phase:float):
		var afloat:=0.
		if retractable:
			afloat=clampf(front.get_parent().position.y/.174,0.,1.)
		# Existing free axles keep their actual radius and rolling phase.
		# Turn is the signed bearing error already filtered by the chassis.
		steering=clampf(turn*1.36,-.204,.204)*(1.-afloat)
		travel=.009*sway*(1.-afloat)
		front.position.y=center.y-travel*sin(phase+.64)
		front.rotation.y=steering
		if radius>0.:
			front.rotation.z=-distance/radius
		if rear:
			rear.position.y=rear_center.y-travel*sin(phase-1.18)
			if retractable:rear.rotation.z=-distance/radius

static func _front(parent:Node3D,wheel:Mesh,at:Vector3,paint:Material)->MeshInstance3D:
	var front:=MeshInstance3D.new()
	front.name="Front"
	front.mesh=wheel
	front.material_override=paint
	front.position=at
	parent.add_child(front)
	return front

static func _running(key:String,model:Node3D,part:MeshInstance3D)->Running:
	if key in ["crawler","kite"]:return null
	var live:=Running.new()
	if model is Fleet.Drive:
		live.front=_front(model,model.steering.mesh,model.steering.at,part.material_override)
		live.radius=model.radius
		live.sway=.72 if key=="bike" else 1.
	elif model is Final.Tender:
		if not _bogie:
			var stock:=P.new()
			for side:float in FEET:
				Works.wheel(stock,Vector3.ZERO,side,Final.PILOT_TIRE,.19,.351,Final.STEEL,10)
			for i in stock.colors.size():stock.colors[i]=stock.colors[i].srgb_to_linear()
			var axle:=stock.mesh(true)
			_bogie=axle.mesh
			axle.free()
		# Preserve the entire deployment stroke. Both axles lift together.
		var lift:=Node3D.new()
		lift.name="Retract"
		lift.position=model.running.position
		model.add_child(lift)
		live.rear=model.running
		live.rear.reparent(lift,false)
		live.rear.mesh=_bogie
		live.rear.position=Final.PILOT_REAR
		model.running=lift
		live.front=_front(lift,_bogie,Final.PILOT_FRONT,part.material_override)
		live.radius=Final.PILOT_TIRE
		live.retractable=true
	else:
		live.front=model.front
		live.rear=model.rear
	live.center=live.front.position
	if live.rear:live.rear_center=live.rear.position
	return live

# Only immutable meshes are shared. Lights, contact poses, suspension and
# every handoff between a working flatbed and its Buggy remain per vehicle.
static func fit(key:String,variant:int,model:Node3D)->Running:
	if key not in ENTRIES or variant<0 or variant>2 or not is_instance_valid(model):return null
	if not accepts(key,model) or model.has_meta("docket"):return null
	var code:=key+str(variant)
	var body:=model.get_node("Paint") as MeshInstance3D
	if not _issue_book.has(code):
		var maker:=new()
		maker.job=variant
		maker.rig=model
		maker._build(key)
		var surfaces:={"body":body.mesh}
		if model is Fleet.Drive:
			surfaces.frames=model.frames
			surfaces.body=model.frames[0]
		if model is Kiln.Tipper:surfaces.tray=model.bed.mesh
		_issue_book[code]=surfaces
	else:
		var kit:Dictionary=_issue_book[code]
		if model is Fleet.Drive:
			# Resource metadata serializes arrays untyped. Restore the driver
			# contract once on first assignment without mutating its donor.
			if not kit.frames.is_typed():
				var issued:Array[Mesh]=[]
				issued.assign(kit.frames)
				kit.frames=issued
			model.frames=kit.frames
			body.mesh=model.frames[model.pose]
		else:body.mesh=kit.body
		if model is Kiln.Tipper:model.bed.mesh=kit.tray
	model.set_meta("docket",variant)
	return _running(key,model,body)

func _build(key:String):
	match key:
		"bike":
			unit=Fleet.RUNNER_UNIT
			_bike()
		"buggy","flatbed":
			unit=Shop.UNIT
			_pickup(key=="flatbed")
		"hauler","scrapper":
			unit=Shop.UNIT
			_lorry(key=="scrapper")
		"crawler":_gallery()
		"tender":_launch()
		"tipper":_lime()
		"kite":_sail()
		_:assert(false,"Unissued chassis")
	_issue(rig.get_node("Paint"))

# Repaint specific pressings, not the whole vehicle. Godot packs its
# vertex colours in *linear* bytes. Never change a shared source mesh.
func _paint(issued:Color,replacement:Color):
	var key:=issued.srgb_to_linear()
	coats[key.to_rgba32()]=replacement.srgb_to_linear()
	# A packed mesh can truncate a channel instead of rounding.
	var floor_key:=Color(floorf(key.r*255.)/255.,floorf(key.g*255.)/255.,floorf(key.b*255.)/255.)
	coats[floor_key.to_rgba32()]=replacement.srgb_to_linear()

func _issue(part:MeshInstance3D):
	if unit!=1.:p.verts=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*unit),Vector3.ZERO)*p.verts
	for i in p.colors.size():p.colors[i]=p.colors[i].srgb_to_linear()
	if part.name=="Paint" and rig is Fleet.Drive:
		# Keep the rolling animation on the same single draw surface.
		var fresh:Array[Mesh]=[]
		for mesh in rig.frames:fresh.append(_body(mesh))
		rig.frames=fresh
		part.mesh=fresh[rig.pose]
	else:part.mesh=_body(part.mesh)
	p=P.new()
	coats.clear()

func _body(source:Mesh)->ArrayMesh:
	var data:=source.surface_get_arrays(0)
	var colors:PackedColorArray=data[Mesh.ARRAY_COLOR]
	var vertices:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
	var normals:PackedVector3Array=data[Mesh.ARRAY_NORMAL]
	var indices:PackedInt32Array=data[Mesh.ARRAY_INDEX]
	for i in colors.size():
		var old:=colors[i].to_rgba32()
		if coats.has(old):colors[i]=coats[old]
	if rig is Fleet.Drive and rig.steering:
		var axle:Dictionary=rig.steering
		var roll:=indices.slice(0,axle.first)
		roll.append_array(indices.slice(axle.first+axle.count))
		indices=roll
	var first:=vertices.size()
	for i in p.verts.size():indices.append(first+i)
	vertices.append_array(p.verts)
	normals.append_array(p.normals)
	colors.append_array(p.colors)
	data[Mesh.ARRAY_VERTEX]=vertices
	data[Mesh.ARRAY_NORMAL]=normals
	data[Mesh.ARRAY_COLOR]=colors
	data[Mesh.ARRAY_TANGENT]=null
	data[Mesh.ARRAY_INDEX]=indices
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	return mesh

func _rod(a:Vector3,b:Vector3,r:float,paint:Color,n:=5):
	Works.tube(p,a,b,r,paint,n)

func _pin(a:Vector3,b:Vector3,r:float,paint:Color,n:=8):
	Shop._tube(p,a,b,r,paint,n)

func _plate(at:Vector3,u:Vector3,v:Vector3,paint:Color):
	Shop.plate(p,at,u,v,paint)

func _brace(a:Vector3,b:Vector3,r:float,paint:Color):
	_rod(a,b,r,paint,4)

func _press(at:Vector3,size:Vector3,paint:Color):
	Works.press(p,at,size,paint,minf(size.x,minf(size.y,size.z))*.134)

# Glazing behind an angle-iron frame and expanded mesh. Leave a clear
# band above the wires so the outline of the glass survives at play scale.
func _screen(a:Vector3,b:Vector3,c:Vector3,d:Vector3,r:float,paint:Color):
	_brace(a,b,r,paint)
	_brace(b,c,r,paint)
	_brace(c,d,r,paint)
	_brace(d,a,r,paint)
	for i in 6:
		var f:float=(i+1.)/7.
		_brace(a.lerp(b,f),d.lerp(c,f),r*.46,DARK)
	for f:float in [.28,.55]:
		_brace(a.lerp(d,f),b.lerp(c,f),r*.46,ZINC)
	p.quad(d,c,c.lerp(b,.13),d.lerp(a,.15),paint)

func _patch(at:Vector3,u:Vector3,v:Vector3,paint:Color):
	var n:=v.cross(u).normalized()*u.length()*.022
	if n.dot(at)<0:n=-n
	_plate(at,u,v,DARK)
	_plate(at+n,u*.96,v*.91,paint)
	Shop.wear(p,at+n*2.-u*.89+v*.89,u*.95,-v*.95,OXIDE)
	for s:float in FEET:
		_plate(at+n*2.+u*s*.796-v*.634,u*.054,v*.069,EDGE)

func _chain(a:Vector3,b:Vector3,fall:Vector3,r:float):
	var last:=a
	for j in 12:
		var f:=(j+1.)/12.
		var q:=a.lerp(b,f)+fall*(4.*f*(1.-f))
		_rod(last,q,r if j%2 else r*1.32,TAR if j%2 else ZINC,4)
		last=q

func _tire(at:Vector3,axis:Vector3,r:float):
	var front:=at+axis*r*.307
	var back:=at-axis*r*.307
	_rod(front,back,r,TAR,14)
	_rod(front,back,r*.595,DARK,14)
	for side:float in FEET:
		var face:=at+axis*r*.307*side
		Works.rim(p,face,axis*side,r*.777,r*.422,TAR)
		Works.rim(p,face+axis*side*.005,axis*side,r*.62,r*.057,ZINC)
	var u:=X if absf(axis.x)<.9 else Y
	for i in 12:
		var spoke:=u.rotated(axis,TAU*i/12.)
		_plate(at+spoke*r*1.006,axis*r*.233+axis.cross(spoke)*r*.071,axis.cross(spoke)*r*.081,DARK)

func _roll(at:Vector3,axis:Vector3,r:float,length:float,paint:Color):
	var a:=at-axis*length*.5
	var b:=at+axis*length*.5
	_pin(a,b,r,paint,10)
	for f:float in [.16,.814]:
		var point:=a.lerp(b,f)
		_rod(point-axis*length*.033,point+axis*length*.033,r*1.042,TAR,10)
	for side:float in FEET:
		var face:=at+axis*length*.501*side
		Shop.disk(p,face,axis*side,r*.76,paint.darkened(.19),9)
		Shop.disk(p,face+axis*side*r*.018,axis*side,r*.29,paint,7)

func _can(at:Vector3,paint:Color):
	_press(at,Vector3(.323,.447,.169),paint)
	_press(at+Y*.241,Vector3(.176,.115,.068),DARK)
	_press(at+Y*.231,Vector3(.106,.057,.081),paint)
	_pin(at+X*.109+Y*.197,at+X*.127+Y*.249,.045,ZINC)
	for side:float in FEET:
		var eye:=at+Z*.09*side
		for m:float in FEET:
			_plate(eye,X*.014,Y*.127+X*m*.095,paint.lightened(.137))
		_plate(eye+Z*.006*side,X*.161,Y*.028,DARK)

# Both tyres, swingarm, fork and courier remain visible. The panniers are
# clipped to the sprung frame, never carried by the rear mudguard itself.
func _bike():
	_paint(Fleet.RED,[OXIDE,SLATE,MARINE][job])
	_paint(Fleet.RUST,[SAGE,OXIDE,TIN][job])
	for side:float in FEET:
		var knee:=Vector3(.14,.722,.229*side)
		_rod(knee,Vector3(-.07,.834,.206*side),.024,SAGE)
		var cheek:=Vector3(-.74,.862,.161*side)
		_brace(cheek,cheek-Y*.306,.023,ZINC)
		_brace(cheek-Y*.306,Vector3(-.407,.777,.09*side),.021,TAR)
		# Hand guards in the driver's glove line.
		var grip:=Vector3(.494,1.114,.343*side)
		_plate(grip,Y*.049,Z*.094,OXIDE if side<0 else PAPER)
		_brace(grip+Z*.084*side,grip-X*.095+Z*.051*side,.014,DARK)
	match job:
		0:
			# Waterproof signed dockets on one side, tool wrap on the other.
			for side:float in FEET:
				var case:=Vector3(-.722,.711,.234*side)
				if side>0:
					_press(case,Vector3(.437,.374,.179),SAGE)
					_patch(case+Z*.096,X*.195,Y*.131,CLOTH)
					_press(case+Y*.129,Vector3(.464,.108,.194),TIN)
					for d:float in FEET:
						_plate(case+Z*.108+X*.13*d,Y*.178,X*.023,DARK)
				else:_roll(case,X,.126,.483,CLOTH)
			# A short off-white rally fairing, pinched around the headlamp.
			var a:=Vector3(.588,1.016,0)
			var b:=Vector3(.46,1.345,0)
			p.quad(a-Z*.128,a+Z*.128,b+Z*.164,b-Z*.164,SLATE)
			_plate(a.lerp(b,.53)+X*.011,Z*.149,Vector3(-.032,.084,0),PAPER)
			Shop.disk(p,a-Y*.021+X*.016,X,.086,Fleet.LAMP)
		1:
			# Stream sampler. Two plugged metal flasks in a welded carrier,
			# a rolled flood chart and a high inlet above the spray line.
			for i in 2:
				var q:=Vector3(-.819+i*.228,.565,.248)
				_pin(q,q+Y*.301,.097,TIN if i else CLAY,9)
				_pin(q+Y*.295,q+Y*.36,.057,EDGE)
				_rod(q+Y*.136,q+Y*.184,.101,DARK,9)
			_roll(Vector3(-.735,.739,-.242),X,.105,.481,SLATE)
			_roll(Vector3(-.231,1.199,0),Z,.114,.428,CLOTH)
			var pipe:=Vector3(.309,1.193,-.122)
			_rod(Vector3(.093,.61,-.141),pipe,.044,TAR)
			_pin(pipe-Y*.03,pipe+Y*.036,.061,EDGE)
			_patch(Vector3(-.005,1.269,.207),X*.079,Y*.072,CLAY)
		2:
			# Night convoy pilot. Twin lamps, chromed fork and the striped
			# pennant which identifies the last rider in a flight.
			for side:float in FEET:
				var lamp:=Vector3(.618,1.043,.122*side)
				_pin(lamp-X*.103,lamp,.091,ZINC)
				Shop.disk(p,lamp+X*.008,X,.071,Fleet.LAMP)
				_roll(Vector3(-.727,.755,.221*side),X,.093,.449,TIN)
			var tip:=Vector3(-.857,1.737,.207)
			_rod(Vector3(-.642,.731,.15),tip,.015,ZINC)
			var end:=tip+Vector3(-.341,-.06,.044)
			p.triangle(tip,tip-Y*.197,end,CLAY)
			p.quad(tip.lerp(end,.218),tip.lerp(end,.395),(tip-Y*.197).lerp(end,.395),(tip-Y*.197).lerp(end,.218),PAPER)

# A marshal rides beside the covered tailgate. He stands in the pocket
# between the bed side and the spare with his weight braced on the rail.
func _marshal():
	var waist:=Vector3(-1.322,1.423,.527)
	var shoulder:=waist+Vector3(.113,.356,.02)
	for side:float in FEET:
		var boot:=Vector3(-1.365+side*.197,.762,.592)
		var knee:=boot+Vector3(.114,.332,-.05)
		_rod(boot,knee,.094,DARK,6)
		_rod(knee,waist+Z*side*.086,.112,SLATE,6)
		var arm:=shoulder+Z*.17*side
		var elbow:=arm+Vector3(.139,-.181,.063*side)
		var grip:=Vector3(-.826,1.645,.531)
		if side>0:
			elbow=arm+Vector3(-.047,.078,.249)
			grip=elbow+Vector3(.093,.235,.107)
			# One short, folded hand signal from ticket cloth.
			var tip:=grip+Vector3(.092,.284,.068)
			_brace(grip-Y*.079,tip,.016,ZINC)
			p.quad(tip,tip-Y*.198,tip+Vector3(-.329,-.28,.064),tip+Vector3(-.373,-.056,.018),CLAY)
			p.triangle(tip,tip-X*.327-Y*.052,tip-X*.087-Y*.082,BRASS)
		_rod(arm,elbow,.086,CLAY,6)
		_rod(elbow,grip,.067,CLOTH,6)
		_pin(grip-Y*.025,grip+Y*.056,.052,TAR,6)
	_rod(waist-Y*.056,shoulder,.206,CLAY,7)
	_rod(waist+Y*.086,waist+Y*.158,.187,PAPER,8)
	var head:=shoulder+Vector3(.062,.095,0)
	_pin(head-Y*.119,head+Y*.116,.115,CLOTH)
	_plate(head+X*.12,Z*.104,Y*.045,DARK)
	_pin(head+Y*.067,head+Y*.156,.149,PAPER,10)
	_pin(head+Y*.079+X*.032,head+Y*.101+X*.032,.167,PAPER,10)

# A bent salvage rail on two cheeks, with the tow slack hung clear of
# the front axle. Nose and rake are chosen against each donor bumper.
func _guard(at:Vector3,w:float,h:float,paint:Color):
	var high:=at+Y*h-X*(h*.137)
	var span:=Z*w
	_press(at,Vector3(h*.153,h*.248,w*2.),paint)
	_plate(at+X*(h*.078),Y*h*.056,span*.979,DARK)
	_brace(high-span*.79,high+span*.79,h*.046,ZINC)
	for side:float in FEET:
		var heel:=at+span*side*.47
		var corner:=high+span*side*.52
		_brace(heel-X*h*.166,heel,h*.075,DARK)
		_brace(heel-Y*h*.064,corner+Y*h*.052,h*.065,paint)
		_brace(at+span*side*.958,high+span*side*.786,h*.047,ZINC)
		_plate(heel+X*h*.082,Z*w*.061,Y*h*.086,BRASS)
	_chain(at+X*h*.093-Z*w*.47,at+X*h*.093+Z*w*.456,-Y*h*.292,h*.023)

func _pickup(recovery:bool):
	var colour:Color=[MARINE,OXIDE,SLATE][job]
	var repair:Color=[SAGE,SLATE,PAPER][job]
	_paint(Shop.BLUE,colour)
	_paint(Color("79785d"),repair)
	_paint(Shop.DEEP,colour.darkened(.19))
	if job!=2:
		_guard(Vector3(2.491,.581,0),.922,.54,OXIDE if not job else ZINC)
		_screen(Vector3(.976,1.143,-.771),Vector3(.976,1.143,.78),Vector3(.53,1.625,.696),Vector3(.53,1.625,-.697),.031,DARK)
		_patch(Vector3(-1.596,.988,.908),X*.419,Y*.064,repair)
		_patch(Vector3(.122,.734,.93),X*.474,Y*.171,repair)
		# One panel changed in the field. Keep the latch clear.
		_plate(Vector3(-.17,.742,.952),X*.048,Y*.156,EDGE)
	else:
		for s:float in FEET:
			_plate(Vector3(.086,.76,.914*s),X*.579,Y*.083,colour)
			_plate(Vector3(.354,.76,.919*s),X*.022,Y*.106,PAPER)
	if recovery:
		_recovery()
		return
	match job:
		0:
			_marshal()
			_can(Vector3(-1.371,1.361,.936),SAGE)
			_can(Vector3(-1.724,1.361,.936),CLAY)
			_brace(Vector3(-1.953,1.149,.859),Vector3(-1.05,1.149,.859),.05,ZINC)
			_brace(Vector3(-1.964,1.356,1.037),Vector3(-1.032,1.356,1.037),.023,DARK)
		1:
			# An empty hogshead in a two-strap frame above the bed. Its
			# two skids are forward of the queue-board's rising arc.
			for s:float in FEET:
				var beam:=Vector3(-1.614+s*.274,1.287,0)
				for side:float in FEET:
					_brace(beam+Z*.786*side-Y*.178,beam+Z*.786*side,.053,DARK)
				_brace(beam-Z*.832,beam+Z*.832,.061,ZINC)
			_roll(Vector3(-1.589,1.715,0),Z,.398,1.383,MARINE)
			var tap:=Vector3(-1.501,1.57,.691)
			_pin(tap,tap+Z*.117,.056,BRASS)
			for side:float in FEET:
				_chain(Vector3(-2.108,1.219,.796*side),Vector3(-1.697,2.128,.439*side),X*.06,.024)
				_brace(Vector3(-1.697,2.127,.439*side),Vector3(-1.009,1.245,.775*side),.039,CLOTH)
			_can(Vector3(-.089,1.96,.317),SAGE)
			_roll(Vector3(-.05,1.875,-.059),X,.148,.81,CLOTH)
		2:
			# Pair of pilot lamps beneath a low rack. Spare lashed flat.
			_roof_rack()
			_tire(Vector3(-.074,1.975,.033),Y,.386)
			for side:float in FEET:
				var lamp:=Vector3(.484,1.906,.566*side)
				_pin(lamp-X*.107,lamp,.119,DARK)
				Shop.disk(p,lamp+X*.003,X,.098,Shop.WHITE)
				_brace(Vector3(-.526,1.855,.511*side),Vector3(.379,1.84,-.566*side),.031,CLAY)
			_brace(Vector3(-.386,2.103,.343),Vector3(.238,2.103,-.277),.026,CLOTH)

func _roof_rack():
	for side:float in FEET:
		var end:=Vector3(-.086,1.842,.621*side)
		_brace(end-X*.479,end+X*.522,.036,ZINC)
		for x:float in [-.451,.276]:
			_brace(Vector3(x,1.692,.612*side),Vector3(x,1.849,.612*side),.034,DARK)
	for x:float in [-.526,.366]:
		_brace(Vector3(x,1.832,-.68),Vector3(x,1.832,.68),.041,TAR)

func _recovery():
	# Side gear clears the moving skid and the running work light. The
	# three liveries use the pickup doors of their eventual patrol cabs.
	match job:
		0:
			_roof_rack()
			var spool:=Vector3(-.114,2.112,.041)
			_roll(spool,Z,.26,.836,DARK)
			for side:float in FEET:
				_pin(spool+Z*.393*side,spool+Z*.478*side,.312,BRASS,10)
				_brace(spool+Z*.486*side,spool-Y*.264+X*.215+Z*.482*side,.074,OXIDE)
				_brace(spool+Z*.486*side,spool-Y*.264-X*.261+Z*.482*side,.074,OXIDE)
				Shop.disk(p,spool+Z*.492*side,Z*side,.095,ZINC)
			for i in 7:
				_rod(spool+Z*(.08*i-.29),spool+Z*(.08*i-.261),.269,ZINC,10)
		1:
			_roof_rack()
			for z:float in [-.461,.443]:
				var rail:=Vector3(-.054,1.932,z)
				_press(rail,Vector3(1.141,.157,.338),BRASS)
				for i in 6:_plate(rail+Y*.082+X*(-.423+i*.167),X*.036,Z*.114,TAR)
				for x:float in [-.388,.381]:
					_pin(rail+X*x+Z*.062,rail+X*x+Z*.207,.119,TAR)
					Shop.disk(p,rail+X*x+Z*.214,Z,.062,ZINC)
			_roll(Vector3(-.034,1.972,0),X,.137,.951,CLOTH)
			_chain(Vector3(-.887,1.511,1.069),Vector3(-1.914,1.236,1.055),-Y*.417,.026)
		2:
			# Bottles travel upright in the side cages. Behind the cab the
			# chocks and torch case ride above the empty front of the skid.
			for side:float in FEET:
				var shelf:=Vector3(-1.359,1.257,1.156*side)
				_press(shelf,Vector3(.689,.09,.407),OXIDE)
				_brace(shelf-Y*.035,shelf-Y*.126-X*.11-Z*.163*side,.056,DARK)
				for i in 2:
					var foot:=shelf+X*(i*.316-.167)
					_pin(foot,foot+Y*.824,.139,MARINE if i==0 else CLAY)
					_pin(foot+Y*.824,foot+Y*.88,.084,ZINC)
					_pin(foot+Y*.861,foot+Y*.963,.047,BRASS)
				for h:float in [.261,.677]:
					_press(shelf+Y*h,Vector3(.693,.062,.326),DARK)
			_press(Vector3(-.093,1.835,0),Vector3(.628,.217,1.033),TIN)
			_patch(Vector3(-.101,1.948,.066),X*.217,Z*.201,OXIDE)

# Shared cab-over pressing, with a different driver's door and nose for
# each job. A Picker uses the short frame, a Bowser the long wheelbase.
func _lorry(picker:bool):
	var d:=-1.021 if picker else 0.
	var metal:Color=[TIN,OXIDE,SLATE][job] if picker else [CLAY,SAGE,PAPER][job]
	if picker:_paint(Color("cc9236"),[Color("cc9236"),Color("b57f37"),Color("bd8a44")][job])
	else:
		_paint(Color("ac4932"),metal)
		_paint(Fleet.PAINT,[Color("a49c82"),Color("93816c"),Color("d7d3bf")][job])
	if job!=2:
		_guard(Vector3(d+(3.417 if picker else 3.48),.744,0),1.167,1.028,ZINC if job else OXIDE)
		_screen(Vector3(d+3.479,1.981,-1.013),Vector3(d+3.479,1.981,1.016),Vector3(d+3.349,2.685,.974),Vector3(d+3.349,2.685,-.974),.047,ZINC if job else DARK)
		var door:=Vector3(d+2.51,1.424,1.19)
		_patch(door,X*.629,-Y*.237,metal if picker else [SAGE,SLATE][job])
		# A white brush cross on the loose replacement door.
		_plate(door+Z*.038,X*.181+Y*.121,Y*.031,PAPER)
		_plate(door+Z*.041,X*.156-Y*.155,Y*.023,PAPER)
		for z:float in [.586,-.583]:
			var ear:=Vector3(d+3.269,2.725,z)
			_brace(ear,ear-X*.361+Y*.173,.038,TAR)
		_press(Vector3(d+3.224,2.827,0),Vector3(.501,.088,2.269),metal)
	if picker:_picker(d)
	else:_bowser()

func _bowser():
	match job:
		0:
			# Salvaged grate spanning the front. A scabbed replacement
			# saddle holds the split in the tank jacket beside the strap.
			_tire(Vector3(2.355,3.275,.039),Y,.49)
			for side:float in FEET:
				_brace(Vector3(1.644,3.052,.773*side),Vector3(3.039,3.052,.773*side),.059,DARK)
				_brace(Vector3(1.723,2.843,.761*side),Vector3(1.723,3.051,.761*side),.062,TAR)
				_brace(Vector3(3.037,2.833,.767*side),Vector3(3.037,3.051,.767*side),.059,TAR)
				_brace(Vector3(2.356,3.049,.784*side),Vector3(2.356,3.452,.431*side),.048,CLOTH)
			_brace(Vector3(2.356,3.452,-.431),Vector3(2.356,3.452,.431),.047,CLOTH)
			_patch(Vector3(-2.437,2.25,1.062),X*.299,Vector3(0,-.32,.091),OXIDE)
			# Intake with an accessible pre-cleaner, reaching over the roof.
			var top:=Vector3(1.548,3.421,1.115)
			_pin(top-Y*2.211,top,.118,DARK)
			_pin(top-Y*.19,top,.203,ZINC)
			_pin(top,top+Y*.071,.225,TAR)
		1:
			# Long sections of hose, each capped with a plated coupling.
			for j in 3:
				var foot:=Vector3(-3.194,2.54+.211*j,.882-.21*j)
				var end:=foot+X*3.449
				_pin(foot,end,.139,CLAY if j==1 else DARK,9)
				for f:float in [.041,.34,.76,.95]:
					var ferrule:=foot.lerp(end,f)
					_rod(ferrule-X*.063,ferrule+X*.063,.159,EDGE if f<.1 or f>.9 else TAR,9)
				Shop.disk(p,end+X*.007,X,.089,TAR)
			for x:float in [-2.044,-.548]:
				_brace(Vector3(x,2.146,1.084),Vector3(x,2.562,1.101),.052,ZINC)
				_brace(Vector3(x,2.56,1.101),Vector3(x,3.137,.528),.047,ZINC)
				_brace(Vector3(x,3.137,.528),Vector3(x,2.804,.227),.04,TAR)
			_press(Vector3(2.381,3.099,.091),Vector3(1.245,.224,1.619),DARK)
			_roll(Vector3(2.337,3.364,-.199),Z,.19,1.32,CLOTH)
			_can(Vector3(2.751,3.439,.392),CLAY)
			_can(Vector3(2.75,3.439,.113),SLATE)
		2:
			# Board-owned sanitary tank. Shallow cab fairing, two sealed
			# access covers and a slatted enclosure over the filter head.
			Works.screen(p,Vector3(2.267,3.019,0),Vector3(1.422,.256,1.838),.337,MARINE)
			_press(Vector3(2.089,3.173,0),Vector3(1.122,.104,1.881),PAPER)
			Ticket.ticket(p,Vector3(2.111,3.232,0),X*.423,Z*.304,3)
			for x:float in [-2.525,-.423]:
				_pin(Vector3(x,2.76,0),Vector3(x,2.994,0),.329,MARINE,12)
				_pin(Vector3(x,2.989,0),Vector3(x,3.043,0),.351,ZINC,12)
				_brace(Vector3(x,3.046,-.213),Vector3(x,3.046,.213),.047,OXIDE)
			_press(Vector3(-2.787,1.709,1.062),Vector3(1.031,.821,.347),MARINE)
			for i in 6:_plate(Vector3(-3.176+.144*i,1.712,1.242),X*.044,Y*.301,ZINC)
			for side:float in FEET:
				_plate(Vector3(2.508,1.422,1.19*side),X*.619,Y*.184,MARINE)
				Shop.seal(p,Vector3(2.671,1.44,1.204*side),Z*side,Y,.191)

func _picker(d:float):
	var base:=Vector3(-.993,1.208,1.129)
	match job:
		0:
			# Wide canvas slings folded in a basket, rusted return chain
			# hanging from the cradle instead of crossing the winch.
			for i in 3:
				_roll(Vector3(-1.833+i*.562,1.461,.906),X,.221,.501,CLOTH if i!=1 else SAGE)
			for x:float in [-2.128,-.465]:
				_brace(Vector3(x,1.178,1.046),Vector3(x,1.741,1.102),.041,DARK)
			_brace(Vector3(-2.128,1.726,1.109),Vector3(-.471,1.726,1.103),.04,ZINC)
			_chain(Vector3(-2.119,1.634,1.139),Vector3(-.464,1.64,1.153),-Y*.568,.039)
			_roll(Vector3(d+2.394,3.139,.397),X,.204,1.11,CLAY)
			# Small pulleys still leave the dangling hook visible at rest.
			for side:float in FEET:
				_rod(Vector3(-1.923,1.18,.859*side),Vector3(-2.143,2.766,.333*side),.036,TIN)
		1:
			# Recovery spare wheels on discordant brackets above the
			# fenders. A second spring leaf stands in for one cracked sill.
			for side:float in FEET:
				var wheel:=Vector3(-1.014+side*.194,1.836,.964*side)
				_brace(wheel-Y*.664,wheel,.074,OXIDE)
				_tire(wheel,Z,.482)
				_pin(wheel-Z*.195,wheel+Z*.195,.107,BRASS)
				_chain(wheel-X*.381+Z*.166*side,wheel+X*.391+Z*.166*side,-Y*.262,.038)
			_press(base+X*.192,Vector3(1.996,.142,.12),SLATE)
			_roll(Vector3(1.189,3.203,-.095),Z,.236,1.709,SAGE)
			_roll(Vector3(1.704,3.192,-.087),Z,.194,1.688,DARK)
		2:
			# Lockers keep the ram exposed. Four pull-out trays on the
			# camera side, stowed jack legs and one split work light.
			for side:float in FEET:
				var c:=Vector3(-1.271,1.541,.959*side)
				_press(c,Vector3(1.957,.638,.493),SLATE)
				for i in 4:
					var hatch:=c+X*(i*.46-.69)+Z*.252*side
					_plate(hatch,X*.213,Y*.245,TIN if i!=2 else BRASS)
					_plate(hatch+Z*.009*side+Y*.143,X*.093,Y*.023,TAR)
				_press(Vector3(.057,.973,.982*side),Vector3(.317,1.264,.318),ZINC)
				_press(Vector3(.057,.351,.982*side),Vector3(.448,.157,.398),DARK)
			_press(Vector3(1.544,3.049,0),Vector3(.476,.135,1.966),DARK)
			for side:float in FEET:_press(Vector3(1.552,3.169,.686*side),Vector3(.351,.168,.52),BRASS)

# Mine salvage has a strict gallery roof. Nothing is allowed above the
# driver's crown by more than the clearance of the existing portal.
func _gallery():
	_paint(Color("aa5132"),[OXIDE,MARINE,SLATE][job])
	match job:
		0:
			# Rock screen, driver-side cage and hinged engine fender.
			_screen(Vector3(.076,.406,.014),Vector3(.076,.406,.337),Vector3(.038,.594,.345),Vector3(.038,.594,.009),.012,ZINC)
			for side:float in FEET:
				var n:=Z*side
				for x:float in [-.462,.048]:
					_brace(X*x+Y*.406+n*.355,X*x+Y*.596+n*.355,.013,TAR)
				_brace(Vector3(-.476,.597,0)+n*.355,Vector3(.057,.597,0)+n*.355,.016,ZINC)
				_brace(Vector3(-.482,.596,0)+n*.355,Vector3(-.887,.395,0)+n*.415,.022,DARK)
				_brace(Vector3(.042,.601,0)+n*.355,Vector3(.311,.412,0)+n*.401,.022,DARK)
			_patch(Vector3(-.698,.583,0),X*.217,Z*.144,TIN)
			for j in 4:_plate(Vector3(-.84+.093*j,.594,0),X*.018,Z*.118,TAR)
		1:
			# Dust separators laid along the track guards. Both intakes
			# are screened at their mouth, long before the gallery.
			for s:float in FEET:
				var can:=Vector3(-.287,.496,.415*s)
				_roll(can,X,.104,.914,CLOTH if s>0. else TIN)
				Shop.disk(p,can+X*.46,X,.081,DARK,10)
				for j in 3:_plate(can+Vector3(.465,.032*j-.032,0),Y*.006,Z*.061,ZINC)
				_rod(can-X*.443,Vector3(-.842,.466,.27*s),.058,DARK)
				_press(Vector3(-.742,.59,.119*s),Vector3(.386,.051,.155),MARINE)
			_patch(Vector3(-.214,.625,-.196),X*.161,Z*.115,CLAY)
		2:
			# Each side carries a signal-line drum and a feed roller. The
			# cable runs aft to the survey point at the gallery mouth.
			for s:float in FEET:
				var hub:=Vector3(-.674,.478,.362*s)
				_pin(hub-Z*.108,hub+Z*.108,.111,OXIDE)
				for side:float in FEET:
					var face:=hub+Z*.105*side
					_pin(face-Z*.011,face+Z*.011,.138,BRASS,10)
					Shop.disk(p,face+Z*.013*side,Z*side,.056,DARK)
				_rod(hub+Y*.096,Vector3(-.933,.413,.363*s),.018,DARK)
				_pin(Vector3(-.914,.398,.288*s),Vector3(-.914,.398,.433*s),.041,ZINC)
				_press(Vector3(-.128,.437,.424*s),Vector3(.396,.096,.151),CLAY if s>0. else TIN)
			_screen(Vector3(-.414,.415,.357),Vector3(-.053,.415,.357),Vector3(-.089,.556,.351),Vector3(-.404,.556,.351),.011,DARK)

# A half-cab under a rolling chalk tray. Any added sacking or stake board
# must move with the tray rather than the frame or tail.
func _lime():
	_paint(Color("b35834"),[Color("a46639"),SLATE,MARINE][job])
	_paint(Color("b28952"),[SAGE,OXIDE,SLATE][job])
	for s:float in FEET:
		var low:=Vector3(.042,.109,.338*s)
		var left:=Vector3(-.005,.339,.442*s)
		var right:=Vector3(1.155,.439,.442*s)
		match job:
			0:
				# Oversize patch around the loader impact at the front.
				p.quad(low+X*.498,low+X*.92+Z*.035*s,right-X*.078,left.lerp(right,.573),OXIDE)
				_brace(low+X*.538,left.lerp(right,.577),.027,TIN)
				_brace(left,right,.026,ZINC)
			1:
				# A sheet rolls up at one side, tied across the lime.
				_roll(Vector3(.54,.496,.369*s),Vector3(1,.076,0).normalized(),.061,1.075,CLAY)
				for x:float in [.183,.764]:
					var a:=Vector3(x,.643,.019*s)
					var b:=Vector3(x,.547,.416*s)
					_brace(a,b,.013,CLOTH)
					_brace(b,Vector3(x,.181,.407*s),.016,CLOTH)
					_brace(a,a-Z*.039*s,.013,CLOTH)
			2:
				# Worn board extension along the leading two thirds.
				var a:=left.lerp(right,.341)
				var b:=right-X*.048
				p.quad(a,b,b+Y*.142,a+Y*.091,CLOTH)
				_brace(a+Y*.094,b+Y*.143,.018,DARK)
				for f:float in [.051,.44,.956]:
					var q:=a.lerp(b,f)
					_brace(q+Y*(.109+.048*f),q-Y*.187-Z*.046*s,.025,OXIDE)
	_issue(rig.get_node("Tray"))
	_paint(Color("b35834"),[CLAY,SLATE,MARINE][job])
	match job:
		0:
			_screen(Vector3(.911,.699,0),Vector3(.911,.699,.402),Vector3(.828,.925,.389),Vector3(.828,.925,.015),.014,DARK)
			_screen(Vector3(.434,.711,.414),Vector3(.863,.711,.414),Vector3(.765,.921,.402),Vector3(.449,.921,.402),.012,ZINC)
			_guard(Vector3(1.031,.303,0),.391,.346,OXIDE)
			# Sheet armour on angled brackets protects the air cleaner.
			_patch(Vector3(.677,.816,-.179),X*.263,Z*.151,SAGE)
			_brace(Vector3(.501,.668,-.297),Vector3(.493,.827,-.287),.021,ZINC)
			_brace(Vector3(.867,.668,-.297),Vector3(.85,.827,-.287),.021,ZINC)
		1:
			# A second cyclone above the engine bed.
			for i in 2:
				var bottom:=Vector3(.532+.225*i,.757,-.198)
				_pin(bottom,bottom+Y*.253,.092,ZINC,9)
				_pin(bottom+Y*.227,bottom+Y*.268,.105,TAR,9)
				_rod(bottom+Y*.043,bottom+Y*.079,.095,OXIDE)
			_patch(Vector3(.618,.625,.434),X*.196,-Y*.081,TIN)
			_chain(Vector3(1.058,.295,-.316),Vector3(1.058,.295,.316),-Y*.149,.014)
		2:
			# Raised lip over the glazing, bolted to the cab front.
			_plate(Vector3(.925,.963,.188),Vector3(.115,-.045,0),Z*.231,OXIDE)
			_brace(Vector3(1.,.938,.424),Vector3(.79,.931,.397),.021,DARK)
			_press(Vector3(.723,.857,-.18),Vector3(.37,.191,.335),TIN)
			for i in 6:_plate(Vector3(.598+.051*i,.957,-.182),X*.016,Z*.124,TAR)

# The after locker must open. Rails and the folding davit sit outside
# it, leaving the bright cork ring and both deployment hinges exposed.
func _launch():
	_paint(Color("396866"),[Color("6a776c"),SLATE,OXIDE][job])
	_paint(Color("d9ceb1"),[CLOTH,PAPER,TIN][job])
	match job:
		0:
			# Floated gate key on a spring clip, ladder and rubber buffers.
			for side:float in FEET:
				var n:=Z*side
				var at:=Vector3(-.534,.646,.287*side)
				_roll(at,X,.075,.391,CLOTH)
				_tire(Vector3(.864,.506,.173*side),X,.091)
				_brace(Vector3(.852,.491,.177*side),Vector3(.789,.463,.214*side),.019,TIN)
			_roll(Vector3(-.169,.677,-.016),Z,.093,.566,OXIDE)
			for side:float in FEET:
				_brace(Vector3(-.149,.526,.258*side),Vector3(-.143,.673,.25*side),.016,ZINC)
			_screen(Vector3(.582,.531,-.248),Vector3(.582,.531,.258),Vector3(.469,.716,.229),Vector3(.469,.716,-.227),.013,TIN)
		1:
			# Added spray shelter of waxed cloth bent over two frame bows.
			for x:float in [-.647,-.129]:
				for side:float in FEET:
					var foot:=Vector3(x,.472,.246*side)
					_brace(foot,foot+Y*.316,.015,ZINC)
					_brace(foot+Y*.316,foot+Y*.408-Z*.251*side,.015,ZINC)
			for side:float in FEET:
				var c:=Vector3(-.692,.793,.284*side)
				var d:=Vector3(-.074,.802,.284*side)
				var a:=Vector3(-.699,.903,0)
				var b:=Vector3(-.042,.914,0)
				p.quad(a,b,d,c,CLOTH)
				p.quad(c,d,d-Y*.052,c-Y*.104,OXIDE)
				_brace(a,d,.011,TIN)
				_patch(Vector3(.11,.678,.271*side),X*.102,Y*.045,ZINC)
			_pin(Vector3(.086,.753,0),Vector3(.086,1.036,0),.022,TAR)
			_pin(Vector3(.086,.947,0),Vector3(.086,1.064,0),.045,BRASS)
		2:
			# Recovery tackle for stranded pilots, cable stowed under the
			# tip of the offset davit. The floats move below the platform.
			var foot:=Vector3(-.138,.488,.197)
			var elbow:=foot+Vector3(-.092,.437,0)
			var head:=elbow-X*.516
			_rod(foot,elbow,.043,OXIDE)
			_brace(elbow,head,.049,BRASS)
			_brace(foot+Y*.201,elbow-X*.247,.029,TIN)
			_pin(head-Z*.054,head+Z*.054,.056,TAR)
			_pin(elbow-Z*.061,elbow+Z*.061,.059,DARK)
			_chain(head-Y*.044,head-Y*.214,Z*.017,.011)
			Works.rim(p,head-Y*.211,Z,.044,.021,ZINC)
			_roll(Vector3(-.343,.668,-.129),X,.094,.565,MARINE)
			_brace(Vector3(-.497,.591,-.037),Vector3(-.497,.752,-.189),.017,CLOTH)

# A wing has no spare lift for plate steel. Keep the fabric leading edge,
# duplicate docket and exposed prop. Changes go to the spars, gondola,
# panel joins and running gear instead of a truck's roof and doors.
func _sail():
	_paint(Fleet.CANVAS,[Color("c0ab7f"),Color("abb1a1"),Color("8a7563")][job])
	_paint(Color("527b77"),[SLATE,OXIDE,SAGE][job])
	_paint(Fleet.RED,[CLAY,Color("a9462e"),Color("a05134")][job])
	match job:
		0:
			# High-aspect sail. The spar extensions flatten the tips into
			# small squares beyond the last curved batten.
			for s:float in FEET:
				var a:=Vector3(-.337,.669,1.386*s)
				var b:=Vector3(-.654,.54,1.386*s)
				var c:=Vector3(-.561,.711,1.626*s)
				var d:=Vector3(-.294,.783,1.626*s)
				p.quad(a,b,c,d,PAPER)
				p.quad(a.lerp(d,.46),b.lerp(c,.46),c,d,CLAY)
				_rod(a,d,.015,OXIDE)
				_rod(d,c,.011,TIN)
				_rod(Vector3(.162,.209,.116*s),a,.01,TAR,4)
			_press(Vector3(.107,.194,0),Vector3(.464,.157,.197),SLATE)
			_roll(Vector3(.195,.266,0),X,.069,.269,CLOTH)
		1:
			# Sealed pontoons for the ferry landing. The belly is open
			# between them, clear of the pusher and nosewheel.
			for s:float in FEET:
				var q:=Vector3(.028,.088,.314*s)
				_pin(q-X*.417,q+X*.404,.097,MARINE,10)
				_pin(q+X*.375,q+Vector3(.51,.056,0),.081,CLAY)
				for off:float in [-.233,.241]:
					_brace(q+X*off,q+X*off+Vector3(.018,.112,-.185*s),.026,ZINC)
					_rod(q+X*(off-.014),q+X*(off+.015),.099,PAPER,10)
				var high:=Vector3(-.341,.664,1.388*s)
				p.triangle(high,high+Y*.182-X*.169,high-X*.297-Y*.106,OXIDE)
				_brace(high,high+Y*.18-X*.164,.014,EDGE)
		2:
			# A salvaged outer panel on the starboard side is laced into
			# a kingpost harness. Terminate each wire at a reinforced spar.
			var mast:=Vector3(.034,1.124,0)
			_rod(Vector3(.034,.682,0),mast,.021,OXIDE)
			for s:float in FEET:
				_rod(mast,Vector3(-.142,.691,1.109*s),.009,TAR,4)
			var a:=Vector3(.353,.79,.449)
			var b:=Vector3(-.126,.712,1.104)
			var c:=Vector3(-.476,.656,1.07)
			var d:=Vector3(-.127,.746,.453)
			p.quad(a,b,c,d,SLATE)
			for f:float in [.04,.69]:
				p.quad(a.lerp(b,f),a.lerp(b,f+.06),d.lerp(c,f+.06),d.lerp(c,f),CLOTH)
			for i in 7:
				var f:=.052+i*.112
				_plate(d.lerp(c,f)+Y*.009,X*.026,Z*.011,PAPER)
			Ticket.ticket(p,Vector3(-.132,.728,.896),Vector3(.098,.011,.046),Vector3(-.042,-.008,.076),5)
