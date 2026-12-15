shader_type spatial;
render_mode cull_disabled, unshaded, blend_mix, depth_draw_never, shadows_disabled;
uniform sampler2D fleck : repeat_enable,filter_linear_mipmap;
uniform float wind = 0.0;
uniform float gain = 0.55;
uniform float curl = 0.0;
uniform bool soot = false;
void vertex(){
	// The draft blows west. The bottom edge stays attached to the pipe.
	VERTEX.x += UV.y*(.38+.104*sin(wind*1.72+curl));
}
void fragment(){
	vec2 p=UV;
	vec2 eddy=texture(fleck,p*.18+vec2(.026,-.036)*wind+curl).rg-.5;
	float gust=.042*sin(5.*p.y+wind*1.3+curl)+.11*eddy.x;
	float width=mix(.073,.461,sqrt(p.y));
	float core=abs(p.x-.5+gust*p.y);
	float falloff=1.-smoothstep(.05,.98,core/width);
	float pulse=texture(fleck,p*vec2(.061,.144)+eddy*.112+vec2(.012,-.066)*wind+curl).g;
	float tail=1.-smoothstep(.15,1.,p.y);
	float alpha=clamp(.435+1.133*(pulse-.451)+eddy.x*.169,.0,.96);
	ALBEDO=soot?vec3(.397,.409,.413):vec3(.841,.841,.789);
	ALPHA=gain*falloff*tail*alpha*smoothstep(.0,.13,p.y);
}
