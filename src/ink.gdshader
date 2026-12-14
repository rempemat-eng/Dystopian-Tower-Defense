shader_type canvas_item;
render_mode unshaded;
// Work in physical texels. A snapped grid textures the paint only. Never
// offset the lookup with time, interpolate a silhouette or downsample text.
uniform int detail = 2;
uniform float dusk : hint_range(0.,1.) = 0.;

void fragment() {
	vec2 px = floor(UV / TEXTURE_PIXEL_SIZE);
	vec2 at = (px + .5) * TEXTURE_PIXEL_SIZE;
	vec4 tex = texture(TEXTURE, at);
	vec3 light = sqrt(max(tex.rgb, vec3(0.)));
	vec3 shade = light * (.85 + .15 * light);
	float value = dot(shade,vec3(.24,.64,.12));
	// Integer-sized flecks at 1x, 2x and 3x. Edges always use full resolution.
	float cell = max(1.,round(1./(1280.*TEXTURE_PIXEL_SIZE.x)));
	vec2 paper = floor(px / cell);
	float tooth = mod(paper.x + paper.y,2.)*.24-.12;
	vec3 hue = floor(shade*32.+.5+tooth)/32.;
	vec3 ink = vec3(.076,.048,.115);
	hue = mix(hue*vec3(.99,.976,.964)+vec3(.043,.016,.015),
		ink+hue*vec3(.89,.86,.92),.90-smoothstep(.18,.87,value)*.88);
	hue = (hue - .46)*1.085+.46;
	if (detail > 0) {
		// Ink only the darker side of a change in light. Avoid doubled edges.
		vec3 across = texture(TEXTURE, at+vec2(TEXTURE_PIXEL_SIZE.x,0.)).rgb;
		vec3 below = texture(TEXTURE, at+vec2(0.,TEXTURE_PIXEL_SIZE.y)).rgb;
		vec3 delta = max(max(across,below)-tex.rgb,vec3(0.));
		hue=mix(hue,ink,smoothstep(.16,.67,length(delta))*.51);
	}
	vec2 p = UV-.5;
	hue *= 1.016-dot(p,p)*.22;
	COLOR=vec4(mix(hue,hue*vec3(.94,.79,.76)+vec3(.05,.01,.035),dusk),tex.a);
}
