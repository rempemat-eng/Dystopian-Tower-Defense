extends RefCounted
## The dispatch docket stays visible across the three vehicles on each call.
## Service changes to a donor stay on its existing animated surfaces. In
## particular the auger bit, tow sheave, tailboard and slide are not replaced.
const ENTRIES := {
	"bike":["Runner","bike",["Post run","Wash gauge","Last light"]],
	"buggy":["Buggy","buggy",["Hand signals","Cask carrier","Head escort"]],
	"hauler":["Bowser","hauler",["Half cab","Pay-out drum","Drinking water"]],
	"scrapper":["Picker","scrapper",["Shift spares","Open works","Roadside shop"]],
	"kite":["Glider","kite",["Ridge tandem","Flood landing","Air dispatch"]],
	"crawler":["Auger","crawler",["Guard bridge","Low drift","Cable run"]],
	"tipper":["Lime tipper","tipper",["Timber crib","Hood wagon","High sides"]],
	"flatbed":["Recovery flatbed","flatbed",["Jury derrick","Wheel donor","Lift detail"]],
	"tender":["Tender","tender",["Push knees","Ferry salvage","Rescue davit"]]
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
const REST:=[Vector2(.553,.572),Vector2(.598,.626),Vector2(.506,.536)]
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
	var rear_radius:=0.
	var steering:=0.
	var retractable:=false
	var single:=false

	# Solve the axle centre against the road plane in the sprung body's
	# local frame. Equalise left/right tyre contact through turns, except
	# for a rider whose wheel leans with the frame. Rotation about local
	# Z remains free, including on stock axles driven by their own rig.
	func _seat(axle:MeshInstance3D,rest:Vector3,angle:float,up:Vector3,heave:float):
		axle.position.y=rest.y-(rest.x*up.x+heave)/up.y
		axle.rotation.y=angle
		if not single:
			axle.rotation.x=atan2(up.x*sin(angle)+up.z*cos(angle),up.y)

	func advance(distance:float,turn:float,phase:float,up:=Vector3.UP,heave:=0.):
		var down:=1.
		if retractable:
			down-=clampf(front.get_parent().position.y/.174,0.,1.)
		steering=clampf(turn*1.36,-.204,.204)*down
		up=Vector3.UP.lerp(up,down)
		# Small offsets follow the ruts. Relative travel over a bump
		# reaches the rear after the front, and stops with the wheels.
		_seat(front,center,steering,up,(heave+.004*sin(phase+.64))*down)
		if radius>0.:front.rotation.z=-distance/radius
		if rear:
			_seat(rear,rear_center,0.,up,(heave+.004*sin(phase-1.18))*down)
			if rear_radius>0.:rear.rotation.z=-distance/rear_radius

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
		live.single=key=="bike"
		live.rear_center=model.steering.rear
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
		live.rear_radius=live.radius
	else:
		live.front=model.front
		live.rear=model.rear
	# Salvage tyres differ in section and rolling radius. Running centres
	# stay tyre-high and the steering pivot is still on the axle.
	var issue:int=model.get_meta("docket")
	if issue<2 and key!="tender":
		var section:=1.036 if issue==0 else .935
		if key=="bike":section=1.086 if issue==0 else .911
		if key=="buggy":section=.936 if issue==0 else 1.028
		var radius:=live.front.position.y*section
		live.front.scale=Vector3(section,section,1.022 if key!="bike" else 1.163)
		live.front.position.y=radius
		live.radius=radius
		if live.rear:
			var worn:=.95 if issue==0 else 1.052
			if key=="buggy":worn=1.033 if issue==0 else .957
			live.rear.scale=Vector3(worn,worn,1.027)
			live.rear_radius=live.rear.position.y*worn
			live.rear.position.y=live.rear_radius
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

var graft:=PackedInt32Array()
func _issue(part:MeshInstance3D):
	if unit!=1.:p.verts=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*unit),Vector3.ZERO)*p.verts
	for i in p.colors.size():p.colors[i]=p.colors[i].srgb_to_linear()
	# Weld matching vertex/normal/colour corners once per variant.
	# Spare the CPU and upload cache eight identical unindexed add-ons.
	if p.verts:
		var plate:=p.mesh(true)
		var welded:=plate.mesh.surface_get_arrays(0)
		graft=welded[Mesh.ARRAY_INDEX]
		p.verts=welded[Mesh.ARRAY_VERTEX]
		p.normals=welded[Mesh.ARRAY_NORMAL]
		p.colors=welded[Mesh.ARRAY_COLOR]
		plate.free()
	if part.name=="Paint" and rig is Fleet.Drive:
		# Keep the rolling animation on the same single draw surface.
		var fresh:Array[Mesh]=[]
		for mesh in rig.frames:fresh.append(_body(mesh))
		rig.frames=fresh
		part.mesh=fresh[rig.pose]
	else:part.mesh=_body(part.mesh)
	p=P.new()
	graft.clear()
	coats.clear()
	cuts.clear()
	crush.clear()

# Apertures remove the original donor triangles. Record in chassis units
# and reserve the rolling axle faces before testing our hand-cut windows.
var cuts:Array[AABB]=[]
var crush:Array[Dictionary]=[]
func _cut(lo:Vector3,hi:Vector3):
	cuts.append(AABB(lo.min(hi)*unit,(hi-lo).abs()*unit))

func _dent(at:Vector3,radius:float,offset:Vector3):
	crush.append({"at":at*unit,"reach":radius*unit,"offset":offset*unit})

func _strip(verts:PackedVector3Array,indices:PackedInt32Array)->PackedInt32Array:
	var keep:=PackedInt32Array()
	var end:=indices.size()
	if rig is Fleet.Drive and rig.steering:end=rig.steering.first
	for i in range(0,end,3):
		var centre:=(verts[indices[i]]+verts[indices[i+1]]+verts[indices[i+2]])/3.
		var scrap:=false
		for hole in cuts:
			if hole.has_point(centre):
				scrap=true
				break
		if not scrap:
			keep.append(indices[i])
			keep.append(indices[i+1])
			keep.append(indices[i+2])
	keep.append_array(indices.slice(end))
	return keep

func _battered(at:Vector3,u:Vector3,v:Vector3,paint:Color):
	# A failed seam gets a folded lip. Offset folds and damaged corners
	# differ at each end, the long straight edges sit against the frame.
	var out:=u.cross(v).normalized()
	if out.dot(at)<0:out=-out
	var lip:=out*minf(u.length(),v.length())*.076
	var seam:=[at-u-v*.83,at-u*.76-v,at+u*.32-v*.94,at+u*.61-v*.73-lip,at+u*.98-v*.82,at+u+v*.95,at-u*.88+v,at-u+v*.67]
	var crease:=at+u*.58-v*.14-lip
	for i in seam.size():
		var a:Vector3=seam[i]
		var b:Vector3=seam[(i+1)%seam.size()]
		p.triangle(a,b,crease,paint.darkened(.115 if i in [2,3] else .023*i))
		if i<5:p.quad(a,b,b-lip,a-lip,OXIDE)
	Shop.wear(p,at-u*.869+v*.938+lip*.32,u*.997,-v*.198,OXIDE)
	for side:float in FEET:
		_plate(at+u*.732*side+v*.604+lip*.48,u*.041,v*.053,EDGE)

