shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
uniform float radius;
uniform float spread;
varying vec2 floor_point;
void vertex(){
	floor_point = VERTEX.xz;
}
void fragment(){
	float metres = length(floor_point);
	float soft = 1.0-smoothstep(0.44,1.0,abs(floor_point.y)/max(.025,spread*floor_point.x));
	float falloff = smoothstep(.48,3.1,metres)*(1.-smoothstep(.66*radius,radius,metres));
	ALBEDO=vec3(1.,.72,.32);
	ALPHA=.126*falloff*soft;
}
