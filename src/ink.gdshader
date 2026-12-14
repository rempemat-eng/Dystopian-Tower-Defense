shader_type canvas_item;
render_mode unshaded;
// Native panel pixels. No posterization, dither, sharpening halo or blur.
uniform int detail = 2;
uniform float dusk : hint_range(0.,1.) = 0.;

void fragment() {
	vec4 sample_px = texture(TEXTURE, UV);
	vec3 lit = sqrt(max(sample_px.rgb,vec3(0.)));
	float k = dot(lit,vec3(.26,.63,.11));
	vec3 paint = mix(vec3(k), lit, .66);
	paint = paint * (vec3(.79,.81,.85)+paint*vec3(.26,.23,.15));
	paint += vec3(-.018,-.011,-.003);
	vec2 p = UV-.5;
	float falloff = detail == 0 ? .13 : .16;
	paint *= 1.013-dot(p,p)*falloff;
	COLOR = vec4(mix(paint,paint*vec3(.94,.79,.76)+vec3(.05,.01,.035),dusk),sample_px.a);
}
