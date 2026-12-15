extends "res://test/dry_road/finals/rake.gd"
## The inland outfit works the last usable horse lock. A crawler lifted
## from a kiln and a shortened pump truck share the rope makers' tackle.
const BLUE:=Color("477172")
const INDIGO:=Color("3e5056")
const OAK:=Color("9b7047")
const CUT:=Color("c49b63")
const HEMP:=Color("b49560")
const TIN:=Color("7b8684")
const HAWSE=preload("res://src/regional/canal/sockets.gd").HAWSE
const HEAD=preload("res://src/regional/canal/sockets.gd").HEAD

func sheave(q:Vector3,r:float,b:float,tint:Color,turn:=true):
	var first:=p.verts.size()
	pipe(q-Z*b,q+Z*b,r*.72,BAR,20)
	for j in 9:
		var a:=q+Z*(j-4)*b*.213
		pipe(a-Z*.097*b,a+Z*.098*b,r*.832,HEMP if j%4 else OAK,26)
	for s:float in S:
		var w:=Z*s
		var at:=q+w*b
		pipe(at-w*.048,at+w*.031,r,tint,26)
		pipe(at+w*.032,at+w*.039,r*.821,SOOT,24)
		for j in 6:
			var d:=X.rotated(Z,TAU*j/6.)
			beam(at+w*.06,at+w*.06+d*r*.86,r*.12,r*.141,tint.lightened(.08))
		pipe(at,at+w*.129,r*.234,STEEL,12)
		nut(at+w*.13,w,r*.088)
	if turn:joint(first,"pulley",q,r)

func dredger():
	# A dragline stripped of its bucket. The original hoist and return
	# line now haul loose carts out of the queue. Mouth centred over lane.
	chassis(-3.59,4.458,1.244,2.79)
	box(Vector3(.417,1.662,0),Vector3(8.132,.464,3.346),INDIGO,.101)
	for s:float in S:_chain(s)
	var turn:=Vector3(.184,1.894,0.)
	for row in [[.132,1.66,STEEL],[.267,1.533,BAR],[.405,1.61,SIGNAL]]:
		pipe(turn,turn+Y*row[0],row[1],row[2],34)
		turn.y+=row[0]
	box(turn,Vector3(5.769,.284,3.136),RAIL,.065)
	var house:=Vector3(1.636,3.665,0.)
	box(house,Vector3(2.69,1.477,2.894),BLUE,.197)
	box(house+Y*.727,Vector3(2.511,.155,2.797),PETROL,.054)
	powerpack(Vector3(3.695,1.895,.274),.883)
	booth(Vector3(-1.662,2.816,-.907),1.895,1.484,Color("b87035"),SAND,.184)
	var stem:=Vector3(-1.59,2.937,.32)
	var foot:=Vector3(1.641,4.43,0.)
	var apex:=foot+Y*1.381-X*.624
	for s:float in S:
		var w:=Z*s
		var cover:=house+w*1.451
		grid(cover+X*.263,X*.662,Y*.422,w,8,RAIL)
		tally(cover-X*.786,.471,.587,s)
		for i in 3:bruise(cover-X*(.331+i*.293)-Y*.519,X*.148,Y*.03,w)
		stave(Vector3(3.118,1.895,1.643*s),Vector3(4.351,1.895,1.643*s),w,.912,2,SAND)
		stair(Vector3(2.897,.593,1.836*s),w,2.34,7)
		# Dual A-frame. The rigging travels between those guides.
		var peak:=apex+w*.261
		for x:float in S:beam(foot+w*1.168+X*x*1.027,peak,.119,.179,OXIDE)
		pipe(peak,HAWSE+w*.294,.043,INK,8)
		pipe(peak,Vector3(4.478,1.948,1.406*s),.038,INK,8)
		var base:=stem+w*.399
		var end:=HAWSE+w*.347
		for y:float in [0.,.392]:beam(base+Y*y,end+Y*y*.66,.094,.128,SIGNAL)
		for j in 8:
			var a:=base.lerp(end,j*.125)
			var b:=base.lerp(end,(j+1)*.125)
			var up:=Y*(.398-j*.017)
			beam(a+(up if j%2 else Vector3.ZERO),b+(Vector3.ZERO if j%2 else up),.073,.064,IRON)
			if not j%2:beam(a,a+up,.068,.077,SIGNAL)
			nut(a+w*.047,w,.047)
		beam(base,Vector3(-2.354,2.764,.342+s*.518),.131,.123,STEEL)
		var lug:=Vector3(-3.549,1.967,s*1.324)
		lamp(lug,.173)
		pipe(lug-X*.013,lug+X*.614,.129,STEEL)
	sheave(HAWSE,.398,.273,SIGNAL)
	sheave(apex,.367,.174,COPPER)
	sheave(Vector3(-.428,3.883,.601),.819,.411,RUST)
	for d:float in S:
		var o:=Vector3(-.428,3.883,.601)+Z*d*.505
		for x:float in S:beam(o,o-Y*1.012+X*x*.607,.147,.149,RAIL)
	pipe(HAWSE+Y*.321,apex+Y*.351,.042,HEMP,7)
	pipe(apex+Y*.351,Vector3(-.798,4.453,.594),.043,HEMP,7)
	pipe(HAWSE-Y*.318,Vector3(-.905,3.608,.394),.043,HEMP,7)
	var start:=p.verts.size()
	var plumb:=HAWSE-X*.343
	pipe(plumb,plumb-Y*1.282,.044,HEMP,8)
	box(plumb-Y*1.283,Vector3(.291,.464,.346),RUST,.071)
	hoop(plumb-Y*1.676,Z,.195,.047,STEEL)
	joint(start,"eye",plumb)
	guard_plates(house+Y*.852,1.561,BLUE)

