extends "res://test/dry_road/shop.gd"
## Wash scouts ride the pump starter between two low-slung sample churns.
const Worker=preload("res://test/dry_road/worker.gd")

func build():
	var fork:=Vector3(-1.49,.448,0)
	var aft:=Vector3(.94,.52,0)
	var copper:=Color("a7683e")
	var blood:=Color("843a23")
	var black:=Color("322624")
	pipe(aft-Z*.293,aft+Z*.293,.069,STEEL)
	pipe(aft-Z*.062,aft+Z*.062,.114,IRON)
	var first:=p.verts.size()
	_rim(fork)
	joint(first,"wheel",fork,.448)
	_fork_guard(fork)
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
		var hinge:=aft+d*.036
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
		pipe(saddle,Vector3(.87,1.243,.067*side),.034,IRON)
		pipe(hinge,Vector3(.87,1.343,.067*side),.034,IRON)
		pipe(step-X*.14,step+X*.163,.034,STEEL)
		pipe(step,step+d*.196,.031,TYRE)
		var grip:=Vector3(-.384,1.17,side*.362)
		pipe(head,grip,.024,BRIGHT)
		pipe(grip-d*.049,grip+d*.12,.035,INK)
		hose([grip-d*.058,head-X*.105-Y*.194,step-X*.082,step+X*.077+Y*.14],.017,TYRE)
		var can:=Vector3(.152,.522,side*.415)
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
		# The breather loops out behind the high-mounted starter box.
		var lug:=Vector3(.94,1.242,0.)+d*.137
		hose([lug,lug+X*.142,lug+X*.24+Y*.169,lug+X*.361+Y*.189],.026,IRON)
		for j in 3:
			var cap:=Vector3(.851+j*.102,1.386,.124*side)
			pipe(cap,cap+Y*.037,.047,STEEL)
		# Pump gearing behind the side cover.
		for i in 9:
			var o:=Vector3(-.133,.312+i*.034,0.)
			pipe(o-d*.119,o+d*.133,.131 if i%2 else .15,STEEL if i%2 else IRON,12)
		var cover:=Vector3(-.279,.779,side*.157)
		pipe(cover-d*.16,cover+d*.024,.176,blood,14,.143)
		tally(cover+d*.029,.189,.146,side)
		hose([cover-Y*.189,step+Y*.055,step+Y*.06+X*.259,step+Y*.169+X*.399],.03,copper)
	box(Vector3(.244,.822,0.),Vector3(.337,.11,.366),TYRE,.037)
	pipe(Vector3(-.529,1.008,-.223),Vector3(-.529,1.008,.223),.041,BRIGHT)
	lamp(Vector3(-.632,1.035,.0),.133)
	# Narrow central clevis through the axle gap. Even on full lean,
	# both starter case straps pass above the tread.
	box(Vector3(.825,1.316,0.),Vector3(.458,.271,.379),blood,.041)
	for u in [-.145,.141]:box(Vector3(.825+u,1.316,0.),Vector3(.028,.284,.39),IRON)
	# Bent-backed outrider, boots braced on the pegs and both hands on the grips.
	Worker.fit(self,Vector3(.264,.944,0.),"rider",Color("ae7539"),1.,
		[Vector3(-.384,1.18,-.381),Vector3(-.384,1.18,.381)],
		[Vector3(-.244,.335,-.291),Vector3(-.244,.335,.291)])
	# Rescued scaffold brackets over the boot rests.
	for side:float in S:
		var knee:=Vector3(-.202,.706,side*.29)
		beam(knee-Y*.072,knee+Y*.102-X*.073,.144,.039,BRIGHT)
		hose([knee-X*.054+Y*.09,knee+Y*.061-X*.135,knee-X*.21-Y*.18,knee-X*.091-Y*.409],.016,STEEL)
	# A numbered survey slat replaces the long fabric streamer.
	var tip:=Vector3(1.202,1.616,-.123)
	pipe(Vector3(1.026,1.307,-.12),tip,.016,STEEL)
	beam(tip-X*.023,tip+X*.193,.047,.165,GOLD)
	beam(tip+X*.012,tip+X*.053,.051,.172,IRON)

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
		if i%2==0:
			# The generic beam swaps axes near vertical. Always put the
			# wide face across the tread, including the two end blocks.
			var upright:=absf((end-start).normalized().y)>=.99
			beam(hub+start*.443,hub+end*.443,.014 if upright else .103,.103 if upright else .014,IRON)

func _fork_guard(hub:Vector3):
	# A fixed spray lip at the old forward limit. Keep both braces clear
	# of the turning rim and close around the original dropout bolts.
	var r:=.4943897
	for i in 18:
		var t:=PI*(.37+.63*i/18.)
		var u:=PI*(.37+.63*(i+1)/18.)
		var a:=hub+Vector3(cos(t),sin(t),0.)*r
		var b:=hub+Vector3(cos(u),sin(u),0.)*r
		var width:=Z*.087
		p.quad(a-width,b-width,b+width,a+width,STEEL if i in [0,14] else IRON)
		for side:float in S:
			var edge:=width*side
			p.quad(a+edge,b+edge,hub.lerp(b,.977)+edge,hub.lerp(a,.977)+edge,STEEL)
	for side:float in S:
		var toe:=hub+Z*side*.119
		for t:float in [1.427,2.598]:
			var head:=hub+Vector3(cos(t),sin(t),0.)*(r-.009)+Z*.083*side
			pipe(toe,head,.009,IRON,7)
			pipe(head,head+Z*.018*side,.018,BRIGHT,6)
