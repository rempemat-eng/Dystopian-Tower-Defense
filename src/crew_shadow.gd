extends MeshInstance3D
## Project the actual crew joints along the site's sun. The offscreen
## target stores only coverage and height. No world colour is resampled.
const CAST=preload("res://src/crew_footprint.gdshader")
const RECEIVE=preload("res://src/crew_receiver.gdshader")
const KEY:="CrewProjection"
const STEP:=deg_to_rad(5.)
var _pieces:Array[MeshInstance3D]=[]
var _copies:Array[MeshInstance3D]=[]
var _head:MeshInstance3D
var _body:MeshInstance3D
var _lens:=Camera3D.new()
var mask:=SubViewport.new()
var _paint:=ShaderMaterial.new()
var _last_ray:=Vector2.INF
var _heading:=INF
var _lift:=-1.
var _cut:=64.
var matte:=ShaderMaterial.new()
var _tier:=-1
var revisions:=0
var span:=0.

static func fit(base:Node3D,sun:DirectionalLight3D,tier:int,floor_y:=.024,installed:=64.):
	var stamp=base.get_node_or_null(KEY)
	if tier==0:
		if stamp:stamp.hide()
		return
	if not stamp:
		stamp=new()
		stamp.name=KEY
		stamp._copy(base)
		base.add_child(stamp)
	stamp.show()
	stamp._refresh(base,sun,tier,floor_y,installed)

func _copy(base:Node3D):
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mesh=PlaneMesh.new()
	_paint.shader=RECEIVE
	_paint.render_priority=-6
	material_override=_paint
	mask.own_world_3d=true
	mask.render_target_update_mode=SubViewport.UPDATE_DISABLED
	mask.transparent_bg=true
	mask.gui_disable_input=true
	_lens.projection=Camera3D.PROJECTION_ORTHOGONAL
	_lens.near=.01
	_lens.far=16.
	_lens.rotation.x=-PI*.5
	_lens.environment=Environment.new()
	_lens.environment.background_mode=Environment.BG_COLOR
	_lens.environment.background_color=Color.BLACK
	mask.add_child(_lens)
	matte.shader=CAST
	for part:MeshInstance3D in base.find_children("*","MeshInstance3D",true,false):
		# The road comb's strip sits in world space out on the road.
		if not part.mesh or part.top_level or part.has_meta("road_surface"):continue
		if part.name=="Head" or not _head:_head=part
		if part.name=="Plinth" or not _body:_body=part
		var projected:=MeshInstance3D.new()
		projected.mesh=part.mesh
		projected.material_override=matte
		projected.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mask.add_child(projected)
		_pieces.append(part)
		_copies.append(projected)
	add_child(mask)
	_paint.set_shader_parameter("footprint",mask.get_texture())

static func ray(sun:DirectionalLight3D)->Vector2:
	# The directional map uses the projected ray. The local mask inherits
	# that transformation through its parent, so start with the site ray.
	var sunward:=sun.position.normalized()
	return -Vector2(sunward.x,sunward.z)/maxf(.1,sunward.y)

func _refresh(base:Node3D,sun:DirectionalLight3D,tier:int,floor_y:float,installed:float):
	# A real directional map on High supplies the long shadow, including
	# self-shadow and changing aim. Keep only tight local occlusion here.
	var real_cast:=tier==2 and sun.shadow_enabled
	var axis:=Vector2.ZERO if real_cast else ray(sun)
	var bearing:float=0. if real_cast else _head.get_parent().rotation.y+_head.rotation.y
	var raised:=_body.scale.y
	var settled:=is_equal_approx(raised,1.)
	if is_equal_approx(_cut,installed) and tier==_tier and axis==_last_ray and is_equal_approx(position.y,floor_y) and absf(angle_difference(_heading,bearing))<STEP:
		if is_equal_approx(_lift,raised) or not settled and absf(_lift-raised)<.12:return
	_cut=installed
	matte.set_shader_parameter("installed_to",installed)
	_tier=tier
	_last_ray=axis
	_heading=bearing
	_lift=raised
	var shear:=Transform3D(Basis(Vector3.RIGHT,Vector3(axis.x,-1.,axis.y),Vector3.BACK),Vector3.ZERO)
	var local:=base.global_transform.affine_inverse()
	var bounds:=AABB()
	for i in _pieces.size():
		var copy:=_copies[i]
		copy.mesh=_pieces[i].mesh
		copy.transform=shear*local*_pieces[i].global_transform
		bounds=bounds.merge(copy.transform*copy.mesh.get_aabb())
	span=maxf(bounds.size.x,bounds.size.z)+.46
	var center:=bounds.get_center()
	position=Vector3(center.x,floor_y,center.z)
	mesh.size=Vector2.ONE*span
	_lens.size=span
	_lens.position=Vector3(center.x,6.,center.z)
	var pixels:=512 if tier==1 or real_cast else 768
	mask.size=Vector2i(pixels,pixels)
	_paint.set_shader_parameter("span",span)
	_paint.set_shader_parameter("center",Vector2(center.x,center.z))
	_paint.set_shader_parameter("cast_strength",.0 if real_cast else .46)
	mask.render_target_update_mode=SubViewport.UPDATE_ONCE
	revisions+=1