func tractor():
	# The short bonnet leaves room for a standing rigger on the back.
	# No factory rear bed. A cast drum reaches both trailer draw pins.
	chassis(-2.513,2.544,1.132,2.576)
	axle(-1.641,.723,1.28,.563,STEEL)
	axle(1.416,.896,1.282,.624,RUST)
	booth(Vector3(-1.299,1.405,-.576),1.873,1.362,RED,SAND)
	powerpack(Vector3(-1.354,1.393,.689),.812)
	nose_rail(-2.613,1.106,1.325)
	for s:float in S:
		var w:=Z*s
		lamp(Vector3(-2.621,1.448,1.074*s),.131)
		var step:=Vector3(-.282,.61,1.272*s)
		for k in 3:
			box(step+Y*.293*k,Vector3(.52,.074,.404),STEEL)
			pipe(step-X*.212+Y*.293*k,step-X*.212+Y*.293*(k+1),.041,IRON,7)
		var cheek:=Vector3(.95,1.917,1.249*s)
		stave(cheek-X*.184,cheek+X*1.161,w,.693,3,SAND)
		box(cheek+X*.501+Y*.212+w*.067,Vector3(1.338,.426,.062),RED)
		tally(cheek+X*.51+Y*.208+w*.106,.459,.28,s)
		var toe:=Vector3(.666,1.45,.592*s)
		beam(toe,toe+Y*.541,.141,.154,OXIDE)
		beam(toe+X*1.304,toe+X*1.309+Y*.506,.141,.154,OXIDE)
		beam(toe+X*1.302+Y*.507,toe+Y*.503,.106,.114,STEEL)
	box(Vector3(1.28,1.898,0),Vector3(1.862,.147,2.542),IRON)
	sheave(Vector3(1.705,2.366,.463),.452,.418,BLUE)
	for s:float in S:
		var pin:=Vector3(1.705,2.366,.463+s*.506)
		for x:float in S:beam(pin,pin+X*x*.312-Y*.432,.093,.103,STEEL)
	pipe(Vector3(1.836,2.679,.451),Vector3(2.514,.997,.0),.047,HEMP)
	stair(Vector3(2.385,.619,-.514),X,1.346,4)
	Operator.fit(self,Vector3(1.383,2.803,-.592),"watch",SAND,.976)
	hoop(Vector3(2.553,.97,0),Y,.189,.068,IRON)

