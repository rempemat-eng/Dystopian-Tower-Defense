// Display-referred finish shared by the world and its physical effects.
// Zero gives the previous print for the two proofs of the same frozen frame.
uniform float print_strength : hint_range(0., 1.) = 1.;

// Black and white trims for the two flatter, dusty lighting rigs.
uniform vec2 fill_trim = vec2(0.);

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
	float shade = .094 * (luma - .40)
		- .025 * (1. - smoothstep(.13, .29, luma))
		+ .015 * smoothstep(.46, .57, luma);
	shade -= fill_trim.x * (1. - smoothstep(.18, .29, luma));
	shade += fill_trim.y * smoothstep(.42, .53, luma);
	shade *= 1. - smoothstep(.57, .83, luma);
	// Reserve headroom in the nearest channel. Never push a deep blue
	// or a hot lamp to a new black or white clip.
	float lower = min(plate.r, min(plate.g, plate.b));
	float upper = max(plate.r, max(plate.g, plate.b));
	float room = max(0., (shade < 0. ? lower : 1. - upper) - .006);
	vec3 trimmed = plate + vec3(clamp(shade, -.8 * room, .8 * room));
	// Leave two levels above black on glass and deep recesses, including
	// subpixel edges composited into the eight-bit colour buffer.
	trimmed = max(trimmed, vec3(0.));
	vec3 toe = .011 * max(vec3(0.), vec3(1.) - trimmed * 48.);
	return mix(plate, trimmed + toe, print_strength);
}
