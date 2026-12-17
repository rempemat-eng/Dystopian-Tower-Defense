extends RefCounted
## Salvaged equipment on the service side of a refitted post. These
## additions are in the same mesh as the existing landing or swivel,
## so placement, training, live play and the guide share the silhouette.
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const IRON=Color("413e39")
const BRASS=Color("bd8b40")
const CANVAS=Color("b9a27b")
const STEEL=Color("8a8c82")
const RUBBER=Color("302e29")
const RED=Color("803e2a")
const GREEN=Color("475d55")
const SIDES=[-1.,1.]

static func leg(b,p:Vector3,h:float,coat:Color)->Vector3:
	var toe:=Vector3(p.x,.027,p.z)
	b.block(toe,Vector3(.173,.084,.166),.016,IRON)
	b.beam(toe,p+Y*h,.074,.078,coat)
	b.beam(toe+Y*.083,toe+Y*.194,.091,.095,STEEL)
	return p+Y*h

static func flask(b,p:Vector3,h:float,r:float,paint:Color):
	var crown:=p+Y*h
	b.pipe(p,crown,r,paint,20)
	b.pipe(crown,crown+Y*r*.48,r,STEEL,20,r*.52)
	b.pipe(crown+Y*r*.44,crown+Y*r*.73,r*.29,IRON,12)
	for v in [.171,.81]:
		var mid:=p.lerp(crown,v)
		b.pipe(mid,mid+Y*.044,r+.012,IRON,16)
		b.block(mid+Z*r,Vector3(.08,.066,.03),.006,BRASS)

static func roll(b,p:Vector3,r:float,core:Color):
	b.pipe(p-Z*.113,p+Z*.115,r*.86,core,18)
	for side:float in SIDES:
		var rim:=p+Z*.115*side
		b.pipe(rim,rim+Z*.036*side,r,IRON,18)
		b.pipe(rim+Z*.036*side,rim+Z*.044*side,r*.75,core,18)
		for j in 5:
			var ray:=X.rotated(Z,j*TAU/5.)
			b.beam(rim+Z*.046*side,rim+Z*.046*side+ray*r*.82,.027,.041,STEEL)
	b.pipe(p-Z*.184,p+Z*.184,r*.21,BRASS,10)

static func slats(b,a:Vector3,end:Vector3,width:float,c:Color,n:=6):
	for i in n:
		var p:=a.lerp(end,(i+.5)/n)
		b.beam(p-X*width*.5,p+X*width*.5,a.distance_to(end)/n+.015,.064,c.lightened(.055*sin(i*4.5)))
	for side:float in SIDES:
		var off:=X*side*width*.413-Y*.041
		b.beam(a+off,end+off,.062,.065,IRON)

static func lantern(b,p:Vector3,axis:Vector3,r:float):
	b.pipe(p-axis*r*.67,p+axis*r*.4,r,GREEN,16,r*1.09)
	b.pipe(p+axis*r*.41,p+axis*r*.68,r*1.12,IRON,16)
	b.pipe(p+axis*r*.68,p+axis*r*.7,r*.833,Color("ddbe72"),16)
	b.pipe(p+axis*r*.7,p+axis*r*.74,r*.492,Color("d9cfaa"),16)

