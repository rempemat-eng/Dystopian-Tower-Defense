shader_type canvas_item;
render_mode unshaded;
// The Compatibility renderer shades linear vertex colors in its sRGB framebuffer.
// Restore the midtones, ink hard contrasts and group the small highlights.
void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	vec2 w = vec2(TEXTURE_PIXEL_SIZE.x,0.);
	vec2 h = vec2(0.,TEXTURE_PIXEL_SIZE.y);
	vec3 near_color = max(texture(TEXTURE,UV+w).rgb,texture(TEXTURE,UV+h).rgb);
	vec3 shade = pow(max(tex.rgb,vec3(.0)),vec3(.54));
	float edge = smoothstep(.35,.76,length(near_color-tex.rgb));
	vec3 hue = floor(shade*24.+.5)/24. + vec3(.05,.028,.065);
	COLOR = vec4(mix(hue,vec3(.13,.065,.13),edge*.39),tex.a);
}