func _engine(at:Vector3,size:Vector3,paint:Color=OXIDE):
	# A cut bonnet exposes the fan, old block and an offset air cleaner.
	# All dimensions include the upright cleaner and ribbed cover.
	var x:=X*size.x
	var y:=Y*size.y
	var z:=Z*size.z
	var r:=minf(size.x,size.z)
	_press(at-y*.181,size*Vector3(.89,.637,.68),TAR)
	for side:float in FEET:
		var cover:=at+y*.112+z*.29*side
		_press(cover,size*Vector3(.84,.227,.303),paint)
		for i in 4:
			var elbow:=cover+x*(.179*i-.283)
			_brace(elbow+z*.165*side,elbow-z*.135*side,r*.021,ZINC)
			_rod(elbow+z*.074*side,elbow-y*.32+z*.181*side,r*.039,ZINC,5)
	var intake:=at-x*.145+y*.381
	_pin(intake-y*.237,intake,r*.101,TAR)
	_pin(intake-y*.074,intake+y*.09,r*.223,ZINC,10)
	Shop.disk(p,intake+y*.105,Y,r*.176,DARK,10)
	Shop.disk(p,intake+y*.112,Y,r*.056,BRASS,6)
	var fan:=at+x*.448-y*.144
	_pin(fan-x*.08,fan+x*.047,minf(r,size.y)*.231,DARK,10)
	Shop.disk(p,fan+x*.05,X,minf(r,size.y)*.105,ZINC)
	_rod(fan-x*.174-y*.13,at+x*.27+y*.299,r*.064,OXIDE)
	_rod(at+x*.27+y*.299,intake,r*.063,TAR)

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
	if cuts:indices=_strip(vertices,indices)
	if rig is Shop:
		# Bed rails and can handles must finish below the folded flag.
		for i in vertices.size():
			var q:=vertices[i]/unit
			if q.x> -2.29 and q.x< -1.42 and q.y<1.241 and q.y>1.103:
				vertices[i].y-=.052*unit
	if rig is Final.Tender:
		# Set the outboard drive four centimetres deeper into its tunnel.
		# The propeller cage stays ahead of the marshalled tow limit.
		for i in vertices.size():
			if vertices[i].x<-.841:vertices[i].x+=minf(.044,(-.841-vertices[i].x)*.524)
	for damage in crush:
		for i in vertices.size():
			var distance:=vertices[i].distance_to(damage.at)
			if distance<damage.reach:vertices[i]+=damage.offset*(1.-smoothstep(0.,damage.reach,distance))
	# Drop the loose, invisible corners of removed donor panels and
	# the split steering axle. Keep the rear hubs in the original bake.
	if cuts or (rig is Fleet.Drive and rig.steering):
		var used:=PackedInt32Array()
		used.resize(vertices.size())
		for index in indices:used[index]=1
		var next:=0
		for i in used.size():
			if not used[i]:continue
			used[i]=next
			vertices[next]=vertices[i]
			normals[next]=normals[i]
			colors[next]=colors[i]
			next+=1
		for i in indices.size():indices[i]=used[indices[i]]
		vertices.resize(next)
		normals.resize(next)
		colors.resize(next)
	var first:=vertices.size()
	for i in graft:indices.append(first+i)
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
	# Spares need open centres. Roll both shoulders and the inner bore
	# as four continuous bands. Avoid layers of hidden concentric walls.
	var low:=Works.Steel._loop(back,axis,r,14)
	var high:=Works.Steel._loop(front,axis,r,14)
	p.band(low,high,TAR)
	var inside:=Works.Steel._loop(back,axis,r*.592,14)
	var outer:=Works.Steel._loop(front,axis,r*.592,14)
	p.band(inside,outer,DARK)
	for side:float in FEET:
		var face:=at+axis*r*.307*side
		var middle:=Works.Steel._loop(face+axis*side*r*.006,axis,r*.654,14)
		p.band(inside if side<0 else outer,middle,ZINC)
		p.band(middle,low if side<0 else high,TAR)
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
	if job<2:
		# Drop the factory parcel box, nose fairing and lamp, expose the
		# cylinder behind the rider's shins, reattach the fork braces.
		_cut(Vector3(-1.1,.89,-.35),Vector3(-.473,1.34,.35))
		_cut(Vector3(.634,.726,-.127),Vector3(1.208,.91,.127))
		_cut(Vector3(.455,.893,-.131),Vector3(.647,1.071,.131))
		_dent(Vector3(-.982,.821,.144),.32,Vector3(.026,.035,.039))
		var block:=Vector3(.211,.562,.132)
		for i in 4:
			_rod(block+Y*.035*i,block+Y*.035*i-X*.202,.019,ZINC,4)
		_rod(block+X*.061+Y*.093,block+X*.036-Y*.149,.043,OXIDE)
		_rod(block+X*.036-Y*.149,Vector3(-.486,.478,.135),.039,OXIDE)
		_rod(Vector3(-.486,.478,.135),Vector3(-.847,.649,.16),.057,DARK)
		_pin(Vector3(-.811,.637,.157),Vector3(-.92,.687,.169),.049,ZINC)
		for side:float in FEET:
			var fork:=Vector3(.658,.563,.105*side)
			_rod(fork-Y*.211+X*.076,Vector3(.476,1.074,.106*side),.028,ZINC)
			var back:=Vector3(-.78,.865,.184*side)
			_brace(back,Vector3(-.39,.566,.134*side),.027,ZINC)
			_brace(back,Vector3(-.434,.831,.066*side),.027,OXIDE)
			var grip:=Vector3(.494,1.114,.343*side)
			_battered(grip,Z*.091,Y*.053,OXIDE if side<0 else PAPER)
			_brace(grip+Z*.074*side,grip-X*.095+Z*.042*side,.016,DARK)
	match job:
		0:
			# Double mail run. An old letter chest sits high and aft on a
			# cantilever, the folded jackets and docket bag lash to its back.
			var crate:=Vector3(-.782,1.136,-.056)
			_press(crate,Vector3(.508,.463,.548),SAGE)
			_press(crate+Y*.191,Vector3(.546,.115,.577),ZINC)
			_battered(crate+Z*.278,X*.25,Y*.169,OXIDE)
			_plate(crate+Z*.291+Y*.066,X*.12,Y*.022,PAPER)
			for side:float in FEET:
				var leg:=Vector3(-.751,.908,.21*side)
				_brace(leg+X*.214-Z*.065*side,leg-X*.306,.053,DARK)
				_brace(leg-X*.229,Vector3(-.719,.444,.12*side),.024,TAR)
				_brace(leg-.206*X,leg+.591*Y-.222*X,.027,TAR)
			_roll(Vector3(-.848,1.487,-.041),Z,.125,.531,CLOTH)
			for side:float in FEET:
				var top:=Vector3(-.838,1.614,-.043+side*.185)
				_brace(top,Vector3(-1.036,.877,top.z),.021,DARK)
				_brace(top,Vector3(-.511,.877,top.z),.022,OXIDE)
			_can(Vector3(-.699,.809,.312),CLAY)
			_brace(Vector3(-.891,.838,.413),Vector3(-.466,.838,.413),.027,DARK)
			_brace(Vector3(-.875,.832,.411),Vector3(-.857,.801,.145),.026,ZINC)
			# Gate card replaces a cracked front screen. A low single lamp
			# hangs off the yoke to leave the number visible to a flagman.
			var nose:=Vector3(.568,1.17,0)
			_battered(nose,Z*.23,Y*.178-X*.068,SLATE)
			Ticket.ticket(p,nose+X*.019,Z*.171,Y*.128-X*.05,1)
			_pin(nose-Y*.167+Z*.142,nose-Y*.181+X*.123+Z*.151,.086,DARK)
			Shop.disk(p,nose-Y*.18+X*.126+Z*.151,X,.074,Fleet.LAMP)
		1:
			# A pole graduated in brass is strapped to a pannier support.
			# Samplers and a lidded tin sit either side of the rear hub.
			_roll(Vector3(-.746,.743,.304),X,.161,.55,MARINE)
			_roll(Vector3(-.758,1.003,-.049),Z,.122,.505,CLAY)
			# Keep the sample can between the carrier and the outermost
			# pannier straps, clear of the reservoir shoulder at full lean.
			_can(Vector3(-.733,.732,-.211),TIN)
			_brace(Vector3(-.905,.719,.315),Vector3(-.574,.831,.145),.033,ZINC)
			_brace(Vector3(-.936,.769,-.258),Vector3(-.534,.838,-.063),.035,DARK)
			_chain(Vector3(-.943,.854,.276),Vector3(-.467,.871,.113),-Y*.161,.016)
			var heel:=Vector3(-.658,.588,.204)
			var tip:=Vector3(-1.273,1.962,.191)
			_pin(heel,tip,.024,TIN,5)
			for f:float in [.56,.69,.82,.95]:
				_rod(heel.lerp(tip,f-.05),heel.lerp(tip,f),.032,BRASS)
			var cap:=tip+Vector3(.04,-.179,.004)
			p.quad(tip,tip-X*.189-Y*.056,cap-X*.137,cap,CLAY)
			_rod(tip-.158*Y,cap,.023,DARK)
			var pack:=Vector3(-.214,1.271,.037)
			_roll(pack,Z,.131,.363,CLOTH)
			for side:float in FEET:
				_rod(pack+Z*.114*side,Vector3(.012,1.407,.172*side),.026,TAR)
			var shelf:=Vector3(.716,1.021,-.008)
			_battered(shelf,X*.212,Z*.215,OXIDE)
			for side:float in FEET:
				_brace(Vector3(.509,1.01,.101*side),shelf+Z*.146*side+X*.144,.028,ZINC)
			_press(shelf+Y*.091,Vector3(.264,.152,.385),CLOTH)
			Ticket.ticket(p,shelf+Y*.173,X*.118,Z*.167,1)
			_pin(shelf-Y*.073-X*.054,shelf-Y*.073+X*.1,.086,DARK)
			Shop.disk(p,shelf-Y*.073+X*.108,X,.068,Fleet.LAMP)
		2:
			# Priority night pilot. A sound factory wing and paired lamps
			# keep a much lighter silhouette than the two cargo carriers.
			for side:float in FEET:
				var lamp:=Vector3(.618,1.043,.122*side)
				_pin(lamp-X*.103,lamp,.091,ZINC)
				Shop.disk(p,lamp+X*.008,X,.071,Fleet.LAMP)
				_roll(Vector3(-.727,.755,.221*side),X,.093,.449,TIN)
				_brace(Vector3(-.591,.81,.073*side),Vector3(-.873,.714,.222*side),.028,TIN)
			var tip:=Vector3(-.857,1.737,.207)
			_rod(Vector3(-.642,.731,.15),tip,.015,ZINC)
			var end:=tip+Vector3(-.341,-.06,.044)
			p.triangle(tip,tip-Y*.197,end,CLAY)
			p.quad(tip.lerp(end,.218),tip.lerp(end,.395),(tip-Y*.197).lerp(end,.395),(tip-Y*.197).lerp(end,.218),PAPER)

