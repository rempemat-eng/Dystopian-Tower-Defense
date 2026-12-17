shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float clock;
varying vec2 tile;
void vertex(){tile=VERTEX.xz;}
void fragment(){
	vec2 p=tile;
	float breeze=clock*.51;
	float cover=exp(-.17*length((p-vec2(-11.5,.1))*vec2(.74,1.5)));
	p.y+=.17*sin(p.x*1.313+sin(p.y*.76-breeze*.17))+.068*cos(3.*p.x+.61*p.y);
	p.x+=.09*cos(p.y*2.44-breeze*.31);
	float swell=sin(p.x*.993+2.7*p.y-breeze+sin(p.y*1.1+sin(p.x*3.1-p.y*.6)));
	float chop=sin(p.y*15.51+p.x*1.05-breeze*2.7+swell*3.2+.63*cos(p.x*3.-p.y*6.99));
	float lee=cos(1.52*p.x-.21*p.y+sin(p.y*1.77)-breeze*.5);
	float rip=sin(p.y*33.+1.4*p.x+swell*5.+sin(7.*p.x-p.y*1.7)*3.+chop*1.43-breeze*5.);
	float fill=clamp(.325+.098*lee+.117*swell+.089*chop+.06*rip+.26*smoothstep(.851,.993,chop+.16*rip+.071*lee),0.,1.);
	vec3 sea=mix(vec3(.065,.162,.172),vec3(.264,.394,.38),fill*(1.-cover*.56));
	float spec=smoothstep(.983,1.,chop)*smoothstep(.2,.8,swell+.43*rip);
	ALBEDO=mix(sea,vec3(.84,.82,.75),spec*.29);
}
