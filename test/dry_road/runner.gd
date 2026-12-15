extends "res://test/dry_road/shop.gd"
## Wash scouts ride the pump starter between two low-slung sample churns.
func build():
	var fork:=Vector3(-1.49,.448,0)
	var aft:=Vector3(.94,.52,0)
	var copper:=Color("a7683e")
	var blood:=Color("843a23")
	var black:=Color("322624")
	pipe(aft-Z*.66,aft+Z*.66,.069,STEEL)
	pipe(aft-Z*.166,aft+Z*.166,.139,IRON)
	var first:=p.verts.size()
	_rim(fork)
	joint(first,"wheel",fork,.448)
	for side:float in S:
		var d:=Z*side
		wheel(aft+d*.4,.52,.43,side,copper)
		first=p.verts.size()
		for i in 15:
			var a:=PI*2*i/15.
			var end:=fork+Vector3(cos(a),sin(a),0.)*.368
			pipe(fork+d*.048,end+d*.036,.007,BRIGHT,5)
		joint(first,"wheel",fork,.448)
		var run:=fork+d*.095
		var head:=Vector3(-.466,1.082,side*.107)
		var saddle:=Vector3(.265,.83,side*.139)
		var step:=Vector3(-.319,.24,side*.197)
		var hinge:=aft+d*.176
		pipe(run,head,.029,STEEL)
		pipe(run,run.lerp(head,.32),.047,IRON)
		pipe(run.lerp(head,.32),run.lerp(head,.67),.021,BRIGHT)
		pipe(run.lerp(head,.67),head,.046,copper)
		for r:float in [.06,.35,.8,.92]:pipe(run.lerp(head,r),run.lerp(head,r+.025),.057,IRON)
		pipe(run-Z*.035,run+Z*.035,.073,IRON,12)
		pipe(head,saddle,.053,blood)
		pipe(head,step,.045,blood)
		pipe(step,hinge,.051,blood)
		pipe(step,saddle,.038,IRON)
		pipe(saddle,hinge,.05,STEEL)
		pipe(saddle,hinge+Y*.32,.034,IRON)
		pipe(hinge,hinge+Y*.42,.034,IRON)
		pipe(step-X*.14,step+X*.163,.034,STEEL)
		pipe(step,step+d*.196,.031,TYRE)
		var grip:=Vector3(-.384,1.17,side*.362)
		pipe(head,grip,.024,BRIGHT)
		pipe(grip-d*.049,grip+d*.12,.035,INK)
		hose([grip-d*.058,head-X*.105-Y*.194,step-X*.082,step+X*.077+Y*.14],.017,TYRE)
		var can:=Vector3(.352,.522,side*.415)
		box(can-Y*.253,Vector3(.449,.046,.287),IRON)
		for dx:float in [-.135,.135]:
			beam(can-Y*.255+X*dx,can-Y*.255+X*dx-d*.274,.042,.044,copper)
		box(can,Vector3(.375,.433,.244),TEAL.lightened(.205 if side>0 else .0),.051)
		for dx:float in [-.121,.123]:
			box(can+X*dx,Vector3(.024,.46,.26),black)
			box(can+X*dx+d*.138+Y*.067,Vector3(.049,.051,.023),BRIGHT)
			pipe(can+X*dx+Y*.217,can+X*dx+Y*.29,.026,TEAL)
		pipe(can+Y*.291-X*.123,can+Y*.291+X*.123,.031,STEEL)
		pipe(can+Y*.21-X*.066,can+Y*.26-X*.066,.045,copper)
		tally(can+d*.128,.142,.114,side)
		hose([hinge+Y*.29,hinge+Y*.481,hinge+Y*.51+X*.278,hinge+Y*.374+X*.492],.026,IRON)
		for j in 3:
			pipe(hinge+X*.102*j+Y*.463,hinge+X*.102*j+Y*.5,.047,STEEL)
		# Pump gearing behind the side cover.
		for i in 9:
			var o:=Vector3(-.133,.312+i*.034,0.)
			pipe(o-d*.119,o+d*.133,.131 if i%2 else .15,STEEL if i%2 else IRON,12)
		var cover:=Vector3(-.279,.779,side*.157)
		pipe(cover-d*.16,cover+d*.024,.176,blood,14,.143)
		tally(cover+d*.029,.189,.146,side)
		hose([cover-Y*.189,step+Y*.055,step+Y*.06+X*.259,step+Y*.169+X*.399],.03,copper)
	box(Vector3(.272,.822,0.),Vector3(.433,.11,.388),TYRE,.037)
	pipe(Vector3(-.529,1.008,-.223),Vector3(-.529,1.008,.223),.041,BRIGHT)
	lamp(Vector3(-.632,1.035,.0),.133)
	box(Vector3(.825,.913,0.),Vector3(.458,.271,.411),blood,.041)
	for u in [-.145,.141]:box(Vector3(.825+u,.913,0.),Vector3(.028,.284,.422),IRON)
	# Bent-backed outrider, boots braced on the pegs and both hands on the grips.
	var hip:=Vector3(.264,.944,0.)
	var shoulder:=Vector3(-.031,1.355,0.)
	var coat:=Color("ae7539")
	pipe(hip,shoulder,.172,coat,12,.22)
	_round(hip,Vector3(.195,.123,.207),IRON)
	_round(shoulder,Vector3(.175,.165,.247),coat)
	for side:float in S:
		var d:=Z*side
		var knee:=Vector3(-.122,.771,.235*side)
		var boot:=Vector3(-.244,.345,.291*side)
		pipe(hip+d*.126,knee,.121,IRON,10,.095)
		pipe(knee,boot,.097,IRON,10,.072)
		_round(knee,Vector3(.099,.114,.105),STEEL)
		pipe(boot,boot+Y*.247,.085,black,10,.103)
		box(boot-X*.059,Vector3(.243,.124,.157),black,.044)
		var elbow:=Vector3(-.068,1.18,side*.332)
		var grip:=Vector3(-.384,1.205,side*.362)
		pipe(shoulder+d*.158,elbow,.104,coat,10,.084)
		pipe(elbow,grip,.079,coat,10,.053)
		_round(elbow,Vector3(.092,.088,.084),black)
		_round(grip,Vector3(.088,.073,.067),TYRE)
		pipe(shoulder-X*.056+d*.16,hip+d*.117,.032,black,6)
	var skull:=Vector3(-.225,1.542,.051)
	_round(skull,Vector3(.137,.165,.142),Color("ab7752"))
	for j in 3:
		var base:=skull-Y*.18+Y*.042*j
		pipe(base,base+Y*.05,.17-.012*j,blood.lightened(.062*j),14)
	for s:float in S:
		var eye:=skull-X*.109+Z*s*.057
		pipe(eye+X*.029,eye-X*.047,.061,IRON)
		pipe(eye-X*.046,eye-X*.06,.047,GLASS)
	_round(skull+Y*.075,Vector3(.146,.128,.159),ASH)
	pipe(skull+Y*.046,skull+Y*.077,.164,TYRE)
	pipe(skull+Y*.079,skull+Y*.115,.161,ASH,15,.152)
	# Two folds in the windward end of the rider's ochre dust wrap.
	var base_edge:=skull+Vector3(.091,-.081,-.075)
	var hem:=base_edge-Y*.106
	for i in 9:
		var t:float=(i+1)/9.
		var next:=skull+Vector3(.091+.56*t,-.081+.074*sin(t*4)+.046*t,-.075-.087*t)
		var lower:=next-Y*(.106-.047*t)
		p.quad(base_edge,next,lower,hem,Color("ce873d") if i<7 else Color("99683b"))
		base_edge=next
		hem=lower
	for j in range(5):
		var tip:=skull+Y*.144+Vector3(-.071+.036*j,0.,.0)
		pipe(tip-Y*.046,tip+Y*(.055-.003*absf(j-2)),.013,IRON)
	# Rescued scaffold brackets over the boot rests.
	for side:float in S:
		var knee:=Vector3(-.202,.706,side*.29)
		beam(knee-Y*.072,knee+Y*.102-X*.073,.144,.039,BRIGHT)
		hose([knee-X*.054+Y*.09,knee+Y*.061-X*.135,knee-X*.21-Y*.18,knee-X*.091-Y*.409],.016,STEEL)
	# A numbered survey slat replaces the long fabric streamer.
	var tip:=Vector3(1.202,1.616,-.123)
	pipe(Vector3(.741,.904,-.12),tip,.016,STEEL)
	beam(tip-X*.023,tip+X*.193,.047,.165,GOLD)
	beam(tip+X*.012,tip+X*.053,.051,.172,IRON)

const ASH=Color("d4ba85")
# Laced steering wheel from the salt line. Only the rim is solid.
func _rim(hub:Vector3):
	pipe(hub-Z*.085,hub+Z*.085,.085,STEEL,14)
	for i in 48:
		var lo:=i*TAU/48
		var hi:=(i+1)*TAU/48
		var start:=X*cos(lo)+Y*sin(lo)
		var end:=X*cos(hi)+Y*sin(hi)
		var last_a:=Vector3.ZERO
		var last_b:=Vector3.ZERO
		for row in [[.361,-.039,STEEL],[.365,.04,STEEL],[.38,.04,BRIGHT],[.396,.061,TYRE],[.435,.054,TYRE],[.443,.034,TYRE],[.443,-.034,TYRE],[.435,-.054,TYRE],[.396,-.061,TYRE],[.38,-.04,TYRE],[.361,-.039,STEEL]]:
			var a:Vector3=hub+start*row[0]+Z*row[1]
			var b:Vector3=hub+end*row[0]+Z*row[1]
			if last_a!=Vector3.ZERO:p.quad(last_a,last_b,b,a,row[2])
			last_a=a
			last_b=b
		if i%2==0:beam(hub+start*.443,hub+end*.443,.103,.014,IRON)