# A marshal rides beside the covered tailgate. He stands in the pocket
# between the bed side and the spare with his weight braced on the rail.
func _marshal():
	var waist:=Vector3(-1.154,1.423,.493)
	var shoulder:=waist+Vector3(.113,.356,.02)
	for side:float in FEET:
		var boot:=Vector3(-1.178+side*.184,.762,.577)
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
	_paint(Shop.BLUE,colour)
	_paint(Color("79785d"),[SAGE,SLATE,Color("728996")][job])
	_paint(Shop.DEEP,colour.darkened(.19))
	if job!=2:
		# Remove the complete roof, screen, mirrors, bonnet, near door
		# and wing. Leave the ladder frame and the two live axles in place.
		_cut(Vector3(-.69,1.075,-1.3),Vector3(2.37,1.84,1.3))
		_cut(Vector3(.86,.971,-1.08),Vector3(2.33,1.17,1.08))
		_cut(Vector3(-.626,.431,.887),Vector3(.84,1.19,1.34))
		_cut(Vector3(.85,.416,.754),Vector3(2.36,1.064,1.01))
		_dent(Vector3(-1.959,.888,.918),.354,Vector3(.078,-.069,-.113))
		_dent(Vector3(2.344,.792,-.758),.543,Vector3(-.061,.043,.072))
		# Leave a working headlight behind a cutoff fence post. The cross
		# member extends just beyond the replacement mudguard on one side.
		var toe:=Vector3(2.478 if job==0 else 2.444,.531,.029)
		var toe_end:=toe+Vector3(-.077,.058,.941)
		_brace(toe_end,toe,.102,ZINC)
		_brace(toe,toe-Z*.973,.116,OXIDE)
		_chain(toe+X*.088+Z*.619,toe+X*.089-Z*.376,-Y*.243,.029)
		for side:float in FEET:
			var eye:=toe+Z*.521*side
			_brace(eye,eye-X*.423,.084,DARK)
			_brace(eye,eye+Y*.484-X*.076,.056,TAR)
			Works.rim(p,eye+X*.089,X,.089,.042,ZINC)
		_brace(toe+Z*.679+Y*.422-X*.061,toe-Z*.546+Y*.466-X*.078,.047,ZINC)
		_doorless(recovery)
		_open_front(recovery)
	else:
		for s:float in FEET:
			_plate(Vector3(.086,.76,.914*s),X*.579,Y*.083,colour)
			_plate(Vector3(.354,.76,.919*s),X*.022,Y*.106,PAPER)
	if recovery:
		_recovery()
		return
	if job<2:
		# Strip old bed fittings. Keep the brake flag and hinge at x=-2.315.
		_cut(Vector3(-2.185,.701,-.71),Vector3(-.688,1.79,.71))
		_cut(Vector3(-2.175,1.097,.709),Vector3(-.711,1.512,.914))
		_brace(Vector3(-2.213,1.066,.879),Vector3(-.694,1.049,.84),.041,TIN)
	match job:
		0:
			_marshal()
			# The marshal braces against an open bar, with spare water for
			# the run lashed to the opposite side of the bed.
			_brace(Vector3(-.815,.705,.633),Vector3(-.815,1.674,.535),.058,ZINC)
			_brace(Vector3(-.816,1.645,.532),Vector3(-1.349,1.068,.799),.044,DARK)
			_brace(Vector3(-.824,1.641,.531),Vector3(-.817,1.633,-.732),.037,ZINC)
			_roll(Vector3(-1.454,.917,-.347),X,.219,1.207,OXIDE)
			_for_bed(Vector3(-1.44,.899,-.341),.377)
			_can(Vector3(-1.838,.841,.954),SAGE)
			_can(Vector3(-1.476,.841,.954),CLAY)
			_brace(Vector3(-2.042,.619,.945),Vector3(-1.217,.619,.929),.054,TIN)
			for x:float in [-1.992,-1.242]:
				_brace(Vector3(x,.627,.997),Vector3(x,1.069,.868),.052,DARK)
			_brace(Vector3(-1.998,.842,1.06),Vector3(-1.246,.845,1.057),.027,ZINC)
		1:
			# An upright cask and a smaller return barrel ride strapped
			# to the sills. The hoses end in a tap above the rear arch.
			var cask:=Vector3(-1.043,1.433,.307)
			_roll(cask,Y,.339,1.435,MARINE)
			_roll(Vector3(-1.074,1.067,-.461),Y,.268,.843,SAGE)
			_pin(cask+Y*.681+X*.199,cask+Y*.798+X*.199,.106,TIN)
			for side:float in FEET:
				var top:=cask+Y*.745+X*.192*side
				_brace(top-Z*.351,top+Z*.341,.036,CLOTH)
				_brace(top-Z*.337,Vector3(top.x,1.14,-.789),.034,CLOTH)
				_chain(Vector3(top.x,1.061,.874),top+Z*.344,Z*.066,.019)
			_pin(cask-Y*.38+Z*.171,cask-Y*.38+Z*.769,.052,BRASS)
			_rod(cask-Y*.379+Z*.739,cask-Y*.636+Z*.739,.041,DARK)
			_tire(Vector3(-.717,1.868,-.398),X,.33)
			_brace(Vector3(-.663,1.084,-.668),Vector3(-.804,1.889,-.256),.061,TAR)
			_battered(Vector3(-1.78,1.195,.903),X*.379,Y*.124,SAGE)
			_tally(Vector3(-1.795,1.191,.929),.154,4)
		2:
			# Head escort keeps the factory cab. Pilot lamps sit on a
			# proper rack with a spare lashed flat between its diagonals.
			_roof_rack()
			_tire(Vector3(-.074,1.975,.033),Y,.386)
			for side:float in FEET:
				var lamp:=Vector3(.484,1.906,.566*side)
				_pin(lamp-X*.107,lamp,.119,DARK)
				Shop.disk(p,lamp+X*.003,X,.098,Shop.WHITE)
				_brace(Vector3(-.526,1.855,.511*side),Vector3(.379,1.84,-.566*side),.031,CLAY)
			_brace(Vector3(-.386,2.103,.343),Vector3(.238,2.103,-.277),.026,CLOTH)

