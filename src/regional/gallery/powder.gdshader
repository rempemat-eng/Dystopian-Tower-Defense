shader_type spatial;
render_mode cull_disabled, unshaded;
uniform vec4 axle[45];
uniform vec4 shell;
uniform float crush = 0.;
void vertex(){
	// Match the visible enamel's two panel dents before suspension travel.
	if(crush>=.28){
		vec3 p=(VERTEX-shell.xyz)*shell.w;
		float d=1.-smoothstep(.02,.19,length(p.xy*vec2(1.5,1.)-vec2(.22,.075)));
		VERTEX.z-=p.z*d*.22*smoothstep(.22,.37,abs(p.z))/shell.w;
	}
	int k=3*int(UV.x+.5);
	vec4 v=vec4(VERTEX,1.);
	VERTEX=vec3(dot(axle[k],v),dot(axle[k+1],v),dot(axle[k+2],v));
}
