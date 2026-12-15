extends "res://test/dry_road/shop.gd"
## Cisterns and first-prime hardware built in full-size metres.
const RED=Color("88402c")
const SEA=Color("588483")
const BAR=Color("433730")
const BODY=Color("ab753b")
const ASH=Color("b29d7e")
const Worker=preload("res://test/dry_road/worker.gd")

func build():
	var nose:=-4.22
	chassis(nose+.01,4.21,1.13,2.29)
	for x:float in [-3.12,-1.24,1.53,3.31]:
		axle(x,.848,1.258,.818,STEEL if x<0 else RUST)
	# A wayside pump truck cut down to a single seat. Space for the pump
	# on the driver's left. Both bolt to the same crossmember.
	var o:=Vector3(-3.23,1.328,.774)
	cab(o,.765,BODY)
	# A white tin sun visor over the short single-seat cab. Steel stays
	# tie the free corners back to the door pillars.
	for s:float in S:
		var q:=o+Vector3(-.57,1.379,.521*s)
		beam(q,q+Vector3(-.177,.173,.032*s),.043,.047,IRON)
		beam(q+Y*.14,q+Y*.255+X*.565,.048,.043,STEEL)
	box(o+Vector3(-.069,1.621,0.),Vector3(1.626,.071,1.322),ASH,.023)
	for xx:float in [-.676,.547]:
		pipe(o+Vector3(xx,1.666,-.645),o+Vector3(xx,1.666,.646),.017,STEEL)
	powerpack(Vector3(-3.17,1.371,-.554),.818)
	nose_rail(nose-.084,1.08,1.599)
	for s:float in S:
		var z:=s*1.165
		lamp(Vector3(nose-.119,1.345,z),.169)
		for i in 3:
			var lo:=Vector3(-2.476,.547+i*.292,s*1.41)
			box(lo,Vector3(.464,.06,.372),IRON)
			for j in 4:box(lo+Z*(j-.5)*.067,Vector3(.43,.017,.012),STEEL)
			for foot:float in S:pipe(lo+X*foot*.218,lo+X*foot*.218+Y*.315,.031,RUST)
		beam(Vector3(-2.152,.699,z),Vector3(-2.152,1.445,z),.144,.123,IRON)
	var tank:=Vector3(.915,2.955,0.)
	vessel(tank,6.086,1.329,SEA,4)
	# The filler and its sun fly occupy only half the deck.
	var deck:=tank+Vector3(-.262,1.362,0.)
	box(deck,Vector3(4.72,.109,1.38),IRON)
	for s:float in S:
		var line:=deck+Z*.635*s
		pipe(line+Y*.914-X*2.287,line+Y*.914+X*2.281,.035,STEEL)
		for xx:float in [-2.28,-1.275,-.27,.774,1.514,2.28]:
			var stem:=line+X*xx
			pipe(stem-Y*.28,stem+Y*.966,.029,IRON)
			pipe(stem-Y*.38,stem,.052,RUST)
		for i in 4:
			var q:=line+X*(-2.29+i*1.516)
			var tie:=_cloth(deck,i/3.,1.+s)
			pipe(q,q+Y*tie.y-Y*deck.y,.026,STEEL)
			pipe(Vector3(q.x,tie.y,q.z),tie,.019,BRIGHT)
			pipe(q+Y*.86,q+Y*1.013,.052,BAR)
	var tap:=deck+Vector3(-1.122,1.094,.155)
	valve(tap,.269)
	pipe(tap-Y*1.12,tap,.061,IRON)
	Worker.fit(self,deck+Vector3(-.592,.871,.175),"deck",Color("bc8243"),.94,
		[tap+Vector3(.152,0.,-.221),tap+Vector3(.195,0.,.185)])
	# The rear ladder must reach the catwalk across the domed end.
	var heel:=Vector3(3.004,deck.y,-.367)
	box(heel+X*.59,Vector3(1.194,.112,.742),IRON)
	for side:float in S:
		var rail:=heel+Z*side*.347
		for x:float in [.058,1.098]:
			pipe(rail+X*x-Y*.283,rail+X*x+Y*.897,.029,STEEL)
		pipe(rail+Y*.897,rail+Y*.897+X*1.114,.027,STEEL)
	# Cut cloth sewn across four bows. Move corners in the wind.
	for lane in 2:
		var c:=Color("99612d") if lane else Color("ba8644")
		for i in 12:
			var a:=i/12.
			var d:=(i+1.)/12.
			p.quad(_cloth(deck,a,lane),_cloth(deck,d,lane),_cloth(deck,d,lane+1.),_cloth(deck,a,lane+1.),c.lightened(.036 if i%4==0 else .0))
	for i in 3:
		for j in 12:pipe(_cloth(deck,j/12.,i),_cloth(deck,(j+1.)/12.,i),.012,BAR,6)
	reel(Vector3(3.116,2.802,1.447),.526)
	ladder(Vector3(4.217,.522,-.392),3.889)
	return_line(Vector3(4.058,2.637,.472),.95)
	tally(Vector3(.116,2.957,1.345),.809,.71)
	for side:float in S:
		box(Vector3(.168,1.067,1.344*side),Vector3(1.082,.751,.562),SEA,.049)
		for j in 2:box(Vector3(.175+(j-.5)*.719,1.067,1.344*side),Vector3(.068,.78,.589),IRON)