func _for_bed(at:Vector3,w:float):
	for side:float in FEET:
		var peak:=at+X*w*side+Y*.264
		_brace(peak,peak-Y*.592+Z*.348,.029,TAR)
		_brace(peak,peak-Y*.242-Z*.48,.032,CLOTH)

func _doorless(recovery:bool):
	var high:=1.794 if job else 1.703
	var colour:=Color("b58341") if recovery else OXIDE
	# A cut-down hard top becomes the signal truck's skeleton cage.
	# The cask lorry keeps half its roof and a narrow visor.
	var rear:=Vector3(-.522,high,.775)
	var nose:=Vector3(.441,high-.055,.787)
	_press(Vector3(.043,1.048,0),Vector3(1.493,.121,1.692),DARK)
	for s:float in FEET:
		var a:=rear*Vector3(1,1,s)
		var b:=nose*Vector3(1,1,s)
		var sill:=Vector3(.812,1.073,.841*s)
		_pin(a,Vector3(-.55,.911,.849*s),.047,ZINC)
		_pin(b,sill,.048,OXIDE)
		_rod(a,b,.05,DARK)
		_brace(a,Vector3(-.789,1.074,.746*s),.044,TAR)
		if s>0:
			if job:_screen(Vector3(-.554,1.109,.857),sill,b,a,.029,ZINC)
			else:_brace(a,sill,.034,SAGE)
		else:
			_battered(Vector3(-.212,1.319,-.846),X*.287,Y*.246,colour)
	_rod(rear,rear-Z*1.551,.044,DARK)
	_rod(nose,nose-Z*1.574,.048,ZINC)
	_rod(rear,nose-Z*1.574,.037,TIN)
	var foot:=Vector3(.845,1.095,.852)
	var middle:=foot-Z*.841
	_screen(middle,foot,nose,nose-Z*.787,.03,TAR)
	if job:
		_battered(Vector3(-.053,high+.031,.087),X*.656-Y*.033,Z*.791,SLATE)
		_rod(rear+Y*.061,nose+Y*.052,.034,ZINC)
		var rail:=foot.lerp(nose,.337)
		p.quad(foot,foot-Z*1.702,rail-Z*1.646,rail,colour)
		p.quad(nose,nose-Z*1.572,nose.lerp(foot,.214)-Z*1.591,nose.lerp(foot,.189),SAGE)
		_battered(Vector3(-.039,.823,.924),X*.594+Y*.019,Y*.311,colour)
		_tally(Vector3(.272,.71,.963),.241,4)
		_plate(Vector3(-.377,1.01,.959),X*.094,Y*.022,TAR)
	else:
		_plate(Vector3(.036,.782,.905),X*.709,Y*.289,DARK)
		_battered(Vector3(.094,.677,.944),X*.614-Y*.116,Y*.22,colour)
		_brace(Vector3(-.475,1.247,.879),Vector3(.626,.441,.973),.046,ZINC)
		_brace(Vector3(-.585,.467,.941),Vector3(.696,.946,.934),.042,TAR)
		_can(Vector3(.019,1.329,.493),CLAY if recovery else SAGE)
		_brace(Vector3(-.213,1.418,.504),Vector3(.492,1.267,.51),.036,ZINC)
	# Driver on the far side, no opaque cab behind the open roll bars.
	var seat:=Vector3(-.244,1.289,-.36)
	_press(seat,Vector3(.197,.543,.518),TAR)
	_rod(seat+X*.174-Y*.122,seat+X*.237+Y*.096,.181,TIN,6)
	var head:=seat+Vector3(.268,.178,0)
	_pin(head-Y*.124,head+Y*.101,.117,CLOTH)
	_plate(head+X*.119,Z*.095,Y*.041,TAR)
	_pin(head+Y*.048,head+Y*.148,.144,EDGE)
	for s:float in FEET:
		var elbow:=seat+Vector3(.338,-.076,.213*s)
		_rod(seat+Vector3(.219,.041,.114*s),elbow,.075,OXIDE,6)
		_rod(elbow,seat+Vector3(.668,-.023,.115*s),.065,CLOTH,6)
	_pin(seat+X*.654-Y*.072,seat+X*.691+Y*.046,.166,TAR)
	_brace(seat+X*.671,Vector3(.709,1.031,-.342),.046,ZINC)

