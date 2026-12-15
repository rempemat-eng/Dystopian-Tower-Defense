extends "res://test/dry_road/finals/carrier.gd"
## Gate tug. A breakwater launch on a six-wheel slip carriage. The
## fairleads survive the conversion because they still operate the gates.
const HULL:=Color("3d716e")
const FOAM:=Color("9eaf9d")
const BILGE:=Color("252f30")
const ORANGE:=Color("b56339")
const LANTERN:=Vector3(-.316,5.628,0.)
# Keel and sheer as longitudinal offsets. The foredeck rises to keep the
# sheaves clear. A flat transom takes the service ladder and stern rubber.
const LINES:=[
	[-5.542,.102,.562],[-5.419,.496,.511],[-5.226,.864,.439],
	[-4.805,1.238,.319],[-4.441,1.459,.231],[-3.852,1.641,.146],
	[-3.128,1.742,.087],[-1.895,1.796,.032],[-.116,1.821,.0],
	[1.529,1.816,.02],[2.663,1.762,.043],[3.672,1.68,.082],
	[4.567,1.558,.119],[4.943,1.402,.157],[5.213,1.059,.19]]

func build():
	chassis(-4.657,4.485,1.026,2.469)
	for x:float in [-3.609,-.219,3.481]:
		axle(x,.779,1.284,.68,RAIL)
	_hull()
	_winch_deck()
	_wheelhouse()
	_light()

func station(i:int,side:float,h:float,width:float,overhang:float)->Vector3:
	var step:Array=LINES[i]
	var x:float=step[0]
	var flare:=overhang*(1. if x<0 else -.546)
	return Vector3(x+flare*pow(absf(x)*.18,3),h+step[2],step[1]*width*side)

func _hull():
	# Continuous rising boot stripe under the rubbed-off gunwale.
	var rows:=[[.971,.605,.92,BILGE],[1.289,.752,.656,BILGE],[1.589,.861,.436,OXIDE],
		[1.732,.891,.364,ORANGE],[1.785,.917,.346,SOOT],[2.274,1.,0.,HULL],
		[2.378,1.017,-.017,INK],[2.427,1.012,-.017,CHALK],[2.504,.975,0.,PETROL]]
	for j in rows.size():
		var band:Array=rows[j]
		var ring:=PackedVector3Array()
		for i in LINES.size():
			ring.append(station(i,-1.,band[0],band[1],band[2]))
		for i in range(LINES.size()-1,-1,-1):
			ring.append(station(i,1.,band[0],band[1],band[2]))
		if j:p.band(_prev,ring,band[3])
		if j==6 or j==8:bead(ring,.037,STEEL if j==6 else FOAM)
		_prev=ring
	for i in range(1,LINES.size()):
		var a:=station(i-1,-1.,2.504,.975,0)
		var b:=station(i,-1.,2.504,.975,0)
		var c:=station(i,1.,2.504,.975,0)
		var d:=station(i-1,1.,2.504,.975,0)
		p.quad(a,b,c,d,BILGE)
		for j in 12:
			var q:=a.lerp(d,(j+.5)/12.)+Y*.013
			var end:=b.lerp(c,(j+.5)/12.)+Y*.013
			var pad:=Z*(d.z-a.z)*.0388
			var lip:=Z*(c.z-b.z)*.0388
			p.quad(q-pad,end-lip,end+lip,q+pad,[RAIL,IRON,SEAM,BAR,RAIL][j%5])
	for s:float in S:
		var w:=Z*s
		for i in range(1,LINES.size()):
			var a:=station(i-1,s,2.223,.998,.027)
			var b:=station(i,s,2.223,.998,.027)
			var lower:=station(i,s,1.771,.916,.345)
			pipe(b,lower,.013,RAIL,6)
			nut(a.lerp(b,.5),w,.026)
			if i%2==0:bruise(a.lerp(b,.369),a.direction_to(b)*.103,Y*.032,w)
			if i>2 and i<14:
				var point:=a.lerp(b,.698)
				p.triangle(point-X*.039+w*.006,point+X*.026+w*.006,point.lerp(lower,.537)+w*.011,OXIDE)
		for j in 3:
			var wear_ring:=Vector3(-2.472+2.541*j,2.06,s*(1.815-.079*absf(j-1)))
			hoop(wear_ring,w,.363,.126,GUM,22)
			hoop(wear_ring+w*.097,w,.332,.026,SOOT,19)
			for i in 16:
				var v:=X.rotated(Z,i*PI/8)
				var q:=wear_ring+v*.484
				beam(q-w*.068,q+w*.068,.027,.031,IRON)
			for dir:float in S:
				var q:=wear_ring+Y*.328+X*.209*dir
				hose([q,q+Y*.197+X*.012,q+Y*.163-w*.178],.029,SAND)
		var bow:=Vector3(-4.071,2.179,s*1.536)
		pipe(bow-w*.28,bow+w*.044,.188,STEEL,14)
		pipe(bow+w*.037,bow+w*.052,.149,INK,14)
		for i in 4:
			var start:=Vector3(-4.59+.132*i,2.353-i*.116,s*(1.392+.007*i))
			pipe(start,start+X*.227,.022,SALT,6)
		var stern:=Vector3(4.792,2.32,s*1.491)
		beam(stern,stern-X*.707+w*.144,.092,.09,IVORY)
		lamp(stern-X*.171-Y*.212,.116)
		stave(Vector3(2.78,2.587,s*1.574),Vector3(4.866,2.675,s*1.308),w,.704,3,FOAM)
	# Black rubber nose replaces the launch's missing stem plate.
	hose([Vector3(-4.481,2.552,-1.468),Vector3(-5.361,2.768,-.882),
		Vector3(-5.571,2.846,-.167),Vector3(-5.571,2.846,.167),Vector3(-5.361,2.768,.882),
		Vector3(-4.481,2.552,1.468)],.141,GUM)
	stair(Vector3(5.368,.669,.097),X,2.041,7)

