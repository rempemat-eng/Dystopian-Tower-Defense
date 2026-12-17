render_mode cull_disabled, specular_schlick_ggx;

// Retain detail along the short axis of oblique roofs, banks and pipework.
// Keep the full mip chain and neutral bias on moving paint to avoid shimmer.
#include "res://src/union_weather.gdshaderinc"
uniform vec3 trade_paint;
uniform bool banded = false;
uniform bool topcoat = false;
uniform sampler2D stock : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec3 sample_paint;
uniform vec3 stripe;
uniform float exposure;
uniform float fit;
uniform int detail = 2;
uniform bool site = false;
uniform vec3 sediment;
uniform bool crew = false;
varying vec2 grain_uv;
varying float mark;
// Each bevel inherits its parent stock. Keep the grain in joint space so
// the grain direction follows the plank when the assembly traverses.
varying flat vec2 finish_code;
varying vec3 local_p;
varying vec3 local_n;
varying float site_height;

#ifdef INSTALL
uniform float installed_to = 64.;
varying float deck_y;
#endif

void vertex() {
#ifdef INSTALL
	deck_y = (MODEL_MATRIX * vec4(VERTEX,1.)).y;
#endif
	site_height = (MODEL_MATRIX * vec4(VERTEX,1.)).y;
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
	// One material sample on Low. The second sample on other tiers follows
	// gravity on cladding and crosses the wind on horizontal surfaces.
	float wall = site ? 1.-smoothstep(.20,.85,abs(local_n.y)) : 0.;
	vec3 wear = patina;
	if (detail>0) {
		vec2 v = mat2(vec2(.73,.68),vec2(-.68,.73))*grain_uv;
		vec2 uv = v*.391 + vec2(.45,.71);
		if (site) {
			uv = mix(uv,vec2(grain_uv.x*1.52+.71,grain_uv.y*.21+.13),wall);
		}
		wear = texture(stock,uv).rgb-.5;
	}
	float grit = dot(patina,vec3(.56,.32,.57));
	if (detail>0) grit += dot(wear,vec3(.32,.28,.15));
	float flake = smoothstep(.22,.48,patina.g*.55 + wear.g*.42 + patina.b*.48);
	float relief = 1.;
	float stain = 0.;
	if (site && COLOR.a>.07) {
		float patchiness = smoothstep(-.05,.27,wear.r+.29*patina.r+.11*patina.b);
		if (COLOR.a>.51 && COLOR.a<.96) {
			// Alpha stores metres across the carriageway, interpolated from
			// the survey. Passing tyres burnish two irregular wandering paths.
			float lane = (COLOR.a-.54)*4.;
			float track = 1.-smoothstep(.065,.208,abs(lane-.51-.116*wear.r));
			float sweep = track * (.62+.38*smoothstep(-.27,.09,wear.g));
			// Two scales of wind scour move the feather independently of the road mesh.
			float drift = sin(local_p.x*1.61+local_p.z*.68+wear.g)*.096+.4*wear.r+.18*patina.g;
			float verge = smoothstep(.69,1.23,lane+drift);
			float deposit = verge*(.05+.85*patchiness);
			paint = mix(paint,sediment*lightness,.65*deposit);
			// Fractured aggregate at the crumbling lip, rubbed smooth in
			// the running tracks. Leave the geometric edge untouched.
			float chips = smoothstep(.15,.33,patina.g+.46*wear.r);
			paint += sediment*.039*verge*chips*(1.-sweep);
			relief = (.39+.52*deposit)*(1.-.52*sweep);
			stain = -.076*sweep+.059*deposit;
			// Pale aggregate is restricted to the surveyed road channel.
			paint += mix(vec3(.097,.079,.057),sediment*.111,.38)*(.84-.29*sweep+.19*patchiness)*(1.-smoothstep(.76,1.16,lane+drift));
			flake = 0.;
		} else {
			// Splash at the foot of the wall, narrow leaching streaks above
			// it. Keep roof crowns and dry wall panels largely intact.
			float foot = 1.-smoothstep(.025,.43,site_height+.24*patina.r);
			float leak = smoothstep(.13,.33,wear.g+.24*patina.g)*(.38+.62*patchiness);
			float splash = foot*(.15+.85*patchiness);
			float rust = wall*(.84*leak+.31*splash);
			// Wind scours the high facets. Exposed lip and pan joints
			// catch the sky, while rain cuts narrow channels down panels.
			// Reuse both existing samples, including on the small fittings.
			float crown = smoothstep(.16,.72,site_height)*roof;
			float bevel = 4.*wall*(1.-wall);
			float ridge = smoothstep(.04,.27,wear.b+.41*patina.g);
			float dry = crown*(.14+.28*ridge)*(.24+.76*patchiness);
			paint = mix(paint,lightness*sediment,dry);
			paint += vec3(.035,.033,.028)*bevel*(.29+.71*ridge);
			paint += vec3(.013,.012,.009)*crown*ridge;
			// Keep streaks local. A vertical stain needs a sheltered
			// edge or an existing patch of oxidised material.
			float runoff = wall*leak*smoothstep(-.017,.16,patina.g+.34*wear.r);
			paint = mix(paint,lightness*vec3(.93,.57,.37),runoff*.48);
			float ground = 1.-smoothstep(.05,.26,site_height);
			float horizontal = mix(.23+.35*patchiness,.51+.47*patchiness,ground);
			relief = mix(horizontal,.24+.63*rust+.26*splash,wall);
			stain = -wall*(.27*splash+.28*leak)-.1*runoff;
			stain += crown*(.091*ridge-.022) - .17*foot*wall;
			paint = mix(paint,lightness*sediment,wall*splash*.34);
			flake *= .05+.83*rust+.18*patchiness;
		}
	} else if (crew) {
		// The occlusion bake identifies sheltered joints. Keep the exposed
		// tread and enamel clearer than the dark recesses below them.
		float sheltered = 1.-smoothstep(.59,.96,COLOR.a);
		relief = .63+.38*sheltered;
		flake *= .21+.75*sheltered;
	}
	if (detail>0) {
		paint = mix(paint,vec3(.164,.053,.024),metal*flake*.74);
		if (detail==2 || crew) {
			NORMAL = normalize(NORMAL + vec3(wear.g-patina.g,patina.b,0.)*(.126*relief));
		}
	}
	grit *= relief;
	float value = clamp(1.+grit*(site ? .76 : .86)+stain,.53,1.47);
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
		// New workshop enamel goes on old painted faces. Preserve timber,
		// cable, stencilled lettering and the baked occlusion underneath.
		float painted=smoothstep(.012,.091,max(paint.r,max(paint.g,paint.b))-min(paint.r,min(paint.g,paint.b)));
		float coloured=step(paint.r*.94,paint.b)+step(paint.r,paint.g);
		float cover=max(mark,painted*min(1.,coloured));
		// Paint is signed off in short runs on the cheek plates. Keep the
		// underlying variations and the dirt in the original metal.
		float area=cover*(1.-smoothstep(.49,.88,lightness));
		float missed=smoothstep(.019,.227,patina.g+.52*patina.r);
		vec3 fresh=trade_paint*(.64+.48*lightness+.21*patina.r);
		if(banded) {
			float lane=abs(fract((local_p.y+.046+.005*patina.r)*2.83)-.5);
			// Rub old red primer back to the underlying dull steel. Stencils
			// use a separate unmodified material on the bolted plate.
			float primer=smoothstep(.035,.14,paint.r-paint.g*1.39);
			vec3 substrate=vec3(.34,.28,.218)*(.39+lightness+.19*patina.r);
			paint=mix(paint,substrate,.62*primer);
			float band=(1.-smoothstep(.022,.043,lane))*(1.-abs(local_n.y));
			vec3 rolled=mix(vec3(.235,.237,.216),vec3(.56,.57,.52),lightness);
			rolled*=.94+.26*patina.g+.27*patina.r;
			paint=mix(paint,rolled,.69*area);
			area*=band;
		}
		paint=mix(paint,fresh,area*(.87-.39*missed));
		paint=mix(paint,vec3(.32,.159,.077),area*.37*missed);
		if(topcoat && local_p.x>.16 && local_p.y>.08 && local_p.y<.57 && abs(local_p.z)<.125)
			paint=mix(paint,vec3(.92,.77,.49),.48);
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
				paint *= mix(vec3(.90,.87,.78),vec3(.86,1.18,1.23),cool);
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
	if(site){
		float grey=dot(paint,vec3(.22,.68,.1));
		paint=mix(paint,vec3(grey),.23);
		value=mix(value,1.,.12);
	}else if(crew){
		// Lift only legible middle values. Keep joints and glass dark.
		float enamel=smoothstep(.018,.154,lightness)*(1.-smoothstep(.54,.91,lightness));
		paint=mix(paint,paint*1.14+vec3(.059,.060,.055),enamel*.76);
		paint=union_wear(paint,patina+.5,wear.r+.5,local_n.y,dot(NORMAL,VIEW),1.-COLOR.a);
		EMISSION+=vec3(.038,.032,.026)*pow(1.-abs(dot(NORMAL,VIEW)),3.);
	}
	ALBEDO = paint*value;
	ROUGHNESS = clamp(rough,.41,.98);
	SPECULAR = gloss;
}
