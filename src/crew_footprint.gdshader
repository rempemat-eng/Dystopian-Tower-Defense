shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

// Inverted height puts the lowest caster nearest the mask camera. Where
// several parts overlap, the shortest trip to the ground decides softness.
uniform float installed_to = 64.;
varying float height;
void vertex() {
	height = max(0., -(MODEL_MATRIX * vec4(VERTEX, 1.)).y);
}
void fragment() {
	if (height > installed_to) discard;
	ALBEDO = vec3(1., 1. - smoothstep(.015, .48, height), clamp(height * .52, 0., 1.));
}
