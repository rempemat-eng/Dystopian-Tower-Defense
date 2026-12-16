shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// A tiny refractive-looking wake inside the stack silhouette. No scene
// readback, distortion of the roadway, or full-screen fog.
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
	ALBEDO=vec3(.21,.155,.118);
	ALPHA=.19*(1.-local.y)*(1.-smoothstep(.12,.78,abs(r)));
}
