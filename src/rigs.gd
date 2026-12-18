extends SubViewport
## Every object in the pass, from tarmac to aircraft, shares one orthographic
## camera, a directional shadow map, the same vertex paint and the same grade.
const Map = preload("res://src/map.gd")
const Fittings = preload("res://src/fittings.gd")
const Exchange = preload("res://src/exchange_rigs.gd")
const Trial=preload("res://src/trial_fleet.gd")
const Final = preload("res://src/final_rigs.gd")
const Kiln = preload("res://src/kiln_rigs.gd")
const Regulars=preload("res://src/regulars.gd")
const Plant = preload("res://src/haul_plant.gd")
const Fleet = preload("res://src/fleet.gd")
const Buggy = preload("res://src/buggy.gd")
const Game = preload("res://src/game.gd")
const StaticStage = preload("res://src/static_stage.gd")
const StaticShade = preload("res://src/static_shade.gd")
const Stroke=preload("res://src/crew_stroke.gd")
const CrewShadow = preload("res://src/crew_shadow.gd")
const Receiving:=preload("res://src/receiving.gd")
var receiving:Receiving
const INSTALL:=preload("res://src/installation.gdshader")
var depot := preload("res://src/depots.gd").new()
var exchange := Exchange.new()
var machinery := Final.new(exchange)
var fleet := Fleet.new()
var kiln := Kiln.new()
var fittings := Fittings.new()
var terrain:=preload("res://src/terrain.gd").new()
var plate:StaticStage
var shade:StaticShade
var _shade_light:=Vector3.ZERO
var finish:=preload("res://src/traffic_paint.gd").new()
var _zoom:=1.
var dust := preload("res://src/ambient.gd").new()
var sun:DirectionalLight3D
const PassWorks=preload("res://src/pass_works.gd")
var _buggy_meshes := {}
var instances := {}
var pass_world:=Node3D.new()
const Aprons=preload("res://src/road_survey.gd")
var scenery:Node3D
var backdrops:={}
var current_set:=""
var stage_camera:Camera3D
var world := Node3D.new()
const Rope=preload("res://src/haul_lines.gd")
const DrillTrail=preload("res://src/drill_trail.gd")
var drill_trail:DrillTrail
var lines:Rope
var road_kit:=preload("res://src/spell_fx.gd").new()
var beam:Node3D
var rotor:Node3D
var buoy:Node3D
var ghost:Node3D
var ghost_type := ""
var portraits := SubViewport.new()
var _portrait_paint:=preload("res://src/traffic_paint.gd").new()
var red := StandardMaterial3D.new()
var green := StandardMaterial3D.new()
var _ghost_meshes: Array[Node] = []
var _ghost_valid := false

# Each rig stores only a contact pose. The shared MultiMesh owns the shadow.
class Contact extends RefCounted:
	var transform:Transform3D
	var visible:=true
	var batch:MultiMeshInstance3D
	var cast_shadow:int:
		get:return batch.cast_shadow

# A presentation-only rig owns each moving part. Cache its joints once so
# the simulation, portraits and other instances of the mesh stay untouched.
class Rig extends Node3D:
	var head: MeshInstance3D
	var plinth: MeshInstance3D
	var seat: Vector3
	var drum: MeshInstance3D
	var level := 0
	var seen := 0
	var created := -INF
	var finish:ShaderMaterial
	var temporary:ShaderMaterial
	var roof:=0.
	var foundation:=0.
	var last_speed:=-1.
	var last_heading:=0.
	var last_station:=INF
	var steering:=0.
	var weight_shift:=0.
	var travel:=0.
	var dive:=0.
	var settle:=0.
	var fired := -INF
	var recoil := 0.0
	var period:=0.
	var echo:=false
	var hp := 0
	var struck := -INF
	var hit_axis:=Vector2.ZERO
	var submerged := 0.0
	var sprung:=false
	var running:Regulars.Running
	var trial:Trial.Drive
	var truck:Fleet.Drive
	var racer:Buggy
	var tipper:Kiln.Tipper
	var fan:Kiln.Fan
	var mate:MeshInstance3D
	var verge:Node3D
	var mat:MeshInstance3D
	var lead:MeshInstance3D
	var detailed:=true
	var flatbed:Exchange.Flatbed
	var machine:Final.Machine
	var plates: Array[MeshInstance3D] = []
	var shade:Contact
	var aim:=0.
	var pan:=0.
	var sample_at:=-INF

var _survey:MeshInstance3D
var _stamp:=Vector3.ZERO

func masked_site(site:Vector2)->bool:
	return scenery!=null and scenery.has_method("masks_site") and scenery.masks_site(site)

func footing_offset(_job:String,_at:Vector2)->Vector3:
	return Vector3.ZERO

func survey(t:Dictionary,safe:bool):
	if t.is_empty():
		if _survey:_survey.hide()
		return
	var stamp:=Vector3(_zoom,t.level,float(safe))
	if _stamp!=stamp:
		if _survey:_survey.queue_free()
		_stamp=stamp
		_survey=preload("res://src/survey.gd").corners((.874+.044*t.level)*Map.tower_scale(_zoom),(1.28 if safe else 1.)/(Map.SCALE.x*_zoom),safe)
		world.add_child(_survey)
	_survey.position=Vector3(t.x,.093,t.z)+footing_offset(t.type,Vector2(t.x,t.z))
	_survey.material_override.no_depth_test=masked_site(Vector2(t.x,t.z))
	_survey.show()

var sail:=ShaderMaterial.new()
var sail_quad:=QuadMesh.new()

# A full sun cast can fall eight metres past a cruising Glider. Keep
# the sky shadow closer to its wing, along the same site bearing, at
# every quality. Never combine it with a second hardware silhouette.
func _sky_light():
	var slope:=CrewShadow.ray(sun)*Vector2(1.,world.scale.z)*.145
	sail.set_shader_parameter("slope",slope)

func _sail(rig:Rig):
	rig.head.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ink:=MeshInstance3D.new()
	ink.name="WingShadow"
	ink.mesh=sail_quad
	ink.scale.z=rig.head.mesh.get_aabb().size.z/2.78
	ink.extra_cull_margin=9.
	ink.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ink.material_override=sail
	rig.add_child(ink)

var contacts:=MultiMeshInstance3D.new()
var _last_time := 0.0
var _session := 0
var _last_pipeline:=-1
var _frame := 0
var _expired: Array[int] = []
var _shots: Dictionary[int, float] = {}
var _other_heads:Dictionary[int,Vector2]={}
var _echoes: Dictionary[int,bool] = {}
var _callbacks: Dictionary[int,bool] = {}
var _hits: Dictionary[int, float] = {}
var _flashes: Array[StandardMaterial3D] = []

var _quality := 2
var _moved := false
# Two-tap trackpad gestures can pause for a few frames between scrolls.
# Avoid rebuilding either full-size attachment during those gaps.
const REST_FRAMES:=9
var _view_changed:=0
var play_offset:=Vector2.INF
const PLAY_ZOOM:=preload("res://src/surveyor.gd").PLAY_ZOOM

