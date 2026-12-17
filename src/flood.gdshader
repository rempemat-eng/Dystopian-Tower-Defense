shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;
// UV.x is signed distance from the road centre in metres. UV.y opens
// the banks on solid ground. All movement follows the simulation.
uniform vec2 hub;
uniform vec2 outlet;
uniform float clock;
uniform float radius;
uniform float opacity;
uniform float drain;
uniform vec4 hulls[12];
uniform int boats;
varying vec2 p;

float hash(vec2 q) {
	vec3 h=fract(vec3(q.xyx)*vec3(.1031,.1030,.0973));
	h+=dot(h,h.yzx+33.33);
	return fract((h.x+h.y)*h.z);
}
float field(vec2 q){
	vec2 a=floor(q);
	vec2 b=fract(q);
	b=b*b*(3.-2.*b);
	return mix(mix(hash(a),hash(a+vec2(1,0)),b.x),
		mix(hash(a+vec2(0,1)),hash(a+vec2(1)),b.x),b.y);
}

void vertex(){
	p=VERTEX.xz;
}

void fragment(){
	float gap=length(p-hub);
	float dst=length(p-outlet);
	float drift=field(4.*p)+.37*field(13.*p);
	float reach=mix(.25,radius+1.55,smoothstep(0.,.48,clock));
	// Shallow lobes follow fixed hollows on the verge. Keep the outer
	// fade inside the strip so the edge never reveals a straight cut.
	float bank=1.22+.38*(field(1.65*p)-.5)+.18*(drift-.68)-.31*drain;
	float edge=mix(.91,bank,UV.y);
	float shore=min(min(radius-gap-.09*drain,reach-dst)+.21*(drift-.77),edge-abs(UV.x));
	float coverage=smoothstep(-.14,.16,shore);
	if(coverage<.002){discard;}
	float time=clock*1.6;
	float current=field(p*vec2(2.4,11.)+vec2(time,-time*1.3));
	float ring=sin(22.*dst-time*7.+1.8*current);
	float grit=field(p*vec2(8.,38.)-time);
	float ripple=.42*current+.16*grit+.07*ring+.35*field(p*vec2(1.6,4.7)+vec2(0,-.42*time));
	float sky=smoothstep(.25,.75,ripple);
	float wake=0.;
	float dark=0.;
	for(int i=0;i<12;i++){
		if(i>=boats){break;}
		vec4 car=hulls[i];
		float half_length=max(.23,length(car.zw));
		vec2 fwd=normalize(car.zw);
		vec2 ray=p-car.xy;
		float back=-dot(fwd,ray);
		float side=abs(dot(vec2(-fwd.y,fwd.x),ray));
		float delta=side-(.12+.19*half_length+.28*(back+.34*half_length));
		wake=max(wake,(1.-smoothstep(.02,.17,abs(delta+.08*ring)))*smoothstep(-.45,.12,back)*(1.-smoothstep(.3,1.5,back)));
		// A compressed, ripple-broken reflection below the sill.
		vec2 v=ray-vec2(.0,.22+.31*current);
		vec2 uv=vec2(dot(fwd,v)/half_length,dot(fwd.yx*vec2(-1,1),v)/(.14+.26*half_length));
		dark=max(dark,1.-smoothstep(.66,1.34,length(uv)+.45*(grit-.5)));
	}
	float depth=smoothstep(-.06,.29,shore);
	float froth=clamp((1.-smoothstep(.14,.72,dst))*1.36+.65*wake,0.,1.);
	vec3 water=mix(vec3(.064,.102,.115),vec3(.279,.377,.403),sky);
	water=mix(vec3(.105,.108,.094),water,depth);
	water*=1.-.69*dark;
	water=mix(water,vec3(.73,.795,.77),max(depth*smoothstep(.69,.82,ripple),froth*(.37+.7*grit)));
	ALBEDO=water;
	ALPHA=coverage*opacity*(.54+.18*sky+.14*froth);
}