func cart(tail:bool):
	chassis(-1.935,1.935,.877,1.984)
	for x:float in S:axle(x*1.056,.576,1.05,.404,STEEL if x<0 else COPPER)
	var tank:=Vector3(0.,1.994,0.)
	vessel(tank,3.656,.827,INDIGO if tail else BLUE,2)
	for s:float in S:
		var w:=Z*s
		# Hinged lock doors on the sides. Two doors per flank.
		for x:float in S:
			var q:=tank+w*1.012+X*.798*x
			beam(q-X*.592-Y*.685,q-X*.59-w*.362-Y*.841,.099,.088,STEEL)
			beam(q+X*.596-Y*.685,q+X*.58-w*.362-Y*.841,.099,.088,STEEL)
			box(q-Y*.057,Vector3(1.505,1.198,.084),OXIDE if s*x>0 else IRON,.037)
			for j:float in S:
				pipe(q+X*.685*j-Y*.522+w*.058,q+X*.686*j+Y*.405+w*.058,.034,IRON)
				nut(q+X*.547*j+Y*.376+w*.048,w,.062)
			if x>0:tally(q+w*.049,.614,.455,s)
			else:bruise(q+w*.048,X*.391,Y*.145,w)
		var p1:=Vector3(1.713*s,1.019,0)
		hoop(p1+X*.238*s,Y,.161,.062,IRON)
		pipe(p1,p1+X*.236*s,.135,STEEL)
	if tail:
		reel(Vector3(1.996,1.987,.0),.5)
		pipe(tank+X*1.621,tank+X*2.221,.109,IRON)
	else:
		valve(tank+Y*.937,.24)