func set_view(zoom:float,translation:Vector2,tilting:=false):
	if not stage_camera:return
	if zoom!=_zoom:
		_zoom=zoom
		finish.set_zoom(zoom)
		for id:int in instances:
			_size(instances[id],id)
		if ghost_type:ghost.scale=Vector3.ONE*Map.tower_scale(zoom)
	# Expand the site in world space for Fit. The camera remains orthographic.
	var depth:=Map.depth(zoom)
	if world.scale.z!=depth:
		world.scale.z=depth
		_sky_light()
	# The cast shadow follows the same ground transform as the baked
	# contact mesh. Keep the physical sun position for the CPU shadow.
	sun.look_at(Vector3(0.,0.,sun.position.z*(1.-depth)))
	var eye:=Map.eye()
	var pixels:=Vector2(1.,eye.y)*Map.SCALE.x*zoom
	var center:=(Vector2(640,360)-Map.ORIGIN-translation)/pixels
	stage_camera.size=1280./pixels.x
	stage_camera.position=Vector3(center.x,0.,center.y)+eye*35.
	stage_camera.rotation=Vector3(-Map.pitch,0.,0.)
	# Fit and Play are stable immediately. A free view settles after a
	# short pause. Never stretch or translate a previous colour or depth map.
	if plate and plate.matches(stage_camera):return
	_view_changed=_frame
	var moving:=tilting or not ((zoom==1. and translation==Vector2.ZERO) or (zoom==PLAY_ZOOM and translation==play_offset))
	if _moved!=moving or (plate and not plate.matches(stage_camera)):
		_moved=moving
		set_quality(_quality)


func set_quality(tier:int):
	var changed:=tier!=_quality
	_quality=tier
	msaa_3d=Viewport.MSAA_4X if tier>0 else Viewport.MSAA_2X
	finish.set_detail(tier)
	preload("res://src/district_finish.gd").quality(tier)
	if not stage_camera:return
	for id:int in instances:
		if id<0:
			_crew_ground(instances[id])
			CrewShadow.fit(instances[id],sun,tier)
	# A change in Settings can expose previously unused slots. Fill them
	# at the paused clock, without advancing the simulation or animations.
	if scenery:
		scenery.set_quality(tier)
		scenery.advance(_last_time)
	else:
		dust.set_quality(tier)
		dust.advance(_last_time)
	var surface:MeshInstance3D=terrain.fixed_surface if not scenery else scenery.fixed_surface
	_static_shade(surface)
	if plate:
		if not changed and not _moved and not sun.shadow_enabled and plate.source==surface and plate.resolution==size and plate.matches(stage_camera):return
		plate.source.show()
		plate.hide()
		plate.queue_free()
		plate=null
	if not _moved and not sun.shadow_enabled:
		plate=StaticStage.new(surface,stage_camera,sun,size,msaa_3d)
		world.add_child(plate)

# Without real-time shadows, the fixed scenery still casts its sun shadow
# through one mask rendered per map. See static_shade.gd.
func _static_shade(surface:MeshInstance3D):
	var light:=-sun.global_transform.basis.z
	var want:=surface!=null and not sun.shadow_enabled
	if shade and (not want or shade.source!=surface or not light.is_equal_approx(_shade_light)):
		shade.queue_free()
		shade=null
	if want and not shade:
		_shade_light=light
		shade=StaticShade.new(surface,sun)
		world.add_child(shade)

func _ready():
	# Sample triangle coverage at the output pixel. Keep the orthographic
	# world and colour grade at 1:1. No reconstruction or screen-space AA.
	msaa_3d=Viewport.MSAA_4X
	_setup(self,Vector2i(1280,720),Map.ORIGIN)
	sail.shader=preload("res://src/glider_shadow.gdshader")
	sail.render_priority=-5
	_sky_light()
	var shape:=_shadow_mesh()
	contacts.multimesh=MultiMesh.new()
	contacts.multimesh.transform_format=MultiMesh.TRANSFORM_3D
	contacts.multimesh.mesh=shape.mesh
	contacts.material_override=shape.material_override
	contacts.cast_shadow=shape.cast_shadow
	contacts.multimesh.instance_count=48
	contacts.multimesh.visible_instance_count=0
	world.add_child(contacts)
	shape.free()
	world.add_child(pass_world)
	pass_world.add_child(terrain)
	pass_world.add_child(Aprons.new(terrain.Map))
	pass_world.add_child(dust)
	for item in Map.Pass.SCENERY:
		# Group only immobile, opaque props with the fixed terrain. The
		# working pump, turbine and buoy keep updating even on Low.
		var container:Node3D=pass_world if item[0] in ["pump","mill","buoy"] else terrain.fixed_surface
		var model:Node3D
		if item[0] in ["pole","wreck","boiler","valve","buoy","yard","derrick"]:
			model = preload("res://src/scenery.gd").new()
			model.make(item[0],item[1].x)
			container.add_child(model)
		else:
			model = spawn(item[0],container)
		model.position = Vector3(item[1].x,0,item[1].y)
		model.rotation.y = item[3]
		match item[0]:
			"pump": beam = model.find_child("Beam",true,false)
			"mill": rotor = model.find_child("Rotor",true,false)
			"buoy": buoy = model
	finish.surface(pass_world)
	for mat in [red,green]:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.vertex_color_use_as_albedo=true
		mat.roughness=.87
		mat.cull_mode=BaseMaterial3D.CULL_DISABLED
		mat.albedo_color = Color("f5946ead") if mat==red else Color("f3e0cbe0")
	# Share eight short impact flashes across all rigs.
	# The first entry clears the overlay entirely between impacts.
	_flashes.append(null)
	for i in range(1,9):
		var glow := StandardMaterial3D.new()
		glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		glow.albedo_color = Color(1.0,.71,.38,i*.039)
		_flashes.append(glow)
	add_child(portraits)
	_setup(portraits,Vector2i(2500,332),Vector2(600,66))
	portraits.transparent_bg = true
	# The atlas is a parking layout in logical coordinates. Only the cameras
	# for visible cards capture it, at the physical size of their own card.
	portraits.msaa_3d = Viewport.MSAA_4X
	portraits.render_target_update_mode = SubViewport.UPDATE_DISABLED
	for i in Game.TYPES.size():
		var type:String = Game.TYPES.keys()[i]
		var model := spawn(type+"1",portraits)
		_portrait_paint.mount(model,type,true)
		_portrait(model,depot.stock_slot(i),-.39)
		for branch in 2:
			for level in [2,3]:
				var preview_model := spawn(type+str(level),portraits,branch)
				_portrait_paint.mount(preview_model,type,true)
				_portrait(preview_model,Rect2((i*2+branch)*120,100+(level-2)*116,120,116),-.39)
	_rolling_portraits()

