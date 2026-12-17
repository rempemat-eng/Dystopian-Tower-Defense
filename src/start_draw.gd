extends RefCounted
## Compile the infrequent water and collision draws on the actual backend.
## Loading a shader resource alone does not ask ANGLE for the Metal pipeline.
## Use a private, single-frame viewport so no warm-up prop can enter the map,
## its shadow atlas, a pick test, or a player's first frame.
const Metal=preload("res://src/quarry_mesh.gd")

static func _piece(view:SubViewport,mesh:Mesh,mat:Material,x:float,shadow:bool):
	var chip:=MeshInstance3D.new()
	chip.mesh=mesh
	chip.material_override=mat
	chip.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	chip.position.x=x
	view.add_child(chip)

static func prime(stage:SubViewport,shadows:bool):
	if DisplayServer.get_name()=="headless" or stage.has_meta("paint_primed"):return
	stage.set_meta("paint_primed",true)
	var view:=SubViewport.new()
	view.size=Vector2i(96,32)
	view.msaa_3d=stage.msaa_3d
	view.own_world_3d=true
	view.render_target_update_mode=SubViewport.UPDATE_ONCE
	stage.add_child(view)
	var lens:=Camera3D.new()
	lens.projection=Camera3D.PROJECTION_ORTHOGONAL
	lens.size=1.9
	lens.position=Vector3(0.,3.,2.)
	lens.look_at_from_position(lens.position,Vector3.ZERO)
	view.add_child(lens)
	var key:=DirectionalLight3D.new()
	key.rotation_degrees=Vector3(-55.,35.,0.)
	key.shadow_enabled=shadows
	key.directional_shadow_max_distance=8.
	view.add_child(key)
	# A torn sill and a muzzle use the workshop batch's position, tangent
	# and vertex-colour layout. The stream uses that layout with alpha.
	var metal:=Metal.new()
	metal.box(Vector3.ZERO,Vector3(.82,.55,.88),Color("666666"))
	var panel:=metal.finish("Sill")
	var enamel:=ShaderMaterial.new()
	enamel.shader=preload("res://src/trial_enamel.gdshader")
	enamel.set_shader_parameter("surface",preload("res://art/surface.png"))
	_piece(view,panel.mesh,panel.material_override,-1.8,true)
	_piece(view,panel.mesh,enamel,-.6,true)
	var spray:=StandardMaterial3D.new()
	spray.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	spray.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	_piece(view,panel.mesh,spray,.6,false)
	panel.free()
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
	_piece(view,road,film,1.8,false)
	RenderingServer.frame_post_draw.connect(view.queue_free,CONNECT_ONE_SHOT)
