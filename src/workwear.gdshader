shader_type spatial;
render_mode cull_disabled;
#include "res://src/union_weather.gdshaderinc"
uniform bool stencil = false;
uniform sampler2D tooth : repeat_enable,filter_linear_mipmap_anisotropic;
varying vec2 grain_uv;
varying float facing;

void vertex() {
	// Use the local blank before its hinge, suspension or pan moves.
	vec3 n=abs(NORMAL);
	grain_uv=n.y>max(n.x,n.z)?VERTEX.xz:(n.x>n.z?VERTEX.zy:VERTEX.xy);
	grain_uv+=vec2(.31,.59)*dot(VERTEX,NORMAL);
	facing=NORMAL.y;
}
void fragment(){
	if(!FRONT_FACING){NORMAL=-NORMAL;}
	vec3 grain=texture(tooth,grain_uv*vec2(.53,.71)).rgb;
	float streak=texture(tooth,grain_uv*vec2(1.21,.27)).r;
	float chip=smoothstep(.59,.714,grain.r*.76+streak*.24);
	// Quarry batches store the converted linear values in the colour channel.
	vec3 enamel=COLOR.rgb;
	if(OUTPUT_IS_SRGB){enamel=1.055*pow(enamel,vec3(.4166667))-.055;}
	float paper=smoothstep(.53,.82,dot(enamel,vec3(.29,.6,.11)));
	vec3 paint=mix(enamel,vec3(.61,.41,.26),.43*chip*(1.-paper));
	if (stencil) {
		ALBEDO=paint*clamp(.82+.39*grain.r+.18*(streak-.5)+.06*facing,.68,1.18);
	} else {
		// The world resolve lifts midtones. Leave more of the original
		// linear pigment under the light than on the high-contrast sign.
		if (OUTPUT_IS_SRGB) paint=mix(paint,COLOR.rgb,.38);
		paint=union_wear(paint,grain,streak,facing,dot(NORMAL,VIEW),0.);
		ALBEDO=paint*clamp(.76+.42*grain.r+.22*(streak-.5)+.023*facing,.61,1.13);
	}
	EMISSION=vec3(.044,.041,.031)*(stencil ? 1. : .48)*pow(1.-abs(dot(NORMAL,VIEW)),3.);
	ROUGHNESS=.89-.18*chip;
	SPECULAR=.19;
}
