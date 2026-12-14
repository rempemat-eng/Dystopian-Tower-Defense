shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;

// Vertex colour carries each drop's phase and velocity. The gust moves
// on a diagonal so a squall crosses the yard in several seconds.
uniform float clock = 0.;
varying float strength;

void vertex() {
	float phase = fract(COLOR.r+clock*(1.17+.54*COLOR.g));
	float gust = .5+.5*sin(VERTEX.x*.41+VERTEX.z*.47-clock*1.75);
	VERTEX += vec3(-2.42, -4.33, .28)*phase;
	strength = (.122+.39*gust*gust)*smoothstep(.0,.11,phase)*(1.-smoothstep(.88,1.,phase));
}

void fragment() {
	ALBEDO = vec3(.55,.75,.82);
	ALPHA = strength * .64;
}
