shader_type spatial;
render_mode unshaded, cull_disabled;

// A sheltered reach. Each wavelet follows the current across the mouth,
// loses definition under the lift and leaves an interrupted line on the wall.
uniform vec4 deep;
uniform vec4 crest;
uniform vec4 foam_colour;
uniform float clock;
varying vec2 tile;

void vertex() {
	tile=VERTEX.xz;
}

float plate(vec2 p,vec2 c,vec2 r) {
	vec2 d=abs(p-c)-r;
	return length(max(d,0.))+min(0.,max(d.x,d.y));
}

void fragment() {
	vec2 p=tile;
	vec2 s=p-vec2(-15.53,8.21);
	float bow=smoothstep(4.7,9.5,s.x);
	float stern=smoothstep(6.7,9.2,-s.x);
	float hull=plate(s,vec2(.15,0),vec2(9.26,1.93-1.54*bow-.84*stern));
	float wall=min(plate(p,vec2(0,-14.5),vec2(35.,15.)),
		min(plate(p,vec2(13.45,-8.47),vec2(21.6,14.)),plate(p,vec2(-1.725,6.),vec2(1.795,4.43))));
	wall=min(wall,min(plate(p,vec2(17.,-3.08),vec2(17.,10.)),plate(p,vec2(26.,5.15),vec2(10.38,3.))));
	float gap=min(hull,wall);
	float breeze=clock*.56;
	float swell=sin(p.x*.993+2.7*p.y-breeze+sin(p.y*1.1+sin(p.x*3.1-p.y*.6)));
	float chop=sin(p.y*15.51+p.x*1.05-breeze*2.7+swell*3.2+.63*cos(p.x*3.-p.y*6.99));
	float lee=cos(1.52*p.x-.21*p.y+sin(p.y*1.77)-breeze*.5);
	float rip=sin(p.y*33.+1.4*p.x+swell*5.+sin(7.*p.x-p.y*1.7)*3.+chop*1.43-breeze*5.);
	float fill=clamp(.325+.098*lee+.117*swell+.089*chop+.06*rip+.26*smoothstep(.851,.993,chop+.16*rip+.071*lee),0.,1.);
	float under=plate(p,vec2(-20.,2.15),vec2(12.,1.4));
	vec3 sea=mix(deep.rgb,crest.rgb,fill)*(.67+.33*smoothstep(-.4,.51,under));
	sea*=.52+.48*smoothstep(.01,.98,gap);
	float lather=1.-smoothstep(.0,.51,abs(gap-.09-.098*lee-.083*swell));
	float spec=smoothstep(.983,1.,chop)*smoothstep(.2,.8,swell+.43*rip);
	float foam=max(.45*spec,lather*smoothstep(-.47,1.18,rip+lee*.36+chop*.89)*.78);
	ALBEDO=mix(sea,foam_colour.rgb,foam);
}
