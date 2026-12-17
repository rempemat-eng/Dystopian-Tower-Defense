shader_type spatial;
render_mode cull_disabled,specular_schlick_ggx;
#include "res://src/union_weather.gdshaderinc"
uniform vec3 trade_paint;
uniform bool topcoat = false;
uniform sampler2D surface : repeat_enable,filter_linear_mipmap_anisotropic;
// No blended proxy or screen texture. Keep baked wear on the moving mesh.
uniform bool low = false;
// Same duty, different donor paint and local repair. Keep safety marks,
// black tyres, work clothing and the pale strokes legible on every truck.
uniform int issue = 0;
uniform float char_level = 0.;
uniform bool wing = false;
uniform float strike = 0.;
// Donor-space direction and signed distance from the centre of this cab.
uniform vec3 hit_plane = vec3(0.);
uniform vec3 shell_center = vec3(0.);
uniform vec3 shell_scale = vec3(1.);
uniform float damage = 0.;
uniform bool fabricated = false;
uniform bool depot_staff = false;
uniform bool textile = false;
uniform vec3 shop_red;
uniform vec3 shop_blue;
uniform vec3 fallout;
uniform float deposit = 0.;
uniform bool frozen = false;
uniform bool brine = false;
varying float upper;
varying vec3 local;
varying vec3 axis;
varying vec3 edge;
varying float shade;
void vertex(){
	local=VERTEX*(fabricated ? 3.05 : 1.);
	// Two small creases in the painted flank, away from the axles.
	if (damage >= .28 && !wing && !fabricated) {
		vec3 p=(VERTEX-shell_center)*shell_scale;
		float dent=1.-smoothstep(.02,.19,length(p.xy*vec2(1.5,1.)-vec2(.22,.075)));
		VERTEX.z-=p.z*dent*.22*smoothstep(.22,.37,abs(p.z))/shell_scale.z;
	}
	upper=NORMAL.y;
	axis=abs(NORMAL);
	edge=vec3(UV,UV2.x);
	shade=COLOR.a;
}
void fragment(){
	if(!FRONT_FACING){NORMAL=-NORMAL;}
	vec3 w=pow(axis,vec3(3.));
	w/=max(.001,w.x+w.y+w.z);
	vec3 s=local*.19;
	vec3 grains=texture(surface,s.xz + (low ? vec2(s.y*.62,s.y*.17) : vec2(0.))).rgb;
	if(!low){
		grains=texture(surface,s.xy).rgb*w.z+grains*w.y+texture(surface,s.zy).rgb*w.x;
	}
	vec2 seam=local.xy+local.z*vec2(.63,.35);
	float patina=low ? grains.r : texture(surface,seam*vec2(.138,.052)).r;
	float tooth=low ? grains.b : texture(surface,seam*vec2(.69,.91)).r;
	vec3 coat=COLOR.rgb;
	if(fabricated){
		// QuarryMesh supplies linear colour and no edge/AO atlas.
		coat=1.055*pow(max(coat,vec3(.0001)),vec3(.416667))-.055;
	}
	float v=dot(coat,vec3(.26,.64,.1));
	float paint=smoothstep(.2,.34,v)*(1.-smoothstep(.68,.91,v));
	if(issue != 0){
		vec3 pigment=issue==1 ? vec3(.51,.28,.17) : vec3(.18,.34,.35);
		float side=sign(local.z)*(issue==1 ? 1. : -1.);
		float panel=step(.2,local.y)*smoothstep(.36,.62,patina+.062*side);
		float bare=smoothstep(.16,.29,v)*(1.-smoothstep(.59,.73,v));
		coat=mix(coat,2.7*v*pigment,(.17+panel*.63)*bare*paint);
	}
	float dist=min(edge.x,min(edge.y,edge.z));
	float width=.002+max(0.,grains.r-.41)*.028;
	float wear=1.-smoothstep(width*.4,width+max(fwidth(dist)*.61,.002),dist);
	if(fabricated)wear=smoothstep(.635,.798,tooth*.71+grains.r*.29)*.49;
	float chalk=0.;
	if(deposit>0.){
		// Enamel keeps its warm or cool identity. Leave tyres, lamps,
		// sight glass and pale ID marks out of the repaint.
		float chroma=max(coat.r,max(coat.g,coat.b))-min(coat.r,min(coat.g,coat.b));
		float warm=smoothstep(-.04,.07,coat.r-coat.b);
		vec3 enamel=mix(shop_blue,shop_red,warm);
		float masked=smoothstep(.15,.32,v)*(1.-smoothstep(.61,.82,v));
		float ratio=v/max(.09,dot(enamel,vec3(.26,.64,.1)));
		float coat_mix=mix(.29,.85,smoothstep(.018,.144,chroma));
		coat=mix(coat,enamel*clamp(ratio,.57,1.16),masked*(frozen?.70:coat_mix));
		float high=smoothstep(.27,.91,upper);
		float grain=grains.r*.4+patina*.34+tooth*.26;
		float salt=smoothstep(.49,.69,grain+.064*wear);
		chalk=deposit*mix(.16,1.,salt)*(.25+.74*high+.28*wear);
		if(frozen) chalk=deposit*(high*(.41+.68*salt)+.29*salt);
		if(brine) coat=mix(coat,vec3(.57,.27,.126),.36*wear*salt*(1.-high));
	}
	float flake=smoothstep(.58,.705,(.43*tooth+.33*patina+.24*grains.r)+.105*wear);
	if(fabricated)flake*=textile?.07:.31;
	float dust=smoothstep(.1,.79,grains.r*.74+tooth*.26);
	vec3 metal=mix(coat,vec3(.39,.188,.086),paint*flake*.78);
	metal=mix(metal,vec3(.78,.68,.52),wear*(.085+.3*paint)*(.36+tooth));
	metal=mix(metal,vec3(.69,.525,.35),clamp((.24-local.y*.097)*dust,.0,.16));
	// A single deposition pass below keeps the paint in shadow intact.
	if(fabricated){
		float grain=texture(surface,local.xz*.36+local.y*vec2(.31,.53)).g;
		float grime=1.-smoothstep(.32,.54,patina*.71+tooth*.29);
		metal*=.965+.11*grain-.124*grime;
		if(textile){
			// Cross weave fades before a thread is smaller than a pixel.
			vec2 thread=seam*92.;
			float weave=cos(thread.x)*sin(thread.y);
			metal*=1.+.083*weave*(1.-smoothstep(.38,2.9,length(fwidth(thread))));
		}
	}
	metal*=clamp(.69+grains.r*.45+tooth*.21,.65,1.28);
	float ao=fabricated ? (.9+.1*upper) : .18+shade*.94;
	// The shared world resolve takes the square root. Keep full pigment on worn steel.
	metal=pow(max(metal,vec3(.0)),vec3(1.55,1.59,1.62));
	if(fabricated){
		vec3 intact=pow(max(coat,vec3(0.)),vec3(1.54));
		metal=mix(metal,intact,textile?.43:.20);
	}
	float soot=smoothstep(.41,.67,tooth*.43+patina*.57);
	// Blackened steel in the recesses. Keep exposed seams and the
	// Board tallies light across regional paint and donor swaps.
	metal *= 1.-char_level*(.18+.27*soot)*(1.-smoothstep(.52,.84,v))*(1.-.48*wear);
	metal *= 1.-damage*(.067+.42*soot);
	float crown=smoothstep(.48,.95,upper);
	float ink=smoothstep(.08,.27,v)*(1.-smoothstep(.67,.89,v));
	if(depot_staff){
		vec3 primer=mix(vec3(.62,.57,.49),vec3(.57,.69,.65),step(coat.r,coat.b));
		metal=mix(metal*1.075,primer,ink*.27);
		float panel=smoothstep(.018,.15,max(coat.b,coat.g)-coat.r+.012);
		float rise=((local-shell_center)*shell_scale).y;
		float band=smoothstep(.04,.13,rise)*(1.-smoothstep(.23,.31,rise));
		float intact=1.-smoothstep(.51,.73,patina);
		float coverage=max(.25*panel,.72*band)*ink;
		metal=mix(metal,trade_paint*(.82+.47*v),coverage*(.32+.48*intact));
		if(topcoat) metal=mix(metal,vec3(.98,.84,.61),ink*crown*.45);
		metal=union_wear(metal,grains,patina,upper,dot(NORMAL,VIEW),1.-ao);
	}else if(deposit>0.){
		// Chalk only sun-facing tops. Keep tyres, windows and dark hoods.
		metal*=1.-ink*(.30-.16*crown);
		metal+=vec3(.066,.06,.049)*crown*ink*(.47+.51*patina);
		// Deposits gather on shoulders, upward-facing cowlings and seams.
		// Keep clean black officer paint untouched (deposit = 0).
		float ledge=smoothstep(.31,.79,upper);
		float settled=clamp(.07+.55*ledge+.34*wear-.08*soot,0.,1.);
		float bloom=ink*(.34*chalk+.27*deposit*settled)*(.21+.79*ledge);
		metal=mix(metal,fallout,min(.32,bloom));
		// Chalk collects on seams, never over the cab glass.
		metal+=vec3(.075,.07,.05)*wear*crown*ink;
	}
	ALBEDO=metal*ao;
	ROUGHNESS=clamp(.94-wear*.23-paint*.18+grains.g*.065,.53,.98);
	SPECULAR=.23+paint*.15;
	if(textile){ROUGHNESS=.98;SPECULAR=.035;}
	if(wing && abs(local.z)>.45 && local.y>1.67){
		ROUGHNESS=.99;
		SPECULAR=.025;
		ALBEDO=mix(ALBEDO,pow(max(coat,vec3(.0)),vec3(1.52))*ao*vec3(.80,.72,.59),flake*.81);
	}
	EMISSION=metal*vec3(.072,.046,.027)*ao+vec3(.055,.049,.044)*pow(1.-abs(dot(NORMAL,VIEW)),3.);
	// A strike catches the raised edges of the near shoulder. Local
	// machines and indirect hits have no incoming plane. Keep that
	// glint on the forward cab instead of lighting the whole body.
	if (strike>0.) {
		vec3 p=(local-shell_center)*shell_scale;
		float face=dot(hit_plane,vec3(local.xz,1.));
		float panel=dot(hit_plane.xy,hit_plane.xy)>0.
			? smoothstep(-.15,.4,face)
			: 1.-smoothstep(.035,.35,abs(p.x-.245));
		float shoulder=smoothstep(-.29,-.05,p.y)*(1.-smoothstep(.24,.50,p.y));
		float fleck=wear*wear*(.68+.32*tooth);
		float lift=(.013+.065*paint+.20*fleck)*panel*shoulder*ao;
		EMISSION+=vec3(1.,.55,.22)*strike*lift;
	}
}