# Keep the previous vehicle fixtures reproducible in this viewport.
# The playable scene installs the current stock through line_rigs.gd.
func _rolling_portraits():
	for i in Game.CONVOY.size():
		var spec = Game.CONVOY.values()[i]
		var car := spawn(spec.type,portraits)
		if spec.type in Plant.ENTRIES:Plant.fit(spec.type,0,car)
		elif spec.type in Regulars.ENTRIES:Regulars.fit(spec.type,0,car)
		_portrait_paint.mount(car,spec.type,false)
		_portrait(car,Rect2((i+5)*100,0,100,100),-.4)
	var tipper := spawn("tipper",portraits) as Kiln.Tipper
	Regulars.fit("tipper",0,tipper)
	_portrait_paint.mount(tipper,"tipper",false)
	tipper.advance(1.0,.5)
	_portrait(tipper,Rect2(1200,0,100,100),-.54)
	var fan := spawn("fan",portraits) as Kiln.Fan
	fan.advance(0,true,.55)
	_portrait(fan,Rect2(1300,0,100,100),-.86)
	# Old atlas slots stay fixed. Salt-only equipment has its own cells.
	var wagon := spawn("flatbed",portraits)
	Regulars.fit("flatbed",0,wagon)
	_portrait_paint.mount(wagon,"flatbed",false)
	_portrait(wagon,Rect2(1500,0,100,100),-.54)
	for i in Final.PORTRAITS.size():
		var machine := spawn(Final.PORTRAITS[i],portraits) as Final.Machine
		if Final.PORTRAITS[i] in Plant.ENTRIES:Plant.fit(Final.PORTRAITS[i],0,machine)
		elif Final.PORTRAITS[i] in Regulars.ENTRIES:Regulars.fit(Final.PORTRAITS[i],0,machine)
		_portrait_paint.mount(machine,Final.PORTRAITS[i],false)
		machine.advance({"warning":0,"rush":0,"afloat":true},.4,.5)
		_portrait(machine,Rect2(1600+i*100,0,100,100),-.57)

# Calculate the silhouette only once, at atlas creation. The two taller
# capstones otherwise bleed into their neighbours or lose their top pixels.
static func _project(model: Node3D) -> Rect2:
	var bounds := Rect2()
	for part in model.find_children("*","MeshInstance3D",true,false):
		var to_world:Transform3D = part.global_transform
		# Projection bounds need only the outside points. This avoids a
		# readback of every normal, UV, index and vertex on the 50 kits.
		var points:PackedVector3Array=part.mesh.get_meta("portrait_vertices") if part.mesh.has_meta("portrait_vertices") else part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for v in points:
			var p:Vector3 = to_world*v
			bounds = bounds.expand(Vector2(p.x,p.z*Map.EYE.y-p.y*Map.EYE.z)*32.)
	return bounds

static func _portrait(model:Node3D,slot:Rect2,yaw:float) -> void:
	model.rotation.y = yaw
	var bounds := _project(model)
	var fit := (slot.size-Vector2(12,12))/bounds.size
	var k := minf(fit.x,fit.y)
	var offset := slot.get_center()-Vector2(600,66)-k*bounds.get_center()
	model.position = Vector3(offset.x/32.,0.,offset.y/(32.*Map.EYE.y))
	model.scale *= k

# One-shot orthographic view of the shared dry dock. The same framing serves
# a tiny convoy tile, a result medal and the large field guide illustrations.
class PortraitCell extends SubViewport:
	var camera:=Camera3D.new()
	var last_slot:=Rect2()

	func _init(atlas:SubViewport):
		world_3d=atlas.find_world_3d()
		transparent_bg=true
		msaa_3d=Viewport.MSAA_4X
		render_target_update_mode=SubViewport.UPDATE_DISABLED
		camera.environment=atlas.get_camera_3d().environment
		camera.keep_aspect=Camera3D.KEEP_WIDTH
		camera.projection=Camera3D.PROJECTION_ORTHOGONAL
		add_child(camera)

	func frame(atlas:SubViewport,slot:Rect2,pixels:Vector2i):
		if slot==last_slot and pixels==size:return
		last_slot=slot
		size=pixels
		var source:=atlas.get_camera_3d()
		var unit:=source.size/atlas.size.x
		var offset:=(slot.get_center()-Vector2(atlas.size)*.5)*unit
		camera.transform=source.transform.translated_local(Vector3(offset.x,-offset.y,0))
		camera.size=slot.size.x*unit
		render_target_update_mode=SubViewport.UPDATE_ONCE

# Cache a single texture for duplicate portraits at the same size. Release
# hidden entries after drawing so visiting each roster or changing DPI cannot
# leave a full multi-resolution sheet resident.
class PortraitCache:
	var cells:Dictionary[Vector4i,PortraitCell]={}
	var used:={}

	func draw(host:CanvasItem,atlas:SubViewport,slot:Rect2,box:Rect2,layout:Transform2D,density:float):
		var area:=layout*box
		var pixels:=Vector2i((area.size*density).round()).max(Vector2i.ONE)
		var key:=Vector4i(int(slot.position.x),int(slot.position.y),pixels.x,pixels.y)
		if not cells.has(key):
			var cell:=PortraitCell.new(atlas)
			host.add_child(cell)
			cell.frame(atlas,slot,pixels)
			cells[key]=cell
		used[key]=true
		var snapped:=Rect2((area.position*density).round()/density,Vector2(pixels)/density)
		host.draw_texture_rect(cells[key].get_texture(),layout.affine_inverse()*snapped,false)

	func finish():
		if used.size()!=cells.size():
			for key in cells.keys():
				if not used.has(key):
					cells[key].queue_free()
					cells.erase(key)
		used.clear()

# Ground contact remains when directional shadows are disabled. Share the
# same dark core across rigs and counteract pitch and banking by keeping
# it in world space. Only the silhouette above it casts a directional shadow.
static func _shadow_mesh() -> MeshInstance3D:
	var p := preload("res://src/props.gd").new()
	# Tuck the darkest patch beneath the deck, with a narrow shoulder
	# at the feet. Both gradients stay in the existing contact batch.
	var core := p.ring(0,0,0,.56,.56,18)
	var foot := p.ring(0,0,0,.76,.76,18)
	var edge := p.ring(0,0,0,1,1,18)
	var umbra:=Color("0a090adb")
	p.cap(core,umbra)
	p.band(core,foot,umbra)
	p.band(foot,edge,umbra)
	for i in p.verts.size():
		var r:=p.verts[i].length_squared()
		if r>.8:p.colors[i].a=0.
		elif r>.4:p.colors[i].a=.51
	var shape := p.mesh()
	shape.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shape.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shape.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return shape

func _ground(rig:Rig,x:float,z:float,angle:float,half_length:float,half_width:float,h:=.069,incline:=0.):
	if not rig.shade:
		rig.shade=Contact.new()
		rig.shade.batch=contacts
	var shape := Basis(Vector3.UP,angle)
	if incline:shape*=Basis(Vector3.BACK,incline)
	shape=shape.scaled_local(Vector3(half_length,1,half_width))
	rig.shade.transform = Transform3D(shape,Vector3(x,h,z))