func _open_front(recovery:bool):
	var colour:=CLAY if recovery else SLATE
	var sill:=Vector3(1.576,.748,-.026)
	_press(sill,Vector3(1.47,.08,1.51),DARK)
	_engine(Vector3(1.512,1.119,.017),Vector3(1.29,.72,1.11),colour)
	var brow:=Vector3(1.536,.953,.851)
	_battered(brow,X*.578-Y*.044,Z*.192,SAGE if job else OXIDE)
	_brace(brow+X*.513,Vector3(2.289,.496,.854),.047,TIN)
	_brace(brow-X*.508,Vector3(.804,.428,.864),.055,ZINC)
	_brace(brow+X*.539+Z*.191,brow-X*.524+Z*.199,.036,ZINC)
	var panel:=Vector3(1.591,1.077,-.679)
	_battered(panel,X*.672-Y*.047,Z*.249,colour)
	Ticket.ticket(p,panel+Y*.023,X*.301-Y*.021,Z*.16,2)
	if job:
		var hood:=Vector3(1.991,1.281,-.011)
		_battered(hood,X*.33-Y*.114,Z*.841,OXIDE if recovery else MARINE)
		_brace(Vector3(2.294,.936,.728),Vector3(2.265,1.176,.769),.04,DARK)
		_chimney(Vector3(.948,.752,.65),.062,1.314,-.16)
		_rod(Vector3(1.34,1.171,.41),Vector3(.957,1.02,.647),.061,DARK)
	else:
		_chimney(Vector3(1.099,.862,-.503),.074,.681,-.192)
		_screen(Vector3(2.39,.78,-.49),Vector3(2.39,.782,.5),Vector3(2.377,1.144,.467),Vector3(2.354,1.193,-.472),.029,ZINC)

func _roof_rack():
	for side:float in FEET:
		var end:=Vector3(-.086,1.842,.621*side)
		_brace(end-X*.479,end+X*.522,.036,ZINC)
		for x:float in [-.451,.276]:
			_brace(Vector3(x,1.692,.612*side),Vector3(x,1.849,.612*side),.034,DARK)
	for x:float in [-.526,.366]:
		_brace(Vector3(x,1.832,-.68),Vector3(x,1.832,.68),.041,TAR)

func _recovery():
	# Keep the loading slide, powered winch and spinning beacon. The
	# derrick and donor wheels are ahead of the hinge's entire stroke.
	match job:
		0:
			# Rail offcuts form a lifting triangle, hung from the slide
			# saddles. Cable from the winch returns over the slotted sheave.
			var tip:=Vector3(-1.638,2.785,.333)
			var winch:=Vector3(-.902,1.692,.259)
			for side:float in FEET:
				var heel:=Vector3(-.959,1.409,.928*side)
				var ear:=tip+Z*.097*side
				_brace(heel,ear,.099,OXIDE if side>0 else ZINC)
				_brace(heel-X*.999,ear,.062,TIN)
				_brace(heel,heel-X*1.08,.088,DARK)
				_battered(heel-X*.198+Z*.099*side,X*.293,Y*.161,SLATE)
				_brace(heel+X*.1-Y*.19,heel-.233*X+Y*.428,.071,TAR)
			_pin(tip-Z*.116,tip+Z*.116,.181,DARK,10)
			_pin(tip-Z*.167,tip+Z*.167,.129,BRASS,10)
			Shop.disk(p,tip+Z*.179,Z,.062,TAR)
			_rod(winch,tip+Y*.147,.026,DARK)
			_rod(tip+Y*.148,tip-X*.161,.024,ZINC)
			_chain(tip-X*.164,Vector3(-1.942,1.469,.925),-X*.082,.03)
			var spool:=Vector3(-1.377,1.835,1.026)
			_roll(spool,Z,.259,.281,TAR)
			_pin(spool+Z*.121,spool+Z*.183,.293,BRASS,10)
			Shop.disk(p,spool+Z*.194,Z,.16,DARK,10)
			Shop.disk(p,spool+Z*.207,Z,.072,ZINC,7)
			_brace(spool,Vector3(-1.078,1.596,.901),.064,ZINC)
			_brace(spool,Vector3(-1.562,1.409,.972),.068,DARK)
			_chain(Vector3(-1.907,1.424,1.008),Vector3(-.91,1.4,.982),-Y*.467,.029)
		1:
			# Two scrounged wheel sets, marked for the recovery crew.
			# One stays upright against the stanchions. The other two
			# lie strapped to the half-roof on a bent rail carrier.
			_roof_rack()
			for i in 2:
				var wheel:=Vector3(-.061+i*.032,2.008+i*.229,-.041)
				_tire(wheel,Y,.373 if i else .411)
			for side:float in FEET:
				var anchor:=Vector3(-.418,1.843,.61*side)
				var ridge:=Vector3(-.279,2.368,.134*side)
				_brace(anchor,ridge,.036,CLOTH)
				_brace(ridge,Vector3(.341,2.348,.091*side),.031,CLOTH)
				_brace(Vector3(.341,2.348,.091*side),Vector3(.293,1.847,.585*side),.034,CLOTH)
			_brace(Vector3(-1.861,1.334,1.038),Vector3(-.804,1.334,1.045),.094,TAR)
			_tire(Vector3(-1.322,1.794,1.035),Z,.401)
			_brace(Vector3(-1.439,1.461,.963),Vector3(-1.238,2.042,1.126),.057,ZINC)
			_chain(Vector3(-.874,1.802,.99),Vector3(-1.708,1.422,.961),Z*.242,.031)
			_can(Vector3(-1.842,1.572,1.042),CLAY)
			_battered(Vector3(-1.529,1.223,1.122),X*.613,Y*.161,TIN)
			_tally(Vector3(-1.547,1.223,1.163),.196,3)
		2:
			# Priority lift. Long wheel skates slide off the roof rails
			# and under a vehicle that has lost its running gear.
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

# The inspection office has one intact cab per three tickets. Break the
# other two down to their sill and mudguards. Doorless half-cabs put the
# driver on the inside of the column and the engine on a service step.
func _lorry(picker:bool):
	var d:=-1.021 if picker else 0.
	_paint(Color("cc9236") if picker else Color("ac4932"),[OXIDE,SLATE,Color("bf8a49") if picker else PAPER][job])
	if not picker:_paint(Fleet.PAINT,[Color("a49c82"),Color("93816c"),Color("d7d3bf")][job])
	if job!=2:
		_cut(Vector3(1.36+d,1.106,-2.),Vector3(3.62+d,3.45,2.))
		var open:=picker==(job==1)
		var origin:=Vector3(d,0.,0.)
		_press(origin+Vector3(2.401,1.105,0),Vector3(2.011,.148,2.31),DARK)
		# Bent channel recovered from the weighbridge. Thickened only at
		# each hitch, where chain and recovery eyes bear on the frame.
		var toe:=origin+Vector3(3.367 if open else 3.33,.681,.035)
		for s:float in FEET:
			var nose:=toe+Vector3(-.091 if s>0 else 0.,s*.046,1.124*s)
			for h:float in [-.094,.097]:
				_brace(toe+Y*h,nose+Y*h,.069,OXIDE if h>0 else ZINC)
			_brace(toe,nose,.113,DARK)
			_brace(nose-Z*.388*s,origin+Vector3(3.07,.676,.714*s),.118,DARK)
			Works.rim(p,nose-Z*.28*s+X*.091,X,.109,.052,ZINC)
		_chain(toe+Vector3(.139,.039,-.842),toe+Vector3(.05,.065,.852),-Y*.306,.035)
		if open:_cutaway(origin,picker)
		else:_cage_cab(origin,picker)
	if picker:_picker(d)
	else:_bowser()

