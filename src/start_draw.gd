extends RefCounted
## Compile the infrequent water and collision draws on the actual backend.
## Loading a shader resource alone does not ask ANGLE for the Metal pipeline.
## Use a private viewport for a short run of frames so no warm-up prop can enter the map,
## its shadow atlas, a pick test, or a player's first frame.
const Metal=preload("res://src/quarry_mesh.gd")

# Ratchet's shot uses a canvas shader with both textured and untextured
# geometry. A 3D flash alone leaves the tracer and smoke draw cold on ANGLE.
# Reuse the real drawing code, without connecting a game or advancing it.
class FirstShot extends "res://src/fx.gd":
	func _ready():
		super._ready()
		set_process(false)
		flights.hide()
		_steam_density()

	func _draw():
		_particles=0
		_tracer(Vector2(14,47),Vector2(77,43),.1,1.,1.)
		_brass(Vector2(14,55),Vector2.RIGHT,12.,.1)

static func _piece(view:SubViewport,mesh:Mesh,mat:Material,cell:int,shadow:bool):
	var chip:=MeshInstance3D.new()
	chip.mesh=mesh
	chip.material_override=mat
	chip.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	chip.position=Vector3((cell%4-1.5)*1.2,0.,(cell/4-1)*1.45)
	view.add_child(chip)

