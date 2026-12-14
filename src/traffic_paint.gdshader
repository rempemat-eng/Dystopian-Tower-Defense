shader_type spatial;
render_mode cull_disabled;

// The palette is painted into the original meshes. Pick out just the enamel
// of this class, leaving the same chips, joints and hardware around it.
uniform vec3 sample_paint;
uniform vec3 stripe;
uniform float exposure;
uniform float fit;
uniform int cab;
varying vec3 local;
varying float mark;

void vertex() {
	local = VERTEX;
	vec3 d = abs(COLOR.rgb-sample_paint);
	mark = 1.0-step(.005,max(d.r,max(d.g,d.b)));
}

void fragment() {
	vec3 paint = COLOR.rgb;
	float face = abs(dot(NORMAL,VIEW));
	float rim = 1.0 - smoothstep(.10,.39,face);
	float roof = smoothstep(.35,.87,abs(dot(NORMAL,VIEW_MATRIX[1].xyz)));
	float metal = dot(paint,vec3(.26,.63,.11));
	// Hold the dark verticals. Broken sky light on the upper planes
	// separates a cab from the road even in a building's cast shadow.
	float strength = .45+.55*fit;
	float lift = exposure*strength*roof*smoothstep(.018,.24,metal);
	float band = mark*(.68+.32*fit);
	ALBEDO = mix(paint,stripe*.57,band);
	EMISSION = mix(vec3(lift)*vec3(.95,.98,1.),stripe*(.52+.16*roof),band)
		+ vec3(.30,.31,.28)*rim*strength;
	// A single cut in the roof paint, wide enough to hold at fit. Heights
	// exclude wheels, glass and frames. Keep the joints under the paint.
	if (cab != 0 && roof > .5) {
		float x = local.x;
		float z = local.z;
		float mask = 0.;
		vec3 ink = vec3(.008,.012,.014);
		if (cab == 1 && (local.y > .72 || (local.y > .47 && x > .2))) {
			// Buggy. Extend the offset bonnet stripe over the roof.
			mask = 1. - step(.092,abs(z+.104));
			ink = stripe;
		} else if (cab == 2 && local.y > .75 && x > .02) {
			// Picker. Black recovery chevron on yellow.
			mask = 1. - step(.085,abs(x-.17-.83*abs(z)));
		} else if (cab == 3 && local.y > .55 && x < -.46) {
			// Auger. Two diagonal slashes across the engine grille.
			mask = 1. - step(.064,abs(abs(x+.69+z*.38)-.132));
		} else if (cab == 4 && local.y > .97 && abs(x+.325) < .264) {
			// Bowser. Chalk borders around the existing water band.
			mask = step(.155,abs(x+.325));
			ink = vec3(.92,.91,.8);
		} else if (cab == 5 && local.y > .99 && x > .21) {
			// Flatbed. Crossed lifting slings.
			mask = 1. - step(.093,abs(abs(x-.59)-abs(z)*.84));
		} else if (cab == 6 && local.y > .92 && abs(x-.10)<.135) {
			// Tender. A single crossbar above the flotation gear.
			mask = 1.;
			ink = stripe;
		}
		float coverage = mask*strength;
		ALBEDO = mix(ALBEDO,ink*.56,coverage);
		EMISSION = mix(EMISSION,ink*.85,coverage);
	}
	ROUGHNESS = 1.;
}
