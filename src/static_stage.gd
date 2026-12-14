extends MeshInstance3D
## Fixed orthographic camera, fixed lighting. On shadowless presets draw
## the opaque terrain and fixed buildings once per map and resolution. No pixel transfers
## to the CPU. All moving parts, signs, effects and water still render live.
const Plate = preload("res://src/stage_plate.gdshader")
const Depth = preload("res://src/stage_depth.gdshader")
var source:MeshInstance3D
var resolution:Vector2i
var samples:Viewport.MSAA
var lens_pose:Transform3D
var lens_width:float

func matches(lens:Camera3D)->bool:
	return lens_pose==lens.global_transform and lens_width==lens.size

func _init(surface:MeshInstance3D, camera:Camera3D, sun:DirectionalLight3D, size:Vector2i, aa:Viewport.MSAA):
	source=surface
	resolution=size
	lens_pose=camera.global_transform
	lens_width=camera.size
	samples=aa
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mesh=QuadMesh.new()
	mesh.size=Vector2(2,2)
	extra_cull_margin=60
	var mat:=ShaderMaterial.new()
	mat.shader=Plate
	mat.set_shader_parameter("paint",_capture(camera,sun,false))
	mat.set_shader_parameter("relief",_capture(camera,sun,true))
	material_override=mat
	source.hide()

func _capture(camera:Camera3D,sun:DirectionalLight3D,depth:bool) -> ViewportTexture:
	var view:=SubViewport.new()
	view.own_world_3d=true
	view.size=resolution
	# Match the live colour buffer. The second target contains packed
	# depth digits, so averaging edge samples there would corrupt depth.
	view.msaa_3d=Viewport.MSAA_DISABLED if depth else samples
	view.render_target_update_mode=SubViewport.UPDATE_ONCE
	add_child(view)
	var lens:=Camera3D.new()
	lens.projection=camera.projection
	lens.keep_aspect=camera.keep_aspect
	lens.size=camera.size
	lens.near=camera.near
	lens.far=camera.far
	lens.transform=camera.global_transform
	view.add_child(lens)
	var encoded:ShaderMaterial
	if depth:
		encoded=ShaderMaterial.new()
		encoded.shader=Depth
		# Reverse Z. Empty areas under the moving sea clear to the far plane.
		lens.environment=Environment.new()
		lens.environment.background_mode=Environment.BG_COLOR
		lens.environment.background_color=Color.BLACK
	else:
		lens.environment=camera.environment
		var key:=DirectionalLight3D.new()
		key.transform=sun.global_transform
		key.light_color=sun.light_color
		key.light_energy=sun.light_energy
		view.add_child(key)
	# Copy shared mesh references, never the scene scripts or animation.
	# The depth view must see exactly the same transforms as the colour view.
	var surfaces:=source.find_children("*","MeshInstance3D",true,false)
	surfaces.push_front(source)
	for part:MeshInstance3D in surfaces:
		var ground:=MeshInstance3D.new()
		ground.mesh=part.mesh
		ground.transform=part.global_transform
		ground.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ground.material_override=encoded if depth else part.material_override
		view.add_child(ground)
	return view.get_texture()
