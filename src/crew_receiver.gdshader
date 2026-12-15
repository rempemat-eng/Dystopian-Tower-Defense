shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;

uniform sampler2D footprint : filter_linear, repeat_disable;
uniform sampler2D surface : hint_depth_texture, filter_nearest, repeat_disable;
uniform float span;
uniform vec2 center;
uniform float cast_strength;
varying vec3 origin;
varying vec3 local_x;
varying vec3 local_z;
void vertex() {
	origin = MODEL_MATRIX[3].xyz;
	// The receiver travels and scales with its crew, independent of zoom.
	local_x = MODEL_MATRIX[0].xyz / dot(MODEL_MATRIX[0].xyz, MODEL_MATRIX[0].xyz);
	local_z = MODEL_MATRIX[2].xyz / dot(MODEL_MATRIX[2].xyz, MODEL_MATRIX[2].xyz);
}
void fragment() {
	// Reconstruct the actual opaque surface, including cached terrain.
	// Reject vertical scenery, lowered pans, voids and elevated crossings.
	float depth = texture(surface, SCREEN_UV).r;
	vec4 point = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2. - 1., mix(CLIP_SPACE_FAR, 1., depth), 1.);
	vec3 d = (INV_VIEW_MATRIX * vec4(point.xyz / point.w, 1.)).xyz - origin;
	if (d.y < -.20 || d.y > .09) { discard; }
	vec2 uv = .5 + vec2(dot(d,local_x),dot(d,local_z)) / span;
	vec3 core = texture(footprint, uv).rgb;
	// Fingers and struts remain tight at their feet. A second ring of
	// taps softens elevated shapes only, never the terrain or the model.
	float reach = smoothstep(.45, 2.1, length((uv - .5) * span + center));
	float r = (.018 + .036 * reach) / span;
	vec2 x = vec2(.43,.17)*r;
	vec2 y = vec2(-x.y,x.x);
	vec2 a = vec2(.38,.81)*r;
	vec2 b = vec2(-a.y,a.x);
	vec2 c = vec2(.78,.19)*r;
	vec2 e = vec2(-c.y,c.x);
	vec2 ink = core.rg * .144;
	ink += (texture(footprint,uv+x).rg + texture(footprint,uv-x).rg +
			texture(footprint,uv+y).rg + texture(footprint,uv-y).rg) * .118;
	ink += (texture(footprint,uv+a).rg + texture(footprint,uv-a).rg +
			texture(footprint,uv+b).rg + texture(footprint,uv-b).rg +
			texture(footprint,uv+c).rg + texture(footprint,uv-c).rg +
			texture(footprint,uv+e).rg + texture(footprint,uv-e).rg) * .048;
	float contact = max(ink.g, core.g * .8);
	float darkness = ink.r * cast_strength + contact * (.76 - cast_strength);
	ALBEDO = vec3(.008, .009, .013);
	ALPHA = darkness * smoothstep(-.20,-.135,d.y);
}
