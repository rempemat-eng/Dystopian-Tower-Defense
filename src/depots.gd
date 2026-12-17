extends RefCounted
## The yard issues one rigid model per refit. The same indexed surfaces are
## reused for play, placement, depot inventory and the field guide. Baked sky
## visibility lives in vertex alpha. Materials stay local to each viewport.
const LIBRARY:=preload("res://art/crew_shift.res")
const Props:=preload("res://src/props.gd")
const LIFT:=.314
# The pivot stays over the stand. The marksman and the optical axis
# run forward together on a 309 mm stay (tools/crews/bench.py).
const SIGHT_SLIDE:=.309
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
		# Travelling crews use local assemblies, separate from the atlas.
		if not LIBRARY.get_meta("assemblies").has(type+"0"):
			return 1.6+.12*level
		var heights:=PackedFloat32Array()
		var assemblies:Dictionary=LIBRARY.get_meta("assemblies")
		for variant in 5:
			var top:=0.
			for part:Dictionary in assemblies[type+str(variant)].values():
				top=maxf(top,part.full.get_aabb().end.y+part.at.y+(LIFT if type=="repeater" and part==assemblies[type+str(variant)].Head else 0.))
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
	var swivel:Dictionary=plan.Head
	if type=="repeater":
		swivel=swivel.duplicate()
		swivel.at+=Vector3.UP*LIFT
	var head:=_mount(model,"Head",swivel)
	_mount(model,"Plinth",plan.Plinth)
	if plan.has("Fittings"):_mount(model,"Fittings",plan.Fittings)
	if plan.has("Drum"):
		var drum:=_mount(head,"Drum",plan.Drum)
		# The packed pivot is relative to the original deck. The raised
		# carrier and its rotating insert must share the same translation.
		if type=="repeater":drum.position.y+=LIFT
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
var _link:Mesh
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
		p.box(Vector3(0,0,z),Vector3(.292,.032,step-.012),rubber)
		for side in [-1.,1.]:
			p.box(Vector3(side*.113,.033,z),Vector3(.047,.009,step-.028),tint)
		if i<left:
			for j in 2:
				var center:=Vector3(0,.036,z+step*(.25-.5*j))
				var r:=Vector3(.063,0,0)
				var f:=Vector3(0,0,.04)
				var tip:=center+Vector3(-.015,.113,.013)
				p.triangle(center-r,tip,center+f,Color(.69,.62,.51))
				p.triangle(center+f,tip,center+r,Color(.3,.25,.22))
				p.triangle(center+r,tip,center-f,Color(.24,.18,.13))
				p.triangle(center-f,tip,center-r,Color(.51,.45,.38))
	# End clamps remain at both ends, even when a crew spends the last section.
	for side in [-1.,1.]:
		p.box(Vector3(0,.043,side*.947),Vector3(.332,.026,.098),worn)
		for edge in [-1.,1.]:
			p.box(Vector3(.125*edge,.069,side*.947),Vector3(.04,.009,.052),Color(.53,.45,.34))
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
	mat.set_meta("road_surface",true)
	mat.hide()
	return mat

# A short double webbing splice belongs to the verge crew. It follows the
# edge of the actual mat, even as the game camera changes the deck's scale.
const MOUTH:=Vector3(1.72,.135,.645)
func lead_instance(parent:Node3D)->MeshInstance3D:
	if not _link:
		var p:=Props.new()
		var rubber:=Color("211f1c").srgb_to_linear()
		var tape:=Color("ad8750").srgb_to_linear()
		for side in [-1.,1.]:
			var x:float=side*.042
			p.box(Vector3(x,0,.5),Vector3(.066,.025,1.),rubber)
			p.box(Vector3(x,.024,.5),Vector3(.026,.004,.99),tape)
		for mark in [.05,.942]:
			p.box(Vector3(0,.029,mark),Vector3(.164,.011,.06),Color(.38,.32,.25))
		var model:=p.mesh(true)
		_link=model.mesh
		model.free()
	var cable:=mat_instance(parent)
	cable.name="Return"
	cable.mesh=_link
	return cable

static func splice(cable:MeshInstance3D,seat:Node3D,unit:float,clamp_at:Vector3):
	cable.set_meta("clamp",clamp_at)
	var mouth:Vector3=cable.get_parent().to_local(seat.to_global(MOUTH*unit))
	var run:=clamp_at-mouth
	var right:=Vector3.UP.cross(run)
	if right.length_squared()<.000001:
		cable.hide()
		return
	right=right.normalized()
	cable.transform=Transform3D(Basis(right,run.cross(right).normalized(),run),mouth)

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
		"sight":
			var muzzle:=1.021 if variant==0 else (1.133 if variant<=2 else 1.057)
			end=Vector3(SIGHT_SLIDE+muzzle,.034,0.)
		# Work from a real outlet. The centre of a forked rail, a
		# pair of feeds or a flak fan can be open air between them.
		"rack":
			if variant==4:end=Vector3(1.464,.825,.428)
			elif variant==2:end=Vector3(.927,.746,0.)
			else:end=Vector3(.952,.494,0.)
		"flak":
			if variant==4:end=Vector3(.652,1.327,.091)
			elif variant==2:end=Vector3(.977,1.584,.162)
			else:end=Vector3(1.138,1.182,.19)
		"standpipe":
			if variant==4:end=Vector3(1.525,1.,.277)
			elif variant==2:end=Vector3(1.43,1.067,0.)
			else:end=Vector3(1.458,1.,0.)
		"watch":
			if variant==4:end=Vector3(.173,.392,0.)
			elif variant==2:end=Vector3(.315,.786,0.)
			else:end=Vector3(.45,.998,0.)
		"winch":
			return Vector3(1.09 if variant==2 else 1.29,3.555 if variant==2 else (1.904 if variant==4 else 2.225),0.).rotated(Vector3.UP,SETTING)*float(joint.size)
	var seat:Vector3=joint.at if type=="comb" else joint.at.rotated(Vector3.UP,SETTING)
	if type=="repeater":seat.y+=LIFT
	return seat+end.rotated(Vector3.UP,-angle)*float(joint.size)