static func mount(b,job:String,level:int,branch:int):
	if level<2:return
	var q:=branch==0
	var full:=level==3
	var rise:=1. if full else .83
	match job:
		"repeater":
			# Paired recoil screens versus a split, raised observation yoke.
			for side:float in SIDES:
				if q:
					var heel:=Vector3(-.279,-.179,side*.231)
					var tip:=heel+Vector3(.158,.607*rise,side*.141)
					b.beam(heel,tip,.082,.379,GREEN)
					b.beam(tip,tip+X*.16,.091,.057,STEEL)
					b.beam(tip-X*.172,tip,.091,.057,STEEL)
					b.beam(heel.lerp(tip,.61),heel.lerp(tip,.73),.095,.394,RED)
				else:
					var top:=Vector3(-.253,.497*rise,side*.304)
					b.beam(Vector3(-.248,-.104,.0),top,.067,.066,IRON)
					lantern(b,top,X,.124)
			if not q:b.beam(Vector3(-.253,.497*rise,-.327),Vector3(-.253,.497*rise,.327),.062,.059,STEEL)
		"sight":
			# The shooter's back, face and glass stay visible from above.
			# All tall pieces are aft of the boots on the moving cradle.
			if q:
				var heel:=Vector3(-.467,-.142,.398)
				var cap:=heel+Y*.585*rise
				b.beam(heel,heel-Z*.316,.049,.041,IRON)
				b.beam(heel,cap,.024,.022,IRON)
				b.beam(heel+Y*.225,heel-Z*.183,.032,.037,STEEL)
				for h in [.05,.147]:
					b.pipe(heel+Y*h,heel+Y*(h+.029),.031,BRASS,10)
				# Rolled range chart tied to the vane stanchion.
				b.pipe(cap-Y*.039,cap+Y*.019,.033,STEEL,10)
				b.pipe(cap-Y*.035,cap-Y*.004,.035,RED,10)
			else:
				# Skids and knee-height side rests, open ahead of the
				# elbows. No sheet across the cheek, sight or muzzle.
				for side:float in SIDES:
					var rail:=Vector3(-.276,-.123,.077+side*.31)
					b.beam(rail,rail-Z*side*.192,.039,.048,IRON)
					b.beam(rail-X*.135,rail+X*.206,.047,.029,IRON)
					for x in [-.123,.123]:
						var stud:Vector3=rail+X*x
						b.pipe(stud,stud+Y*.083,.017,STEEL,9)
					b.pipe(rail-X*.172+Y*.082,rail+X*.171+Y*.082,.048,Color("745b3f"),15)
					for x in [-.128,.113]:
						b.pipe(rail+X*x+Y*.082,rail+X*(x+.028)+Y*.082,.051,IRON,12)
		"mortar":
			if q:
				for s:float in SIDES:
					var cap:=leg(b,Vector3(.574*s,0,-.437),1.065*rise,IRON)
					b.beam(cap,cap+Y*.135,.124,.153,BRASS)
					b.beam(cap,cap-X*.253*s-Y*.171,.071,.081,IRON)
			else:
				var p:=Vector3(-.441,1.328 if full else 1.111,.054)
				b.pipe(p,p+Y*.118,.052,IRON)
				b.beam(p+Y*.122-X*.368,p+Y*.122+X*.368,.134,.078,CANVAS)
		"flak":
			if q:
				for side:float in SIDES:
					var p:=Vector3(-.241,.093,.359*side)
					b.beam(-X*.17,p,.081,.085,IRON)
					b.beam(p-X*.118,p+Vector3(.236,.162,.094*side),.162,.298,STEEL)
					b.beam(p+Vector3(.218,.147,.087*side),p+Vector3(.263,.172,.1*side),.171,.312,RED)
			else:
				var p:=Vector3(-.465,.36*rise,-.11)
				b.beam(-X*.143,p,.067,.054,IRON)
				b.pipe(p-Z*.43,p+Z*.42,.061,STEEL,10)
				for s:float in SIDES:lantern(b,p+Z*.39*s,X,.113)
		"rack":
			if q:
				# Matching inclined supply trays along the edges of the rack.
				for s:float in SIDES:
					var p:=Vector3(-.44,.419,.54*s)
					var end:=p+Vector3(.84,.781*rise,0)
					b.beam(p,end,.172,.128,GREEN)
					b.beam(p,p-Y*.32,.078,.074,IRON)
					b.beam(end,end-Y*(end.y-.1),.064,.065,IRON)
					for i in 4:
						var cross:=p.lerp(end,.11+.265*i)+Y*.069
						b.beam(cross-Z*.098,cross+Z*.098,.071,.047,BRASS)
			else:
				# Quarantine shutter on the cancellation branch.
				for side:float in SIDES:
					var stay:=leg(b,Vector3(-.035+side*.457,0,-.523),1.293*rise,IRON)
					b.beam(stay,stay+Z*.219-Y*.184,.053,.053,STEEL)
				for j in 4:
					var plank:=Vector3(-.035,1.32*rise-j*.119,-.532-.051*j)
					b.beam(plank-X*.599,plank+X*.599,.089,.114,RED if j==2 else STEEL)
		"pitch":
			if q:
				var p:=leg(b,Vector3(-.552,0,-.408),1.583*rise,IRON)
				b.pipe(p-Y*.521,p+Y*.097,.119,IRON,14)
				b.pipe(p+Y*.082,p+Y*.211,.149,STEEL,14,.114)
				b.pipe(p+Y*.21,p+Y*.216,.096,RUBBER,14)
			else:
				for j in 2:
					var p:=Vector3(-.497+.329*j,.083,-.471)
					flask(b,p,(1.334+.261*j)*rise,.151,GREEN if j else BRASS)
		"comb":
			if q:
				for s:float in SIDES:
					var hub:=leg(b,Vector3(.544*s,0,-.38),.642*rise,IRON)
					roll(b,hub,.255,BRASS)
			else:
				var top:=leg(b,Vector3(-.488,0,-.412),1.241*rise,IRON)
				b.beam(top-X*.161,top+X*.516,.172,.204,IRON)
				for j in 3:
					var lane:=top+X*(.118*j*2-.068)
					b.beam(lane-X*.046+Z*.101,lane+X*.033+Z*.101,.033,.201,BRASS)
		"block":
			if q:
				for s:float in SIDES:
					var p:=leg(b,Vector3(.549*s,0,-.36),1.267*rise,IRON)
					flask(b,p-Y*.797,.68,.113,BRASS)
					b.beam(p,p-X*s*.206-Y*.31,.071,.061,STEEL)
			else:
				var p:=leg(b,Vector3(.571,0,-.362),.799*rise,GREEN)
				roll(b,p,.292,STEEL)
		"winch":
			if q:
				var p:=leg(b,Vector3(.53,0,-.47),1.45*rise,IRON)
				roll(b,p,.23,BRASS)
			else:
				var a:=leg(b,Vector3(-.523,0,-.479),1.031*rise,IRON)
				var c:=leg(b,Vector3(.523,0,-.479),1.031*rise,IRON)
				b.beam(a,c,.122,.128,STEEL)
				for s:float in SIDES:roll(b,a.lerp(c,.5+s*.38),.201,RED)
		"standpipe":
			if q:
				var end:=leg(b,Vector3(-.477,0,-.326),1.503*rise,GREEN)
				b.pipe(end-Y*.785,end,.179,STEEL,18)
				for j in 3:
					var band:=end-Y*j*.36
					b.pipe(band,band+Y*.058,.196,BRASS,18)
			else:
				var end:=leg(b,Vector3(.433,0,-.443),.774*rise,IRON)
				roll(b,end,.331,GREEN)
		"watch":
			if q:
				var top:=leg(b,Vector3(-.401,0,-.413),1.842*rise,IRON)
				lantern(b,top,Z,.185)
				b.beam(top-Y*.317,top-Y*.65+X*.362,.052,.061,STEEL)
			else:
				var top:=leg(b,Vector3(-.398,0,-.508),1.464*rise,STEEL)
				b.beam(top,top+X*.784,.071,.069,IRON)
				b.beam(top+X*.784,Vector3(.386,.061,-.508),.064,.069,IRON)
				for i in 3:
					var bar:=top+X*.392+Y*(.152-i*.212)
					b.beam(bar-X*.514,bar+X*.514,.132,.149,GREEN if i==1 else CANVAS)
		"nest":
			# Keep the ladder-side locker. The other side now carries the field reloads.
			# A roofed relief station remains open on the ladder side.
			if q:
				for s:float in SIDES:
					var back:=Vector3(-.875,.516,-.558) if s<0. else Vector3(.952,.516,-.755)
					b.beam(Vector3(.53*s,.511,-.537),back,.071,.067,IRON)
					# Two shielded task lamps over the loading benches. Bent
					# conduit, dark metal hoods and a recessed amber lens.
					# The lights face the loaders below the gun sweep.
					var top:=back+Y*((.456 if full else .417) if s<0. else (.379 if full else .351))
					var crown:=top-Z*.134
					b.pipe(back-Y*.08,top-Y*.092,.031,IRON,9)
					b.pipe(top-Y*.092,top-Z*.071,.033,STEEL,9)
					b.pipe(top-Z*.071,crown,.032,STEEL,9)
					b.pipe(crown,crown-Y*.106,.041,IRON,10)
					var axis:=(X*.88*s-Y*.47-Z*.068).normalized()
					var lamp:=crown-Y*.215
					b.pipe(lamp-axis*.126,lamp-axis*.039,.074,IRON,12,.136)
					b.pipe(lamp-axis*.04,lamp+axis*.106,.136,GREEN,16,.169)
					b.pipe(lamp+axis*.106,lamp+axis*.129,.176,STEEL,16)
					b.pipe(lamp+axis*.129,lamp+axis*.142,.151,IRON,16)
					b.pipe(lamp+axis*.142,lamp+axis*.15,.129,BRASS,16)
					b.pipe(lamp+axis*.15,lamp+axis*.159,.111,Color("ffe1a3"),16,.094)
					var vertical:=axis.cross(X).normalized()
					for i in [-1.,0.,1.]:
						var point:Vector3=lamp+axis*.163+vertical*.066*i
						b.beam(point-X*.117,point+X*.117,.013,.014,IRON)
					var frame:=Vector3(.711*s,.575,-.026)
					if s>0.:continue
					b.beam(frame-X*s*.194,frame+X*s*.267,.802,.074,IRON)
					for i in 6:
						var slat:=frame+X*s*.214-Z*(.326-.13*i)
						b.beam(slat,slat-Y*.394,.118,.069,CANVAS.darkened(.035*(i%3)))
					for i in [.077,.323]:
						var band:Vector3=frame-Y*i+X*s*.246
						b.beam(band-Z*.418,band+Z*.418,.041,.061,GREEN)
			else:
				slats(b,Vector3(.116,.756,-1.29),Vector3(.116,.818,-.881),.73,GREEN)
				if full:
					b.block(Vector3(.116,.701,-1.294),Vector3(.643,.116,.038),.01,RED)
					for i in 5:b.block(Vector3(.04*i+.021,.701,-1.316),Vector3(.021,.062,.013),.003,CANVAS)
		"blade":
			# Bolt to the turning bed, never the stationary pad.
			if q:
				var bar:=Vector3(-.154,.511,-.491)
				for side:float in SIDES:
					var ear:=bar+X*.224*side
					b.beam(ear-Y*.236,ear,.054,.055,STEEL)
				slats(b,bar-Z*.198,bar+Z*.173+Y*.118,.709,GREEN)
			else:
				var top:=Vector3(.014,.286,-.542)
				b.block(top,Vector3(.509,.207,.156),.018,IRON)
				for j in 4:
					var rib:=top+X*(.174-.111*j)
					b.beam(rib-Y*.11-Z*.085,rib+Y*.11-Z*.085,.043,.042,STEEL)
		"gang","grit","sorter":
			# Brace the projecting hoist/chute and the off-side rolls.
			var h:float={"gang":1.98,"grit":1.16,"sorter":1.41}[job]
			var p:=Vector3(-.476,.19+h*(1. if full else .84),-.434)
			if q:
				var end:Vector3=p+{"gang":Vector3(.914,.222,0),"sorter":Vector3(.656,0,0),"grit":Vector3(.877,-.46,-.16)}[job]
				b.beam(p-Y*.884,end,.069,.073,IRON)
				if job=="gang":roll(b,end,.22,BRASS)
				elif job=="sorter":
					b.beam(end,end-Y*.61,.079,.101,GREEN)
					b.beam(p+Y*.11,end+Y*.11,.214,.061,STEEL)
				else:
					b.beam(end,end+X*.254-Y*.127,.353,.127,STEEL)
			else:
				var hub:=p-Y*.15
				for s:float in SIDES:
					var flank:=X if job=="gang" else Z
					b.beam(hub+flank*.292*s,hub-Y*.872+flank*.105*s,.089,.115,GREEN)
					b.pipe(hub+flank*.274*s,hub+flank*.347*s,.096,BRASS,12)
		"decant":
			if q:
				for i in 2:
					var tip:=Vector3(-.464+.421*i,1.49-.207*i,-.28)
					b.pipe(tip,tip+Y*(.745*rise),.126,STEEL,16)
					b.pipe(tip+Y*(.733*rise),tip+Y*(.82*rise),.181,BRASS,16)
			else:
				var head:=Vector3(.177,1.513 if full else 1.236,-.251)
				for s:float in SIDES:
					var lug:=head+X*.32*s
					b.beam(lug,lug+Y*.422,.081,.082,IRON)
				b.pipe(head+Y*.394-X*.484,head+Y*.394+X*.475,.137,STEEL,16)
		"scale":
			var heel:=Vector3(.962,1.659,-.127)
			if q:
				for i in 2:
					var p:=heel+Y*.544-X*(.194+i*.915)
					b.beam(p-Y*.099,p+Y*.313,.088,.069,IRON)
					b.pipe(p+Y*.109,p+Y*.322,.115,BRASS,12)
					b.pipe(p+Y*.318,p+Y*.363,.146,IRON,12)
			else:
				var e:=Vector3(-.741,2.375,-.127)
				b.beam(heel,e+Y*.177,.082,.068,GREEN)
				roll(b,e,.24,STEEL)
		"capstan":
			if q:
				for side:float in SIDES:
					var nut:=Vector3(.479*side,.624+(.926 if full else .667),-.335)
					b.pipe(nut,nut+Y*.274,.121,STEEL,14)
					b.pipe(nut+Y*.229,nut+Y*.291,.166,IRON,14)
			else:
				var top:=leg(b,Vector3(.52,0,-.445),1.571*rise,GREEN)
				roll(b,top,.271,BRASS)
		"bell":
			if q:
				# An open truss below the semaphore.
				var bar:=Vector3(-.028,3.047,.166)
				for side:float in SIDES:
					b.beam(bar-Y*.66,bar+X*(.84 if full else .64)*side+Y*.097*side,.065,.076,STEEL)
			else:
				var p:=Vector3(-.028,2.94,.166)
				b.pipe(p,p+Y*.551,.137,IRON,16,.248)
				b.pipe(p+Y*.538,p+Y*.607,.26,STEEL,16)
				b.pipe(p+Y*.606,p+Y*.617,.192,RUBBER,16)
		"condenser":
			if q:
				b.beam(Vector3(-.515,1.89,-.149),Vector3(.55,1.89,-.149),.114,.106,IRON)
			else:
				var p:=Vector3(-.468,1.78,-.078)
				b.beam(p-Y*.316,p+Y*.327,.083,.081,IRON)
				b.pipe(p+Y*.309-X*.213,p+Y*.309+X*.169,.122,STEEL,14)
