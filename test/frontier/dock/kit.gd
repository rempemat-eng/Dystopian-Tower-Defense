extends "res://test/dry_road/finals/carrier.gd"
## Stock cut on the quay. Models are in the workshop's real metre scale.
const BLUE:=Color("456875")
const SLAB:=Color("847668")
const POT:=Color("934033")
const GREY:=Color("a5aca1")
const BLEACH:=Color("e9d8b8")
const OAK:=Color("906b44")
const DIAL:=Vector3(-.2,3.15,-.72)

func sling():
	# A tank pontoon hung from two yokes on a shortened launch tractor.
	chassis(-2.66,2.77,1.07,2.468)
	# A launch tug. The driver looks past the exposed pack on the
	# starboard rail. Nothing above the driving well competes with the sling.
	axle(-1.851,.537,1.16,.412,OXIDE)
	axle(1.791,.656,1.185,.534,STEEL)
	powerpack(Vector3(-1.477,1.355,.653),.74)
	var seat:=Vector3(-1.175,1.937,-.614)
	box(seat-Y*.316,Vector3(.571,.557,.572),BLUE,.052)
	box(seat+X*.281+Y*.219,Vector3(.106,.512,.612),BLACK,.035)
	var tiller:=seat-X*.615+Y*.389
	hoop(tiller,Vector3(-.65,.76,0),.219,.02,IRON)
	pipe(tiller,tiller-X*.284-Y*.498,.051,STEEL)
	box(Vector3(-2.109,1.59,-.589),Vector3(.54,.506,1.118),BLUE,.064)
	Operator.fit(self,seat,"driver",SAND,.99,[tiller-Z*.199,tiller+Z*.199])
	for rail:float in [-1.148,-.058]:
		var foot:=Vector3(-.829,1.354,rail)
		pipe(foot,foot+Y*1.62,.063,SIGNAL)
		pipe(foot+Y*1.62,foot+Y*.376-X*1.453,.046,SIGNAL)
		pipe(foot+Y*.387,foot+Y*.387-X*1.453,.038,IRON)
	pipe(Vector3(-.829,2.971,-1.148),Vector3(-.829,2.971,-.058),.064,SIGNAL)
	# Split rubber fender and a tow eye in place of the road fleet plough.
	for i in 5:
		var stop:=Vector3(-2.628,.985,.48*(i-2))
		box(stop,Vector3(.321,.57,.411),GUM,.092)
		box(stop+Y*.211-X*.166,Vector3(.026,.079,.346),CHALK)
	hoop(Vector3(-2.556,1.49,0),Z,.148,.045,OXIDE)
	for s:float in S:
		var w:=Z*s
		lamp(Vector3(-2.69,1.218,1.02*s),.135)
		var bar:=Vector3(.951,1.461,1.145*s)
		beam(bar-X*1.418,bar+X*1.747,.109,.15,PETROL)
		for x:float in [-.323,2.236]:
			var foot:=X*x+Y*1.336+w*1.103
			beam(foot,foot+Y*2.374,.131,.171,SIGNAL)
			beam(foot+Y*1.812,foot+Y*2.391-w*.443,.073,.109,OXIDE)
			nut(foot+Y*.341+w*.086,w,.063)
			var pin:=foot+Y*2.379-w*.468
			hoop(pin-Y*.145,Z,.124,.044,IRON)
			pipe(pin-Y*.17,Vector3(x,2.979,s*.818),.041,BLACK)
		var sill:=bar-Y*.282
		for i in 3:
			var q:=sill-X*(1.106-.143*i)-Y*i*.168
			box(q,Vector3(.479,.086,.371),STEEL)
			beam(q,q+Y*(.174+i*.165),.071,.083,IRON)
	for x:float in [-.323,2.236]:
		beam(Vector3(x,3.711,-1.23),Vector3(x,3.711,1.23),.173,.161,SIGNAL)
	# Two opposed falls rise to a lifting eye. The empty wedge between
	# tank and eye is the recognition mark even with all side plates gone.
	var pin:=Vector3(.943,4.696,0.)
	hoop(pin+Y*.259,Z,.272,.068,SIGNAL,21)
	pipe(pin-Z*.321,pin+Z*.321,.102,STEEL,13)
	for x:float in [-.323,2.236]:
		for s:float in S:
			var toe:=Vector3(x,3.745,.824*s)
			beam(toe,pin+Z*s*.231,.105,.146,SIGNAL)
			nut(toe,Z*s,.087)
	var centre:=Vector3(.945,2.301,0.)
	vessel(centre,3.145,.799,POT,2)
	for x:float in [-.323,2.236]:
		hoop(X*x+Y*2.301,X,.821,.055,BLACK,26)
		for s:float in S:
			beam(X*x+Y*1.343+Z*s*.764,X*x+Y*1.847+Z*s*.628,.109,.145,STEEL)
	for s:float in S:
		var side:=centre+Z*.81*s
		tally(side,.623,.366,s)
		for k in 3:
			var t:=side+X*(.564+.204*k)
			bruise(t,X*.086,Y*.029,Z*s)
	var first:=p.verts.size()
	for s:float in S:
		var lip:=centre+Z*.881*s
		for step in 3:
			var plate:=lip+X*(step-1)*.774
			box(plate,Vector3(.732,1.091,.054),SIGNAL if step==1 else STEEL,.054)
			beam(plate+Y*.512,plate+Y*.514+Z*s*.194,.098,.058,IRON)
			beam(plate+Y*.512+Z*s*.194,plate-Y*.501,.072,.054,OXIDE)
			for k:float in S:nut(plate+X*.296*k+Y*.429+Z*.029*s,Z*s)
		beam(lip-X*1.242,lip+X*1.25,.134,.125,IRON)
	joint(first,"guard",centre)

