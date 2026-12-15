extends "res://test/dry_road/local/yard.gd"
## The Exchange's recovery kit is bolted to a Board patrol pickup.
## Both versions retain the original cab, radiator and driver's position.
const BRICK=Color("a44029")
const PUMICE=Color("b89068")
const FIN=Color("50544b")
const SUN=Color("dc9645")

func patrol(recovery:bool):
	var c:=INLET if recovery else BRICK
	var tail:=3.51 if recovery else 2.23
	var rail:=.644 if recovery else .425
	for s:float in S:
		var u:=Z*rail*s
		beam(u-X*2.136+Y*.677,u+X*tail+Y*.677,.133,.192,TAR)
		beam(u-X*2.212+Y*.746,u+X*tail+Y*.746,.142,.043,STEEL)
		guard(-1.459,.472,.957,.481,s,ENAMEL if s<0 else BROWN)
		_cab_side(s,c)
	for x:float in [-1.95,-.82,.628]:
		var o:=Vector3(x,.673,0)
		beam(o-Z*.77,o+Z*.77,.092,.098,IRON)
	axle(-1.459,.472,.957,.344,ENAMEL)
	_nose(c)
	box(Vector3(-.087,.622,0),Vector3(1.439,.121,1.613),IRON)
	box(Vector3(.52,1.033,0),Vector3(.091,.824,1.546),c,.033)
	box(Vector3(-.719,1.06,0),Vector3(.17,.829,1.438),IRON)
	box(Vector3(-.673,1.456,0),Vector3(.274,.115,1.493),FIN)
	driver(Vector3(.135,1.181,.343),Color("9b7139") if recovery else INLET)
	# Passenger place has become a cradle for a reserve collection cask.
	drum(Vector3(-.148,.683,-.339),.254,.754,TEAL if not recovery else CORK)
	for z:float in [-.614,.07]:
		for xx:float in [-.37,.053]:pipe(Vector3(xx,.68,z),Vector3(xx,.991,z),.031,IRON)
		beam(Vector3(-.378,.986,z),Vector3(.067,.986,z),.057,.058,STEEL)
	for o:Vector3 in [Vector3(-.375,2.257,0),Vector3(.433,2.256,0),Vector3(.519,1.511,0)]:
		pipe(o-Z*.737,o+Z*.737,.048,ANVIL)
	# Split sun cloth leaves the operator visible down the open side.
	var last:=Vector3.ZERO
	for j in 10:
		var unit:=j/9.
		var at:=Vector3(lerpf(-.487,.443,unit),2.301-.083*sin(PI*unit)+.01*sin(13.*unit),-.226)
		if j:
			sheet(last-Z*.54,at-Z*.54,at+Z*.54,last+Z*.54,Y,CORK if j!=3 else BROWN)
			for s:float in S:pipe(last+Z*.54*s,at+Z*.54*s,.009,TWINE,6)
		if j in [1,9]:
			pipe(at-Z*.54,at+Z*.54,.017,TWINE)
			pipe(at+Z*.54,at+Z*.954,.012,TWINE)
		last=at
	for z:float in [-.701,-.394,-.086,.212,.505,.703]:
		pipe(Vector3(-.721,1.484,z),Vector3(-.425,2.233,z),.016,ANVIL)
	for j in 3:
		var o:=Vector3(-.596+.047*j,1.829+.135*j,0)
		beam(o-Z*.741,o+Z*.741,.048,.021,BROWN)
	oil_bath(Vector3(-.96,1.485,-.533),.621)
	pipe(Vector3(-.942,1.742,-.533),Vector3(-.619,1.742,-.533),.023,IRON)