func _tally(at:Vector3,w:float,count:int):
	for i in count:
		_plate(at+X*w*(i*.31-.48)+Y*w*.042*(i%2),Y*w*(.42+.063*(i%2))+X*w*.086,X*w*.041,PAPER)
	if count>3:_plate(at+Z*.011,X*w*.82+Y*w*.219,Y*w*.046,PAPER)

func _chimney(low:Vector3,width:float,height:float,lean:float):
	var knee:=low+Y*height
	var rim:=knee+Vector3(lean,.164,.041)*(width/.11)
	_rod(low,knee,width,DARK,9)
	_pin(low+Y*height*.14,knee-Y*height*.236,width*1.32,TIN,10)
	_rod(knee-Y*width*.44,rim,width,ZINC,9)
	for f:float in [.17,.221,.652,.747]:
		_rod(low+Y*height*f,low+Y*(height*f+width*.42),width*1.355,TAR,9)
	var n:=(rim-knee).normalized()
	Shop.disk(p,rim+n*.008,n,width*.79,TAR)

func _cutaway(o:Vector3,picker:bool):
	# A section of field shed supplies a lean-to over one seat. A lorry
	# door closes the blind side. The old hood is completely gone.
	var tone:=Color("bc823e") if picker else SLATE
	_press(o+Vector3(2.36,1.465,-.537),Vector3(1.697,.643,1.117),tone)
	_press(o+Vector3(2.386,2.091,-.559),Vector3(1.403,.71,.951),TAR)
	var a:=o+Vector3(3.241,1.803,-1.089)
	var b:=o+Vector3(3.241,1.803,.036)
	var c:=o+Vector3(2.842,2.542,.049)
	var d:=o+Vector3(2.883,2.529,-1.189)
	_screen(a,b,c,d,.055,ZINC)
	for q:Vector3 in [c,d]:
		var rear:=Vector3(o.x+1.537,q.y+.09,q.z*.948)
		_brace(q,rear,.069,OXIDE)
		_brace(rear,Vector3(rear.x,1.168,rear.z),.072,DARK)
		_brace(rear,Vector3(o.x+2.536,1.713,rear.z),.053,ZINC)
	_battered(o+Vector3(2.259,2.583,-.569),X*.897-Y*.058,Z*.706,OXIDE if picker else CLOTH)
	_plate(o+Vector3(2.359,2.624,-.564),X*.38-Y*.026,Z*.14,MARINE)
	# The fan, manifolds and recovery bottle sit inside the guard cage.
	_engine(o+Vector3(2.45,1.648,.618),Vector3(1.521,.954,.937),OXIDE if picker else MARINE)
	_chimney(o+Vector3(1.612,1.239,.906),.104,2.245 if picker else 1.984,-.345)
	_chimney(o+Vector3(1.906,1.242,.923),.079,1.457,-.102)
	for i in 4:
		var port:=o+Vector3(2.148+i*.224,1.915,1.037)
		_rod(port-Z*.227,port,.062,ZINC)
		_rod(port,port+Vector3(-.118,-.431,.115),.06,TIN)
	_rod(o+Vector3(1.628,1.434,1.16),o+Vector3(2.762,1.5,1.164),.091,TAR)
	_battered(o+Vector3(2.351,1.353,1.219),X*.855+Y*.023,Y*.189-Z*.047,tone)
	_tally(o+Vector3(2.411,1.373,1.293),.262,4 if picker else 3)
	var tip:=o+Vector3(3.34,1.59,.049)
	for s:float in FEET:
		var top:=tip+Z*.988*s
		_brace(top,top+Vector3(.079,-.894,0),.095,DARK)
		_brace(top,top+Vector3(-.601,-.399,-.018),.054,ZINC)
		_pin(top-X*.15,top+X*.102,.143,OXIDE)
		Shop.disk(p,top+X*.11,X,.106,EDGE)
	_brace(tip-Z*1.17,tip+Z*1.12,.095,ZINC)
	_screen(tip-Z*.589-Y*.753,tip+Z*.619-Y*.753,tip+Z*.619,tip-Z*.589,.047,DARK)

func _cage_cab(o:Vector3,picker:bool):
	var tone:=Color("bd853c") if picker else Color("425856")
	_press(o+Vector3(2.352,1.582,0),Vector3(1.81,.931,2.182),tone)
	_press(o+Vector3(2.289,2.405,0),Vector3(1.309,1.218,1.956),TAR)
	# Trapezoidal plate visor with two clear sight slots. The repaired
	# half of the roof falls away towards the driver's replacement door.
	var a:=o+Vector3(3.421,1.998,-1.124)
	var b:=o+Vector3(3.411,1.998,1.086)
	var c:=o+Vector3(3.029,2.964,1.008)
	var d:=o+Vector3(2.972,3.101,-1.043)
	_screen(a,b,c,d,.076,OXIDE)
	p.quad(a,b,b.lerp(c,.352),a.lerp(d,.466),SLATE)
	p.quad(d,c,b.lerp(c,.735),a.lerp(d,.721),tone)
	_brace(a.lerp(b,.441),d.lerp(c,.438),.041,TIN)
	var sill:=o+Vector3(1.571,1.958,1.103)
	var high:=o+Vector3(1.48,3.011,1.043)
	_screen(sill,b,c,high,.061,TIN)
	_brace(high,b,.048,OXIDE)
	_battered(o+Vector3(2.433,1.66,1.142),X*.824+Y*.056,Y*.474,OXIDE if picker else Color("974d32"))
	_tally(o+Vector3(2.471,1.626,1.179),.593,4)
	_press(o+Vector3(2.33,1.142,1.169),Vector3(2.21,.123,.149),ZINC)
	_battered(o+Vector3(2.293,3.065,.016),X*1.039+Y*.016,Z*1.166-Y*.071,tone)
	_chimney(o+Vector3(1.537,1.123,-1.104),.136,2.526,-.334)
	var grate:=o+Vector3(3.359,1.469,0)
	_screen(grate-Z*1.004-Y*.514,grate+Z*1.004-Y*.514,b,a,.066,TIN)
	for s:float in FEET:
		var side:=grate+Z*.961*s
		_brace(side+Y*.511,side+Vector3(.079,-.836,0),.074,ZINC)
		_pin(side-X*.341,side+X*.087,.159,OXIDE)
		Shop.disk(p,side+X*.093,X,.111,EDGE)
	if picker:
		# A chain return from cradled spare to the service step.
		var wheel:=o+Vector3(2.029,3.607,.119)
		_tire(wheel,Z,.528)
		_tire(wheel-X*.023-Z*.364,Z,.501)
		for x:float in [1.587,2.417]:
			_brace(o+Vector3(x,2.969,.387),wheel+Z*.17,.061,ZINC)
		_chain(wheel+Z*.17,o+Vector3(1.667,2.766,1.125),Vector3(.11,-.21,.098),.044)
	else:
		# Water still comes from the hose, not a roof load. A roller
		# mounted across the leading edge pays it out to service hydrants.
		var q:=o+Vector3(2.362,3.41,.079)
		_roll(q,Z,.363,1.728,OXIDE)
		for s:float in FEET:
			_brace(q+Z*.872*s,o+Vector3(1.677,3.001,s*.869),.075,DARK)
			_brace(q+Z*.872*s,o+Vector3(2.831,3.019,s*.869),.069,ZINC)
			_pin(q+Z*.851*s,q+Z*.956*s,.423,DARK,13)
			Shop.disk(p,q+Z*.964*s,Z*s,.149,BRASS)

