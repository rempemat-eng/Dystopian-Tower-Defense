shader_type spatial;
render_mode unshaded, cull_disabled;

// The ocean, reservoir shoulders and low-water foam all use the same
// world-space wave field. Time comes from the simulation, including pause.
uniform float clock = 0.;
uniform float level = 0.;
uniform bool channel = false;
uniform bool pumping = false;
uniform vec4 deep;
uniform vec4 crest;
uniform vec4 foam_colour;
varying vec2 tile;
varying float across;

void vertex() {
	tile = (MODEL_MATRIX * vec4(VERTEX,1.)).xz;
	across = COLOR.r;
}

void fragment() {
	vec2 p = tile;
	float wind = p.x * .95 + p.y * 2.81 - clock * 1.41;
	float swell = sin(wind + .71 * sin(p.x * 1.92 - clock * .47) + .82*sin(p.y*1.05+p.x));
	float ripple = sin(p.y * 12.3 + p.x * 1.07 - clock * 3.1 + 2.51 * swell + .79*sin(p.x*4.+p.y*6.));
	float lee = cos(p.x*1.43 - p.y*.28 + sin(p.y*2.1) - clock*.62);
	float wash = smoothstep(.43,1.04,swell + .35*ripple);
	float shade = clamp(.28+.094*lee+.16*swell+.118*ripple+.25*wash,0.,1.);
	// Brighter facets ride the crests; the lee remains continuous.
	shade = mix(shade, smoothstep(.14,.89,shade),.31);
	float foam = smoothstep(.961,.998,ripple)*smoothstep(.74,.95,swell+.26*lee);
	if (channel) {
		float bank = 1.-smoothstep(.0,.055,abs(across-.965-.025*swell));
		float breaker = 1.-smoothstep(.023,.106,abs(across-(1.-level)+swell*.042));
		foam = max(foam, max(breaker,bank)*smoothstep(-.75,.63,ripple+lee));
		if (pumping) {
			float current = sin((p.x+p.y)*12.+clock*7.+swell);
			foam = max(foam,smoothstep(.864,1.,current)*.68*smoothstep(.22,.74,lee));
		}
	}
	if (!channel) {
		float edge = max(abs(p.y)-12.81,abs(p.x)-26.93);
		float surf = 1.-smoothstep(.04,1.15,abs(edge-.117*lee-.224*swell));
		foam = max(foam,surf*smoothstep(-.52,.63,ripple+swell*.91)*.81);
	}
	vec3 sea = mix(deep.rgb,crest.rgb,shade);
	ALBEDO = mix(sea,foam_colour.rgb,foam*.82);
}