func _setup(view:SubViewport,dimensions:Vector2i,origin:Vector2):
	view.size = dimensions
	view.own_world_3d = true
	if view==self: add_child(world)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.keep_aspect = Camera3D.KEEP_WIDTH
	camera.far = 90
	var scale_px:=Map.SCALE if view==self else Map.GROUND_PLANE*32.
	camera.size = dimensions.x/scale_px.x
	view.add_child(camera)
	var center := Vector3((dimensions.x/2.0-origin.x)/scale_px.x,0,(dimensions.y/2.0-origin.y)/scale_px.y)
	camera.position = center + Map.EYE*35.
	camera.look_at(center)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("ced6df")
	env.ambient_light_energy = .45 if view==self else .88
	camera.environment = env
	var light := DirectionalLight3D.new()
	view.add_child(light)
	light.position = Vector3(-16.,10.,6.).rotated(Vector3.UP,depot.SETTING)
	light.look_at(Vector3.ZERO)
	light.light_color = Color(1.,.849,.682).linear_to_srgb()
	light.light_energy = 1.04
	if view==self:
		sun = light
		stage_camera=camera
	light.shadow_enabled = view==self
	light.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	light.directional_shadow_max_distance = 65
	# Bias units track shadow texels. At 4096 these are already half
	# the former distance. Further reduction caused stripes on the ground.
	light.shadow_bias = .19
	light.shadow_normal_bias = 1.4

func spawn(key:String,container:Node=world,branch:=-1) -> Node3D:
	if Game.TYPES.has(key.left(-1)):return depot.spawn(key,container,branch)
	if key in Final.PORTRAITS:
		var equipment := machinery.make(key)
		container.add_child(equipment)
		return equipment
	if key=="flatbed":
		var rig:Node3D = exchange.flatbed()
		container.add_child(rig)
		return rig
	if key=="fan" or key=="tipper":
		var machine:Node3D = kiln.fan() if key=="fan" else kiln.tipper()
		container.add_child(machine)
		return machine
	if fleet.owns(key):
		var chassis := fleet.make(key)
		container.add_child(chassis)
		return chassis
	if key=="buggy":
		var racer := Buggy.new()
		racer.name = "Buggy"
		racer.setup(_buggy_meshes)
		container.add_child(racer)
		return racer
	if key=="boss" or key=="flag":
		return preload("res://src/mainline.gd").spawn(key,container)
	# Depot, pumpjack and wind pump retain their pivot names on both
	# the active board and title. No embedded untextured GLB material.
	assert(key in ["depot","pump","mill"])
	var model:=PassWorks.new().build(key)
	container.add_child(model)
	return model

func preview(type:String,pos:Vector2,valid:bool,strip:Dictionary={}):
	var changed := type != ghost_type
	if changed:
		if is_instance_valid(ghost): ghost.queue_free()
		_ghost_meshes.clear()
		ghost_type = type
		if type:
			ghost = spawn(type+"1")
			ghost.scale=Vector3.ONE*Map.tower_scale(_zoom)
			depot.lay_out(ghost,type)
			_ghost_meshes = ghost.find_children("*","MeshInstance3D",true,false)
	if type:
		# Only the ghost and selection chalk can show through a raised
		# deck. Keep the real kit, shadow and the pointer ray untouched.
		green.no_depth_test=valid and masked_site(pos)
		ghost.position = Vector3(pos.x,.12,pos.y)
		if type=="comb":ghost.rotation.y=0. if strip.is_empty() else -pos.angle_to_point(Vector2(strip.x,strip.z))
		if changed or _ghost_valid != valid:
			_ghost_valid = valid
			for part in _ghost_meshes:
				part.material_override = green if valid else red
				part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

# Events arrive before sync. A new tower may already have fired or the target
# may have died during this tick. Store IDs only until their next render pass.
func animate(event: Dictionary, time: float) -> void:
	if lines:lines.released(event,time)
	if event.kind=="leak" and receiving:
		receiving.raid(time,event.get("lost",event.get("value",0)))
	# Local machines discharge in place. Their one "rush" cue still fires,
	# but the rush movement timer only runs on a Drought breakthrough.
	if event.kind == "rush":
		for rig in instances.values():
			if rig.machine is Final.Boss:
				rig.machine.discharge_at=time
	if event.kind != "shot":
		return
	if not event.get("jump",false):
		_shots[event.tower_id] = time
		if event.get("mate",false):
			_other_heads[event.tower_id]=event.get("cab_point",Vector2(event.tx,event.tz))
		if event.get("extra","")=="repeat":_echoes[event.tower_id]=true
		if event.get("extra","") in ["reserve","notice"]:_callbacks[event.tower_id]=true
	# Tracking and a projectile leaving the post do not hit a driver.
	# Actual impact and heat damage also arrive through the HP change.
	var extra:String=event.get("extra","")
	if extra in ["spot","lob"]:return
	if extra=="heat" and Vector2(event.tx-event.x,event.tz-event.z).length_squared()>event.radius*event.radius:return
	_hits[event.target_id] = time
	# Use the actual origin of a jump, never a stale tracking target.
	var cab:Rig=instances.get(event.target_id)
	if cab:
		cab.hit_axis=Vector2(event.tx-event.x,event.tz-event.z).normalized() if event.has("tx") else Vector2.ZERO

# The longitudinal envelope must still fit bumper-to-bumper traffic.
# Local X follows the road. The fan and overturned tanks keep their scale.
func _size(rig:Rig,key:int):
	if rig.trial:return # Cast dimensions are also the turning envelope.
	if key<0:
		rig.scale=Vector3.ONE*Map.tower_scale(_zoom)
		if rig.verge:
			rig.verge.transform=rig.transform.affine_inverse()
			if rig.mat.visible:
				depot.splice(rig.lead,rig.head.get_parent(),rig.head.get_meta("assembly").size,rig.lead.get_meta("clamp"))
	elif key>0 and key<(1<<32):
		rig.scale=Vector3(1.,Map.vehicle_height(_zoom),1.+.05*Map.fit_boost(_zoom))

# Change the mesh only at the detail boundary. Never stretch a cached
# image or let a quality change modify the aim, pivot or placement.
func _detail(rig:Rig):
	var ppm:=size.x*Map.SCALE.x*_zoom/1280.
	var full:=_quality>0 or ppm>=76.
	if full==rig.detailed:return
	rig.detailed=full
	depot.detail(rig.plinth,full)
	depot.detail(rig.head,full)
	depot.detail(rig.drum,full)
	depot.detail(rig.mate,full)

# A live spray stays seated on the joint during the pressure stroke. A
# detached trace (e.g. after a sale) keeps its recorded static point.
func working_tip(fx:Dictionary)->Vector3:
	var rig:Rig=instances.get(-fx.get("tower_id",-1))
	if not rig or not rig.plinth or rig.level!=fx.level:return Vector3.INF
	if fx.get("mate",false) and rig.mate:
		var tip:=Vector3(.322,.673,0.) if fx.type=="watch" else Vector3(1.33,.952,0.)
		return (rig.mate.transform*(tip*float(rig.mate.get_meta("assembly").size)))*rig.scale
	var local:=depot.origin(fx.type,fx.level,fx.get("branch",-1),0.)-rig.seat
	return (rig.head.transform*local)*rig.scale

