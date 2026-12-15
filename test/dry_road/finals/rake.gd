extends "res://test/dry_road/finals/carrier.gd"
## Kiln rake. The old travelling grate rides on quarry crawler shoes.
## The twin induced-draught fans throw fines across both approach grades.
const CLAY:=Color("ac5032")
const SCALE:=Color("68483b")
const KNEE:=Vector3(-2.188,1.193,0.)
const HEAT:=Color("e18738")

func build():
	chassis(-3.59,4.453,1.244,2.779)
	box(Vector3(.358,1.67,0),Vector3(8.219,.481,3.348),OXIDE,.103)
	for s:float in S:_chain(s)
	_teeth()
	booth(Vector3(-2.289,1.897,.473),2.27,1.884,CLAY,Color("af6945"),.236)
	powerpack(Vector3(-2.347,1.881,-.912),.906)
	for i in 2:
		var point:=Vector3(-3.629,2.204,.218+i*.756)
		beam(point,point+X*.726,.312,.23,IRON)
		lamp(point,.148)
	var casing:=Vector3(.71,2.494,0)
	box(casing,Vector3(3.592,1.273,2.702),SCALE,.171)
	box(casing+Y*.673,Vector3(3.424,.197,2.642),CLAY,.058)
	var hot:=casing+Y*.783
	box(hot,Vector3(2.57,.117,1.772),INK)
	for i in 10:
		var grate:=hot+X*(i-4.5)*.254+Y*.079
		beam(grate-Z*.896,grate+Z*.896,.147,.112,IRON if i%2 else RUST)
	var first:=p.verts.size()
	for i in 9:
		var bar:=hot+X*(i-4)*.254+Y*.076
		beam(bar-Z*.788,bar+Z*.788,.088,.066,HEAT)
	joint(first,"embers",hot)
	for s:float in S:
		var w:=Z*s
		var flank:=casing+w*1.362
		grid(flank,X*1.423,Y*.454,w,7,OXIDE)
		for j in 4:
			var pin:=flank+X*(j-1.5)*.86+w*.067
			beam(pin-Y*.538,pin+Y*.628,.061,.073,COPPER)
			nut(pin-Y*.401,w)
		var deck:=casing+Y*.592+w*1.538
		box(deck,Vector3(3.283,.124,.598),IRON)
		beam(deck-X*.97,deck-X*.7-Y*.467-w*.24,.057,.076,STEEL)
		beam(deck+X*.97,deck+X*.7-Y*.467-w*.24,.057,.076,STEEL)
		var return_damper:=Vector3(3.32,1.905,0.)+w*.764
		_fan(return_damper,s)
		stair(Vector3(-.698,.428,1.812*s),w,1.47,5)
	guard_plates(casing+Y*.738,1.756,COPPER)
	stave(Vector3(4.365,1.903,-1.526),Vector3(4.365,1.903,1.478),X,.893,4,SAND)
	stair(Vector3(4.687,.526,.218),X,1.353,5)

func _fan(o:Vector3,s:float):
	var w:=Z*s
	# Twin flues on ceramic boots and pressure collars.
	var prev:=o
	var r:=.685
	for data in [[.184,.727,STEEL],[.272,.666,IRON],[.907,.642,CLAY],[1.098,.594,OXIDE],
			[1.301,.617,CLAY],[1.416,.621,SALT],[1.554,.563,IRON],[1.937,.413,BAR],
			[2.259,.402,STEEL],[2.343,.47,COPPER],[2.603,.45,CLAY],[2.696,.431,STEEL]]:
		var end:Vector3=o+Y*data[0]
		pipe(prev,end,r,data[2],26,data[1])
		prev=end
		r=data[1]
	var mouth:=o+Y*2.692
	pipe(mouth,mouth+Y*.022,.378,INK,26)
	for j in 5:
		var a:=mouth+Y*.042+w*(j-2)*.136
		pipe(a-X*.344,a+X*.345,.025,IRON,6)
	for i in 14:
		var radial:=X.rotated(Y,i*TAU/14.)
		nut(o+Y*.184+radial*.676,Y,.03)
		pipe(o+Y*.277+radial*.661,o+Y*.877+radial*.643,.029,SCALE,6)
	var from:=o+w*.764+Y*.587
	hose([o+Y*.529+w*.253,from,from-X*.263+Y*.34,from-X*.58+Y*.455,from-X*.781+Y*.421,from-X*1.314+Y*.105-w*.184],.133,TEAL)
	for i in 3:
		var tap:=from-X*(.603+.144*i)+Y*.446
		pipe(tap-X*.029,tap+X*.027,.156,STEEL,10)
	var duct:=o+w*.639+Y*1.226
	pipe(duct-w*.297,duct+w*.292,.419,SCALE,16)
	pipe(duct+w*.263,duct+w*.318,.391,IRON,16)
	pipe(duct+w*.291,duct+w*.365,.351,INK,16)
	for i in 8:
		var v:=X.rotated(Z,i*PI/4.)
		beam(duct+w*.369,duct+w*.394+v*.327,.103,.033,RUST)
	nut(duct+w*.383,w,.109)
	var first:=p.verts.size()
	for j in 8:
		var d:=X.rotated(Y,j*.843)
		var at:=mouth+Y*(.114+j*.132)+d*(.192+.049*j)
		beam(at,at+w*.138+Y*.134,.069,.107,CHALK if j%2 else SAND)
	joint(first,"ash",mouth,0.,w)

