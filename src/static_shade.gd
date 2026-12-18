extends MeshInstance3D
## Shadowless presets: cast the fixed scenery's sun shadow once per map.
## The fixed meshes are projected along the sun onto the ground plane and
## rendered from above into a mask, then one ground-level layer darkens the
## world under the mask. The layer stays put while the camera pans, unlike
## the cached stage plate, so shadows never drop out between frames. Moving
## traffic, crews and effects keep their own contact shadows.
const MASK_PX:=2048
const FLOOR:=.045
var source:MeshInstance3D
var _view:SubViewport

const PROJECT:="""
shader_type spatial;
render_mode unshaded, cull_disabled, skip_vertex_transform, depth_draw_never, depth_test_disabled;
uniform vec3 light_dir;
uniform float floor_height;
varying float height;
void vertex(){
	vec3 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	height=world.y;
	vec3 ground=world-light_dir*(world.y/light_dir.y);
	VERTEX=(VIEW_MATRIX*vec4(ground.x,0.,ground.z,1.)).xyz;
}
void fragment(){
	if(height<floor_height)discard;
	ALBEDO=vec3(0.);
}
"""

const OVERLAY:="""
shader_type spatial;
render_mode unshaded, blend_mul, cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D mask:filter_linear,repeat_disable;
uniform vec4 extent;
uniform vec3 shade:source_color=vec3(.6,.62,.69);
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	vec2 uv=(world.xz-extent.xy)/extent.zw;
	vec2 px=1./vec2(textureSize(mask,0));
	float lit=0.;
	for(int i=-1;i<=1;i++)for(int j=-1;j<=1;j++)lit+=texture(mask,uv+vec2(float(i),float(j))*px*1.2).r;
	lit/=9.;
	ALBEDO=mix(shade,vec3(1.),lit);
}
"""

static var _project_shader:Shader
static var _overlay_shader:Shader

func _init(surface:MeshInstance3D,sun:DirectionalLight3D,height:=.03):
	source=surface
	name="Static shade"
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if not _project_shader:
		_project_shader=Shader.new()
		_project_shader.code=PROJECT
		_overlay_shader=Shader.new()
		_overlay_shader.code=OVERLAY
	var parts:=surface.find_children("*","MeshInstance3D",true,false)
	parts.push_front(surface)
	var box:=AABB()
	var first:=true
	for part:MeshInstance3D in parts:
		if not part.mesh:continue
		var b:=part.global_transform*part.get_aabb()
		box=b if first else box.merge(b)
		first=false
	var light:=-sun.global_transform.basis.z.normalized()
	if light.y>-.05:light.y=-.05
	# Leave room for the longest shadow beyond the scenery.
	var reach:=box.end.y/maxf(.1,-light.y)
	var x0:=box.position.x-reach
	var z0:=box.position.z-reach
	var w:=box.size.x+2.*reach
	var d:=box.size.z+2.*reach
	_view=SubViewport.new()
	_view.own_world_3d=true
	_view.transparent_bg=false
	_view.msaa_3d=Viewport.MSAA_DISABLED
	_view.size=Vector2i(MASK_PX,clampi(roundi(MASK_PX*d/w),64,MASK_PX))
	_view.render_target_update_mode=SubViewport.UPDATE_ONCE
	var env:=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color.WHITE
	var lens:=Camera3D.new()
	lens.projection=Camera3D.PROJECTION_ORTHOGONAL
	lens.environment=env
	lens.size=d
	lens.keep_aspect=Camera3D.KEEP_HEIGHT
	lens.near=.05
	lens.far=200.
	lens.transform=Transform3D(Basis.looking_at(Vector3.DOWN,Vector3.FORWARD),Vector3(x0+w*.5,100.,z0+d*.5))
	_view.add_child(lens)
	var mat:=ShaderMaterial.new()
	mat.shader=_project_shader
	mat.set_shader_parameter("light_dir",light)
	mat.set_shader_parameter("floor_height",FLOOR)
	for part:MeshInstance3D in parts:
		if not part.mesh or part.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:continue
		var copy:=MeshInstance3D.new()
		copy.mesh=part.mesh
		copy.transform=part.global_transform
		copy.material_override=mat
		copy.extra_cull_margin=200.
		_view.add_child(copy)
	add_child(_view)
	mesh=PlaneMesh.new()
	mesh.size=Vector2(w,d)
	position=Vector3(x0+w*.5,height,z0+d*.5)
	var overlay:=ShaderMaterial.new()
	overlay.shader=_overlay_shader
	overlay.set_shader_parameter("mask",_view.get_texture())
	overlay.set_shader_parameter("extent",Vector4(x0,z0,w,d))
	material_override=overlay
	extra_cull_margin=60.