func _reel(rig:Rig,t:Dictionary,age:float,since:=INF):
	if t.type=="winch":
		rig.head.rotation.y=0.
		if rig.mate:rig.mate.rotation.y=0.
		return
	var crossing:Dictionary=t.get("strip",{})
	var active:bool=not crossing.is_empty() and t.get("deploy",0.)>.001 and age>.1
	rig.mat.visible=active
	rig.lead.visible=active
	if not active:
		rig.head.rotation.z=0.
		return
	var bearing:float=crossing.angle
	var direction:=Vector2.from_angle(bearing).orthogonal()
	var center:=Vector2(crossing.x,crossing.z)
	var width:float=crossing.width
	var toe:=Vector2(t.x,t.z)
	if direction.dot(toe-center)<0.:direction=-direction
	var extension:=maxf(.002,t.get("deploy",1.))
	rig.mat.mesh=depot.strip(t.level+2,t.teeth)
	var pos:=center+direction*width*(1.-extension)
	rig.mat.position=Vector3(pos.x,crossing.get("height",0.)+.067,pos.y)
	rig.mat.rotation.y=-bearing
	rig.mat.scale.z=width*extension
	rig.head.rotation.z=Stroke.comb(extension,since)
	var deck:Node3D=rig.head.get_parent()
	deck.rotation.y=-toe.angle_to_point(center)
	var fasten:=center+direction*width*(1.-.05*extension)
	var anchor:=Vector3(fasten.x,rig.mat.position.y+.043,fasten.y)
	depot.splice(rig.lead,deck,rig.head.get_meta("assembly").size,anchor)

func _attach(key: int, model: String, branch:=-1) -> Rig:
	var rig := Rig.new()
	world.add_child(rig)
	var body:=spawn(model,rig,branch)
	if key<0:depot.lay_out(body,model.left(-1))
	elif model in Plant.ENTRIES:Plant.fit(model,(key-1)%3,body)
	elif model in Regulars.ENTRIES:
		# A turned-over Bowser keeps the cab, straps and tally it arrived in.
		var ticket:int=key-(1<<32) if key>=(1<<32) else key
		rig.running=Regulars.fit(model,Regulars.pick(ticket),body)
	if key==0 or key>=(1<<32):
		finish.surface(body)
	else:
		finish.mount(body,model.left(-1) if key<0 else model,key<0)
		_size(rig,key)
	instances[key] = rig
	return rig

# Set the foundation before the braces, then the deck and its machinery.
# Nothing stretches. Refits preserve the deck, and the first shot always
# finishes the installation immediately. No build shader in steady play.
func _commission(rig:Rig,time:float,roof:float):
	rig.created=time
	rig.roof=roof
	rig.foundation=clampf(rig.seat.y,.19*roof,.71*roof)
	rig.finish=rig.head.material_override
	rig.temporary=ShaderMaterial.new()
	rig.temporary.shader=INSTALL
	for name_ in ["stock","crew","exposure","sample_paint","stripe"]:
		rig.temporary.set_shader_parameter(name_,rig.finish.get_shader_parameter(name_))
	for part in [rig.plinth,rig.head,rig.mate,rig.drum]:
		if part:part.material_override=rig.temporary

# Dry fitting the swivel. The foot and crossbraces lock before the
# rotating carriage comes upright. The pivot stays on the seat.
static func _fitting_phase(refit:bool,age:float)->float:
	return clampf(age/(.246 if refit else .324),0.,1.)

static func _seat_angle(refit:bool,age:float)->float:
	var u:=_fitting_phase(refit,age)
	var close:=smoothstep(.28 if refit else .57,.92,u)
	var catch:=smoothstep(.8,.92,u)*(1.-smoothstep(.92,1.,u))
	return -.139*(1.-close)+.022*catch

func _installation(rig:Rig,age:float)->float:
	if not rig.temporary:return 64.
	var refit:=rig.level>1
	var u:=_fitting_phase(refit,age)
	if u>=1. or rig.fired>=rig.created:
		for part in [rig.plinth,rig.head,rig.mate,rig.drum]:
			if part:part.material_override=rig.finish
		rig.temporary=null
		return 64.
	var deck:=rig.foundation
	var shoe:=smoothstep(0.,.17,u)
	var trestle:=smoothstep(.163,.47,u)
	var below:=1. if refit else .09+.22*shoe+.69*trestle
	var above:=smoothstep(.03 if refit else .457,.896,u)
	var height:=deck*below+(rig.roof-deck)*above
	rig.temporary.set_shader_parameter("installed_to",rig.position.y+height*rig.scale.y)
	rig.temporary.set_shader_parameter("detail",_quality)
	rig.temporary.set_shader_parameter("fit",finish.fit)
	return height

func _crew_ground(rig:Rig):
	# Low retains the compact batch. On other presets keep its dense
	# centre underneath the deck and let the fitted mask trace the feet.
	var away:=-Vector2(sun.position.x,sun.position.z).normalized()*(.19 if _quality==0 else .032)
	var reach:float=(1.04+.055*rig.level) if _quality==0 else .48
	_ground(rig,rig.position.x+away.x,rig.position.z+away.y,0,reach,reach*.93,.018)