func _cloth(deck:Vector3,x:float,t:float)->Vector3:
	var heights:=[1.963,2.183,2.035,1.918]
	var i:=mini(2,floori(x*3))
	var ratio:=x*3-i
	var h:float=lerpf(heights[i],heights[i+1],ratio)-.191*sin(ratio*PI)
	var tie:=maxf(0.,t-1.)*exp(-pow((x-.38)*4.,2.))
	return deck+Vector3(-2.29+4.548*x,h-.108*(1.-absf(t-1.))+.046*cos(x*9.+t)+.085*tie,
		.714*(t-1.)+.065*sin(x*16.+t*.86)-.303*tie)

func chassis(first:float,last:float,h:float,w:float):
	var top:=Y*h
	for s:float in S:
		beam(top+X*first+Z*w*s*.302,top+X*last+Z*w*s*.302,.161,.433,IRON)
		beam(top+X*first+Z*w*s*.302+Y*.195,top+X*last+Z*w*s*.302+Y*.195,.234,.057,RUST)
		for k in 2:
			var x:=first+.2 if k==0 else last-.2
			beam(Vector3(x,h,-w*.5),Vector3(x,h,w*.5),.18,.37,STEEL)
	box(Vector3((first+last)*.5,h+.216,0),Vector3(last-first,.142,w),BAR,.024)

func axle(x:float,r:float,tread:float,w:float,paint:Color):
	var e:=Vector3(x,r,0)
	pipe(e-Z*tread,e+Z*tread,r*.175,IRON)
	pipe(e-Z*.207,e+Z*.207,r*.353,BAR,14)
	for side:float in S:
		var loc:=e+Z*tread*side
		wheel(loc,r,w,side,paint)
		for i in 3:
			var v:=e+Z*side*.61+Y*(i*.067+.11)
			beam(v-X*(.624-i*.092),v+X*(.624-i*.092),.123,.062,STEEL if i==0 else IRON)
		box(e+Z*side*.639+Y*.169,Vector3(.192,.487,.168),IRON)
		var last:=loc+Vector3(-r*.99,r*.357,0.)
		for j in 10:
			var theta:=(j+1)*.232+.409
			var pt:=loc+Vector3(-cos(theta),sin(theta),0.)*r*1.091
			beam(last,pt,w*.839,.038,RUST if j in [0,9] else IRON)
			last=pt
		for s:float in S:
			var b:=loc+X*r*s*.56+Y*r*.95
			pipe(b,b-Z*side*tread*.571-Y*r*.535,.039,STEEL)

