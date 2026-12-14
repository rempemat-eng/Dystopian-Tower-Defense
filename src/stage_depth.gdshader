shader_type spatial;
render_mode unshaded, cull_disabled;

// Orthographic depth is linear. Use only middle tones and three codes
// per step, allowing a one-code rounding error in each colour channel.
void fragment() {
	float z = floor(FRAGCOORD.z * 262143.0 + 0.5);
	vec3 digits = mod(floor(z / vec3(4096.0, 64.0, 1.0)), 64.0);
	ALBEDO = (32.0 + digits * 3.0) / 255.0;
}