func _tower(game: Game, t: Dictionary, time: float, dt: float, joining:=false) -> void:
	var key: int = -t.id
	var rig: Rig = instances.get(key)
	if not rig or rig.level != t.level:
		var starting_angle: float = -t.angle
		if rig:
			starting_angle = rig.head.rotation.y
			rig.hide()
			rig.queue_free()
		rig = _attach(key,t.type+str(t.level),t.branch)
		rig.position = Vector3(t.x,0,t.z)+footing_offset(t.type,Vector2(t.x,t.z))
		rig.level = t.level
		_crew_ground(rig)
		rig.head = rig.find_child("Head",true,false)
		rig.plinth = rig.find_child("Plinth",true,false)
		rig.mate=rig.find_child("Fittings",true,false)
		rig.seat = rig.head.position
		if t.type=="repeater" and t.level>1 and t.branch==0:
			rig.drum=rig.head.get_node("Drum")
		if t.type=="comb":
			# Cancel the shed's local pose, but inherit the road projection.
			# Top-level geometry would entirely bypass the survey transform.
			rig.verge=Node3D.new()
			rig.add_child(rig.verge)
			rig.verge.transform=rig.transform.affine_inverse()
			rig.mat=depot.mat_instance(rig.verge)
			rig.lead=depot.lead_instance(rig.verge)
		elif t.type!="winch":
			rig.head.rotation.y=starting_angle
			rig.pan=starting_angle
		if not joining:_commission(rig,time,depot.height(t.type,t.level,t.branch))
	_detail(rig)
	rig.seen = _frame
	if _shots.has(t.id):
		rig.fired = _shots[t.id]
		rig.echo=_echoes.has(t.id)
		# The actual interval can include a handoff, a jam bonus or cover.
		# A late reserve cue must not restart an existing recovery.
		if rig.period<=0. or not _callbacks.has(t.id) or t.cooldown*float(t.rate)>.96:
			rig.period=t.cooldown if t.cooldown>0. else 1./t.rate
	elif rig.period<=0.:
		rig.period=maxf(t.cooldown,1./t.rate)
	var since := time - rig.fired
	var age := time - rig.created
	var yaw: float = -t.angle
	# Hold the firing line briefly, then follow the next legal target while
	# recharging. Simulation targeting and damage are never delayed by motion.
	if t.type not in ["comb","winch"] and since > .09 and not game.enemies.is_empty():
		# Only the idle tracking animation is sampled. A firing event always
		# takes precedence, even when it lands between visual samples.
		if time >= rig.sample_at:
			var target := game._target(t)
			rig.aim = yaw if target.is_empty() else -atan2(target.z-t.z,target.x-t.x)
			rig.sample_at=time+1./(12.+6.*_quality)
		yaw=rig.aim
	else:
		rig.sample_at=-INF
	# A new contact can be behind the last one. Keep the release frame
	# and its flash on exactly the same bearing, even at a low frame rate.
	if since>.09:yaw=lerp_angle(rig.pan,yaw,1.0-exp(-dt*19.))

	var installed:=_installation(rig,age)
	if t.type in ["comb","winch"]:
		rig.head.position=rig.seat
		if t.type=="winch":
			var spin:=Stroke.cable(t.get("latch",-1)>=0,t.get("winding",false),since)
			rig.head.rotation.z+=dt*spin
			if rig.mate:rig.mate.rotation.z-=dt*spin*.646
		preload("res://src/shift_hands.gd").attend(rig.head.get_parent(),t.type,t.level,t.branch,t,time,installed)
		_reel(rig,t,age,since)
		CrewShadow.fit(rig,sun,_quality,.024,installed)
		return

	var u:=Stroke.progress(t.cooldown,rig.period)
	var move:=Stroke.pose(t.type,since,u,t.branch,rig.echo)
	rig.recoil=move.x
	var drop:=.026 if t.type=="mortar" else (.014 if t.type=="rack" else .004)
	rig.head.position=rig.seat+Vector3(move.y,-drop*move.x,0.).rotated(Vector3.UP,yaw)
	var seat:=_seat_angle(rig.level>1,age) if rig.temporary else 0.
	# Keep the independent pan free of a temporary search or working sweep.
	rig.head.rotation=Vector3(0,yaw+move.w,move.z+seat)
	preload("res://src/shift_hands.gd").attend(rig.head.get_parent(),t.type,t.level,t.branch,t,time,installed)
	rig.pan=yaw
	if rig.mate:
		var offset:=.581 if t.type=="pitch" else -.233
		if _other_heads.has(t.id):
			var foot:=rig.position+rig.mate.position*rig.scale
			rig.mate.rotation.y=-Vector2(foot.x,foot.z).angle_to_point(_other_heads[t.id])
		elif t.type not in ["repeater","watch"] or since>.09:
			rig.mate.rotation.y=lerp_angle(rig.mate.rotation.y,yaw+offset-move.w*.63,1.-exp(-dt*19.))
		rig.mate.rotation.z=move.z*.76
	if rig.drum and since<.39:
		rig.drum.rotation.x+=dt*18.*(1.-smoothstep(.06,.39,since))
	CrewShadow.fit(rig,sun,_quality,.024,installed)

# A damped, one-shot transfer of weight, derived from actual motion.
# The settled pitch is zero even if the queue is held for several seconds.
static func brake(rig:Rig,velocity:float,dt:float,weight:float)->float:
	if rig.last_speed<0.:rig.last_speed=velocity
	if dt<=0.:return clampf(rig.dive,-.037,.02)
	var delta:=clampf(rig.last_speed-velocity,-1.55,2.4)
	rig.last_speed=velocity
	rig.settle=clampf(rig.settle-delta*.58,-1.45,.68)
	var k:=19./weight
	var c:=rig.settle+k*rig.dive
	var decay:=exp(-k*dt)
	rig.dive=(rig.dive+c*dt)*decay
	rig.settle=(rig.settle-k*c*dt)*decay
	return clampf(rig.dive,-.037,.02)

# The queue can hold a truck even while its engine requests full speed.
# Use the last resolved step to weight the suspension. Sample curvature
# from distance covered instead of using render-frame heading lag.
static func _ride(rig:Rig,e:Dictionary,dt:float,impact:float,phase:float)->Vector3:
	var bike:bool=e.type=="bike"
	var rigid:=not rig.running and not rig.sprung
	var loaded:bool=e.type in ["hauler","tipper","boss","crawler"] or e.tow>=0
	var weight:=1.37 if loaded else (.74 if bike else 1.)
	var speed:float=e.velocity
	if e.has("prior"):
		speed=clampf((e.distance-e.prior)/Game.TICK,0.,e.speed*1.85)
	var transfer:=brake(rig,speed,dt,weight)
	if dt>0.:
		var length:float=e.distance-rig.last_station
		var command:=0.
		if length>.0001:
			command=atan2(.52*e.length*angle_difference(rig.last_heading,-e.angle),length)
		rig.steering=lerpf(rig.steering,clampf(command,-.48,.48),1.-exp(-14.*dt))
		var moving:=smoothstep(.06,e.speed*.95,speed)
		rig.travel=lerpf(rig.travel,moving,1.-exp(-12.*dt/weight))
		rig.weight_shift=lerpf(rig.weight_shift,clampf(rig.steering*6.4,-1.,1.)*moving,1.-exp(-10.*dt/weight))
	if dt>0. or rig.last_station==INF:
		rig.last_station=e.distance
		rig.last_heading=-e.angle
	# Short wheelbase, loaded springs and solid-track plant have different
	# travel. Both irregular road inputs die away once the queue stops.
	var chatter:float=(.68*sin(phase)+.32*sin(.61*phase+1.2))*rig.travel
	var roll:float=rig.weight_shift+.15*sin(phase*.73)*rig.travel
	var pitch:=transfer+.011*chatter+impact*.021
	if rigid:
		return Vector3(roll*.007,0.,pitch*.25)
	if bike:
		return Vector3(-.221*roll,0.,clampf(pitch,-.039,.04))
	if rig.running and not rig.running.rear:
		return Vector3(roll*.017,0.,clampf(pitch*.65,-.017,.023))
	if loaded:
		return Vector3(.02*roll,.021+.003*chatter,clampf(pitch*.61,-.017,.019))
	return Vector3(.038*roll,.009+.006*chatter,clampf(pitch,-.031,.032))

# Keep trial contacts and joints with their respective bed. Towed tanks
# use the same mesh and stock length as the body released on the road.
func _proving_rig(map:Map,e:Dictionary,key:int,time:float,dt:float,joining:bool):
	var rig:Rig=instances.get(key)
	var bed:int=e.get("tank",0) if key>=(1<<32) else -1
	if rig and (not rig.trial or rig.trial.job!=e.trial or rig.trial.load_id!=bed):
		rig.hide()
		rig.queue_free()
		rig=null
	if not rig:
		rig=Rig.new()
		rig.trial=Trial.make(e.trial,bed)
		rig.trial.shadows(_shadow_mesh())
		rig.add_child(rig.trial)
		rig.head=rig.trial.beds[0].paint
		world.add_child(rig)
		instances[key]=rig
	rig.seen=_frame
	rig.trial.advance(map,e,time,dt,_quality,_hits.get(key,-INF),joining)