func _nose(c:Color):
	# Sheet bonnet folded along its centre rib. The salvaged left wing
	# stops short of the radiator so its corner tie is visible.
	var stations:=[
		[-2.24,.441,1.264],[-2.159,.49,1.324],[-1.85,.544,1.358],
		[-1.536,.591,1.376],[-1.231,.603,1.391],[-.693,.691,1.46]]
	var old:=[]
	for station in stations:
		var x:float=station[0]
		var w:float=station[1]
		var h:float=station[2]
		var row:=[]
		for crease in [[-1.,.72],[-1.,h-.112],[-.949,h-.045],[-.805,h-.008],[0.,h+.055],
				[.805,h-.008],[.949,h-.045],[1.,h-.112],[1.,.72]]:
			row.append(Vector3(x,crease[1],crease[0]*w))
		if old:
			for i in 8:
				var n:=Vector3(0,1 if i in [3,4] else .26,signf(i-3.5))
				sheet(old[i],row[i],row[i+1],old[i+1],n,c if i!=0 else BROWN)
			pipe(old[4],row[4],.018,STEEL,6)
			pipe(old[1],row[1],.013,ANVIL,6)
			pipe(old[7],row[7],.013,ANVIL,6)
		old=row
	for j in 9:
		var at:=Vector3(-1.533+.076*j,1.431+.01*j,.01)
		for s:float in S:
			beam(at-Y*.001,at+Z*.36*s-Y*.045,.037,.034,ANVIL)
	for j in 5:
		var at:=Vector3(-2.235,1.274,(j-2)*.147)
		rivet(at-X*.051,-X,.012)
	var face:=Vector3(-2.241,1.013,0)
	box(face,Vector3(.092,.586,.936),BROWN,.031)
	box(face-X*.043,Vector3(.064,.534,.833),INK,.021)
	for j in 17:
		var o:=face-X*.086+Z*.046*(j-8)
		pipe(o-Y*.233,o+Y*.23,.009,STEEL,6)
	for s:float in S:
		var d:=Z*s
		var light:=face+d*.661+Y*.071
		pipe(light+d*.062-Y*.132,light,.035,IRON)
		beam(light-Y*.133+d*.089,face-Z*.005-Y*.116,.042,.084,ANVIL)
		lamp(light,.137)
		var n:=face-X*.178+d*.518-Y*.286
		pipe(n,n+Y*.548,.047,IRON)
		pipe(n+Y*.548,n+Y*.528-X*.009-d*.325,.034,BROWN)
		pipe(n+Y*.392,face-X*.022+d*.419+Y*.088,.032,IRON)
		beam(n+d*.254-X*.012,n+d*.321-X*.041+Y*.205,.059,.062,BRIGHT)
	var bumper:=face-X*.148-Y*.305
	beam(bumper-Z*1.04,bumper+Z*1.04,.156,.162,ANVIL)
	for z:float in [-.927,-.696,-.55,.556,.693,.925]:
		rivet(bumper-X*.079+Z*z,-X,.023)
	for s:float in S:
		var a:=bumper+Z*.476*s
		beam(a,a+X*.514,.129,.107,IRON)

func _cab_side(s:float,c:Color):
	var d:=Z*s
	var skin:=CORK if s<0 else c
	var door:=Vector3(-.092,1.039,s*.792)
	box(door,Vector3(1.241,.743,.075),skin,.024)
	var sill:=door+d*.048
	beam(sill-X*.624-Y*.263,sill+X*.62-Y*.263,.03,.037,STEEL)
	beam(sill-X*.632+Y*.323,sill+X*.645+Y*.323,.039,.051,ANVIL)
	tally(sill+X*.011,.58,.352,s)
	for j in 4:chip(sill-X*(.42-.119*j)-Y*(.178+.044*sin(j*4.34)),X*.042,Y*.023,d)
	for y:float in [-.193,.243]:
		var lug:=sill-X*.576+Y*y
		pipe(lug-Y*.061,lug+Y*.058,.032,IRON,8)
		rivet(lug+X*.071,d)
	grip(sill+X*.29+Y*.211,sill+X*.482+Y*.211,d,.044)
	var step:=Vector3(-.106,.451,s*.964)
	box(step,Vector3(1.099,.074,.301),IRON)
	for t:float in [-.392,.413]:
		beam(step+X*t,step+X*t-Z*s*.344+Y*.225,.058,.065,BROWN)
	for j in 10:
		var o:=step+X*.101*(j-4.5)+Y*.043
		beam(o-d*.132,o+d*.125,.033,.011,STEEL)
	var a:=Vector3(-.734,1.382,.732*s)
	var b:=Vector3(-.375,2.257,.732*s)
	var post:=Vector3(.433,2.256,.732*s)
	hose([a,b,post,Vector3(.533,1.406,.732*s)],.049,ANVIL)
	var arm:=a+Y*.198+X*.069
	var mirror:=arm+d*.337-X*.115+Y*.097
	pipe(arm,mirror,.019,STEEL)
	pipe(arm+Y*.106+X*.054,mirror,.012,STEEL)
	box(mirror,Vector3(.051,.178,.111),IRON)
	box(mirror+X*.031,Vector3(.009,.159,.096),FOG)
