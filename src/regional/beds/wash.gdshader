shader_type spatial;
render_mode unshaded, cull_disabled;
// Fixed water surfaces, including a reserve strip inside each drain.
// The two aprons change from damp concrete to a foaming spill independently.
uniform float clock;
uniform vec2 overflow;
varying vec2 plan;
void vertex(){plan=VERTEX.xz;}
void fragment(){
	vec2 p=plan;
	bool channel=p.x>10.;
	bool discharge=!channel && abs(p.y)>5.;
	float surge=(p.y>0.)?overflow.y:overflow.x;
	float t=clock*(channel?.92:.34);
	float course=channel?p.y:p.x;
	float depth=channel?p.x:p.y;
	float swell=sin(course*.59+depth*1.35-t+.8*sin(depth*.86-course*.37-t*.44));
	float warp=sin(p.x*2.14-p.y*4.19+t*1.19)+.57*sin(p.y*8.42-t*2.8+swell*2.92);
	float wake=sin(p.y*17.35+warp*2.48+.78*sin(p.x*9.7-p.y*5.+t)+swell*2.69-t*3.6);
	float scatter=sin(p.y*52.+5.*warp+t*3.2+2.*sin(p.x*3.48+p.y*3.51));
	float ripple=.46+.12*swell+.036*warp+.017*scatter+.07*wake;
	vec3 deep=vec3(.104,.205,.188);
	vec3 pale=vec3(.284,.44,.401);
	if(p.x< -8.7){
		deep=vec3(.182,.189,.109);
		pale=vec3(.413,.415,.232);
	}
	float glint=smoothstep(.91,1.04,wake+.17*scatter)*smoothstep(.46,.77,ripple);
	vec3 wet=mix(deep,pale,ripple)+glint*vec3(.19,.186,.138);
	if(!channel && !discharge){
		float d=min(4.06-abs(p.y),3.91-abs(p.x-(p.x< -8.7?-13.11:-4.3)));
		wet*=.72+.28*smoothstep(0.,.59,d+.013*warp);
	}
	if(channel)wet*=.88+.12*smoothstep(.96,2.08,abs(p.y));
	if(discharge){
		float foam=sin(p.x*2.83-clock*3.+warp*1.21+p.y*7.);
		float froth=smoothstep(.44,1.,.41*foam+.23*scatter+.55*wake+.28*swell);
		vec3 water=mix(vec3(.18,.36,.314),vec3(.76,.8,.71),froth+.1*(1.+swell));
		wet=mix(vec3(.194,.193,.159)+warp*.023,water,smoothstep(0.,.7,surge));
	}
	ALBEDO=wet;
}
