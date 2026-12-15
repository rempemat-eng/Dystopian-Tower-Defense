extends "res://test/dry_road/local/yard.gd"
## Lime tipper. The open half of the split cover sheds chalk when the
## bed lifts. A single high seat looks over the near front tyre.
const PALE=Color("ded7bc")
const QUICKLIME=Color("c4c3ac")
const CINDER=Color("666451")
const CREST=Color("c89543")
const WASH=Color("9b6231")
const PIN=Vector3(3.01,1.532,0.)

func build():
	axle(-2.278,.671,1.177,.472,WASH,.576)
	axle(.978,.676,1.177,.487,CINDER,.576)
	axle(2.482,.676,1.177,.487,CREST,.576)
	for s:float in S:
		var d:=Z*s
		beam(Vector3(-3.36,.909,0)+d*.551,Vector3(3.207,.909,0)+d*.551,.234,.274,CINDER)
		beam(Vector3(-3.3,1.098,0)+d*.551,Vector3(3.26,1.098,0)+d*.551,.259,.126,BROWN)
		var base:=Vector3(.94,1.202,0)+d*.537
		beam(base-X*.67,base+X*2.194,.248,.263,IRON)
		beam(PIN+d*.543-Y*.316,PIN+d*.543,.229,.223,ANVIL)
		beam(Vector3(-1.333,1.433,0)+d*1.231,Vector3(-3.299,1.433,0)+d*1.231,.495,.154,CREST)
		var handrail:=Vector3(-3.233,1.46,0)+d*1.441
		var rail_end:=handrail+X*(1.128 if s>0 else 1.941)
		hose([handrail,handrail+Y*.653,rail_end+Y*.653,rail_end],.027,WASH)
		pipe(handrail+Y*.289,rail_end+Y*.289,.02,ANVIL)
		var battery:=Vector3(-.432,.826,0)+d*.934
		box(battery,Vector3(1.146,.748,.652),INLET if s<0 else ANVIL,.079)
		for xx:float in [-.42,.416]:
			var tie:=battery+X*xx
			beam(tie-Y*.31+d*.337,tie+Y*.323+d*.337,.031,.078,STEEL)
			beam(tie+Y*.385-d*.362,tie+Y*.385+d*.311,.078,.042,STEEL)
		var point:=battery+X*.214+Y*.367+d*.146
		pipe(point,point+Y*.083,.111,IRON)
		pipe(point+Y*.083,point+Y*.094,.128,CREST,10)
		var marker:=Vector3(3.134,1.137,0)+d*.955
		beam(marker,marker-d*.471,.114,.206,IRON)
		box(marker+X*.065,Vector3(.093,.116,.184),ENAMEL)
	pipe(PIN-Z*1.125,PIN+Z*1.125,.127,STEEL,14)
	_cab()
	_scraper()
	_load()

func _cab():
	box(Vector3(-2.27,1.399,0),Vector3(2.31,.214,2.774),CINDER,.078)
	box(Vector3(-2.18,1.662,.638),Vector3(1.691,.336,1.262),WASH,.061)
	var hip:=Vector3(-1.982,2.371,.731)
	driver(hip,ENAMEL)
	for z:float in [.145,1.27]:
		var a:=Vector3(-2.992,1.779,z)
		var b:=Vector3(-2.751,3.431,z)
		hose([a,b,Vector3(-1.46,3.431,z),Vector3(-1.439,1.764,z)],.052,ANVIL)
		pipe(a+X*.069+Y*.505,a+X*1.542+Y*.505,.039,STEEL)
	box(Vector3(-1.465,2.364,.693),Vector3(.083,1.208,1.135),CREST)
	var top:=Vector3(-2.132,3.426,.687)
	box(top,Vector3(1.891,.116,1.512),WASH,.043)
	for i in 7:
		var line:=top+Z*.201*(i-3)+Y*.061
		beam(line-X*.852,line+X*.857,.022,.028,CORK)
	var post:=Vector3(-2.924,2.073,.711)
	box(post,Vector3(.142,.784,1.172),CREST,.076)
	for i in 8:
		var lower:=post+Y*.328+Z*.14*(i-3.5)
		pipe(lower,lower+Y*.973+X*.132,.016,IRON)
	for j in 3:
		var line:=post+Y*(.47+.269*j)+X*(.012+.038*j)
		beam(line-Z*.571,line+Z*.571,.058,.019,ANVIL)
	var flap:=Vector3(-2.238,2.009,1.29)
	box(flap,Vector3(1.237,.501,.058),CREST)
	tally(flap+Z*.038,.543,.326)
	grip(flap+Z*.034+X*.303+Y*.162,flap+Z*.034+X*.507+Y*.162,Z)
	var side:=Vector3(-1.254,.301,1.389)
	for s:float in S:
		var foot:=side+X*.221*s
		hose([foot,foot+Y*1.654,foot-X*.119+Y*1.715,foot-X*.178+Y*1.625],.026,STEEL)
		beam(foot+Y*.215,foot+Y*.35-Z*.312,.067,.087,IRON)
	for j in 5:
		var step:=side+Y*(.035+.281*j)
		beam(step-X*.235,step+X*.233,.145,.046,WASH if j==0 else ANVIL)
	oil_bath(Vector3(-1.762,1.821,-.271),1.27)
	for i in 2:
		var stack:=Vector3(-1.509+.261*i,1.378,-1.135)
		pipe(stack,stack+Y*1.679,.079,BROWN)
		pipe(stack+Y*.727,stack+Y*1.281,.134,STEEL,14)
		pipe(stack+Y*1.654,stack+Y*1.843+X*.087,.084,ANVIL)
		pipe(stack+Y*1.838+X*.086,stack+Y*1.849+X*.089,.068,TAR)
		beam(stack+Y*1.121,stack+Y*1.12+Z*.336,.046,.061,CINDER)

