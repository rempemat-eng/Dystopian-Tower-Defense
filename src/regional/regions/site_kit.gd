extends "res://src/sight_glass.gd"
## The proving grounds share the shop drawings for gauges and enamel plates.

# Rotate the service gate with the ladder. The stiles sit on the real
# chord at their separation, not at the tangent to the centre of the
# vessel. Short shoes land on the shell below each hoop.
const HALF_STEP:=.171
const CLIMB_CLEAR:=.109
const WALK_RISE:=.392
const DIESEL_FACE:=.94
const OIL_FACE:=.65
static func stile(r:float,angle:float,side:float)->Vector3:
	var n:=X.rotated(Y,-angle)
	return n*(sqrt(r*r-HALF_STEP*HALF_STEP)+CLIMB_CLEAR)+n.cross(Y)*side*HALF_STEP

static func tank_access(b:B,o:Vector3,r:float,h:float,angle:float,seat:float,metal:Color):
	var axis:=X.rotated(Y,-angle)
	var rim:=r-.026
	var gap:=asin(HALF_STEP/rim)
	var span:=TAU-2.*gap
	var crown:=o+Y*h
	for j in 27:
		var a:=crown+axis.rotated(Y,gap+span*j/27.)*rim
		var end:=crown+axis.rotated(Y,gap+span*(j+1)/27.)*rim
		if j%2==0:b.pipe(a-Y*.056,a+Y*WALK_RISE,.018,metal,7)
		if j==26:b.pipe(end-Y*.056,end+Y*WALK_RISE,.018,metal,7)
		for rise:float in [.186,WALK_RISE]:
			b.pipe(a+Y*rise,end+Y*rise,.014,SEAT if rise<.3 else metal,6)
	for side:float in [-1.,1.]:
		var toe:=o+stile(r,angle,side)
		var radial:=(toe-o).normalized()
		b.pipe(toe+Y*(seat-.022),toe+Y*(h+WALK_RISE+.016),.021,metal,8)
		b.pipe(toe+Y*seat,toe+Y*(seat+.027),.035,IRON,8)
		for y:float in [.335,h*.39,h*.692,h-.144]:
			var wedge:=o+Y*y+radial*(r-.028)
			b.pipe(wedge,wedge+radial*.055,.043,SEAT,7)
			b.beam(wedge+radial*.016,toe+Y*y,.046,.031,metal)
		for rise:float in [.186,WALK_RISE]:
			var gate:=toe+Y*(h+rise)
			b.pipe(gate,gate-axis*.141,.014,metal,6)
	var first:=o+stile(r,angle,-1.)
	var last:=o+stile(r,angle,1.)
	var steps:=ceili((h-seat)/.175)
	for i in range(1,steps+1):
		var dy:=Y*lerpf(seat,h,float(i)/steps)
		b.pipe(first+dy,last+dy,.016,BRASS if i%4==0 else SEAT,7)
