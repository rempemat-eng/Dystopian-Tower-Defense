shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, fog_disabled;

// The paired gores and pusher keel cast a single soft silhouette. Trace
// from the current opaque surface, so the wing can cross a ramp, roof or
// brine pan without a floating patch at the height of the road.
uniform sampler2D surface : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec2 slope;
varying vec3 pivot;
varying mat3 to_local;
varying vec3 ray;
varying float elevation;

void vertex() {
	pivot = MODELVIEW_MATRIX[3].xyz;
	to_local = inverse(mat3(MODELVIEW_MATRIX));
	vec3 incoming = mat3(VIEW_MATRIX) * vec3(slope.x, -1., slope.y);
	ray = to_local * incoming;
	elevation = MODEL_MATRIX[3].y;
	// Only rasterise the swept bounds, including the lowered salt pans.
	vec2 sweep = incoming.xy * (elevation + 1.9);
	vec2 radius = abs(MODELVIEW_MATRIX[0].xy) * .78 + abs(MODELVIEW_MATRIX[2].xy) * 1.53
			+ abs(MODELVIEW_MATRIX[1].xy) * .97 + vec2(.34);
	vec3 p = pivot;
	p.xy += .5 * sweep + VERTEX.xy * (2. * radius + abs(sweep));
	POSITION = PROJECTION_MATRIX * vec4(p, 1.);
}

void fragment() {
	float depth = texture(surface, SCREEN_UV).r;
	vec4 clip = vec4(SCREEN_UV * 2. - 1., mix(CLIP_SPACE_FAR, 1., depth), 1.);
	vec4 view = INV_PROJECTION_MATRIX * clip;
	vec3 point = view.xyz / view.w;
	float below = elevation - (INV_VIEW_MATRIX * vec4(point, 1.)).y;
	if (below < .008 || below > elevation + 1.85) { discard; }
	vec3 p = to_local * (point - pivot);
	// Trace to the central spar, then account for the fall to each tip.
	vec2 run = ray.xz / -ray.y;
	vec2 wing = p.xz - run * (.769 - p.y);
	wing += .114 * abs(wing.y) * run;
	float z = abs(wing.y);
	float delta = max(z - 1.39, max(.82 * (wing.x + .713 * z - .65),
			.93 * (-wing.x - .391 * z - .114)));
	vec2 pod = p.xz - run * (.28 - p.y);
	float keel = length(vec2(max(abs(pod.x + .09) - .28, 0.), pod.y)) - .128;
	float edge = .024 + .018 * below;
	float shade = 1. - smoothstep(-edge, edge, min(delta, keel));
	ALBEDO = vec3(.012, .011, .018);
	ALPHA = shade * mix(.59, .43, smoothstep(.1, 5., below));
}