func _bowser():
	match job:
		0:
			# Pannier drums sit in a cradle on the rolled tank's service side.
			for x in [-2.947,-2.21,-1.47]:
				var foot:=Vector3(x,1.912,1.094)
				_brace(foot-Y*.843,foot+Y*.797,.065,DARK)
				_brace(foot+Y*.797,foot+Vector3(.045,1.302,-.852),.063,ZINC)
				_roll(Vector3(x,3.173,.171),Z,.341,1.189,OXIDE if x<-2.5 else TIN)
				_brace(Vector3(x,2.437,1.093),Vector3(x,3.534,.563),.047,CLOTH)
				_brace(Vector3(x,3.534,.563),Vector3(x,3.531,-.293),.055,TAR)
				_brace(Vector3(x,3.531,-.293),Vector3(x,2.385,-.934),.052,CLOTH)
			_brace(Vector3(-3.207,2.184,1.141),Vector3(-1.041,2.141,1.124),.091,OXIDE)
			_battered(Vector3(-2.072,1.722,1.141),X*1.204-Y*.053,Y*.347,SLATE)
			_tally(Vector3(-2.184,1.736,1.175),.593,4)
			_chain(Vector3(-3.12,2.16,1.231),Vector3(-1.263,2.15,1.212),-Y*.603,.047)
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
			_battered(Vector3(-2.597,1.72,1.103),X*.653,Y*.431,SAGE)
			_battered(Vector3(-.017,1.667,1.108),X*.599+Y*.069,Y*.416,OXIDE)
			var z:=Vector3(.821,2.515,.908)
			_tire(z,Z,.548)
			_brace(z,Vector3(.753,1.177,1.144),.082,OXIDE)
			_pin(z-Z*.611,z+Z*.254,.129,BRASS)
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
			_battered(Vector3(-1.167,1.409,1.126),X*.972+Y*.053,Y*.181,SLATE)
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
			_brace(Vector3(-2.138,1.149,1.024),Vector3(-1.717,2.952,.244),.067,TIN)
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
	if job<2:_field_drill()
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
	if job<2:_crib()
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
				_roll(Vector3(.582,.496,.369*s),Vector3(1,.076,0).normalized(),.061,.989,CLAY)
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
	if job<2:_pit_cab()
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
	if job<2:_works_skiff()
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
	if job<2:_ridge_sail()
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

# The two cut-down gallery hulls have different service access. First
# loses the rear grille and gets a tall sacrificial guard, the other runs
# low with its hood open and a single filter raft standing off one side.
func _field_drill():
	if job==0:
		_cut(Vector3(-1.,.41,-.324),Vector3(-.48,.61,.324))
		_engine(Vector3(-.721,.527,.031),Vector3(.454,.326,.551),OXIDE)
		_battered(Vector3(-.698,.526,.338),X*.232-Y*.036,Y*.104,SLATE)
		_chimney(Vector3(-.864,.493,-.179),.041,.263,-.077)
		var tip:=Vector3(-.744,.749,.032)
		for s:float in FEET:
			var z:=Z*.382*s
			_brace(Vector3(-.913,.396,.391*s),tip+z,.029,OXIDE)
			_brace(tip+z,Vector3(-.033,.676,.36*s),.027,TIN)
			_brace(Vector3(-.033,.676,.36*s),Vector3(.204,.358,.399*s),.021,ZINC)
		_battered(Vector3(-.342,.729,.022),X*.435-Y*.042,Z*.413,SAGE)
		_tally(Vector3(-.726,.5,.357),.161,4)
		_chain(Vector3(-.847,.652,.411),Vector3(-.162,.657,.369),-Y*.178,.015)
	else:
		_cut(Vector3(-.47,.515,-.021),Vector3(.081,.681,.38))
		_battered(Vector3(-.143,.563,.139),X*.209-Y*.057,Z*.254,OXIDE)
		_screen(Vector3(-.367,.404,.358),Vector3(.042,.403,.364),Vector3(.02,.538,.342),Vector3(-.382,.625,.353),.015,TIN)
		var tank:=Vector3(-.618,.607,-.134)
		_roll(tank,X,.158,.627,OXIDE)
		_brace(tank-X*.202,Vector3(-.77,.409,-.387),.028,TAR)
		_brace(tank+X*.24,Vector3(-.364,.409,-.384),.03,SLATE)
		_battered(Vector3(-.561,.391,.527),X*.303+Y*.026,Y*.069,OXIDE)
		_tally(Vector3(-.54,.398,.543),.093,3)

# Cab visor goes on the chassis. Patched boards and the tarpaulin move
# with the separately pivoted tray when the driver dumps a chalk load.
func _crib():
	if job==0:
		_dent(Vector3(-.023,.412,.568),.372,Vector3(-.098,-.107,-.136))
		for i in 5:
			var q:=Vector3(.091+i*.236,.453+i*.023,.582)
			_brace(q-Y*.326-Z*.052,q+Y*.196+Z*.047,.029,DARK)
			if i<4:_battered(q+Vector3(.113,.037,.003),X*.135+Y*.026,Y*(.158 if i!=2 else .112)+Z*.042,SAGE if i%2 else OXIDE)
		_chain(Vector3(.104,.615,.62),Vector3(.953,.668,.613),-Y*.252,.023)
	else:
		for i in 4:
			# Keep the last canvas bow clear of a following cab even
			# at full tip with the chassis rocking backwards.
			var a:=Vector3(.159+.265*i,.563+.029*i,.571)
			var c:=a+Vector3(-.033,.182,-.491)
			var opposite:=a-Z*1.127
			_brace(a-Y*.143,a,.021,OXIDE)
			_brace(a,c,.018,ZINC)
			_brace(c,opposite,.017,ZINC)
			_brace(opposite,opposite-Y*.139,.022,OXIDE)
			if i<3:
				var arm:=X*.272+Y*(.057 if i==0 else .018)
				p.quad(a,c,c+arm,a+arm,TIN if i==2 else SLATE)
				p.quad(c,opposite,opposite+arm,c+arm,SAGE)
				p.quad(a,a+arm,a+arm-Y*.206,a-Y*.136,CLOTH if i==0 else SLATE)
		_battered(Vector3(.478,.295,.557),X*.379+Y*.057,Y*.119+Z*.037,OXIDE)
		_tally(Vector3(.48,.279,.592),.133,4)

