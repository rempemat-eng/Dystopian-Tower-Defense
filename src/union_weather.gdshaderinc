// Uniforms, painted rigging and stock decks receive the same dry wear.
// Both samples follow the part while it turns. The long grain breaks up
// drips on vertical faces, the short grain scuffs sandbags and steel edges.
vec3 union_wear(vec3 base, vec3 grain, float run, float up, float view_cos, float recess) {
	float top = smoothstep(.23, .86, up);
	float grit = grain.g * .53 + grain.b * .26 + run * .21;
	float dirt = 1. - smoothstep(.26, .52, grit);
	float chip = smoothstep(.59, .76, grain.b * .57 + grain.r * .43);
	float edge = 1. - smoothstep(.06, .47, abs(view_cos));
	float dust = top * smoothstep(.42, .73, run * .67 + grain.g * .33);
	float luma = dot(base, vec3(.26, .63, .11));
	// Keep coal, iron and the under-deck shadow. Leave daylight headroom
	// for the pale fittings, especially where the sunlight grazes them.
	float pale = smoothstep(.16, .68, luma);
	float blue = smoothstep(.025, .20, min(base.g,base.b)-base.r);
	float soil = clamp(.07 + .08*blue + .26*dust + .32*chip, 0., .66);
	base = mix(base, luma*vec3(1.10,.94,.75), soil);
	float grime = dirt*(.12 + .15*(1.-top) + .13*recess);
	float rub = edge*(.13 + .18*chip);
	return base*(1.-.19*pale-.07*blue)*(1.-grime-rub-.07*chip);
}
