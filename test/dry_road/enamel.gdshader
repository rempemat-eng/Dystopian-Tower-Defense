shader_type spatial;
render_mode cull_disabled,specular_schlick_ggx;
uniform sampler2D surface : repeat_enable,filter_linear_mipmap_anisotropic;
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
	vec3 grains=texture(surface,s.xy).rgb*w.z+texture(surface,s.xz).rgb*w.y+texture(surface,s.zy).rgb*w.x;
	vec2 seam=local.xy+local.z*vec2(.63,.35);
	float patina=texture(surface,seam*vec2(.138,.052)).r;
	float tooth=texture(surface,seam*vec2(.69,.91)).r;
	vec3 coat=COLOR.rgb;
	float v=dot(coat,vec3(.26,.64,.1));
	float paint=smoothstep(.2,.34,v)*(1.-smoothstep(.68,.91,v));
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
	ALBEDO=metal*ao;
	ROUGHNESS=clamp(.94-wear*.23-paint*.18+grains.g*.065,.53,.98);
	SPECULAR=.23+paint*.15;
	EMISSION=metal*vec3(.072,.046,.027)*ao;
}
