shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;

// Retain detail along the short axis of oblique roofs, banks and pipework.
// Keep the full mip chain and neutral bias on moving paint to avoid shimmer.
uniform sampler2D stock : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec3 sample_paint;
uniform vec3 stripe;
uniform float exposure;
uniform float fit;
uniform int detail = 2;
uniform bool site = false;
uniform bool crew = false;
varying vec2 grain_uv;
varying float mark;

void vertex() {
	vec3 d = abs(COLOR.rgb-sample_paint);
	mark = 1.0-step(.005,max(d.r,max(d.g,d.b)));
	// Use a continuous oblique projection across curved tank panels.
	// On moving rigs the grain travels in local coordinates with the joint.
	vec3 n = abs(NORMAL);
	vec2 sheet = VERTEX.xz + vec2(.43,-.64)*VERTEX.y;
	if (site && n.y < max(n.x,n.z)) {
		sheet = n.x > n.z ? VERTEX.zy : VERTEX.xy;
	}
	grain_uv = sheet*(site ? .091 : .36);
}

void fragment() {
	// Vertex albedos in Dustline are linear. GLES samples them as data.
	// Lift the toe on dark rubber, asphalt and glazing without bleaching salt.
	vec3 paint = COLOR.rgb;
	if (OUTPUT_IS_SRGB && !crew) {
		paint = mix(paint,sqrt(max(paint,vec3(0.))),(site ? .33 : .24)*(1.-smoothstep(.04,.42,dot(paint,vec3(.26,.63,.11)))));
	}
	float top = abs(dot(NORMAL,VIEW_MATRIX[1].xyz));
	float roof = smoothstep(.31,.95,top);
	float lightness = dot(paint,vec3(.26,.63,.11));
	float metal = site ? (1.-roof*.82) : .91;
	if (!site && !crew) {
		// Leave the dark frame in shade. Use the existing enamel masks
		// for one restrained, worn accent rather than emissive hardware.
		paint = mix(paint,stripe*.61,mark*.36);
		float lift = exposure*(.15+.27*fit)*roof*smoothstep(.028,.23,lightness);
		EMISSION = vec3(.98,.98,.94)*lift + stripe*mark*(.04+.065*fit);
		float rim = 1.-smoothstep(.03,.29,abs(dot(NORMAL,VIEW)));
		EMISSION += vec3(.038,.039,.037)*rim;
	}
	// 2048 texels cover 10.99 m of terrain. A small bias offsets the
	// overhead camera's foreshortening on the stationary ground plane.
	vec3 patina = texture(stock,grain_uv,site ? -.125 : 0.).rgb-.5;
	float grit = dot(patina,vec3(.56,.32,.57));
	if (detail>0) {
		// Cross the scales obliquely. Runoff and grit must not repeat on
		// the same interval as the large patches of compacted silt.
		vec2 v = mat2(vec2(.73,.68),vec2(-.68,.73))*grain_uv;
		vec3 wear = texture(stock,v*.391+vec2(.45,.71)).rgb-.5;
		grit += dot(wear,vec3(.32,.28,.15));
		float flake = smoothstep(.22,.48,patina.g*.55 + wear.g*.42 + patina.b*.48);
		paint = mix(paint,vec3(.164,.053,.024),metal*flake*.74);
		if (detail==2 || crew) {
			NORMAL = normalize(NORMAL + vec3(wear.g-patina.g,patina.b,0.)*.126);
		}
	}
	// Keep route paint light enough to read on the quarry and salt.
	float value = clamp(1.+grit*(site ? .76 : .86),.53,1.47);
	if (crew) {
		// The eight rays in tools/crews/stamp.py encode sky as .507–1.
		// Decode that interval before lighting. Open tank tops reflect
		// light, while gaps beneath floorboards get the bounce alone.
		float sky = clamp((COLOR.a-.507)/.493,0.,1.);
		float daylight = sky*(.55+.45*sky);
		paint = mix(paint,stripe,mark*.19);
		value = mix(1.,value,.79)*mix(.26,1.42,daylight);
		// Reflected sky keeps roof and sunward edges legible at fit.
		// Tint by the actual enamel. No grey lift on frame or rubber.
		float edge = 1.-smoothstep(.04,.28,abs(dot(NORMAL,VIEW)));
		float fill = exposure*(.19+.32*fit)*roof;
		EMISSION = daylight*(paint*(fill+.04*mark)+vec3(.016)*edge);
	}
	ALBEDO = paint*value;
	ROUGHNESS = clamp(.91-.19*metal+patina.g*.22,.54,.98);
	SPECULAR = .13+.1*metal;
}
