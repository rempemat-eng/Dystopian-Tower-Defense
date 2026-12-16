shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// A tiny refractive-looking wake inside the stack silhouette. No scene
// readback, distortion of the roadway, or full-screen fog.
uniform bool hot = false;
varying vec2 local;
void vertex(){
	int j = VERTEX_ID % 6;
	float h = (j >= 2 && j <= 4) ? 1.0 : 0.0;
	float u = (j == 1 || j == 2 || j == 3) ? 1.0 : -1.0;
	local=vec2(u,h);
	VERTEX.z+=h*.028*sin(8.0*TIME+MODEL_MATRIX[3].x);
}
void fragment(){
	float r=local.x+.23*sin(local.y*9.0-9.0*TIME);
	// A short copper cough at the lip, timed by road travel so it
	// holds still when a vehicle stops. No billboard beyond the stack.
	float pulse = hot ? smoothstep(.92,1.,sin(dot(MODEL_MATRIX[3].xz,vec2(4.87,2.39)))) : 0.;
	float flame=pulse*(1.-smoothstep(.04,.69,local.y))*(1.-smoothstep(.11,.72,abs(local.x)));
	ALBEDO=mix(vec3(.21,.155,.118),vec3(1.,.372,.082),flame);
	ALPHA=flame+.19*(1.-local.y)*(1.-smoothstep(.12,.78,abs(r)));
}
