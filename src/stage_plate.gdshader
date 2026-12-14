shader_type spatial;
render_mode unshaded, cull_disabled;

uniform sampler2D paint : source_color, filter_nearest, repeat_disable;
uniform sampler2D relief : filter_nearest, repeat_disable;

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

void fragment() {
	ALBEDO = texture(paint, SCREEN_UV).rgb;
	// Restore depth, so lamps, animated ocean, buried Augers and trains
	// behind the bridge all pass the same depth test as the live surface.
	vec3 rgb = texture(relief, SCREEN_UV).rgb;
	vec3 digits = max(round((rgb * 255.0 - 32.0) / 3.0), vec3(0.0));
	DEPTH = dot(digits, vec3(4096.0, 64.0, 1.0)) / 262143.0;
}
