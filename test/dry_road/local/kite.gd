extends "res://test/dry_road/local/yard.gd"
## A ridge mail trike. The leading edges follow the paired slopes used
## by the flight shadow. The pilot steers through the lower control bar.
const KEEL=Vector3(-.31,2.504,0)
const HUB=Vector3(1.143,1.228,0)
const OXBLOOD=Color("923c2b")
const GORE=Color("d5c79d")
const RIB=Color("ae9057")
const CANVAS=Color("647b72")
const FOLD=Color("594838")

func build():
	_frame()
	_motor()
	for side:float in S:
		_wing(side)
		_stays(side)
	# Signed packet for the gate desk. Two leather bands go under the tray.
	var dispatch:=Vector3(.153,.691,.357)
	box(dispatch,Vector3(.516,.291,.147),CORK,.025)
	for i:float in [-.173,.176]:
		var rail:=dispatch+X*i
		beam(rail-Y*.147+Z*.083,rail+Y*.151+Z*.083,.044,.015,BROWN)
		beam(rail+Y*.153+Z*.083,rail+Y*.153-Z*.079,.039,.016,BROWN)
		box(rail+Z*.091,Vector3(.057,.061,.021),STEEL,.004)
	tally(dispatch+Z*.081,.244,.158)
	var mast:=Vector3(-.238,2.572,0)
	pipe(mast,mast+Y*.611,.026,ANVIL)
	pipe(mast+Y*.592,mast+Y*.637,.043,ENAMEL)
	for s:float in S:pipe(mast+Y*.609,_cloth(.70,.137,s),.008,STEEL,5)
	for f in [.014,.86]:pipe(mast+Y*.609,_cloth(.0,f,1.),.007,ANVIL,5)

func _frame():
	var hip:=Vector3(-.459,1.112,0)
	var handles:=hip-X*.541+Y*.327
	cushion(hip)
	Crew.fit(self,hip,"pilot",Color("cf702e"),1.,[handles-Z*.266,handles+Z*.266])
	pipe(handles-Z*.577,handles+Z*.577,.027,BRIGHT)
	beam(Vector3(-1.578,.485,0.),Vector3(.917,.519,0),.186,.121,ANVIL)
	beam(Vector3(-.947,.526,0.),Vector3(.487,.546,0),.578,.064,OXBLOOD)
	var nose:=Vector3(-1.512,.222,0)
	wheel(nose,.222,.112,1.,ENAMEL,false)
	for side:float in S:
		var d:=Z*side
		var end:=handles+d*.575
		pipe(end,KEEL,.028,STEEL)
		pipe(handles+d*.172,handles+d*.403,.039,TYRE)
		var fork:=nose+d*.101
		pipe(fork,fork+X*.164+Y*.417,.032,ANVIL)
		pipe(fork,fork-d*.07,.047,STEEL)
		var foot:=Vector3(-1.423,.52,0)+d*.059
		hose([foot,foot+X*.348+Y*.264+d*.097,foot+X*1.339+Y*.277+d*.211],.028,ANVIL)
		var main:=Vector3(.627,.266,.807*side)
		wheel(main,.266,.139,side,OXBLOOD,false)
		for x:float in [-.584,.744]:
			var up:=Vector3(x,.548,.229*side)
			pipe(up,main,.043,STEEL)
		var support:=Vector3(.146,.557,.198*side)
		var mount:=Vector3(.391,1.898,.241*side)
		pipe(support,mount,.047,ANVIL)
		pipe(mount,KEEL,.044,ENAMEL)
		pipe(mount,Vector3(.793,.483,.064*side),.021,STEEL)
		beam(Vector3(-.497,.519,.157*side),hip+d*.166-Y*.176,.062,.074,ANVIL)
		beam(Vector3(-.694,.618,.188*side),Vector3(-.411,.558,.131*side),.112,.042,STEEL)
		var link:=main-d*.092
		pipe(link,mount,.011,TWINE,6)
		pipe(foot,_cloth(0.,.023,side),.023,IRON)
		var a:=foot-X*.107-Y*.027
		var b:=a+X*.719+Y*.013+d*.202
		var c:=b+Y*.351
		var e:=foot+X*.206+Y*.234+d*.052
		sheet(a,b,c,e,d,OXBLOOD)
		sheet(c,c-d*.1+X*.045,e-d*.076,e,Y,BROWN)
		pipe(e,c,.015,RIB)
		pipe(a,b,.022,IRON)
		for t:float in [.14,.4,.66,.88]:rivet(e.lerp(c,t)-Y*.021,d,.009)
	var keel_front:=_cloth(0.,.0,1.)
	var keel_rear:=_cloth(0.,.996,1.)
	# Twin coamings bridge the pilot's clear observation panel. Carry the
	# ridge pole around the window so it cannot cross the helmet.
	pipe(KEEL,keel_rear-Y*.045,.05,ANVIL)
	for side:float in S:
		var knuckle:=Vector3(-1.23,2.62,.428*side)
		pipe(keel_front-Y*.043,knuckle,.029,ANVIL)
		pipe(knuckle,KEEL,.029,ANVIL)
		pipe(knuckle,handles+Z*.575*side,.016,STEEL)
	pipe(KEEL-Y*.076,KEEL+Y*.146,.068,STEEL)
	pipe(nose+Y*.298,keel_front-Y*.064,.026,OXBLOOD)

