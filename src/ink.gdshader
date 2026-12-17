shader_type canvas_item;
render_mode unshaded;
// Native panel pixels. No posterization, dither, sharpening halo or blur.
uniform int detail = 2;
#include "res://src/print_finish.gdshaderinc"
uniform float dusk : hint_range(0.,1.) = 0.;

void fragment() {
	vec4 sample_px = texture(TEXTURE, UV);
	vec3 lit = sqrt(max(sample_px.rgb,vec3(0.)));
	float k = dot(lit,vec3(.26,.63,.11));
	// Keep the muted sand and smoke grade. Preserve the richer
	// pigments of enamel swatches using only this native sample.
	float spread = max(lit.r,max(lit.g,lit.b))-min(lit.r,min(lit.g,lit.b));
	vec3 paint = mix(vec3(k),lit,.66+.26*smoothstep(.16,.42,spread));
	paint = paint * (vec3(.79,.81,.85)+paint*vec3(.26,.23,.15));
	paint += vec3(-.018,-.011,-.003);
	vec2 p = UV-.5;
	float falloff = detail == 0 ? .13 : .16;
	paint *= 1.013-dot(p,p)*falloff;
	paint = mix(paint,paint*vec3(.94,.79,.76)+vec3(.05,.01,.035),dusk);
	// Ten percent more chroma at constant display luma, after the grade.
	// Neutral steel, shadow values and the separate HUD remain unchanged.
	float y = dot(paint, vec3(.2126,.7152,.0722));
	COLOR = vec4(finish_print(vec3(y) + (paint-vec3(y))*1.10), sample_px.a);
}
