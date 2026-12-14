shader_type canvas_item;
render_mode unshaded;
// Keep the native 720-line grid. A half-step of ordered dither breaks up
// shade bands without temporal noise, and a one-texel edge darkens silhouettes.
uniform float dusk : hint_range(0.,1.) = 0.;
void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	vec2 pixel = floor(UV / TEXTURE_PIXEL_SIZE);
	vec2 w = vec2(TEXTURE_PIXEL_SIZE.x,0.);
	vec2 h = vec2(0.,TEXTURE_PIXEL_SIZE.y);
	vec3 near_color = max(texture(TEXTURE,UV+w).rgb,texture(TEXTURE,UV+h).rgb);
	float edge = smoothstep(.26,.82,length(near_color-tex.rgb));
	vec3 shade = pow(max(tex.rgb,vec3(.0)),vec3(.545));
	float value = dot(shade,vec3(.24,.64,.12));
	float tooth = mod(pixel.x+pixel.y,2.)*.36-.18;
	vec3 hue = floor(shade*27.+.5+tooth)/27.;
	vec3 ink = vec3(.119,.067,.153);
	hue = mix(hue*vec3(.98,.973,.96)+vec3(.049,.017,.016),
		ink + hue * vec3(.84,.79,.88), .91-smoothstep(.18,.87,value)*.88);
	hue = mix(hue,ink,edge*.39);
	vec2 p = UV-.5;
	hue *= 1.02-dot(p,p)*.36;
	hue = mix(hue, hue * vec3(.94,.79,.76) + vec3(.05,.01,.035), dusk);
	COLOR = vec4(hue,tex.a);
}
