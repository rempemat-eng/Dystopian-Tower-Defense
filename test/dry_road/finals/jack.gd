extends "res://test/dry_road/finals/carrier.gd"
## Rail jack. The salt pit's plate lifter is still riding a shunter frame.
## Rows of salvage shutters along two side racks stand up as it takes a load.
const YELLOW:=Color("c08e41")
const BLUE:=Color("446270")
const COIL:=Color("ba633b")
const BRASS:=Color("a77c44")
const BRINE:=Color("9baba9")
const ROOT:=Vector3(1.621,4.153,0)
const TIP:=Vector3(-3.091,6.034,0)

func build():
	chassis(-4.883,4.843,1.258,2.707)
	for x:float in [-3.882,-.222,3.763]:
		axle(x,.813,1.274,.662,RAIL if x>0 else YELLOW)
	box(Y*1.667,Vector3(9.707,.307,3.31),BLUE,.085)
	box(Y*1.838,Vector3(9.652,.076,3.28),YELLOW,.031)
	for s:float in S:
		var w:=Z*s
		_support(s)
		# Original shunting lights above sprung rail buffers.
		for d:float in S:
			var ref:=Vector3(4.782*d,1.272,1.159*s)
			pipe(ref-X*.127*d,ref+X*.256*d,.202,IRON,15)
			pipe(ref+X*.161*d,ref+X*.323*d,.269,SEAM,16)
			pipe(ref+X*.312*d,ref+X*.365*d,.301,RAIL,22)
			for i in 4:
				var q:=ref+X*.358*d+X*d*.013+Y*(i-1.5)*.109
				beam(q-Z*.126,q+Z*.13,.018,.024,STEEL)
			if d<0:lamp(ref+Y*.414-X*.091,.119)
			else:pipe(ref+Y*.464,ref+Y*.464+X*.177,.131,RED)
		var sill:=Vector3(-2.861,1.924,1.468*s)
		beam(sill-X*1.72,sill+X*1.83,.139,.159,STEEL)
		for j in 3:
			var chock:=sill-X*1.711+X*1.517*j
			pipe(chock,chock+Y*.242,.074,IRON)
			pipe(chock+Y*.208,chock+Y*.294,.103,BRASS)
		var rack:=Vector3(.268,2.347,1.459*s)
		beam(rack-X*2.249,rack+X*2.253,.341,.144,IRON)
		for j in 5:
			var leg:=rack+X*(j-2)*1.082
			beam(leg,leg-Y*.538,.138,.124,YELLOW)
		# Folding access ladder and compressed air line.
		stair(Vector3(2.634,.483,s*1.722),w,1.39,5)
		for j in 2:
			var line:=Vector3(1.721,1.942+.158*j,1.311*s)
			pipe(line,line-X*3.605,.058,COIL if j else BRINE)
			for k in 4:
				var box_at:=line-X*(.171+k*1.073)
				pipe(box_at,box_at-X*.086,.073,BLACK)
	guard_plates(Vector3(1.372,2.548,0),1.722,YELLOW)
	guard_plates(Vector3(-.836,2.548,0),1.722,BLUE,4)
	var cabin:=Vector3(2.637,1.877,0)
	booth(cabin,2.096,2.246,BLUE,BRINE,-.049)
	powerpack(Vector3(4.183,1.861,0),.595)
	for s:float in S:
		var w:=Z*s
		var foot:=Vector3(3.864,1.876,s*1.427)
		stave(foot,foot+X*.873,w,.834,2,BRASS)
		pipe(foot-X*.038-w*.428,foot-X*.038-w*.428+Y*1.781,.124,INK)
		var o:=Vector3(1.46,1.882,.931*s)
		beam(o,o+Y*2.195,.159,.15,IRON)
		beam(o+Y*2.101,o-X*1.371,.174,.144,BLUE)
		beam(o-X*1.379,o+Y*.267,.192,.178,BRINE)
		beam(o+Y*1.111-X*.67,o+Y*1.111,.1,.12,YELLOW)
		pipe(ROOT-w*.471,ROOT+w*1.084,.189,SAND,16)
		nut(ROOT+w*1.072,w,.114)
	# Recessed magnet seat forward of the motor.
	pipe(Vector3(-3.102,1.869,0),Vector3(-3.102,1.951,0),1.239,SOOT,29)
	hoop(Vector3(-3.102,1.963,0),Y,1.126,.047,YELLOW,21)
	reel(Vector3(.517,2.683,.179),.711)
	box(Vector3(.566,2.061,.173),Vector3(1.501,.385,.75),BLUE)
	_lattice()
	_plate_lifter()