func shop():
	# Two ex-pontoon ballast tanks flank a wheeled capstan shop. The travelling
	# beam on the roof drops the skirts over the sponsons in the second descent.
	chassis(-4.68,4.629,1.446,3.23)
	for x:float in [-3.34,-1.518,1.427,3.291]:axle(x,.779,1.44,.6,RAIL if x>0 else RUST)
	# A mobile slipway. The front is an actual flared bow with a
	# continuous rubbing strake, freeing the bridge crew to see both sides.
	var stem:=Vector3(-4.973,2.857,0.)
	var keel:=Vector3(-4.676,1.421,0.)
	for s:float in S:
		var chine:=Vector3(-2.116,1.65,1.551*s)
		var shoulder:=Vector3(-3.592,2.68,1.675*s)
		var aft:=Vector3(-1.538,2.756,1.627*s)
		var fore:=Vector3(-3.821,1.524,1.22*s)
		var deck:=Vector3(-1.531,2.756,0.)
		for panel in [[keel,stem,shoulder,fore],[fore,shoulder,aft,chine],[chine,aft,deck,Vector3(-2.12,1.64,0)]]:
			p.quad(panel[0],panel[1],panel[2],panel[3],PETROL if s>0 else BLUE)
		p.quad(stem,shoulder,aft,deck,RAIL)
		for rib in [[keel,stem],[stem,shoulder],[shoulder,aft],[fore,shoulder],[chine,aft]]:
			beam(rib[0],rib[1],.103,.143,IRON)
		for t in [.31,.79]:
			var stripe:=stem.lerp(keel,t)
			var knuckle:=shoulder.lerp(fore,t)
			beam(stripe,knuckle,.081,.101,SALT if t<.4 else RUST)
			beam(knuckle,aft.lerp(chine,t),.08,.101,SALT if t<.4 else RUST)
		for x:float in [-3.49,-2.831]:
			var cleat:=Vector3(x,2.743,1.24*s)
			pipe(cleat,cleat+Y*.45,.143,BLACK)
			pipe(cleat+Y*.436,cleat+Y*.526,.195,SAND)
		beam(Vector3(-4.076,2.765,.866*s),Vector3(-1.622,3.24,1.273*s),.078,.097,OXIDE)
	for s:float in S:
		var w:=Z*s
		lamp(Vector3(-4.09,2.79,.879*s),.176)
		var o:=Vector3(1.284,2.434,1.063*s)
		vessel(o,5.786,.664,PETROL if s<0. else BLUE,3)
		var deck:=Vector3(1.302,3.258,s*1.682)
		stave(deck-X*3.068,deck+X*3.023,w,.776,7,BRIGHT)
		for x:float in [-1.762,.34,2.168,4.317]:
			var q:=Vector3(x,1.734,s*.177)
			beam(q,q+Y*1.484,.149,.181,IRON)
			beam(q+Y*1.471,q+Y*1.471+w*1.559,.136,.152,STEEL)
		for i in 6:
			var lo:=o+X*(i-2.5)*.939+w*.71
			beam(lo-Y*.482,lo-Y*.739-w*.284,.105,.113,OXIDE)
			beam(lo,lo+Y*.71-w*.142,.082,.135,IRON)
			var first:=p.verts.size()
			box(lo,Vector3(.891,1.274,.053),POT if i%2 else OXIDE,.027)
			nut(lo-X*.344+Y*.553+w*.028,w,.054)
			nut(lo+X*.344+Y*.553+w*.028,w,.054)
			beam(lo-X*.403-Y*.502+w*.035,lo+X*.399+Y*.521+w*.035,.046,.069,COPPER)
			joint(first,"plate",lo,i+1 if s>0 else i+7)
	box(Vector3(1.268,3.202,0),Vector3(6.31,.153,3.427),RAIL,.08)
	booth(Vector3(-.636,3.258,.016),1.927,2.612,BLUE,CHALK,.031)
	# Raised pilot house, mast lamp and paired, bent ventilator cowls.
	for s:float in S:
		var vent:=Vector3(.662,3.26,s*1.041)
		pipe(vent,vent+Y*1.93,.21,OXIDE,16)
		pipe(vent+Y*1.91,vent+Y*2.19-X*.255,.22,OXIDE,16,.287)
		pipe(vent+Y*2.19-X*.255,vent+Y*2.19-X*.46,.296,OXIDE,16)
		pipe(vent+Y*2.19-X*.457,vent+Y*2.19-X*.472,.241,INK,16)
	beam(Vector3(-.58,5.445,-.844),Vector3(-.58,5.445,.844),.062,.064,STEEL)
	var bench:=Vector3(1.651,3.777,.522)
	box(bench,Vector3(1.925,1.058,1.071),RAIL,.065)
	stair(Vector3(4.643,.761,0.),X,2.49,8)
	for s:float in S:
		var w:=Z*s
		for x:float in [1.32,3.51]:
			var foot:=Vector3(x,3.255,s*1.344)
			var crown:=Vector3(x,6.278,s*.879)
			beam(foot,crown,.151,.22,SIGNAL)
			beam(crown,foot+X*.697,.075,.112,RUST)
			beam(crown,crown-w*.917,.161,.221,SAND)
			nut(foot+Y*.123+w*.107,w,.068)
			nut(crown+w*.112,w,.042)
		beam(Vector3(1.298,6.31,.873*s),Vector3(4.318,6.31,.873*s),.156,.128,SIGNAL)
		for i in 3:
			var pipe_:=Vector3(2.861+i*.213,3.291,s*.687)
			pipe(pipe_,pipe_+Y*.876,.087,IRON)
			pipe(pipe_+Y*.819,pipe_+Y*.944,.118,CHALK)
		var apron:=Vector3(-1.798,3.164,1.229*s)
		beam(apron,apron-X*.814-Y*1.457,.114,.169,STEEL)
	beam(Vector3(3.51,6.278,-.837),Vector3(3.51,6.278,.837),.23,.246,STEEL)
	var q:=Vector3(3.51,5.95,0)
	pipe(q-Z*.72,q+Z*.72,.23,INK,18)
	for s:float in S:
		var anchor:=q+Z*.34*s
		pipe(anchor,anchor-Y*.774,.029,STEEL)
		pipe(anchor,anchor+Y*.346,.094,IRON)
	hoop(q-Y*.944,X,.362,.069,SIGNAL)
	var first:=p.verts.size()
	pipe(Vector3(-.64,5.28,0),Vector3(-.64,5.746,0),.154,SIGNAL,12)
	joint(first,"alarm",Vector3(-.64,5.28,0))
	for s:float in S:reel(Vector3(1.712,4.751,s*.482),.372)

