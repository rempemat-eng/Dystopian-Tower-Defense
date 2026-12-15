extends RefCounted
## The yard issues one rigid model per refit. The same indexed surfaces are
## reused for play, placement, depot inventory and the field guide. Baked sky
## visibility lives in vertex alpha. Materials stay local to each viewport.
const LIBRARY:=preload("res://art/crew_shift.res")
const Props:=preload("res://src/props.gd")
var catalog:Dictionary=LIBRARY.get_meta("assemblies")
var _surface:=StandardMaterial3D.new()

func _init():
	_surface.vertex_color_use_as_albedo=true
	_surface.roughness=.89
	_surface.cull_mode=BaseMaterial3D.CULL_DISABLED

# Heights are measured once on each full kit, so the hit area and
# stencil stay stable when an operator switches mesh detail mid-run.
static var _roofs:Dictionary[String,PackedFloat32Array]={}
static func height(type:String,level:int,branch:int)->float:
	if not _roofs.has(type):
		var heights:=PackedFloat32Array()
		var assemblies:Dictionary=LIBRARY.get_meta("assemblies")
		for variant in 5:
			var top:=0.
			for part:Dictionary in assemblies[type+str(variant)].values():
				top=maxf(top,part.full.get_aabb().end.y+part.at.y)
			heights.append(top)
		_roofs[type]=heights
	return _roofs[type][0 if level<=1 else level-1+2*maxi(0,branch)]

static func stock_slot(i:int)->Rect2:
	# Slots 5 through 19 belong to traffic and installed site equipment.
	return Rect2((i if i<5 else i+15)*100,0,100,100)

func spawn(key:String,container:Node,branch:int) -> Node3D:
	var type:=key.left(-1)
	var level:=int(key.right(1))
	var variant:=0 if level<=1 else level-1+2*maxi(0,branch)
	var plan:Dictionary=catalog[type+str(variant)]
	var model:=Node3D.new()
	model.name=key
	container.add_child(model)
	# Place independent joints at the actual deck pivots, not the origin.
	var head:=_mount(model,"Head",plan.Head)
	_mount(model,"Plinth",plan.Plinth)
	if plan.has("Fittings"):_mount(model,"Fittings",plan.Fittings)
	if plan.has("Drum"):
		var drum:=_mount(head,"Drum",plan.Drum)
		drum.transform=head.transform.affine_inverse()*drum.transform
	return model

# Turn the deck, seat and attached fittings together. A live swivel still
# traverses in world coordinates. The Road comb always faces its crossing.
const SETTING := -deg_to_rad(25.)
static func lay_out(model:Node3D,type:String):
	if type=="comb":return
	if type=="winch":
		# The two rollers spin on their local axes.
		model.rotation.y=SETTING
		return
	for joint:Node3D in model.get_children():
		joint.position=joint.position.rotated(Vector3.UP,SETTING)
		joint.rotation.y+=SETTING

func _mount(parent:Node3D,label:String,part:Dictionary)->MeshInstance3D:
	var joint:=MeshInstance3D.new()
	joint.name=label
	joint.mesh=part.full
	joint.set_meta("assembly",part)
	joint.material_override=_surface
	joint.position=part.at
	joint.rotation.y=part.yaw
	parent.add_child(joint)
	return joint

static func detail(part: MeshInstance3D,close:bool):
	if part:
		var stock:Dictionary=part.get_meta("assembly")
		part.mesh=stock.full if close else stock.small

# One shared deck per number of surviving paint sections. An incident
# removes a chalk band rather than adding a number plate above traffic.
var _mats:={}
func strip(count:int,left:int)->ArrayMesh:
	var key:=count*10+left
	if _mats.has(key):return _mats[key]
	var p:=Props.new()
	var step:=2./count
	var rubber:=Color("272426").srgb_to_linear()
	var worn:=Color("796550").srgb_to_linear()
	for i in count:
		var z:float=-1.+step*(.5+i)
		var tint:=Color("e4ac48").srgb_to_linear() if i<left else worn
		p.box(Vector3(0,0,z),Vector3(.232,.024,step-.012),rubber)
		for side in [-1.,1.]:
			p.box(Vector3(side*.089,.025,z),Vector3(.046,.008,step-.028),tint)
		if i<left:
			for j in 2:
				var center:=Vector3(0,.031,z+step*(.25-.5*j))
				var r:=Vector3(.063,0,0)
				var f:=Vector3(0,0,.04)
				var tip:=center+Vector3(0,.083,.013)
				p.triangle(center-r,tip,center+f,Color(.69,.62,.51))
				p.triangle(center+f,tip,center+r,Color(.3,.25,.22))
	var part:=p.mesh(true)
	_mats[key]=part.mesh
	part.free()
	return _mats[key]

func mat_instance(parent:Node3D)->MeshInstance3D:
	var mat:=MeshInstance3D.new()
	mat.name="Crossing"
	mat.material_override=_surface
	mat.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mat)
	mat.top_level=true
	mat.hide()
	return mat

# Graphic attachment points are measured in the same unscaled local
# coordinates as the mesh source. The game handles camera magnification.
static func origin(type:String,level:int,branch:int,angle:float)->Vector3:
	var variant:=0 if level<=1 else level-1+2*maxi(0,branch)
	var collection:Dictionary=LIBRARY.get_meta("assemblies")
	var slot:String=type+str(variant)
	if not collection.has(slot):return Vector3.UP*.93
	var joint:Dictionary=collection[slot].Head
	var end:=Vector3.ZERO
	match type:
		"repeater":
			end=Vector3(1.641,.926,0.) if variant==2 else Vector3(1.33 if variant==4 else 1.469,.952,0.)
		"pitch":
			end=Vector3(1.9,.41,0.) if variant==4 else Vector3(1.38,.10,0.)
		"mortar":
			end=Vector3(.35,1.92,0.) if variant==4 else Vector3(.53,1.63,0.)
		"sight":end=Vector3(1.97,.03,0.)
		"rack":
			end=Vector3(1.59,.61,0.) if variant==4 else Vector3(.94,.38,0.)
		"flak":end=Vector3(1.14,1.38 if variant==2 else 1.12,0.)
		"standpipe":end=Vector3(1.48,.92,0.)
		"watch":end=Vector3(.62,.85,0.) if variant!=4 else Vector3(.24,.42,0.)
		"winch":
			return Vector3(1.09 if variant==2 else 1.29,3.555 if variant==2 else (1.904 if variant==4 else 2.225),0.).rotated(Vector3.UP,SETTING)*float(joint.size)
	var seat:Vector3=joint.at if type=="comb" else joint.at.rotated(Vector3.UP,SETTING)
	return seat+end.rotated(Vector3.UP,-angle)*float(joint.size)
