extends "res://test/concepts/road_kit.gd"
## Stripped former hose wagon. Two winding drums share a cast distributor.
## Slide arms carry the hose ends onto the opposite standposts and latch.
const TITLE:="Manifold truck"
const KIND:="vehicle"
const PEER:="hauler"
const RULE:="While both taps are coupled, the next leak takes one extra water. Tow hook interrupts."
const STOP:="deadwater"
const STILL:=3.
const POST:="none"
const PATINA:=Color("52685c")
const REPAIR:=Color("915231")
const LEAD:=Color("535458")
var taps:Node3D
var dials:Array[Node3D]=[]
var reels:Array[Node3D]=[]
var collars:Array[Node3D]=[]
var runs:Array[Array]=[]
var light:Node3D

func _front(b:B):
	frame(b,1.262,.41,.292,PATINA)
	for x:float in [-.953,-.409]:
		wheel(b,x,.246,.362,OX)
	wheel(b,.946,.194,.367,PATINA)
	cab(b,Vector3(.495,.423,0.),PATINA,PATINA,true,false)
	b.block(Vector3(1.005,.559,0),Vector3(.525,.286,.456),.056,REPAIR)
	b.block(Vector3(1.27,.563,0.),Vector3(.042,.28,.394),.019,ASH)
	for i in 10:
		var at:=Vector3(1.298,.564,(i-4.5)*.033)
		b.beam(at-Y*.116,at+Y*.116,.013,.029,TAR)
	b.block(Vector3(1.107,.734,0.),Vector3(.189,.101,.254),.023,IRON)
	for i in 3:
		var p:=Vector3(1.193,.749,(i-1)*.073)
		b.pipe(p,p+X*.049,.034,ASH,12)
		b.pipe(p+X*.049,p+X*.052,.023,TAR,12)
	for side:float in SIDES:
		var c:=Vector3(.937,.437,side*.354)
		b.beam(c-X*.207,c+X*.228,.209,.042,PATINA)
		b.beam(c+X*.228,c+X*.29-Y*.093,.211,.034,ASH)
		b.beam(c-X*.211,c-X*.282-Y*.147,.21,.04,OX)
		b.block(c+X*.182+Y*.037,Vector3(.145,.074,.143),.026,IRON)
		lamp(b,c+X*.239+Y*.048,X,.043)
		b.beam(Vector3(-1.241,.549,.414*side),Vector3(-.121,.549,.414*side),.187,.05,REPAIR)
		b.beam(Vector3(.139,.348,.431*side),Vector3(.698,.348,.431*side),.122,.028,ASH)
		b.beam(Vector3(.192,.31,.478*side),Vector3(.625,.31,.478*side),.049,.064,TAR)
		for j in 5:
			var a:=Vector3(.881+j*.057,.491,.232*side)
			b.beam(a,a+Y*.14-X*.035,.017,.024,TAR)
		b.beam(Vector3(1.286,.302,.28*side),Vector3(1.367,.482,.236*side),.043,.047,ASH)
	b.beam(Vector3(1.367,.482,-.28),Vector3(1.367,.482,.28),.037,.043,TAR)
	exhaust(b,Vector3(.123,.389,-.308),.851)
	b.pipe(Vector3(.3,.92,.223),Vector3(.3,1.049,.223),.042,IRON,10)
	var shade:=B.new()
	lamp(shade,Vector3.ZERO,X,.049,BRASS)
	light=assemble(shade,"Beacon",Vector3(.3,1.062,.223))

func _tap(b:B,p:Vector3,s:float):
	b.block(p-Y*.544,Vector3(.539,.112,.408),.065,ASH)
	b.pipe(p-Y*.504,p-Y*.068,.133,OCEAN,17,.115)
	for n:float in [-.477,-.176]:
		b.pipe(p+Y*n,p+Y*(n+.047),.165,IRON,16)
		for i in 9:
			var pin:=p+Y*n+X.rotated(Y,TAU*i/9.)*.144
			b.pipe(pin,pin+Y*.067,.011,TIN,6)
	b.pipe(p-Y*.1-Z*.127*s,p-Y*.1+Z*.127*s,.075,BRASS)
	b.pipe(p-Y*.1+Z*.11*s,p-Y*.1+Z*.219*s,.032,ASH)
	var axle:=p-Y*.1+Z*.211*s
	for i in 16:
		var a:=Y.rotated(Z,TAU*i/16)
		var c:=Y.rotated(Z,TAU*(i+1)/16)
		b.pipe(axle+a*.11,axle+c*.11,.014,OX)
		if i%4==0:b.pipe(axle,axle+a*.112,.009,REPAIR,6)
	b.pipe(p-Y*.091,p-Y*.016,.128,ASH,16)
	b.pipe(p-Y*.014,p,.098,TAR,14)
	for c:float in SIDES:
		b.pipe(p+X*.127*c-Y*.051,p+X*.127*c,.024,BRASS,9)

