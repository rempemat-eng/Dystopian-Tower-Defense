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
	vec3 plate = display + (vec3(curve) + chroma * (display - vec3(y)));
	// Keep the previous print at zero. Shift all three channels together so
	// the chroma lift survives the extra contrast. Ease off towards snow.
	float luma = y + curve;
	float shade = .118 * (luma - .40)
		- .018 * (1. - smoothstep(.13, .30, luma))
		+ .011 * smoothstep(.46, .57, luma);
	shade *= 1. - smoothstep(.57, .83, luma);
	// Reserve headroom in the nearest channel. Never push a deep blue
	// or a hot lamp to a new black or white clip.
	float lower = min(plate.r, min(plate.g, plate.b));
	float upper = max(plate.r, max(plate.g, plate.b));
	float room = max(0., (shade < 0. ? lower : 1. - upper) - .006);
	return plate + vec3(print_strength * clamp(shade, -.8 * room, .8 * room));
}