func _vehicle(e: Dictionary, time: float, dt: float) -> void:
	var rig: Rig = instances.get(e.id)
	# A completed recovery changes chassis but keeps the simulation ID.
	if rig and (rig.trial or (rig.flatbed and e.type!="flatbed")):
		rig.hide()
		rig.queue_free()
		rig=null
	if not rig:
		var key:String=e.type
		if key=="boss" and e.get("machine","") in Final.BOSSES: key=e.machine
		rig = _attach(e.id,key)
		rig.head = rig.find_child("Paint",true,false)
		rig.rotation.y = -e.angle
		if e.type=="kite":_sail(rig)
		rig.hp = e.max_hp
		if rig.head.get_parent() is Final.Machine:
			rig.machine = rig.head.get_parent()
		elif rig.head.get_parent() is Fleet.Drive:
			rig.truck = rig.head.get_parent()
		elif e.type=="buggy":
			rig.racer = rig.head.get_parent()
		elif e.type=="flatbed":
			rig.flatbed = rig.head.get_parent()
		elif e.type=="tipper":
			rig.tipper = rig.head.get_parent()
		if e.type=="boss":
			for i in (8 if e.get("machine")=="jack" else 4):
				var panel := fittings.plate()
				panel.visible = false
				rig.head.add_child(panel)
				finish.surface(panel)
				rig.plates.append(panel)
	rig.seen = _frame
	# Direct impacts and chained hits arrive in events. Splash only lowers HP.
	rig.struck = _hits.get(e.id,time if e.hp < rig.hp else rig.struck)
	rig.hp = e.hp
	var impact := 1.0 - smoothstep(.014,.105,time-rig.struck)
	var glow := _flashes[roundi(8*impact)]
	if rig.head.material_overlay != glow:
		rig.head.material_overlay = glow

	# Travel rather than elapsed time drives the suspension. A vehicle in
	# slow traffic bounces less often, while gliders still ride the thermals.
	var phase: float = e.distance*5.7 + e.id*1.77
	var yaw := lerp_angle(rig.rotation.y,-e.angle,1.0-exp(-dt*24.0))
	var turn := clampf(angle_difference(yaw,-e.angle),-.16,.16)
	var pitch:=0.
	var roll:=0.
	var h:=.031
	var heave:=0.
	var incline:float=e.get("incline",0.)
	if e.type!="kite":
		var ride:=_ride(rig,e,dt,impact,phase)
		roll=ride.x
		pitch=ride.z
		heave=ride.y
		if not rig.running:
			# Track shoes and rigid bogies are part of the body mesh.
			h+=.47*absf(pitch)+.33*absf(roll)-rig.head.mesh.get_aabb().position.y*rig.scale.y
		elif rig.running and not rig.running.rear:
			heave=-rig.running.rear_center.x*sin(pitch)+absf(roll)*(.011 if rig.running.single else .22)
		h+=heave
	if e.type == "kite":
		var flight:float=e.get("flight",1.)
		# The lifted tip trails the banking input. Unequal thermal periods
		# keep a formation from rocking in step. Settle level on either deck.
		var drift:float=time*1.83+e.id*1.71
		var breeze:float=time*2.97+e.id*.93
		var bank:=clampf(.133*sin(drift)+.049*sin(breeze)-turn*3.,-.28,.28)
		roll=lerpf(rig.rotation.x,bank,1.-exp(-dt*8.)) if dt>0. else rig.rotation.x
		roll=clampf(roll,-.28*flight,.28*flight)
		pitch=(.022*cos(drift)+.016*sin(breeze)+impact*.062)*flight
		h=Map.glider_height(flight)+(.118*cos(drift)+.035*sin(breeze)-impact*.09)*flight+e.get("deck_rise",0.)
	elif e.type == "crawler":
		rig.submerged = DrillTrail.depth(e,rig.submerged,dt,false)
		h = lerpf(h,-.63,smoothstep(0,1,rig.submerged))
		pitch += DrillTrail.angle(rig.submerged,e.burrowed or e.get("cut_shield",false))
		rig.head.visible=rig.submerged<1.
	var anchor:=Map.anchor(e)
	rig.position = Vector3(anchor.x,h+e.get("height",0.)+e.get("axle_rise",0.),anchor.y)
	rig.rotation = Vector3(roll,yaw,pitch+incline)
	if rig.machine:
		rig.machine.advance(e,time,dt)
	elif rig.truck:
		rig.truck.advance(e.distance,time)
	elif rig.racer:
		rig.racer.advance(e.distance,e.get("chute",0.0),yaw)
	elif rig.flatbed:
		rig.flatbed.advance(e.distance,e.get("working",false),time,dt)
	elif rig.tipper:
		rig.tipper.advance(e.distance,dt)
		rig.tipper.bed.material_overlay = glow
	if rig.running:
		var normal:Vector3=(Basis(Vector3.UP,yaw)*Basis(Vector3.BACK,incline)).y
		rig.running.advance(e.distance,rig.steering,phase,rig.basis.transposed()*normal,heave*cos(incline))
	if e.type=="boss":
		var stowed:bool=not rig.machine and not e.get("doors_spent",false) and not e.armor
		for i in rig.plates.size():
			var panel := rig.plates[i]
			_active_plate(panel,i,i<e.get("armor",0),dt,rig.machine!=null,stowed)
	if e.type!="kite":
		var width:float = .215 if e.type=="bike" else (.75 if e.type=="boss" else .48)
		var half:float = .364 if e.type=="bike" else e.length*.58
		_ground(rig,anchor.x,anchor.y,yaw,half,width,.069+e.get("height",0.),e.get("incline",0.))
		rig.shade.visible = not e.burrowed

static func _active_plate(panel:MeshInstance3D,index:int,attached:bool,dt:float,flank:=false,stowed:=false) -> void:
	const Coachwork = preload("res://src/coachwork.gd")
	var side := -1 if index%2==0 else 1
	var at := Vector3(-.742+.478*floorf(index/2.0),1.429,.449*side)
	# Articulated chassis carry their plates in the machine's local frame.
	# On the pump truck the same proportions are baked into the shell.
	if flank:
		at = Vector3(-.519+.478*floorf(index/2.0),1.175,.651*side)
	else:
		at *= Coachwork.BOSS_SIZE
		panel.scale = Coachwork.BOSS_SIZE
	# Rack lids travel flattened against the tank. A hinge rolls them
	# outward, with no break in the axis when the head turns mid-fold.
	if attached or stowed:
		if not panel.visible:
			panel.position=at+Vector3(0,.156,-.145*side)
			panel.rotation.x=0.
		var angle:float=0. if stowed else (1.046 if flank else .954)*side
		panel.rotation.x=move_toward(panel.rotation.x,angle,dt*2.66)
		var fold:=1.-absf(sin(panel.rotation.x))
		panel.position=at+Vector3(0,.156*fold,-.145*side*fold)
	panel.visible=attached or stowed

# The preinstalled blower occupies ID 0. Its turntable follows the wind
# control, independent of tower upgrades and weapon target selection.
func _fan(data:Dictionary,running:bool,dt:float):
	var rig:Rig = instances.get(0)
	if not rig:
		rig = _attach(0,"fan")
		rig.fan = rig.get_node("Fan")
		rig.head = rig.fan.head
		rig.position = Vector3(data.x,0,data.z)
		_ground(rig,data.x,data.z,0,1.044,1.044,-.018)
	rig.seen = _frame
	rig.fan.advance(data.angle,running,dt)

