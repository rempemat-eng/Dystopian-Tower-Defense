shader_type canvas_item;
render_mode unshaded;
// Sample the physical pixel once, without moving the art or the camera.
// The dither belongs to the enamel. Keep the silhouette at native resolution.
uniform int detail = 2;
uniform float dusk : hint_range(0.,1.) = 0.;

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	vec3 light = sqrt(max(tex.rgb,vec3(0.)));
	float y = dot(light,vec3(.26,.63,.11));
	vec3 paint = mix(vec3(y), light, .67);
	// Blue-black iron in shade, warm sun on the exposed faces.
	paint = paint * (vec3(.77,.79,.80)+paint*vec3(.28,.23,.16));
	paint += vec3(.014,.026,.032) - .042;
	float cell = max(1.,round(1./(1280.*TEXTURE_PIXEL_SIZE.x)));
	vec2 grid = floor(UV/(TEXTURE_PIXEL_SIZE*cell));
	float tooth = mod(grid.x + grid.y,2.)*.25-.125;
	vec3 hue = floor(paint*40.+.5+tooth)/40.;
	if (detail > 0) {
		// Ink the dark side only. No diffusion or lower-resolution pass.
		vec3 across = texture(TEXTURE,UV+vec2(TEXTURE_PIXEL_SIZE.x,0.)).rgb;
		vec3 below = texture(TEXTURE,UV+vec2(0.,TEXTURE_PIXEL_SIZE.y)).rgb;
		vec3 d = max(max(across,below)-tex.rgb,vec3(0.));
		hue = mix(hue,vec3(.055,.067,.073),smoothstep(.012,.31,dot(d,d))*.58);
	}
	vec2 p = UV-.5;
	hue *= 1.013-dot(p,p)*.18;
	COLOR=vec4(mix(hue,hue*vec3(.94,.79,.76)+vec3(.05,.01,.035),dusk),tex.a);
}
