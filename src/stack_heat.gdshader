shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// Local exhaust jet above the pipe lip, extended under load. No scene
// readback, distortion of the roadway, or full-screen fog.
uniform vec3 engine = vec3(0.);
uniform bool hot = false;
varying vec2 local;
void vertex(){
	int j = VERTEX_ID % 6;
	float h = (j >= 2 && j <= 4) ? 1.0 : 0.0;
	float u = (j == 1 || j == 2 || j == 3) ? 1.0 : -1.0;
	local=vec2(u,h);
	float load=hot?smoothstep(.03,.72,engine.y):0.;
	// Crossed strips share their lower seam at the stack lip. Widen
	// in the horizontal plane at the tip, keeping the idle wake narrow.
	float spread=load*u*(.016+.109*h);
	VERTEX.x+=h*load*(-.241+.034*sin(engine.x*9.));
	VERTEX.y+=h*load*(.319+.051*cos(engine.x*13.));
	if (VERTEX_ID % 12 < 6) VERTEX.x+=spread;
	else VERTEX.z+=spread;
	VERTEX.z+=h*.028*sin(5.0*engine.x);
}
void fragment(){
	float r=local.x+.23*sin(local.y*9.0-6.0*engine.x);
	float beat=.5+.5*sin(12.*engine.x);
	float pulse=hot?smoothstep(.03,.7,engine.y)*(.94+.06*beat):0.;
	float flame=pulse*(1.-smoothstep(.4,1.,local.y))*(1.-smoothstep(.33,.97-.25*local.y,abs(r)));
	ALBEDO=mix(vec3(.145,.123,.103),mix(vec3(1.,.21,.032),vec3(1.,.88,.37),flame*flame),flame);
	ALPHA=min(1.,flame+(.09+.075*beat+.46*engine.z)*(1.-local.y)*(1.-smoothstep(.12,.78,abs(r))));
}