func cab(base:Vector3,scale:float,c:Color):
	var o:=base
	var u:=scale
	for step in [[.07,2.24,1.78,.162],[.207,2.301,1.813,.18],[1.06,2.187,1.69,.117],[1.19,2.047,1.664,.099],[1.925,1.708,1.396,.069],[2.016,1.816,1.599,.052]]:
		var pos:Vector3=o+Y*step[0]*u+X*step[0]*.092*u
		var row:=PackedVector3Array()
		for j in 16:
			var a:=j*PI*.125
			row.append(pos+Vector3(signf(cos(a))*pow(absf(cos(a)),.524)*step[1]*.5,0,signf(sin(a))*pow(absf(sin(a)),.524)*step[2]*.5)*u)
		if step[0]==1.925 and c==BODY:
			# Open the right window and the front quarter down to the sill.
			for j in 16:
				if j in [3,4,5,6,7,8,9]:continue
				var k:=(j+1)%16
				p.quad(_prev[j],_prev[k],row[k],row[j],GLASS)
		elif _prev.size():p.band(_prev,row,GLASS if step[0]==1.925 else c)
		_prev=row
	p.cap(_prev,c)
	_prev.clear()
	if c==BODY:
		var point:=o+Vector3(.179,.735,.144)*u
		box(point-Y*.105,Vector3(.468,.112,.449),TYRE)
		box(point+X*.131+Y*.113,Vector3(.088,.571,.472),TYRE)
		var rim:=o+Vector3(-.46,1.267,.145)*u
		pipe(rim,rim-X*.232-Y*.177,.034,IRON)
		var rad:=Z*.142
		for j in 20:
			var v:=Vector3(-.084,.107,0.)
			var a:=j*PI*.1
			var d:=a+PI*.1
			pipe(rim+v*sin(a)+rad*cos(a),rim+v*sin(d)+rad*cos(d),.016,TYRE,7)
		Worker.fit(self,point,"driver",Color("805a38"),u*1.158,[rim-rad,rim+rad])
	box(o+Vector3(.138,2.024,0)*u,Vector3(1.804,.097,1.494)*u,c.lightened(.05),.04)
	for s:float in S:
		for xx:float in [-.826,.017,.821]:
			var t:=o+Vector3(xx+.1,1.103,.739*s)*u
			beam(t,t+Vector3(.135-xx*.138,.898,-.089*s)*u,.073*u,.088*u,IRON)
		var door:=o+Vector3(.174,.707,.867*s)*u
		box(door,Vector3(1.29,.77,.054)*u,c.darkened(.094),.016)
		for xx:float in [-.571,.571]:
			for h:float in [-.309,.309]:
				pipe(door+Vector3(xx,h,0)*u,door+Vector3(xx,h,s*.047)*u,.024*u,BRIGHT,6)
		box(door+Vector3(.39,.236,s*.052)*u,Vector3(.223,.041,.045)*u,STEEL)
		tally(door+Z*s*.038*u,.614*u,.48*u,s)
		pipe(door-X*.508*u+Y*.624*u,door+Vector3(-.733,.823,s*.268)*u,.024*u,STEEL)
		box(door+Vector3(-.736,.854,s*.266)*u,Vector3(.076,.269,.112)*u,IRON)
		box(o+Vector3(.242,1.818,s*.753)*u,Vector3(1.056,.226,.045)*u,c)
	box(o+Vector3(-.753,1.885,0)*u,Vector3(.506,.096,1.572)*u,STEEL)
	for j in 8:
		var bottom:=o+Vector3(-.942,1.144,-.653+.189*j)*u
		pipe(bottom,bottom+Vector3(.264,.731,0)*u,.019*u,IRON)
	pipe(o+Vector3(-.89,1.236,0)*u,o+Vector3(-.738,1.968,0)*u,.056*u,STEEL)

var _prev:=PackedVector3Array()
func powerpack(base:Vector3,u:float):
	var o:=base
	box(o+Y*.641*u,Vector3(1.69,1.216,1.133)*u,IRON,.125)
	box(o+Y*1.209*u,Vector3(1.605,.242,1.2)*u,STEEL,.077)
	box(o+Vector3(-.88,.738,0)*u,Vector3(.207,1.417,1.376)*u,BAR,.069)
	for j in 10:
		var corner:=o+Vector3(-1.012,.159,(j-4.5)*.12)*u
		pipe(corner,corner+Y*1.15*u,.024*u,STEEL,7)
	for s:float in S:
		for j in 4:
			var outlet:=o+Vector3(.464-.33*j,.88,s*.48)*u
			hose([outlet,outlet+Z*s*.294*u,outlet+Vector3(.17,-.493,s*.323)*u,outlet+Vector3(.38,-.568,s*.062)*u],.081*u,STEEL)
		var drum:=o+Vector3(.449,1.027,s*.473)*u
		pipe(drum,drum+Y*1.39*u,.21*u,IRON)
		for h:float in [1.01,1.128,1.237,1.349]:
			pipe(drum+Y*h*u,drum+Y*(h+.058)*u,.262*u,STEEL,16)
		pipe(drum+Y*1.392*u,drum+Y*1.513*u,.291*u,RUST,16,.184*u)

func vessel(center:Vector3,length:float,r:float,paint:Color,sections:int):
	var a:=center-X*length*.5
	var b:=center+X*length*.5
	pipe(a+X*r*.23,b-X*r*.23,r,paint,40)
	for s:float in S:
		var start:=center+X*length*.5*s
		pipe(start-X*s*r*.23,start,r,paint,40,r*.758)
		pipe(start,start+X*s*r*.028,r*.757,paint.darkened(.152),36)
		pipe(start+X*s*r*.028,start+X*s*r*.059,r*.705,paint,36)
	for i in range(sections+1):
		var at:=a+X*(r*.326+(length-r*.652)*i/sections)
		pipe(at-X*.07,at+X*.07,r+.032,BAR,40)
		pipe(at-X*.031,at+X*.031,r+.044,STEEL,40)
		for side:float in S:
			box(at+Z*r*.933*side-Y*r*.189,Vector3(.22,.277,.18),IRON)
			box(at+Z*r*.97*side-Y*r*.198,Vector3(.111,.134,.195),BRIGHT)
			beam(at+Z*r*.61*side-Y*r*.831,at+Z*r*.54*side-Y*(center.y-1.316),.153,.186,IRON)
	for j in 2:
		var o:=center+X*(j-.5)*length*.54+Y*r
		pipe(o-Y*.113,o+Y*.165,.426,IRON,24)
		pipe(o+Y*.146,o+Y*.204,.49,STEEL,24)
		pipe(o+Y*.21,o+Y*.266,.422,paint,24)
		for i in 10:
			var stem:=o+Vector3(cos(i*PI/5),0,sin(i*PI/5))*.433
			pipe(stem+Y*.193,stem+Y*.251,.029,BRIGHT,6)
	var side_line:=a+Vector3(.414,-.739,r*.868)
	pipe(side_line,side_line+X*(length-.826),.066,STEEL)
	for j in 8:
		var o:=side_line+X*(length-.826)*j/7.
		pipe(o-X*.029,o+X*.029,.091,IRON,10)
		pipe(o,o-Z*.194,.034,IRON)