func _winch_deck():
	for s:float in S:
		var w:=Z*s
		var spindle:=Vector3(-2.599,2.752,.725*s)
		pipe(spindle-Y*.257,spindle,.649,BLACK,22)
		var start:=p.verts.size()
		pipe(spindle,spindle+Y*.149,.646,ORANGE,26)
		pipe(spindle+Y*.139,spindle+Y*.765,.478,IRON,24)
		for i in 8:
			hoop(spindle+Y*(.195+.071*i),Y,.498,.036,SAND if i%2==0 else STEEL,23)
		pipe(spindle+Y*.731,spindle+Y*.851,.638,BLACK,26)
		pipe(spindle+Y*.847,spindle+Y*.905,.598,ORANGE,26)
		pipe(spindle+Y*.902,spindle+Y*1.057,.268,STEEL,14,.193)
		for i in 8:
			var d:=X.rotated(Y,i*PI/4.)
			var place:=spindle+Y*.909+d*.49
			nut(place,Y,.039)
			if i%2==0:beam(place,place-d*.267,.122,.025,IVORY)
		joint(start,"capstan",spindle,0.,Y*s)
		var fairlead:=Vector3(-4.688,2.866,.578*s)
		box(fairlead,Vector3(.673,.144,.757),BILGE,.054)
		for i:float in S:
			var pin:=fairlead+w*.221*i
			pipe(pin,pin+Y*.612,.136,STEEL,14)
			pipe(pin+Y*.45,pin+Y*.603,.176,IRON,14)
		hose([spindle+w*.515+Y*.398,fairlead+w*.108+X*.256+Y*.202,fairlead+Y*.237,fairlead-X*.45-w*.077+Y*.318],.043,SAND)
		var near:=Vector3(-3.577,2.659,s*1.431)
		stave(near,near-X*.899-w*.237+Y*.129,w,.554,2,FOAM)
		var step:=Vector3(-4.245,2.883,.012)
		var bow_eye:=Vector3(-5.064,3.196,.493*s)
		pipe(bow_eye,step,.038,IRON)
	# A single rocker sends both hawser calls from the wheelhouse.
	beam(Vector3(-1.215,2.522,-1.55),Vector3(-1.215,2.522,1.55),.147,.194,PETROL)