# Lay a loose wreck askew. Under tension the runners straighten so the
# outside sill stays inside the bridge rail through the whole hitch.
static func load_pose(w:Dictionary)->Transform3D:
	var loose:=1.-smoothstep(0.,.52,w.get("weave",0.)/.9)
	var rotation:=Vector3(.032+.218*loose,-w.angle-.35*loose,PI+w.get("incline",0.))
	var pivot:=Map.anchor(w)
	var pose:=Basis.from_euler(rotation).scaled_local(Vector3(.68,.52,.8))
	# The tank rolls from its cage onto the hatch under tension.
	# Keep the underside just above the asphalt through both poses.
	var rest:=Regulars.wreck_rest(w.get("id",1),loose)
	return Transform3D(pose,Vector3(pivot.x,rest+w.get("height",0.)+w.get("axle_rise",0.),pivot.y))

func socket_world(_id:int,_key:String)->Vector3:
	return Vector3.INF

func vehicle_socket(id:int,key:String)->Vector2:
	var p:=socket_world(id,key)
	if not p.is_finite():return Vector2.INF
	return Map.screen(Vector2(p.x,p.z))-Map.lift(p.y)

func regional_finish()->Shader:return null

func sync(game: Game,time: float) -> void:
	if game.map.backdrop!=current_set:
		if scenery:scenery.hide()
		current_set=game.map.backdrop
		pass_world.visible=current_set.is_empty()
		if current_set:
			if not backdrops.has(current_set):
				var site:Node3D=load(current_set).new(game.map)
				world.add_child(site)
				finish.surface(site)
				backdrops[current_set]=site
			scenery=backdrops[current_set]
			scenery.show()
			scenery.light(sun,stage_camera)
		else:
			scenery=null
			sun.position=Vector3(-16.,10.,6.).rotated(Vector3.UP,depot.SETTING)
			sun.look_at(Vector3.ZERO)
			sun.light_color=Color(1.,.849,.682).linear_to_srgb()
			sun.light_energy=1.04
			stage_camera.environment.ambient_light_color=Color("ced6df")
			stage_camera.environment.ambient_light_energy=.45
		sun.look_at(Vector3(0.,0.,sun.position.z*(1.-world.scale.z)))
		_sky_light()
		set_quality(_quality)
	var joining:=_session != game.get_instance_id()
	var pipeline:=int(msaa_3d)*2+int(sun.shadow_enabled)
	if joining or pipeline!=_last_pipeline:
		_last_pipeline=pipeline
		preload("res://src/start_draw.gd").prime(self,sun,stage_camera,regional_finish())
	if joining:
		if not receiving or receiving.site!=game.map.id or receiving.resource_id!=game.reserve_id:
			if receiving:receiving.free()
			receiving=Receiving.new(game.map,game.reserve_id)
			world.add_child(receiving)
			finish.surface(receiving)
		receiving.reset(game.water,game.starting_water())
		finish.set_map(game.map.id)
		if scenery and scenery.has_method("bind_traffic"): scenery.bind_traffic(game.map.traffic)
		for rig in instances.values():
			rig.queue_free()
		instances.clear()
		_session = game.get_instance_id()
		_last_time = time
	receiving.advance(time,game.water,game.starting_water())
	var dt := maxf(0,time-_last_time)
	_last_time = time
	_frame += 1
	if _moved and not sun.shadow_enabled and _frame-_view_changed>=REST_FRAMES:
		_moved=false
		set_quality(_quality)
	if scenery:
		scenery.advance(time)
		if scenery.has_method("tide"):scenery.tide(game.rules.levels,game.rules.pumped if game.rules.left else -1,game.rules.surge>0)
		if scenery.has_method("returns"):scenery.returns(game.rules.rebuilds)
		if scenery.has_method("occupancy"):scenery.occupancy(game.towers,game.map.equipment.has("free_ground"))
	else:
		dust.advance(time)
		PassWorks.stroke(beam,time*1.3)
		# Integrate two gust speeds analytically. Pausing or revisiting a
		# frame should leave the turbine and marker exactly where they were.
		rotor.rotation.z = -time*1.3+.31*sin(time*.81)+.11*sin(time*1.51)
		var ripple:=time*2.8+.22*sin(time*.47)
		buoy.position.y = .053+sin(ripple)*.027+.008*sin(time*4.32)
		buoy.rotation.z = cos(ripple-.28)*.055+.015*cos(time*4.32)
	# IDs are unique per session. Towers use negative keys, vehicles positive,
	# and static wrecks use a separate range to avoid per-frame string keys.
	if game.fan:
		_fan(game.fan,game.phase=="wave",dt)
	for t in game.towers:
		_tower(game,t,time,dt,joining)
	for e in game.enemies:
		if not drill_trail and e.get("burrowed",false) and e.has("dig_start"):
			drill_trail=DrillTrail.new()
			world.add_child(drill_trail)
		if e.get("trial","")!="":_proving_rig(game.map,e,e.id,time,dt,joining)
		else:_vehicle(e,time,dt)
		if instances.has(e.id):preload("res://src/haul_trim.gd").ride(instances[e.id],e,time,game.map.id)
	for w in game.wrecks:
		var key: int = (1 << 32) + w.id
		if w.get("trial","")!="":
			_proving_rig(game.map,w,key,time,dt,joining)
			continue
		_wreck(w,key,time,joining)
	if not lines:
		lines=Rope.new()
		world.add_child(lines)
	if joining:lines.strokes.clear()
	lines.sync(self,game,time)
	if drill_trail:drill_trail.sync(game,time,joining)
	road_kit.sync(self,game)
	# One draw for all contact shadows. Compact away buried, airborne and
	# retired rigs before upload, keeping the allocation between waves.
	var batch:=contacts.multimesh
	if instances.size()>batch.instance_count:
		batch.instance_count=maxi(instances.size(),batch.instance_count*2)
	var count:=0
	for key in instances:
		var rig:Rig=instances[key]
		if rig.seen != _frame:
			_expired.append(key)
		elif rig.shade and rig.shade.visible:
			batch.set_instance_transform(count,rig.shade.transform)
			count+=1
	batch.visible_instance_count=count
	for key in _expired:
		instances[key].queue_free()
		instances.erase(key)
	_expired.clear()
	_hits.clear()
	_shots.clear()
	_other_heads.clear()
	_echoes.clear()
	_callbacks.clear()

func _wreck(w:Dictionary,key:int,_time:float,_joining:bool):
	var wreck: Rig = instances.get(key)
	if not wreck:
		wreck = _attach(key,"hauler")
	wreck.transform=load_pose(w)
	# Follow the overturned frame, including yaw while a line draws taut.
	var axis:Vector3=-wreck.transform.basis.x
	_ground(wreck,wreck.position.x,wreck.position.z,atan2(-axis.z,axis.x),.901,.639,.069+w.get("height",0.),w.get("incline",0.))
	wreck.seen = _frame