func valve(center:Vector3,r:float):
	var prev:=center+X*r
	for j in range(1,21):
		var next:=center+Vector3(cos(j*PI*.1),0,sin(j*PI*.1))*r
		pipe(prev,next,r*.082,RED,7)
		if j%5==0:pipe(center,next,r*.062,RUST,6)
		prev=next
	pipe(center-Y*.059,center+Y*.063,r*.192,STEEL)

func reel(o:Vector3,r:float):
	pipe(o-Z*.316,o+Z*.121,r*.662,IRON,20)
	for j in 6:
		var s:=o+Z*(j*.061-.26)
		pipe(s-Z*.026,s+Z*.026,r*.89,INK,26)
	for z:float in [-.313,.127]:
		var anchor:=o+Z*z
		pipe(anchor,anchor+Z*.028,r,STEEL,24)
		pipe(anchor+Z*.03,anchor+Z*.07,r*.906,IRON,24)
		for i in 6:
			pipe(anchor+Z*.09,anchor+Vector3(cos(i*PI/3)*r*.916,sin(i*PI/3)*r*.916,.09),r*.039,GOLD,6)
		pipe(anchor,anchor+Z*.134,r*.167,RUST)
	hose([o+X*r*.77,o+X*r*.829-Y*r*.43,o+X*r*.62-Y*r*1.05,o+X*r*.375-Y*r*1.252,o-X*r*.41-Y*r*1.33,o-X*r*.669-Y*r*1.1,o-X*r*.803-Y*r*.7],.053,TYRE)

func ladder(o:Vector3,h:float):
	for side:float in S:
		var a:=o+Z*side*.28
		pipe(a,a+Y*h,.029,STEEL)
		for j in 3:pipe(a+Y*(.602+j*1.232),a+Y*(.602+j*1.232)-X*.484,.022,STEEL)
	for j in 12:
		var v:=o+Y*(h*j/12.)
		pipe(v-Z*.28,v+Z*.28,.023,STEEL,9)

func return_line(o:Vector3,u:float):
	var offset:=Vector3(.21,-1.119,.64)*u
	hose([o-X*.284*u,o+X*.21*u,o+X*.21*u-Y*.939*u,o+offset,o+offset+X*.272*u],.087*u,TEAL)
	pipe(o-X*.174*u,o+X*.099*u,.214*u,IRON,16)
	pipe(o+offset+X*.232*u,o+offset+X*.36*u,.139*u,STEEL)
	pipe(o+offset,o+offset+Y*.35*u,.051*u,STEEL)
	valve(o+offset+Y*.352*u,.224*u)

func nose_rail(x:float,y:float,z:float):
	var o:=Vector3(x,y,0.)
	box(o,Vector3(.213,.242,z*2.),IRON)
	# Low stone apron. A return on each face ties the screed to the rails.
	for s:float in S:
		var a:=o+Z*s*.822
		beam(a+X*.448,a-Y*.479,.178,.12,IRON)
		box(a-Y*.284,Vector3(.171,.503,.154),STEEL)
		var skirt:=o-Y*.36-X*.091+Z*s*.751
		box(skirt,Vector3(.122,.473,1.487),RED,.029)
		box(skirt-Y*.212-X*.038,Vector3(.149,.083,1.494),STEEL)
		for dz:float in [-.604,0.,.604]:
			pipe(skirt+Z*dz,skirt+Z*dz-X*.083,.052,IRON,6)
		for j in 3:
			var q:=skirt-X*.066+Z*s*(.159+j*.15)
			beam(q-Y*.147,q+Y*.155+Z*s*.113,.017,.077,ASH)
	for h:float in [-.13,.13]:box(o+Y*h,Vector3(.291,.047,z*2.),STEEL)
	for i in 8:
		var pt:=o+Z*(i-3.5)*z*.26
		pipe(pt,pt-X*.136,.042,BRIGHT,6)