func _support(s:float):
	var w:=Z*s
	var q:=Vector3(-.228,1.052,s*1.53)
	for x:float in S:
		var side:=q+X*x*2.008
		box(side-w*.626,Vector3(.287,.296,1.131),BAR)
	# Narrow outrigger shoes slide on inclined rails clear of the bogie.
	var mark:=p.verts.size()
	box(q,Vector3(4.442,.263,.221),IRON)
	for j in 11:
		var pt:=q+w*.114+X*(j-5)*.387
		p.quad(pt-X*.148-Y*.124,pt+Y*.128,pt+X*.149+Y*.128,pt-Y*.124,YELLOW)
	for x:float in S:
		var shoe:=q+X*x*2.008
		beam(shoe,shoe-w*.731+Y*.278,.185,.163,STEEL)
		pipe(shoe+Y*.235,shoe-Y*.603,.132,YELLOW)
		pipe(shoe-Y*.383,shoe-Y*.611,.157,STEEL)
		box(shoe-Y*.665,Vector3(.562,.107,.261),BLACK)
	joint(mark,"stabiliser",q,0.,w)

func _lattice():
	var mark:=p.verts.size()
	var heel:=ROOT+X*1.62+Y*.501
	var tail:=ROOT-X*.075+Y*.783
	for s:float in S:
		var thick:=Z*s*.493
		var thin:=Z*s*.234
		var p1:=TIP+Y*.331
		beam(ROOT+thick,TIP+thin,.128,.138,BLUE)
		beam(heel+thick,tail+thick,.174,.189,YELLOW)
		beam(tail+thick,p1+thin,.153,.176,YELLOW)
		beam(ROOT+thick,tail+thick,.138,.164,IRON)
		beam(ROOT+thick,heel+thick,.11,.164,BLUE)
		for j in 9:
			var a:=j/9.
			var b:=(j+1.)/9.
			var near:=thick.lerp(thin,a)
			var far:=thick.lerp(thin,b)
			var bottom:=ROOT.lerp(TIP,a)+near
			var top:=tail.lerp(p1,a)+near
			beam(bottom,tail.lerp(p1,b)+far,.069,.071,SAND if j%3 else STEEL)
			if j%2==0:beam(top,bottom,.058,.069,BLUE)
			nut(top+Z*s*.072,Z*s,.043)
			pipe(top,top-near*2.,.043,IRON,6)
		pipe(TIP+thin,TIP+thin*1.44,.216,IRON,19)
		pipe(TIP+thin*1.44,TIP+thin*1.492,.152,BRIGHT,17)
		nut(TIP+thin*1.492,Z*s,.067)
		hose([heel-X*.391+Y*.149+thick*.38,tail+Y*.113+thick*.389,TIP+Y*.226+thin*.74],.029,BLACK)
	box(heel,Vector3(1.206,.514,1.405),BLUE,.107)
	for j in 4:
		box(heel+Y*(j*.092+.239),Vector3(1.189,.088,1.387),YELLOW if j%2 else SEAM)
		for s:float in S:nut(heel+Y*(j*.092+.239)+Z*s*.689,Z*s,.03)
	joint(mark,"boom",ROOT,0.,-Z)

func _plate_lifter():
	var mark:=p.verts.size()
	var sole:=TIP-Y*3.187
	for s:float in S:
		var lug:=TIP+Z*s*.156
		var bar:=lug-Y*2.054
		pipe(lug,bar,.036,IRON,8)
		pipe(bar-Z*.161,bar+Z*.157,.149,YELLOW,10)
		for x:float in S:
			var foot:=sole+Z*s*.475+X*x*.488+Y*.411
			pipe(bar,foot,.037,STEEL,8)
			pipe(foot-Y*.128,foot+Y*.053,.086,COPPER,10)
	pipe(sole,sole+Y*.113,1.079,BLACK,36)
	pipe(sole+Y*.101,sole+Y*.347,1.058,COIL,36,.906)
	pipe(sole+Y*.344,sole+Y*.374,.931,BRASS,32)
	pipe(sole+Y*.364,sole+Y*.611,.878,BLUE,30,.317)
	for j in 18:
		var d:=X.rotated(Y,j*TAU/18.)
		nut(sole+Y*.367+d*.873,Y,.036)
		beam(sole+d*.91+Y*.344,sole+d*.334+Y*.626,.056,.054,STEEL)
	hoop(sole+Y*.113,Y,1.066,.029,STEEL,27)
	joint(mark,"magnet",TIP)
	mark=p.verts.size()
	hoop(sole+Y*.177,Y,1.034,.037,FLARE,30)
	joint(mark,"coil",TIP)