func _wheelhouse():
	var foot:=Vector3(.396,2.865,0)
	box(foot-Y*.151,Vector3(3.064,.421,2.657),HULL,.162)
	booth(foot,2.957,2.36,HULL,SALT,-.177)
	var roof:=foot+Y*2.079-X*.25
	box(roof,Vector3(2.838,.121,2.516),ORANGE,.054)
	for j in 5:
		var rail:=roof+Y*.078+X*(j-2)*.52
		pipe(rail-Z*1.146,rail+Z*1.146,.022,COPPER,6)
	for s:float in S:
		var w:=Z*s
		var edge:=foot+w*1.47
		box(edge-Y*.083,Vector3(3.145,.167,.508),STEEL)
		var upright:=edge+X*1.361
		pipe(upright,upright+Y*1.226,.046,COPPER)
		hose([upright,upright+X*.372+Y*.524,upright+X*.534+Y*.506],.028,BRIGHT)
		# Wrapped copper funnels, high above the gate wake.
		var vent:=Vector3(2.469,2.551,.944*s)
		for pair in [[0.,1.372,.381,BILGE],[1.369,1.527,.397,STEEL],[1.516,1.928,.388,ORANGE],
				[1.923,2.146,.392,SALT],[2.144,2.263,.414,BLACK],[2.244,2.367,.347,SEAM]]:
			pipe(vent+Y*pair[0],vent+Y*pair[1],pair[2],pair[3],18)
		pipe(vent+Y*2.363,vent+Y*2.38,.29,INK,19)
		hose([vent+Y*.331+w*.573,vent+Y*1.813+w*.573,vent+Y*1.981+w*.497,vent+Y*1.995],.059,IRON)
		pipe(vent+Y*.433+w*.438,vent+Y*.433+w*.713,.121,IRON)
		hose([vent+Y*.671,vent+Y*.72+X*.847,vent+Y*.584+X*.993,vent+Y*.21+X*.982],.094,TEAL)
	guard_plates(foot+Y*.357,1.773,ORANGE)
	powerpack(Vector3(3.733,2.693,0),.863)
	reel(Vector3(3.793,3.314,.921),.571)
	# The ramp's signal lamp and red pilot shade flank a ladder mast.
	var heel:=roof+X*.963-Z*.66
	pipe(heel,heel+Y*1.339,.061,IRON)
	pipe(heel+Y*1.301,heel+Y*1.562,.083,STEEL)
	pipe(heel+Y*1.552,heel+Y*1.709,.079,FLARE)
	pipe(heel+Y*.811-Z*.424,heel+Y*.811+Z*.432,.03,STEEL,6)
	for s:float in S:
		pipe(heel+Y*.717,heel+Z*s*.43,.02,IRON,6)

func _light():
	var root:=LANTERN
	pipe(root-Y*.672,root-Y*.271,.183,STEEL)
	pipe(root-Y*.424,root-Y*.269,.264,IRON)
	var mark:=p.verts.size()
	pipe(root+X*.466,root-X*.317,.351,HULL,23,.431)
	pipe(root-X*.319,root-X*.435,.451,INK,22)
	pipe(root-X*.428,root-X*.456,.406,FOAM,21)
	for s:float in S:
		beam(root-Y*.289,root+Z*s*.412,.086,.078,STEEL)
		pipe(root+Z*s*.319,root+Z*s*.504,.117,ORANGE,12)
	for j in 9:
		var d:=Y.rotated(X,j*TAU/9.)
		pipe(root+X*.426+d*.338,root-X*.271+d*.407,.023,STEEL,6)
	joint(mark,"lantern",root,0.,Y)
	mark=p.verts.size()
	pipe(root-X*.464,root-X*.486,.387,Color("efc968"),28,.359)
	pipe(root-X*.482,root-X*.512,.296,IVORY,28,.269)
	joint(mark,"lens",root,0.,Y)