func scale_post(level:int,branch:int):
	var ticket:=branch==1
	# A cast beam balance with its knife edge over a compact signal cabin.
	box(Y*.115,Vector3(2.902,.29,2.502),SLAB,.08)
	for s:float in S:
		for d:float in S:
			var q:=Vector3(1.184*s,.229,.974*d)
			box(q+Y*.145,Vector3(.396,.382,.391),IRON,.045)
			nut(q+Y*.346,Y,.063)
			beam(q,q+Y*1.921,.152,.162,STEEL)
			beam(q+Y*.766,q+Y*1.528-X*s*.692,.086,.111,IRON)
		beam(Vector3(-1.374,1.197,.966*s),Vector3(1.393,1.197,.966*s),.162,.184,PETROL)
	for i in 11:
		box(Vector3(.021,1.284,(i-5)*.216),Vector3(2.807,.095,.21),OAK.lightened((i%3)*.035))
	# Mechanical transfer from scale pit, with a pivoting dial needle.
	var foot:=Vector3(-.206,.277,-.52)
	pipe(foot,foot+Y*2.93,.178,RAIL)
	pipe(foot-Y*.061,foot+Y*.153,.261,OXIDE,16)
	var head:=DIAL+Z*.153
	pipe(head+Z*.181,head-Z*.174,.706,IRON,30)
	pipe(DIAL,DIAL-Z*.053,.624,SIGNAL,30)
	pipe(DIAL-Z*.051,DIAL-Z*.077,.545,BLEACH,30)
	for j in 17:
		var d:=Y.rotated(Z,(j-8)*.215)
		beam(DIAL-Z*.087+d*.487,DIAL-Z*.087+d*(.331 if j%4==0 else .427),.041,.033,OXIDE if j>=14 else INK)
	var first:=p.verts.size()
	var hub:=DIAL-Z*.118
	pipe(hub+Z*.048,hub-Z*.046,.101,IRON,9)
	beam(hub,hub+Y*.492,.052,.043,OXIDE)
	joint(first,"needle",hub)
	stair(Vector3(1.514,.019,.447),X,1.321,5)
	var bar:=Vector3(-.376,2.413,.48)
	pipe(bar-Z*.591,bar+Z*.485,.066,IRON)
	for s:float in S:
		var end:=bar+Z*.346*s
		beam(end,end-Y*1.088,.072,.072,PETROL)
	Operator.fit(self,Vector3(.356,2.241,.427),"rigger",SAND,.95,[bar-Z*.226,bar+Z*.226])
	var pan:=Vector3(-.757,1.731,-.266)
	box(pan,Vector3(.727,.457,1.729),PETROL,.044)
	beam(pan-Y*.216,pan-Y*.394,.341,.447,IRON)
	if level<2:return
	var tint:=BLUE if ticket else SIGNAL
	for s:float in S:
		var arm:=Vector3(1.101*s,1.333,-.93)
		beam(arm,arm+Y*2.727,.111,.154,OXIDE)
		beam(arm+Y*2.591,arm+Y*2.604+Z*1.941,.091,.119,IRON)
		beam(arm+Y*1.969,arm+Z*.727+Y*2.595,.094,.084,STEEL)
		beam(arm+Y*1.39,arm+Y*1.39+X*.475*(-s),.156,.156,tint)
	for j in 9:
		var pos:=Vector3(.0,3.983+.064*sin(j*.44),-.586+.19*j)
		box(pos,Vector3(2.732,.064,.21),tint.darkened((j%3)*.064))
		beam(pos-X*1.387+Y*.039,pos+X*1.387+Y*.039,.035,.038,IRON)
	if ticket:
		box(Vector3(-1.113,2.347,-.867),Vector3(.63,.641,.569),PETROL,.071)
		for i in 3:
			var strip:=Vector3(-1.112,2.398-.095*i,-1.167)
			beam(strip-X*.222,strip+X*.222,.042,.034,CHALK)
	else:
		var lever:=Vector3(1.09,2.611,-1.017)
		for i in 4:
			var ear:=lever+Y*(.12*i-.177)
			pipe(ear,ear+Y*.117,.268,IRON if i%2 else RUST,16)
	if level<3:return
	for s:float in S:
		var toe:=Vector3(1.107*s,3.943,.061)
		var pivot:=Vector3(0,4.644,.061)
		beam(toe,pivot,.122,.132,STEEL)
		pipe(pivot-Z*.112,pivot+Z*.117,.128,IRON,14)
		if ticket:box(toe+Y*.316,Vector3(.212,.596,.292),RAIL,.055)
	first=p.verts.size()
	var arm:=Vector3(0,4.644,.061)
	beam(arm-X*1.418,arm+X*1.418,.122,.184,tint)
	if ticket:
		for j in 2:
			var o:=arm-X*(1.15-.353*j)
			pipe(o-Z*.271,o+Z*.271,.265,SALT,18)
			pipe(o-Z*.368,o+Z*.368,.103,IRON,8)
		box(arm+X*.84,Vector3(.683,.387,.382),BLUE,.041)
	else:
		for s:float in S:
			var q:=arm+X*1.244*s
			pipe(q,q-Y*.492,.048,IRON)
			for i in 3:pipe(q-Y*(.221+.079*i),q-Y*(.284+.079*i),.207+i*.038,OXIDE,16)
	joint(first,"beam",arm)