func _motor():
	# A strut basket protects the folded dispatch pouches from the pusher.
	var frame:=HUB-X*.137
	ring(frame,Z*.931,Y*.931,.028,ANVIL,34)
	ring(frame+X*.239,Z*.913,Y*.913,.017,STEEL,32)
	for i in 16:
		var u:=Z*sin(TAU*i/16.)+Y*cos(TAU*i/16.)
		var a:=frame+u*.93
		var b:=frame+X*.239+u*.915
		pipe(a,b,.014,FOLD,6)
		pipe(a,frame-X*.151,.011,STEEL,6)
		if i%4==0:pipe(a,frame-X*.45+u*.341,.029,ANVIL)
	box(frame-X*.366,Vector3(.429,.375,.457),IRON,.063)
	pipe(frame-X*.33,HUB,.101,STEEL)
	for side:float in S:
		var cylinder:=frame-X*.397+Z*.184*side
		var along:=(Y+Z*side*.738).normalized()
		pipe(cylinder,cylinder+along*.308,.124,TAR)
		for j in 6:
			var r:=cylinder+along*(.061+.042*j)
			pipe(r,r+along*.018,.135,STEEL)
		var port:=cylinder+along*.319
		pipe(port,port+along*.061,.118,CORK)
		hose([port,port+Z*.18*side,port+Z*.198*side-Y*.667,port+Z*.147*side-Y*.728],.039,BROWN)
		pipe(cylinder,Vector3(.438,.57,side*.183),.042,ANVIL)
	drum(Vector3(.299,.573,-.097),.166,.375,INLET)
	hose([Vector3(.392,.941,-.107),Vector3(.591,.96,-.11),frame-X*.418],.021,TYRE)
	var cut:=p.verts.size()
	pipe(HUB-X*.075,HUB+X*.135,.111,RIB,15,.043)
	for j in 3:
		var theta:=TAU*j/3.+.063
		var radial:=Z*sin(theta)+Y*cos(theta)
		var tangent:=X.cross(radial)
		var prev:=[]
		for triplet in [[.071,.031,.013],[.234,.058,.036],[.531,.061,.057],[.743,.052,.088],[.85,.024,.119]]:
			var point:Vector3=HUB+radial*triplet[0]+tangent*triplet[2]
			var offset:Vector3=tangent*triplet[1]+X*.021
			if prev:sheet(prev[0],prev[1],point+offset,point-offset,X,IVORY if triplet[0]>.79 else BROWN)
			prev=[point-offset,point+offset]
	joint(cut,"prop",HUB,0.,X)

# Batten and stay endpoints are sampled from the sewn membrane.
func _cloth(f:float,q:float,s:float)->Vector3:
	var front:=Vector3(-2.151+3.276*f,2.634-.409*f,4.589*f*s)
	var rear:=Vector3(.386+1.79*f,2.426-.611*f,4.589*f*s)
	var sag:=pow(sin(PI*11*f),2)
	var chord:=front.lerp(rear,q)
	return chord + Y*(.141*sin(PI*q)-.045*sag*q)-X*(.118*sag*q*q)

func _wing(s:float):
	for i in 11:
		var f:=i/11.
		var other:=(i+1.)/11.
		var ua:=_cloth(f,0.,s)
		var ub:=_cloth(other,0.,s)
		pipe(ua-Y*.026,ub-Y*.026,.041,FOLD)
		pipe(ua-Y*.016,ub-Y*.016,.034,OXBLOOD)
		for j in 6:
			var q:=j/6.
			var end:=(j+1.)/6.
			var a:=_cloth(f,q,s)
			var b:=_cloth(other,q,s)
			var c:=_cloth(other,end,s)
			var d:=_cloth(f,end,s)
			# The transparent roof lights are bounded by weather seals.
			# Leave the panes optically clear at distance. Use no alpha pass.
			if i<3 and j<4:
				if i==2:pipe(b,c,.024,ANVIL)
				if j==3:pipe(d,c,.026,ANVIL)
				continue
			var paint:=GORE.darkened(.039*(i%3))
			if j==0 or i==8:paint=OXBLOOD
			elif i==9:paint=RIB
			elif i==10 or i==1 and s<0.:paint=CANVAS
			elif i==0:paint=TAPE
			elif s>0. and i==3 and j==4:paint=CORK
			elif s<0. and i==7 and j in [2,3]:paint=ANVIL
			var mid:=_cloth((f+other)*.5,q,s)
			var tail:=_cloth((f+other)*.5,end,s)
			sheet(a,mid,tail,d,Y,paint)
			sheet(mid,b,c,tail,Y,paint)
			pipe(a,d,.012,TWINE,6)
			if i==10:pipe(b,c,.019,CORK,6)
			if j==5:
				pipe(d,tail,.016,FOLD,6)
				pipe(tail,c,.016,FOLD,6)
			if i in [3,7,8,9]:
				for h:float in [.08,.36,.64,.92]:
					var seam:=a.lerp(d,h)+Y*.012
					beam(seam-Z*.036,seam+Z*.036,.012,.009,TWINE)
			if j in [2,3] and i in [5,6,7]:
				var u:=a.lerp(b,.39)+Y*.013
				var v:=d.lerp(c,.30)+Y*.013
				sheet(u,v,v+Z*.094*s,u+Z*.083*s,Y,OXBLOOD)

func _stays(s:float):
	var foot:=Vector3(-1.,1.439,.575*s)
	for t:float in [.099,.737]:
		pipe(foot,_cloth(6./11.,t,s)-Y*.006,.011,STEEL,6)
	var a:=_cloth(3./11.,.422,s)-Y*.018
	var b:=_cloth(7./11.,.057,s)-Y*.026
	pipe(a,b,.028,ANVIL)