func _pit_cab():
	if job==0:
		_chimney(Vector3(.502,.675,-.283),.052,.401,-.17)
		_dent(Vector3(.846,.923,.39),.366,Vector3(-.068,-.05,-.071))
		var cheek:=Vector3(.677,.611,.451)
		_battered(cheek,X*.243-Y*.024,Y*.127,MARINE)
		_tally(cheek+Z*.011,.162,3)
		var jaw:=Vector3(1.034,.274,.013)
		for s:float in FEET:
			_brace(jaw+Z*.477*s,jaw,.053,ZINC)
			_brace(jaw+Z*.394*s,Vector3(.952,.244,.382*s),.041,OXIDE)
			_brace(jaw+Z*.391*s,Vector3(.902,.623,.365*s),.035,DARK)
		_battered(Vector3(.613,1.059,.081),X*.352-Y*.059,Z*.407,OXIDE)
		for s:float in FEET:
			_brace(Vector3(.434,.663,.317*s),Vector3(.413,1.109,.318*s),.025,TAR)
			_brace(Vector3(.872,.651,.327*s),Vector3(.885,1.023,.324*s),.026,TIN)
	else:
		_cut(Vector3(.397,.676,-.34),Vector3(.987,.829,-.01))
		_engine(Vector3(.673,.846,-.193),Vector3(.474,.388,.34),SAGE)
		_battered(Vector3(.907,.752,.201),Z*.213,Y*.116-X*.036,OXIDE)
		_brace(Vector3(.932,.676,.392),Vector3(.826,.941,.381),.019,DARK)
		_battered(Vector3(.499,.861,.429),X*.105,Y*.11,CLAY)
		var tire:=Vector3(.581,1.097,.104)
		_tire(tire,Y,.24)
		for s:float in FEET:
			_brace(tire+Z*.141*s+Y*.091,tire+Z*.286*s-Y*.139,.028,TAR)
		_brace(tire+Z*.141+Y*.091,tire-Z*.141+Y*.091,.017,CLOTH)

func _works_skiff():
	if job==0:
		_cut(Vector3(.024,.561,-.363),Vector3(.642,.85,.334))
		# The flood driver has an open cowl, wrapped return hose and a
		# push knee made from the end of a storm-gate crossmember.
		var arch:=Vector3(.067,.816,-.007)
		for s:float in FEET:
			_brace(arch+Z*.273*s,Vector3(.031,.4,.271*s),.028,OXIDE)
			_brace(arch+Z*.273*s,Vector3(.413,.54,.253*s),.024,TIN)
			var knee:=Vector3(.892,.667,.197*s)
			_brace(Vector3(.769,.429,.205*s),knee,.041,TIN)
			_brace(Vector3(.85,.277,.134*s),knee,.039,DARK)
			_brace(arch+Z*.277*s,arch,.029,DARK)
			_brace(knee,knee-Y*.37,.046,OXIDE)
		_battered(Vector3(.117,.843,0),X*.185-Y*.014,Z*.31,SLATE)
		_press(Vector3(.188,.62,.081),Vector3(.167,.205,.14),TAR)
		_pin(Vector3(.232,.677,.076),Vector3(.232,.774,.076),.07,TIN)
		_rod(Vector3(.232,.749,.076),Vector3(.231,.785,.076),.082,CLAY,9)
		_chimney(Vector3(-.672,.451,-.213),.051,.611,-.138)
		var drum:=Vector3(-.472,.753,.077)
		_roll(drum,X,.148,.601,OXIDE)
		for x:float in [-.681,-.276]:
			_brace(Vector3(x,.477,.262),Vector3(x,.913,.143),.024,TAR)
			_brace(Vector3(x,.913,.143),Vector3(x,.902,-.072),.023,CLOTH)
			_brace(Vector3(x,.902,-.072),Vector3(x,.578,-.224),.022,TAR)
		_battered(Vector3(.084,.436,.343),X*.491+Y*.024,Y*.09,MARINE)
		_tally(Vector3(.15,.445,.365),.128,4)
	else:
		_battered(Vector3(.431,.799,.013),X*.254-Y*.049,Z*.34,TIN)
		_screen(Vector3(.483,.521,.32),Vector3(.069,.537,.317),Vector3(.066,.755,.319),Vector3(.502,.746,.312),.019,DARK)
		for x:float in [-.593,-.026,.484]:
			var q:=Vector3(x,.512,.394)
			_tire(q,Z,.117)
			_brace(q,Vector3(x,.43,.238),.025,ZINC)
			_chain(q+Z*.048,Vector3(x,.584,.223),Vector3(-.031,-.014,0),.016) # tie
		_chimney(Vector3(-.588,.47,-.309),.039,.652,-.149)
		_battered(Vector3(-.299,.729,.298),X*.244-Y*.028,Y*.135,MARINE)
		_tally(Vector3(-.305,.735,.309),.139,3)

func _ridge_sail():
	# Two kinds of replacement sail. A lowered tailplane on the
	# mountain courier, a split cloth eyebrow over the spray runners.
	if job==0:
		var cross:=Vector3(-.573,.372,.016)
		for s:float in FEET:
			var point:=cross+Z*.474*s
			_brace(Vector3(.112,.217,.133*s),point,.016,ZINC)
			_brace(point,cross,.017,DARK)
			p.triangle(point-X*.071,point+X*.149,point-X*.074+Y*.245,CLAY if s<0 else SLATE)
			p.quad(cross-X*.118,cross+X*.092,point+X*.117,point-X*.093,CLOTH)
		_dent(Vector3(-.33,.66,1.15),.31,Vector3(-.048,-.028,.018))
		var spine:=Vector3(-.249,1.153,0)
		_brace(Vector3(.115,.735,0),spine,.023,OXIDE)
		_rod(spine,cross,.009,TAR)
		for s:float in FEET:_rod(spine,Vector3(-.312,.661,1.345*s),.01,TAR)
	else:
		# Main sail is deeply reefed at the nose and tip. Two new gores
		# widen the trailing edge. The spar is inside the hem.
		for s:float in FEET:
			var tip:=Vector3(-.65,.534,1.379*s)
			var tail:=Vector3(-.525,.628,.403*s)
			var root:=Vector3(-.099,.694,0)
			var root_edge:=Vector3(-.514,.69,0)
			_rod(root_edge,tail,.019,TAR)
			_rod(tail,tip,.015,ZINC)
			p.quad(root,root_edge,tail,Vector3(-.162,.689,.399*s),OXIDE if s>0 else TIN)
			p.quad(Vector3(-.162,.692,.4*s),tail,tip,Vector3(-.482,.585,.969*s),CLOTH if s>0 else SLATE)
			_rod(Vector3(-.27,.159,.31*s),tail,.014,TIN)
			_rod(Vector3(.34,.152,.316*s),Vector3(.553,.779,.083*s),.013,OXIDE)
			_brace(Vector3(-.124,.368,.144*s),Vector3(-.397,.669,.371*s),.018,DARK)
		_battered(Vector3(.077,.371,.149),X*.171,Y*.148,SLATE)
		_tally(Vector3(.054,.371,.168),.165,3)
