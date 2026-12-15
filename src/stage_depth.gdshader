shader_type spatial;
render_mode unshaded, cull_disabled;

// Orthographic depth is linear. Encode in 60..249, above the sRGB
// approximation error near black. Allow one code of rounding per channel.
void fragment() {
	float z = floor(FRAGCOORD.z * 262143.0 + 0.5);
	vec3 digits = mod(floor(z / vec3(4096.0, 64.0, 1.0)), 64.0);
	ALBEDO = (60.0 + digits * 3.0) / 255.0;
}
