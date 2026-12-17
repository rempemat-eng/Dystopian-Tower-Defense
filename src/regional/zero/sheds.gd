extends RefCounted
## A spur from every door. The overhead trolley is fenced inside the
## engine shop. Side sheets change from paint to bare tin at the repair.
const B=preload("res://src/fieldworks.gd")
const Kit=preload("res://src/regional/regions/site_kit.gd")
const Yard=preload("res://src/regional/workyards.gd")
const West=preload("res://src/regional/west_plant.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const IRON=Color("333536")
const PIPE=Color("3f655e")
const PLATE=Color("a29b82")
const OX=Color("905639")
const STONE=Color("807363")
const LIP=Color("57483a")
const ZINC=Color("6c7372")
const BRICK=Color("834e37")
const OAK=Color("88634a")
const BRASS=Color("ac7843")
const ROAD=Color("9c7b5c")

static func track(b:B,route:Array,n:int):
	West.drive(b,route,n,ROAD,.006+.0003*n,.659 if n%2 else .745)

static func shed(b:B,o:Vector3,half:Vector2,h:float,coat:Color,serial:String,open:=true):
	var w:=half.x-.054
	var d:=half.y-.08
	b.block(o+Y*.067,Vector3(2.*w+.082,.172,2.*d+.1),.089,STONE)
	b.block(o+Y*(h*.47),Vector3(2.*w-.1,h*.94,2.*d-.092),.056,coat.darkened(.19))
	var rise:=.31 if d<1.3 else .54
	var crown:=o+Y*(h+rise)
	for side:float in [-1.,1.]:
		var end:=o+X*side*w
		b.triangle(end-Z*d+Y*(h-.16),end+Z*d+Y*(h-.16),end+Y*(h+rise),coat)
		for i in 9:
			var edge:=end-Z*d*(.91-.228*i)
			b.beam(edge+Y*.134,edge+Y*(h+rise*(1.-absf(i-4)/4.)-.015),.031,.053,coat.lightened(.06*sin(i)))
		for sz:float in [-1.,1.]:
			var leg:=end+Z*sz*d
			b.beam(leg,leg+Y*h,.076,.088,IRON)
			b.beam(leg+Y*h,end+Y*(h+rise),.057,.066,IRON)
			b.block(leg+Y*.195,Vector3(.124,.39,.135),.021,STONE)
		var arr:=[coat,ZINC,OX,LIP,coat,PLATE.darkened(.31),coat,ZINC] if w>1.4 else [coat,ZINC,OX,coat]
		b.roof(crown,Z*(d+.109)*side-Y*rise,2.*w+.176,arr)
	# Horizontal purlins carry the sliding door track and an offset light.
	var face:=o+Z*d
	for high in [.23,h-.174]:
		b.beam(face-X*w+Y*high,face+X*w+Y*high,.097,.098,OAK)
	var door:=face-X*w*.315+Y*.145
	var dw:=minf(.67,w*.42)
	var dh:=minf(1.57,h-.43)
	b.block(door+Y*dh*.5,Vector3(dw*2.,dh,.087),.029,IRON)
	for side:float in [-1.,1.]:
		var post:=door+X*side*dw
		b.beam(post,post+Y*dh,.121,.095,ZINC)
	for i in 9:
		if open and i<5:continue
		var plank:=door+X*(dw*((i+.5)/4.5-1.))+Z*.064
		b.beam(plank,plank+Y*dh,dw*.206,.063,coat.lightened(.05*cos(i*7.41)))
	var rail:=door+Y*(dh+.064)+Z*.081
	b.beam(rail-X*(dw+.179),rail+X*dw*2.,.069,.055,IRON)
	var win:=face+X*w*.53+Y*(h*.578)+Z*.027
	b.block(win,Vector3(w*.626,.44,.061),.012,IRON)
	for j in 4:
		b.block(win+X*(j-1.5)*w*.141+Z*.034,Vector3(w*.129,.332,.043),.012,ZINC.darkened(.07*(j%3)))
	b.beam(win-X*.314*w-Y*.225,win+X*.314*w-Y*.225,.168,.05,LIP)
	Kit.plate(b,face+X*(w*.55)+Y*.47+Z*.04,serial,.59,.26,IRON,.135)

static func buildings(b:B):
	var engine:=Vector3(6.26,0.,-8.14)
	shed(b,engine,Vector2(1.97,1.93),2.01,PIPE,"06")
	Yard.vent(b,engine+Y*2.62,.988)
	b.beam(engine+Vector3(-.65,1.8,1.78),engine+Vector3(-.65,1.8,2.53),.092,.109,IRON)
	b.beam(engine+Vector3(-.65,2.08,1.66),engine+Vector3(-.65,1.8,2.455),.051,.047,ZINC)
	var sheave:=engine+Vector3(-.65,1.68,2.39)
	b.pipe(sheave-X*.087,sheave+X*.087,.126,OX,12)
	b.pipe(sheave,sheave-Y*.47,.018,IRON,6)
	b.beam(sheave-Y*.47,sheave-Y*.55+X*.056,.05,.053,BRASS)
	b.beam(sheave-Y*.55+X*.056,sheave-Y*.51+X*.128,.05,.053,BRASS)
	track(b,[Vector2(5.62,-6.24),Vector2(5.77,-5.19),Vector2(5.07,-4.22),Vector2(4.15,-3.97)],7)
	# Small upright furnace with return pipe carried on sleepers into
	# the wall of the engine room. No header goes across a carriageway.
	var boiler:=Vector3(10.36,0,-8.71)
	b.block(boiler+Y*.091,Vector3(2.46,.191,2.209),.134,STONE)
	b.pipe(boiler+Y*.18,boiler+Y*1.74,.805,LIP,20,.69)
	for j in 5:
		b.pipe(boiler+Y*(.33+j*.311),boiler+Y*(.401+j*.311),.852-j*.023,IRON,24)
	b.pipe(boiler+Y*1.73,boiler+Y*2.13,.687,OX,18,.245)
	b.pipe(boiler+Y*2.13,boiler+Y*3.31,.156,IRON,16,.115)
	for h in [2.24,2.97,3.26]:b.pipe(boiler+Y*h,boiler+Y*(h+.052),.163,ZINC,16)
	b.supply(boiler-X*.7+Y*.51,engine+Vector3(1.83,.51,-.57),.129,.0,PIPE)
	var grate:=boiler+Z*.826+Y*.654
	b.block(grate,Vector3(.681,.603,.198),.047,IRON)
	for i in 6:b.beam(grate+Vector3(-.252,.081*i-.202,.111),grate+Vector3(.252,.081*i-.202,.111),.027,.024,ZINC)
	b.bay(Vector3(-6.81,0,-7.44),[OX,ZINC,OX,PIPE,PLATE.darkened(.2)])
	track(b,[Vector2(-7.41,-6.48),Vector2(-7.58,-4.96),Vector2(-7.11,-3.11),Vector2(-6.28,-1.43)],5)
	shed(b,Vector3(-12.91,0,2.83),Vector2(2.24,1.07),1.77,BRICK,"04",false)
	shed(b,Vector3(-9.18,0,4.17),Vector2(1.13,.73),1.53,ZINC,"05")
	track(b,[Vector2(-13.6,3.92),Vector2(-13.72,5.42),Vector2(-14.64,6.57),Vector2(-15.17,9.12)],9)
	track(b,[Vector2(-9.4,4.93),Vector2(-9.41,5.46),Vector2(-10.96,6.62),Vector2(-12.25,6.84),Vector2(-14.61,6.63)],11)

static func reel(b:B,p:Vector3,r:float):
	var drum:=p+Y*(r+.011)
	for side:float in [-1.,1.]:
		var edge:=drum+X*side*.373
		b.pipe(edge-X*.036,edge+X*.036,r,OX,16)
		b.pipe(edge+X*side*.031,edge+X*side*.079,r*.31,IRON,10)
		for i in 7:
			var v:=Z.rotated(X,TAU*i/7.)
			b.beam(edge+X*side*.039+v*r*.18,edge+X*side*.041+v*r*.946,.034,.048,LIP)
		var shoe:=p+Z*r*.47*side+Y*.043
		b.beam(shoe-X*.448,shoe+X*.448,.109,.085,OAK)
	for i in 9:
		var loop:=drum+X*(.074*i-.331)
		b.pipe(loop,loop+X*.072,r*(.67+.005*i),IRON.lightened(.026*(i%4)),15)
	b.beam(p-Z*(r+.038),drum+Y*r*.72-Z*.262,.047,.034,PLATE)
	b.beam(drum+Y*r*.72-Z*.262,drum+Y*r*.729+Z*.241,.047,.034,PLATE)
	b.beam(drum+Y*r*.729+Z*.241,p+Z*(r+.05),.047,.034,PLATE)

static func wash(b:B):
	# Decanting bench. Floc settles in the open trough and the screened
	# water goes through a suction pump to the two rinse baths.
	var floor_:=Vector3(9.22,.013,8.82)
	track(b,[Vector2(4.07,4.13),Vector2(5.18,5.28),Vector2(6.88,6.33),Vector2(9.63,6.52),
		Vector2(12.93,6.29),Vector2(15.03,5.68),Vector2(16.62,4.06),Vector2(18.,2.75),
		Vector2(18.18,1.07),Vector2(17.13,-1.23)],2)
	track(b,[Vector2(6.98,6.43),Vector2(4.09,6.87),Vector2(2.6,7.41),Vector2(1.32,8.)],3)
	track(b,[Vector2(14.73,-1.47),Vector2(15.24,-2.81),Vector2(16.87,-3.66),Vector2(17.81,-5.36),Vector2(18.66,-6.24)],4)
	track(b,[Vector2(10.34,-7.91),Vector2(11.78,-6.47),Vector2(14.24,-6.09),Vector2(16.76,-5.49),Vector2(17.4,-4.92)],6)
	for x in 7:
		for z in 3:
			var slab:=floor_+Vector3((x-3)*1.184,.021,(z-1)*.866)
			b.block(slab,Vector3(1.18,.101,.861),.032,STONE.darkened(.039*((x+z)%3)))
	var trough:=floor_+Vector3(-2.28,.068,-.016)
	b.block(trough+Y*.316,Vector3(3.19,.633,1.71),.074,LIP)
	for side:float in [-1.,1.]:
		var beam:=trough+Y*.666+Z*.814*side
		b.beam(beam-X*1.605,beam+X*1.605,.11,.098,ZINC)
		var end:=trough+Y*.659+X*1.536*side
		b.beam(end-Z*.825,end+Z*.825,.109,.101,PIPE)
		for x in 7:
			var foot:=beam+X*(x-3)*.482+Z*side*.047
			b.beam(foot,foot-Y*.648,.042,.074,IRON)
	for j in 3:
		var cell:=trough+Y*.639+X*(j-1)*1.009
		b.block(cell,Vector3(.968,.014,1.526),.006,[Color("795543"),Color("766551"),Color("475752")][j])
		for i in 5:
			var ripple:=cell-X*(.281-.106*i)+Y*.011+Z*sin(5.615*i+j)*.564
			b.line(ripple,ripple+Z*(.106+.026*i),.018,Color("8e8171"))
	for dx:float in [-.49,.51]:
		var grate:=trough+X*dx+Y*.7
		b.beam(grate-Z*.804,grate+Z*.804,.041,.107,IRON)
	var motor:=floor_+Vector3(.016,.081,0)
	b.pump_motor(motor)
	var mouth:=motor+Y*.442
	b.pipe(mouth,trough+Y*.443+X*1.524,.092,PIPE,10)
	var header:=mouth+Z*.942
	b.pipe(mouth,header,.094,PIPE,10)
	b.supply(header,header+X*3.17,.097,.115,PIPE)
	for i in 2:
		var tub:=floor_+X*(1.415+i*1.716)-Z*.241+Y*.078
		Yard.basin(b,tub,.724 if i==0 else .637,OX if i else PIPE,Color("496d64") if i else Color("425550"))
		b.pipe(header+X*(1.417+i*1.716),tub+Y*.406+Z*.487,.078,PIPE,10)
	var edge:=floor_+Z*1.287
	b.fence(edge-X*4.141,edge+X*4.128,5)
	b.fence(edge+X*4.128,edge+X*4.128-Z*2.143,2)