func _chain(s:float):
	var w:=Z*s
	var base:=Vector3(.496,.722,1.404*s)
	box(base,Vector3(6.617,.622,.533),SOOT,.146)
	for i in 7:
		var drive:=i in [0,6]
		var at:=base+X*(i-3)*1.067-Y*(.0 if drive else .168)
		var radius:=.605 if drive else .442
		var root:=p.verts.size()
		pipe(at-w*.339,at+w*.346,radius,INK,22)
		for row in [[.36,.934,SCALE],[.388,.878,STEEL],[.4,.752,SOOT],[.43,.434,CLAY],[.473,.306,IRON]]:
			pipe(at+w*.339,at+w*row[0],radius*row[1],row[2],20)
		for j in 7:
			var dir:=X.rotated(Z,j*TAU/7)
			nut(at+w*.425+dir*radius*.35,w,.023)
			if drive:pipe(at+w*.37+dir*.378,at+w*.413+dir*.378,.07,INK,8)
		if drive:joint(root,"roller",at,radius)
	# Indexed tread plates wrap the drive at the true pin pitch.
	var run:=6.402
	var r:=.655
	var pitch:=(run*2+TAU*r)/62.
	for i in 62:
		var d:=(i+.25)*pitch
		var turn:=1. if i<31 else -1.
		d=fmod(d,run+PI*r)
		var arc:=maxf(0.,(d-run)/r)
		var up:=Vector3(sin(arc),cos(arc),0)*turn
		var along:=Vector3(cos(arc),-sin(arc),0)*turn
		var at:=base+X*(minf(run,d)-run*.5)*turn+up*r
		if d<run:beam(at-w*.352,at+w*.353,.213,.074,IRON)
		else:pipe(at-w*.354,at+w*.356,.078,IRON,7)
		var q:=at+up*.042
		p.quad(q-w*.373-along*.115,q+w*.373-along*.115,q+w*.373+along*.115,q-w*.373+along*.115,SCALE if i%5 else RUST)
		pipe(q-w*.365,q+w*.373,.026,STEEL,5)
		pipe(at+w*.338,at+w*.389,.045,BLACK,6)
	var cover:=base+Y*.724
	box(cover,Vector3(7.291,.159,.812),CLAY,.058)
	beam(cover-X*3.618+w*.412,cover+X*3.615+w*.412,.046,.077,SAND)
	for i in 9:
		var at:=cover+X*(i-4)*.799+w*.421
		nut(at,w,.035)

func _teeth():
	var first:=p.verts.size()
	for s:float in S:
		var pivot:=KNEE+Z*s*1.802
		var lug:=Vector3(-4.469,1.106,s*1.594)
		# The bucket is swept forward at the crest. Wrap a doubler over
		# the headstock so both arms reach the curved back of the blade.
		var foot:=Vector3(-4.644,.673,s*1.594)
		var top:=Vector3(-4.976,1.695,s*1.594)
		beam(foot,top,.232,.204,OXIDE)
		beam(lug+X*.114,foot,.176,.163,SCALE)
		beam(lug+X*.114,top,.178,.172,IRON)
		beam(lug,Vector3(-4.776,1.096,s*1.594),.224,.192,STEEL)
		beam(lug+Y*.582,top,.147,.139,COPPER)
		for point:Vector3 in [lug,lug+Y*.582]:
			var pin:=point+Z*.131*s
			pipe(point-Z*.119*s,pin,.153,BAR)
			nut(pin,Z*s,.072)
		pipe(pivot-Z*.103,pivot+Z*.11,.204,SCALE)
		beam(pivot,lug,.153,.267,IRON)
		beam(pivot-X*.332,lug+Y*.582,.117,.178,STEEL)
	for i in 11:
		var o:=Vector3(-4.641,.617,(i-5)*.339)
		var prev:=o-X*.117
		for pair in [[-.127,.412],[-.249,.811],[-.38,1.084]]:
			var pt:Vector3=o+X*pair[0]+Y*pair[1]
			beam(prev,pt,.334,.12,CLAY if i%3 else COPPER)
			prev=pt
		var wear:=o-X*.452-Y*.283
		beam(o+X*.068+Y*.044,wear,.144,.178,IRON)
		beam(wear,wear-X*.279-Y*.022,.168,.119,STEEL)
		nut(prev,-X,.051)
		if i%3==0:beam(o+X*.128,prev+X*.153,.103,.136,IRON)
	for pt in [Vector3(-4.67,.659,0),Vector3(-5.007,1.738,0)]:
		beam(pt-Z*1.878,pt+Z*1.868,.187,.154,SAND)
	joint(first,"bucket",KNEE,0.,-Z)