func gang(level:int,branch:int):
	# Shipwright's trestle and tarred cable spools. The second sheave shares
	# the upper pin. The shore brake instead adds a large iron ratchet.
	var twin:=branch==1
	for s:float in S:
		var w:=Z*s
		for x:float in S:
			var start:=Vector3(1.192*x,.024,s*1.018)
			var end:=Vector3(.964*x,2.038,s*.876)
			box(start,Vector3(.641,.324,.594),SLAB,.064)
			beam(start,end,.227,.234,OAK)
			box(start+Y*.284,Vector3(.289,.337,.309),IRON)
			nut(start+Y*.303+w*.151,w,.061)
			beam(start+Y*.243,end-X*x*1.852,.114,.143,CUT)
			beam(start+Y*.697,end-w*1.748,.102,.121,STEEL)
			nut(end-Y*.241+w*.123,w,.053)
		var line:=Vector3(0.,2.033,s*.884)
		beam(line-X*1.454,line+X*1.421,.231,.244,IRON)
		stave(line+Y*.23+w*.477-X*1.347,line+Y*.23+w*.477+X*1.309,w,.788,4,SAND)
		for j in 5:nut(line+X*(j-2)*.594+w*.131,w,.042)
	for i in 11:
		var q:=Vector3(0.,2.212,(i-5)*.255)
		box(q,Vector3(3.04+.039*sin(i),.131,.241),OAK if i%3 else CUT,.019)
		for j:float in S:nut(q+X*1.002*j+Y*.064,Y,.024)
	sheave(Vector3(.041,1.118,0.),.798,.746,RUST)
	pipe(Vector3(.041,1.118,-1.221),Vector3(.041,1.118,1.22),.114,IRON)
	for s:float in S:
		var w:=Z*s
		var u:=HEAD+w*.657
		for x:float in S:
			var p1:=Vector3(-.901+x*.674,2.27,s*.895)
			beam(p1,u,.177,.204,OAK if x<0 else IRON)
			for j in 4:nut(p1.lerp(u,.1+j*.248)+w*.094,w,.038)
		pipe(u-w*.398,u+w*.17,.106,STEEL)
		var stem:=Vector3(.388,2.216,s*1.014)
		pipe(stem,stem+Y*2.125,.052,STEEL)
		pipe(stem+X*1.031,stem+X*1.031+Y*1.972,.058,RUST)
		beam(stem+Y*2.124,stem+X*1.036+Y*1.987,.084,.123,OAK)
		for a:float in S:
			var brace:=stem+X*(.516+.492*a)+Y*1.325
			beam(brace,brace-X*.45*a+Y*.602,.053,.077,IRON)
		var badge:=Vector3(-.411,1.933,s*1.424)
		box(badge,Vector3(1.308,.591,.086),BLUE if twin else RED)
		for j:float in S:nut(badge+X*.581*j+w*.05,w,.039)
		# A stamped 05 district number, facing out on both sides.
		for a in [[-.423,.14,-.192,.14],[-.423,-.14,-.192,-.14],[-.423,-.14,-.423,.14],[-.192,-.14,-.192,.14],
			[.109,.14,.386,.14],[.109,.14,.109,.0],[.109,.0,.386,.0],[.386,.0,.386,-.14],[.386,-.14,.109,-.14]]:
			var centre:=badge+w*.049
			beam(centre+X*a[0]*s+Y*a[1],centre+X*a[2]*s+Y*a[3],.029,.042,SALT)
	pipe(HEAD-Z*.839,HEAD+Z*.839,.094,STEEL)
	for j in (2 if twin else 1):
		var h:=HEAD+Z*((j-.5)*.507 if twin else 0.)
		sheave(h,.421,.161,SIGNAL)
		pipe(h+X*.345,Vector3(.332,2.287,h.z),.042,HEMP)
		pipe(h-X*.348,h-X*.348-Y*1.031,.029,HEMP)
		hoop(h-X*.348-Y*1.168,Z,.15,.036,IRON)
	for i in 7:
		var at:=Vector3(.901,4.38,(i-3)*.347)
		beam(at-X*.783+Y*.101,at+X*.784-Y*.105,.354,.052,BLUE if i!=2 else INDIGO)
		beam(at-X*.783+Y*.122,at+X*.784-Y*.084,.031,.068,STEEL)
	stair(Vector3(1.673,.211,-.372),X,2.07,7)
	var hand:=Vector3(.124,3.249,.363)
	pipe(hand-Y*1.006,hand,.054,IRON)
	pipe(hand-Z*.261,hand+Z*.261,.042,OXIDE)
	Operator.fit(self,Vector3(.786,3.131,.362),"rigger",PETROL,.94,[hand-Z*.226,hand+Z*.226])
	if level>1 and not twin:
		var at:=Vector3(.041,1.118,-1.258)
		sheave(at,.833,.136,SIGNAL,false)
		beam(at-X*.934+Y*.697,at-Y*.138+X*1.161,.147,.114,STEEL)
		beam(at+Y*.318,at+Y*1.068+X*.483,.066,.083,COPPER)
	if level==3:
		if twin:
			sheave(Vector3(-1.149,1.018,0),.532,.77,BLUE)
			pipe(Vector3(-1.149,1.018,-1.1),Vector3(-1.149,1.018,1.1),.115,STEEL)
		else:
			var frame:=Vector3(-.019,3.412,-1.334)
			box(frame,Vector3(2.346,.719,.129),IRON)
			for j in 7:
				var k:=frame-Z*.073+X*(j-3)*.31
				beam(k+Y*.282-X*.078,k-Y*.284+X*.078,.158,.036,SIGNAL)
			for x:float in S:
				var post:=frame+X*x*1.037
				beam(post-Y*1.21,post+Y*.473,.107,.109,CUT)

const SLAB:=Color("897c69")
