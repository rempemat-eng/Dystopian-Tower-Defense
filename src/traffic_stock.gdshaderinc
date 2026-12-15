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
// Each bevel inherits its parent stock. Keep the grain in joint space so
// the grain direction follows the plank when the assembly traverses.
varying flat vec2 finish_code;
varying vec3 local_p;
varying vec3 local_n;

#ifdef INSTALL
uniform float installed_to = 64.;
varying float deck_y;
#endif

void vertex() {
#ifdef INSTALL
	deck_y = (MODEL_MATRIX * vec4(VERTEX,1.)).y;
#endif
	finish_code = UV2;
	local_p = VERTEX;
	local_n = NORMAL;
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

// Sandstone has hard ledges and softer, recessed seams. Work in metres
// through the rock, so a bed wraps a corner and keeps its pitch when the
// player tilts the camera. Slope the beds enough to expose the broken ends
// on the reverse face of the foreground ridge.
float bedding(vec3 p, vec3 grain) {
	vec2 bed = p.xz + vec2(.21,-.34)*p.y;
	vec3 seam = texture(stock, bed*.048 + vec2(.37,.2), -.18).rgb-.5;
	float dip = .044*sin(p.x*1.92+p.z*.61)+.108*sin(p.z*.87-p.x*.57);
	float height = p.y + .195*p.z + dip + seam.g*.077 + grain.r*.019;
	float phase = height*3.26 + .13*sin(7.3*height+1.1);
	float edge = abs(fract(phase+.5)-.5);
	float footprint = max(fwidth(phase),.008);
	float bed_line = 1.-smoothstep(.017,.055+.59*footprint,edge);
	float lip = 1.-smoothstep(.023,.075+.55*footprint,abs(fract(phase+.391)-.5));
	float ledge = (.35+.65*smoothstep(-.18,.11,seam.r+.6*grain.b))*(1.-smoothstep(.09,.39,footprint));
	// Cross joints peter out in the softer layers.
	float cut = abs(sin(3.98*p.x+2.76*p.z+.65*p.y+seam.b*1.24+sin(bed.x*.814)));
	float joint = (1.-smoothstep(.013,.078,cut))*smoothstep(-.1,.12,seam.g+grain.g);
	return clamp(1.+dot(seam,vec3(.17,.26,.29))+ledge*(.225*lip-.405*bed_line-.41*joint),.50,1.49);
}

void fragment() {
#ifdef INSTALL
	// Cut only the temporary fitting pass, including directional shadows.
	if (deck_y > installed_to) discard;
#endif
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
	// A single dominant plane per face leaves a seam on rolled steel.
	// Blend the three projections on a curve, never across unrelated parts.
	vec3 patina;
	if (crew && detail > 0) {
		vec3 axes = abs(local_n);
		axes *= axes;
		axes *= axes;
		axes /= max(dot(axes,vec3(1.)),.0001);
		vec3 p = local_p*.49;
		patina = texture(stock,p.yz,-.20).rgb*axes.x
			+ texture(stock,p.xz,-.20).rgb*axes.y
			+ texture(stock,p.xy,-.20).rgb*axes.z-.5;
	} else {
		patina = texture(stock,grain_uv,site ? -.125 : 0.).rgb-.5;
	}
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
	float gloss = .13+.10*metal;
	if (site && COLOR.a < .07) {
		value *= bedding(local_p,patina);
		gloss = .045;
	}
	float rough = .91-.19*metal+patina.g*.22;
	if (crew) {
		float sky = clamp((COLOR.a-.507)/.493,0.,1.);
		float daylight = sky*(.48+.52*sky);
		float edge = 1.-smoothstep(.025,.36,abs(dot(NORMAL,VIEW)));
		float up = dot(NORMAL,VIEW_MATRIX[1].xyz);
		float bounce = (1.-smoothstep(-.75,.20,up))*(.38+.62*sky);
		paint = mix(paint,stripe,mark*.028);
		vec3 dust = vec3(1.,.89,.79)*dot(paint,vec3(.32,.58,.10));
		paint = mix(paint,dust,.13);
		int stock_id = int(finish_code.x+.5);
		float reflected = .006;
		if (stock_id==1) {
			// Split timber. The growth lines run through the ends, too.
			vec3 board = finish_code.y>.5 ? local_p.zyx : local_p;
			vec2 growth = vec2(board.x*.105,(board.z+board.y*.56)*2.75);
			float grain = texture(stock,growth+vec2(.2,patina.g*.03),-.15).r-.5;
			value = clamp(1.+.53*grit+1.32*grain,.52,1.37);
			paint *= vec3(1.21,1.14,1.05);
			rough=.89;
			gloss=.09;
		} else if (stock_id==2 || stock_id==3) {
			// Exposed rolled edges are cooler than the chipped enamel.
			bool steel = stock_id==2;
			rough = (steel ? .55 : .66)+patina.r*.29;
			gloss = steel ? .41 : .27;
			reflected = steel ? .032 : .012;
			if (steel) {
				paint *= vec3(1.,.95,.89);
			} else {
				// Worn red and amber paint chalks on the crown. Blue and
				// green enamel pick up more sky on their exposed curves.
				float cool = smoothstep(.025,.105,min(paint.g,paint.b)-paint.r);
				paint *= mix(vec3(.90,.87,.78),vec3(.80,1.42,1.55),cool);
				value *= 1.+(.19-.24*roof)*(1.-cool);
			}
		} else if (stock_id==4) {
			value = 1.23+.33*grit;
			rough=.83;
			gloss=.15;
		} else if (stock_id==5 || stock_id==6) {
			rough=.96;
			gloss=.055;
			value = .91+grit*(stock_id==5 ? 1.08 : .51);
		} else if (stock_id>=7) {
			value=1.+grit*.19;
			gloss=.08;
		}
		// The exposed edge takes the sun. Faces behind ladders and
		// inside the frame keep only the visibility baked into the joint.
		value *= mix(.305,1.12,daylight);
		// A small, warm return under overhangs. Leave the darkest joints
		// closed, and keep the light on the faces that can see the sky.
		float fill = exposure*(.12+.26*fit)*roof;
		fill += (.11+.19*sky)*(1.-roof);
		EMISSION = paint*(vec3(.22,.15,.095)*bounce + vec3(1.,.82,.65)*mix(.15,1.,sky)*fill)
			+ vec3(.92,.94,1.)*reflected*edge*daylight;
		float return_light = stock_id==4 ? .027+.013*roof : .017;
		EMISSION += vec3(1.,.89,.79)*return_light*(.36+.64*sky);
		EMISSION += vec3(.043,.029,.018)*lightness;
	}
	ALBEDO = paint*value;
	ROUGHNESS = clamp(rough,.41,.98);
	SPECULAR = gloss;
}
