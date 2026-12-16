shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// A tiny refractive-looking wake inside the stack silhouette. No scene
// readback, distortion of the roadway, or full-screen fog.
uniform vec3 engine = vec3(0.);
uniform bool hot = false;
varying vec2 local;
void vertex(){
	int j = VERTEX_ID % 6;
	float h = (j >= 2 && j <= 4) ? 1.0 : 0.0;
	float u = (j == 1 || j == 2 || j == 3) ? 1.0 : -1.0;
	local=vec2(u,h);
	VERTEX.z+=h*.028*sin(5.0*engine.x);
}
void fragment(){
	float r=local.x+.23*sin(local.y*9.0-6.0*engine.x);
	float beat=.5+.5*sin(12.*engine.x);
	float pulse=hot?engine.y*(.76+.24*beat):0.;
	float flame=pulse*(1.-smoothstep(.04,.86,local.y))*(1.-smoothstep(.11,.72,abs(local.x)));
	ALBEDO=mix(vec3(.145,.123,.103),vec3(1.,.372,.082),flame);
	ALPHA=min(1.,flame+(.09+.075*beat+.46*engine.z)*(1.-local.y)*(1.-smoothstep(.12,.78,abs(r))));
}
