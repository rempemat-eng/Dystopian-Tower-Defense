shader_type canvas_item;
render_mode unshaded;
// Keep the native 720-line grid. A half-step of ordered dither breaks up
// shade bands without temporal noise, and a one-texel edge darkens silhouettes.
uniform float dusk : hint_range(0.,1.) = 0.;
uniform float heat_time = 0.;
uniform int detail = 2;

// Use the simulation clock so pausing freezes the effect. A thin shimmer
// only rises above the boiler, the pipeline and two sun-baked shoulders.
float hot_air(vec2 point, vec2 center, vec2 size) {
	vec2 offset = (point - center) / size;
	return 1.0 - smoothstep(.04, 1.0, dot(offset,offset));
}

void fragment() {
	vec2 sample_uv = UV;
	if (detail == 2 && heat_time > 0.0) {
		float heat = hot_air(UV, vec2(.50,.119), vec2(.065,.091))
		           + hot_air(UV, vec2(.825,.769), vec2(.162,.076))
		           + hot_air(UV, vec2(.125,.137), vec2(.133,.068))
		           + hot_air(UV, vec2(.463,.386), vec2(.095,.064));
		if (heat > .15) {
			float front = sin(UV.y * 211. + UV.x * 27. + heat_time * 3.5);
			float gust = sin(UV.x * 114. - UV.y * 608. - heat_time * 4.6);
			sample_uv.x += TEXTURE_PIXEL_SIZE.x * heat * (.94 * front + .43 * gust);
		}
	}
	vec4 tex = texture(TEXTURE, sample_uv);
	vec2 pixel = floor(UV / TEXTURE_PIXEL_SIZE);
	vec2 w = vec2(TEXTURE_PIXEL_SIZE.x,0.);
	vec2 h = vec2(0.,TEXTURE_PIXEL_SIZE.y);
	// Preserve the same paint on the low-cost single-sample path.
	float edge = 0.;
	if (detail > 0) {
		vec3 near_color = max(texture(TEXTURE,sample_uv+w).rgb,texture(TEXTURE,sample_uv+h).rgb);
		edge = smoothstep(.26,.82,length(near_color-tex.rgb));
	}
	vec3 root = sqrt(max(tex.rgb,vec3(0.)));
	vec3 shade = root * (.85 + .15 * root);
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