func _scraper():
	var box_at:=Vector3(-2.551,1.849,-.609)
	box(box_at,Vector3(1.715,.812,1.201),CREST,.126)
	for j in 8:
		var at:=box_at+Y*.418-X*.69+X*.166*j
		beam(at-Z*.434,at+Z*.462,.062,.046,CINDER)
	var face:=box_at-X*.842
	box(face,Vector3(.072,.687,1.049),TAR)
	for j in 14:
		var strip:=face+Z*.072*(j-6.5)-X*.044
		beam(strip-Y*.293,strip+Y*.296,.026,.053,STEEL)
	for i in 2:
		var belt:=face+Y*.187*(i*2-1)-X*.076
		beam(belt-Z*.531,belt+Z*.531,.047,.038,BROWN)
	var bumper:=Vector3(-3.44,.878,0)
	box(bumper,Vector3(.364,.482,2.849),WASH,.066)
	for s:float in S:
		var light:=bumper+Z*1.091*s-X*.219+Y*.022
		lamp(light,.147)
		var butt:=bumper+Z*.842*s-X*.194
		for j in 5:
			var o:=butt-Z*.121*s*j
			var u:=-Z*s*.076
			var v:=Y*.132+Z*.073*s
			sheet(o-v,o+u-v,o+u+v,o+v,-X,TAPE if s>0 else IRON)
		for off in [-.164,.164]:
			rivet(bumper-X*.184+Y*off+Z*1.291*s,-X,.024)
		var step:=bumper+Z*.272*s-Y*.449
		beam(step,bumper+Z*.447*s,.144,.093,ANVIL)
		beam(step,step-Z*s*.283,.101,.098,IRON)

func _load():
	var start:=p.verts.size()
	var lip:=Vector3(-1.164,1.555,0)
	var rear:=Vector3(3.552,1.555,0)
	beam(lip,rear,2.436,.104,ANVIL)
	var wall:=lip-X*.049+Y*.859
	box(wall,Vector3(.097,1.812,2.584),WASH)
	var tail:=rear-X*.064+Y*.474
	box(tail,Vector3(.105,.832,2.381),QUICKLIME)
	for s:float in S:
		var d:=Z*s
		var a:=lip+d*1.202
		var b:=rear+d*1.202
		var c:=lip+d*1.438-X*.038+Y*1.476
		var e:=rear+d*1.379+X*.068+Y*1.041
		sheet(a,b,e,c,d,CREST)
		sheet(a-d*.07,b-d*.07,e-d*.072,c-d*.071,-d,WASH)
		beam(a,b,.154,.144,BROWN)
		beam(c,e,.182,.125,FOG)
		beam(a,c,.143,.148,CREST)
		beam(b,e,.147,.149,ANVIL)
		for j in 8:
			var f:=(j+.48)/8.
			var foot:=a.lerp(b,f)+d*.017
			var top:=c.lerp(e,f)+d*.051
			beam(foot,top,.11,.118,WASH if j%3 else CINDER)
			beam(top-X*.113,top+X*.137,.142,.069,ASH)
			for t:float in [.083,.897]:rivet(foot.lerp(top,t)+d*.062,d,.023)
			var q:=top+X*.112-d*.041
			var r:=q+X*(.067+.031*cos(1.78*j))
			var sag:=(foot-top)*(.19+.181*cos(j*2.13))
			sheet(q,r,r+sag*.64,q+sag,d,QUICKLIME)
		var edge:=a.lerp(b,.686)+Y*.349+d*.077
		beam(edge-X*.24,edge+X*.24,.062,.323,INLET)
		tally(edge+d*.037,.349,.201,s)
	# Each longitudinal strip follows the narrowing shoulders. One panel of
	# the cover has torn back and is rolled up clear of the exposed stone.
	var old:=[]
	for j in 15:
		var f:=j/14.
		var x:=lerpf(-1.144,3.456,f)
		var row:=[]
		for i in 11:
			var z:=(i-5)*.226
			var h:=2.124+(1.-z*z*.62)*(.582+.417*sin(PI*f))+.066*cos(j*6.61+i*1.334)
			h-=.186*f
			row.append(Vector3(x,h,z))
			if j and i:
				var paint:=PALE.lerp(QUICKLIME,.5+.45*cos(j*2.711+i*.73))
				sheet(old[i-1],row[i-1],row[i],old[i],Y,paint)
		old=row
	for j in 3:
		var a:=Vector3(-1.137,3.228,-1.224)+Z*j*.19
		var b:=Vector3(3.362,2.751,-1.224)+Z*j*.19
		pipe(a,b,.141,CINDER if j else INLET)
	for i in 6:
		var x:=-1.096+.85*i
		var top:=Vector3(x,3.383-(x+1.137)*.106,-1.404)
		hose([top-Y*.397,top,top+Z*.721,top+Z*.727-Y*.217],.023,TWINE)
	joint(start,"hopper",PIN)