static func prime(stage:SubViewport,light:DirectionalLight3D,camera:Camera3D,local:Shader):
	if DisplayServer.get_name()=="headless":return
	# A dock or the title can commission the first post before Settings
	# applies the player's High preset. Shadow and sample count affect PSOs.
	var key_id:="finish_%s_%s"%[int(light.shadow_enabled),stage.msaa_3d]
	if stage.has_meta(key_id):return
	var view:=SubViewport.new()
	view.size=Vector2i(96,96)
	view.msaa_3d=stage.msaa_3d
	view.own_world_3d=true
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	stage.add_child(view)
	var lens:=Camera3D.new()
	lens.projection=Camera3D.PROJECTION_ORTHOGONAL
	lens.size=5.
	lens.environment=camera.environment
	lens.position=Vector3(0.,27.,20.)
	lens.look_at_from_position(lens.position,Vector3.ZERO)
	view.add_child(lens)
	var key:=DirectionalLight3D.new()
	key.rotation=light.rotation
	key.shadow_enabled=light.shadow_enabled
	key.directional_shadow_mode=light.directional_shadow_mode
	key.directional_shadow_max_distance=light.directional_shadow_max_distance
	view.add_child(key)
	# A torn sill and a muzzle use the workshop batch's position, tangent
	# and vertex-colour layout. The stream uses that layout with alpha.
	var metal:=Metal.new()
	metal.box(Vector3.ZERO,Vector3(.82,.55,.88),Color("666666"))
	var panel:=metal.finish("Sill")
	var enamel:=ShaderMaterial.new()
	enamel.shader=preload("res://src/trial_enamel.gdshader")
	enamel.set_shader_parameter("surface",preload("res://art/surface.png"))
	_piece(view,panel.mesh,panel.material_override,0,true)
	_piece(view,panel.mesh,enamel,1,true)
	var spray:=StandardMaterial3D.new()
	spray.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	spray.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	_piece(view,panel.mesh,spray,2,false)
	var soot:=ShaderMaterial.new()
	soot.shader=preload("res://src/stack_heat.gdshader")
	soot.set_shader_parameter("engine",Vector3(.1,.85,.35))
	soot.set_shader_parameter("hot",true)
	_piece(view,panel.mesh,soot,4,false)
	var contact:StandardMaterial3D=panel.material_override.duplicate()
	contact.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	contact.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	_piece(view,panel.mesh,contact,5,false)
	# Sheet armour and a complete painted cab use different vertex formats.
	# A Gun nest's flash, for instance, does not have the skin's UV sets.
	var skin:=ArrayMesh.new()
	var layout:=panel.mesh.surface_get_arrays(0)
	var uv:=PackedVector2Array()
	uv.resize(layout[Mesh.ARRAY_VERTEX].size())
	layout[Mesh.ARRAY_TEX_UV]=uv
	layout[Mesh.ARRAY_TEX_UV2]=uv
	skin.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,layout)
	_piece(view,skin,enamel,6,true)
	# A direct hit adds a non-vertex-colour, alpha-blended pass using
	# the cab mesh itself. The spray uses the same material settings but
	# a different mesh format. Cover both plated and stripped cabs.
	var hit:=spray.duplicate() as StandardMaterial3D
	hit.albedo_color=Color(1.,.71,.38,.312)
	_piece(view,skin,hit,9,false)
	if local:
		var district:ShaderMaterial=enamel.duplicate()
		district.shader=local
		district.set_shader_parameter("surface",preload("res://art/surface.png"))
		district.set_shader_parameter("field_shop",11)
		district.set_shader_parameter("brine",true)
		_piece(view,panel.mesh,district,7,true)
		_piece(view,skin,district,8,true)
		# Exercise the composite draw. Material overlays have a different
		# depth state from a second independent transparent mesh.
		var cab:=view.get_child(-1) as MeshInstance3D
		cab.material_overlay=hit
		_piece(view,skin,district,8,false)
		var wing:=view.get_child(-1) as MeshInstance3D
		wing.position+=Vector3(.24,.68,0)
		wing.material_overlay=hit
	# The Glider's contact samples depth. Its screen-reading plane needs
	# a separate draw even when all flight and body materials are resident.
	var sail:=ShaderMaterial.new()
	sail.shader=preload("res://src/glider_shadow.gdshader")
	sail.render_priority=-5
	sail.set_shader_parameter("slope",Vector2(.14,.04))
	_piece(view,QuadMesh.new(),sail,11,false)
	# The drill throws up triangles directly, with no stored UVs.
	var broken:=ImmediateMesh.new()
	broken.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	broken.surface_set_normal(Vector3.UP)
	broken.surface_set_color(Color(.42,.38,.31))
	broken.surface_add_vertex(Vector3(-.45,0.,-.25))
	broken.surface_add_vertex(Vector3(.45,0.,-.25))
	broken.surface_add_vertex(Vector3(0.,0.,.25))
	broken.surface_end()
	_piece(view,broken,panel.material_override,10,true)
	# Match the instanced tyre and cab shadows too. A single draw of the
	# same translucent material does not compile the instanced variant.
	var print_batch:=MultiMeshInstance3D.new()
	var prints:=MultiMesh.new()
	prints.transform_format=MultiMesh.TRANSFORM_3D
	prints.mesh=panel.mesh
	prints.instance_count=2
	for i in 2:prints.set_instance_transform(i,Transform3D(Basis.IDENTITY,Vector3(.55+i*.25,.0,.0)))
	print_batch.multimesh=prints
	print_batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	print_batch.material_override=contact
	view.add_child(print_batch)
	panel.free()
	# A taut recovery cable is an instanced draw. Warming a normal mesh is
	# insufficient even if both use the same vertex colours.
	var tow:=preload("res://src/haul_lines.gd").new()
	tow._strand(Vector3(-1.,0.,1.4),Vector3(-.3,0.,1.4),.12,Color("535357"))
	tow.end()
	view.add_child(tow)
	var shot:=FirstShot.new()
	view.add_child(shot)
	# Indexed positions and UVs only, identical to the header wash.
	var data:=[]
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX]=PackedVector3Array([Vector3(-.5,0,-.5),Vector3(-.5,0,.5),Vector3(.5,0,-.5),Vector3(.5,0,.5)])
	data[Mesh.ARRAY_TEX_UV]=PackedVector2Array([Vector2(-.5,1),Vector2(.5,1),Vector2(-.5,1),Vector2(.5,1)])
	data[Mesh.ARRAY_INDEX]=PackedInt32Array([0,1,2,2,1,3])
	var road:=ArrayMesh.new()
	road.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	var film:=ShaderMaterial.new()
	film.shader=preload("res://src/flood.gdshader")
	film.set_shader_parameter("radius",2.)
	film.set_shader_parameter("opacity",.8)
	_piece(view,road,film,3,false)
	# Keep StandardMaterial variants resident even after the private viewport is freed.
	var hold:=[]
	for chip in view.get_children():
		if chip is MeshInstance3D:hold.append(chip.material_override)
	hold.append(tow.material_override)
	hold.append(shot.material)
	stage.set_meta(key_id,hold)
	# Give the driver both the first draw and the repeated, resident
	# draw with every in-flight buffer. No waiting on a GPU fence in play.
	_settle(view)

static func _settle(view:SubViewport):
	for i in 4:
		await RenderingServer.frame_post_draw
		if not is_instance_valid(view):return
	view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	view.queue_free()
