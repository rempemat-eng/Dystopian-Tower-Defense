// Display-referred finish shared by the world and its physical effects.
// Zero gives the previous print for the two proofs of the same frozen frame.
uniform float print_strength : hint_range(0., 1.) = 1.;

vec3 finish_print(vec3 display) {
	float y = dot(display, vec3(.2126, .7152, .0722));
	// Keep the black and white anchors. A small bias below the half tone
	// puts the weight back into timber, steel and tyre rubber.
	float t = clamp(y, 0., 1.);
	float curve = .048 * (t - .53) * (4. * t * (1. - t));
	// Roll off at saturated paint and hot sparks, before channel clipping.
	float spread = max(display.r, max(display.g, display.b)) - min(display.r, min(display.g, display.b));
	float chroma = .08 * (1. - smoothstep(.40, .78, spread));
	return display + print_strength * (vec3(curve) + chroma * (display - vec3(y)));
}
