shader_type spatial;
render_mode cull_disabled,specular_schlick_ggx;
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
varying vec3 local;
varying vec3 axis;
varying vec3 edge;
varying float shade;
void vertex(){
	local=VERTEX;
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
	float flake=smoothstep(.58,.705,(.43*tooth+.33*patina+.24*grains.r)+.105*wear);
	float dust=smoothstep(.1,.79,grains.r*.74+tooth*.26);
	vec3 metal=mix(coat,vec3(.39,.188,.086),paint*flake*.78);
	metal=mix(metal,vec3(.78,.68,.52),wear*(.085+.3*paint)*(.36+tooth));
	metal=mix(metal,vec3(.69,.525,.35),clamp((.24-local.y*.097)*dust,.0,.16));
	metal*=clamp(.69+grains.r*.45+tooth*.21,.65,1.28);
	float ao=.18+shade*.94;
	// The shared world resolve takes the square root. Keep full pigment on worn steel.
	metal=pow(max(metal,vec3(.0)),vec3(1.55,1.59,1.62));
	float soot=smoothstep(.41,.67,tooth*.43+patina*.57);
	// Blackened steel in the recesses. Keep exposed seams and the
	// Board tallies light across regional paint and donor swaps.
	metal *= 1.-char_level*(.18+.27*soot)*(1.-smoothstep(.52,.84,v))*(1.-.48*wear);
	metal *= 1.-damage*(.067+.42*soot);
	ALBEDO=metal*ao;
	ROUGHNESS=clamp(.94-wear*.23-paint*.18+grains.g*.065,.53,.98);
	SPECULAR=.23+paint*.15;
	if(wing && abs(local.z)>.45 && local.y>1.67){
		ROUGHNESS=.99;
		SPECULAR=.025;
		ALBEDO=mix(ALBEDO,pow(max(coat,vec3(.0)),vec3(1.52))*ao*vec3(.80,.72,.59),flake*.81);
	}
	EMISSION=metal*vec3(.072,.046,.027)*ao;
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