func _supply(b:B,p:Vector3,s:float):
	var drum:=B.new()
	drum.pipe(-X*.139,X*.139,.211,TAR,24)
	for i in 7:
		var c:=X*(i-3)*.039
		drum.pipe(c-X*.017,c+X*.017,.237,LEAD,24)
	for side:float in SIDES:
		var c:=X*.151*side
		drum.pipe(c-X*.014,c+X*.014,.269,REPAIR,24)
		drum.pipe(c+X*.015*side,c+X*.022*side,.23,TAR,22)
		for i in 6:
			var a:=Y.rotated(X,TAU*i/6)
			drum.beam(c+X*.03*side,c+X*.03*side+a*.247,.03,.029,ASH)
		drum.pipe(c,c+X*.071*side,.058,BRASS,16)
		for d:float in SIDES:
			var foot:=p+X*side*.219+Z*.154*d-Y*.323
			b.beam(foot,p+X*side*.19,.054,.047,IRON)
	reels.append(assemble(drum,"Drum",p))
	var cross:=B.new()
	cross.block(Y*.194,Vector3(.119,.09,.246),.019,ASH)
	cross.beam(Y*.075-Z*.14*s,Y*.175-Z*.14*s,.04,.04,IRON)
	cross.pipe(Y*.117,Y*.212,.072,IRON,14)
	cross.pipe(Y*.028,Y*.123,.127,OCEAN,16)
	cross.pipe(Y*.007,Y*.051,.148,BRASS,16)
	for d:float in SIDES:
		cross.beam(Vector3(d*.14,-.016,0.),Vector3(d*.102,.105,0.),.035,.028,IRON)
	collars.append(assemble(cross,"QuickCoupler"))
	var links:Array=[]
	var piston:=B.new()
	piston.pipe(-Y*.5,Y*.5,.019,TIN,9)
	for i in 14:
		var line:=B.new()
		if i<10:
			line.pipe(-Z*.53,Z*.53,.045,TAR,12)
			if i in [1,8]:line.pipe(-Z*.19,Z*.18,.05,ASH,12)
		else:line.block(Vector3.ZERO,Vector3(.073-.01*(i-10),.072,.367-.014*(i-10)),.012,[LEAD,IRON,ASH,TIN][i-10])
		links.append(assemble(line,"Hose" if i<10 else "Reach"))
	links.append(assemble(piston,"Cylinder"))
	runs.append(links)
	var meter:=B.new()
	var c:=Vector3(0,.156,0.)
	var ring:=c+Z*.079*s
	meter.pipe(c,c+Z*.067*s,.094,IRON,16)
	meter.pipe(c+Z*.067*s,ring,.08,BONE,16)
	meter.beam(ring+Z*.005*s,ring+Z*.006*s+Vector3(.033,.057,0.),.013,.012,TAR)
	meter.pipe(Vector3.ZERO,c,.024,BRASS,10)
	dials.append(assemble(meter,"Meter",Vector3(-.125,.649,.23*s)))

func _init(_branch:int=-1):
	taps=mount("Standposts",Vector3.ZERO)
	var b:=B.new()
	_front(b)
	b.block(Vector3(-.607,.479,0.),Vector3(1.206,.162,.692),.045,LEAD)
	b.pipe(Vector3(-1.139,.686,0.),Vector3(.06,.686,0.),.085,OCEAN,16)
	for s:float in SIDES:
		var x:float=-.613-.308*s
		var h:=B.new()
		_tap(h,Vector3(x,.604,1.417*s),s)
		assemble(h,"Standpipe",Vector3.ZERO,taps)
		var p:=Vector3(x,.89,0.)
		b.pipe(p-Y*.188,p-Y*.188+Z*.323*s,.064,BRASS,12)
		b.pipe(p-Y*.188+Z*.298*s,p-Y*.188+Z*.395*s,.088,IRON,13)
		b.block(Vector3(x,.56,.314*s),Vector3(.199,.197,.127),.013,PATINA)
		_supply(b,p,s)
	assemble(b,"CrossMain")
	Enamel.dress(self,"hauler","deadwater")
	pose(0.,Vector3.ZERO)

func pose(t:float,_target:Vector3):
	taps.position.x=-travel(t)
	for j in 2:
		var s:float=SIDES[j]
		var clock:=t-j*.224
		var x:float=-.613-.308*s
		var slide:=smoothstep(1.19,1.944,clock)*(1.-smoothstep(3.771,4.544,clock))
		var lock:=smoothstep(1.944,2.144,clock)*(1.-smoothstep(3.53,3.773,clock))
		var end:=Vector3(x,.767-.164*lock,s*(.621+.796*slide))
		collars[j].position=end
		reels[j].rotation.x=slide*4.*s
		var start:=Vector3(x,.997,.206*s)
		var last:=start
		for i in 10:
			var f:float=(i+1)*.1
			var next:=start.lerp(end+Y*.141,f)+Y*(.138+.132*slide)*sin(PI*f)
			var direction:=last.direction_to(next)
			var tube:Node3D=runs[j][i]
			tube.transform=Transform3D(Basis(X,direction.cross(X),next-last),(next+last)*.5)
			last=next
		for i in 4:
			var sleeve:Node3D=runs[j][10+i]
			sleeve.position=Vector3(x,.686,s*(.448+i*(.034+.252*slide)))
		var press:Node3D=runs[j][14]
		press.position=end-Z*.14*s
		press.position.y=(end.y+.168+.686)*.5
		press.scale.y=end.y+.168-.686
		dials[j].rotation.z=-s*lock*.76
	light.rotation.y=t*6.4
	tell(t,1.14,"tow")
	tell(t,2.13,"plate")
	tell(t,2.35,"pump")
	tell(t,3.63,"drop")
	tell(t,4.12,"winch")
	roll(t,travel(t))
