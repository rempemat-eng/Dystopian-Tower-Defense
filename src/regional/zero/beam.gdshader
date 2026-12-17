shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
uniform float radius;
uniform float spread;
uniform vec4 house;
varying vec2 direction;
varying vec2 floor_point;
void vertex(){
	floor_point = VERTEX.xz;
	// The camera adapts stage depth at Fit. Test visibility back in
	// surveyed metres so the beam always clips at the same wall.
	direction = (MODEL_MATRIX * vec4(VERTEX, 0.)).xz;
	direction.y /= length(vec2(MODEL_MATRIX[0].z, MODEL_MATRIX[2].z));
}
void fragment(){
	// Segment from the lamp to this fragment versus the footprint.
	// Both corners of the engine house lie on the negative axes.
	vec2 inv = 1.0 / max(-direction, vec2(.00001));
	vec2 first = -house.zw * inv;
	vec2 last = -house.xy * inv;
	if (max(first.x, first.y) < min(1., min(last.x, last.y))) discard;
	float metres = length(floor_point);
	float soft = 1.0-smoothstep(0.44,1.0,abs(floor_point.y)/max(.025,spread*floor_point.x));
	float falloff = smoothstep(.48,3.1,metres)*(1.-smoothstep(.66*radius,radius,metres));
	ALBEDO=vec3(1.,.72,.32);
	ALPHA=.126*falloff*soft;
}
