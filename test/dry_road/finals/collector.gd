extends "res://test/dry_road/finals/carrier.gd"
## Toll collector. The cab and six-foot radiator of a road grader
## lead the convoy. An inspection tank carries four hinged toll doors.
const CHEST:=Color("96492f")
const TANK:=Color("45706b")
const RIB:=Color("72604b")
const RAMP:=Vector3(-2.929,1.076,0)

func build():
	chassis(-3.871,4.652,1.349,2.54)
	for x:float in [-2.92,-.819,1.602,3.684]:
		axle(x,.921,1.337,.803,STEEL if x<0 else RUST)
	# Short cab with a second windscreen flattened into a sun shade.
	var cab_toe:=Vector3(-1.403,1.911,0)
	box(cab_toe-Y*.156,Vector3(2.359,.334,2.91),OXIDE,.082)
	booth(cab_toe,2.28,2.716,CHEST,Color("b47746"),.283)
	for s:float in S:
		var w:=Z*s
		var edge:=cab_toe+w*1.22
		beam(edge-X*1.129-Y*.064,edge+X*1.188-Y*.064,.991,.112,IRON)
		pipe(edge+X*1.011,edge+X*1.011+Y*1.412,.039,STEEL)
		for i in 3:
			var step:=Vector3(-1.825,.691+.374*i,1.572*s)
			box(step,Vector3(.564,.062,.432),IRON)
			for j in 4:beam(step-X*.25+Z*(j-1.5)*.092+Y*.038,step+X*.25+Z*(j-1.5)*.092+Y*.038,.032,.02,STEEL)
			for k:float in S:pipe(step+X*.271*k,step+X*.271*k+Y*.416,.027,STEEL,7)
		var corner:=edge-X*.816-w*.079
		hose([corner,corner+w*.231+Y*.19,corner+w*.231+Y*1.121,corner+Y*1.197],.033,STEEL)
		# Stub exhaust tucked behind the cab. Larger grade marker only on the left.
		var stem:=Vector3(-.091,1.587,1.376*s)
		var h:=2.745 if s>0 else 2.182
		pipe(stem,stem+Y*h,.104,SOOT,16)
		for y:float in [.366,1.099,1.775]:
			pipe(stem+Y*y,stem+Y*(y+.081),.137,RIB,12)
			pipe(stem+Y*y,stem+Y*y-w*.368,.037,IRON,6)
		pipe(stem+Y*1.663,stem+Y*(h-.16),.123,IRON,14)
		pipe(stem+Y*h,stem+Y*(h+.011),.093,INK,14)
		pipe(stem+Y*.262,stem+Y*1.683,.139,COPPER,14)
	var roof:=cab_toe+X*.289+Y*2.047
	box(roof,Vector3(.988,.079,1.295),OXIDE)
	grid(roof+Y*.048,Z*.503,-X*.384,Y,9,STEEL)
	var brow:=cab_toe+Y*1.992-X*.815
	for i in 3:
		var o:=brow+Z*(i-1)*.351
		beam(o,o+Y*.242,.079,.083,BAR)
		lamp(o+Y*.21,.171)
	_radiator()
	_gate()
	_draw()

func _radiator():
	var hood:=Vector3(-3.149,1.763,0)
	box(hood+Y*.494,Vector3(1.496,1.074,1.853),CHEST,.118)
	box(hood+Y*.985,Vector3(1.433,.208,1.738),OXIDE,.094)
	box(hood+Y*1.066,Vector3(1.406,.169,1.375),CHEST,.081)
	var lip:=hood-X*.781+Y*.453
	box(lip,Vector3(.253,1.491,1.788),STEEL,.117)
	grid(lip-X*.129,Z*.796,Y*.622,-X,17,SOOT)
	for i in 7:
		var a:=lip-X*.198+Z*(i-3)*.216
		pipe(a-Y*.632,a+Y*.637,.026,RIB if i%2 else RUST,7)
	pipe(lip+Y*.713,lip+Y*.82,.139,IRON)
	pipe(lip+Y*.819,lip+Y*.855,.16,BRIGHT)
	for s:float in S:
		var w:=Z*s
		var flare:=hood+w*1.317
		box(flare+Y*.125,Vector3(1.684,.265,.925),RUST,.068)
		for j in 2:
			var socket:=flare+Y*.478-X*.791+w*(j-.5)*.38
			pipe(socket,socket+X*.29,.206,IRON)
			lamp(socket,.161 if j else .191)
		grid(hood+w*.931+Y*.563,X*.553,Y*.308,w,8,BAR)
		hose([lip+w*.433+Y*.677,lip+w*.53+Y*.918,hood+X*.674+Y*1.406+w*.649],.031,RIB)
		var pad:=hood+w*1.18+Y*.181
		box(pad+Y*.32,Vector3(.53,.561,.391),BAR)
		pipe(pad+Y*.501,pad+Y*.861,.16,STEEL,10)
		pipe(pad+Y*.834,pad+Y*.951,.187,TANK,10,.117)

func _gate():
	# The two chevron halves are bolted through a scraped grader sole.
	var start:=p.verts.size()
	for s:float in S:
		var w:=Z*s
		var hub:=RAMP+w*1.782
		var lead:=Vector3(-5.056,.991,0)
		var wing:=Vector3(-4.472,.991,s*1.789)
		pipe(hub-w*.267,hub+w*.108,.158,STEEL,10)
		beam(hub,wing+X*.238,.161,.225,BAR)
		beam(wing+X*.241,lead+X*.319+w*.309,.244,.364,OXIDE)
		beam(hub,lead+X*.351+w*.558,.174,.193,IRON)
		var side:=lead.direction_to(wing)
		for j in 8:
			var lo:=lead.lerp(wing,j*.125)
			var hi:=lead.lerp(wing,(j+1)*.125)
			var foot:=Y*.581+X*.054
			var upper:=Y*.649+X*.192
			p.quad(lo-foot,hi-foot,hi+upper,lo+upper,CHEST if (j+int(s))%5 else COPPER)
			var from:=lo-foot+Y*.07-X*.024
			if j%2==0:
				var a:=from+Y*.343+X*.067
				var b:=a+Y*.555+X*.105+side*.226
				p.quad(a,b,b+side*.179,a+side*.181,SAND if j!=4 else IVORY)
			nut(lo.lerp(hi,.5)-foot+Y*.193+X*.028,-X,.046)
			bruise(lo.lerp(hi,.5)-foot+Y*.134+X*.018,Y*.087,side*.046,-X)
		for row in [[-.614,-.067,.143,STEEL],[.667,.183,.119,IRON],[.723,.195,.058,BRIGHT]]:
			var offset:Vector3=Y*row[0]+X*row[1]
			beam(lead+offset,wing+offset,.179,row[2],row[3])
		for j in 4:
			var v:=lead.lerp(wing,.147+.211*j)+X*.046
			beam(v-Y*.579,v+Y*.62+X*.221,.066,.088,BAR)
	joint(start,"plough",RAMP,0.,-Z)

func _draw():
	var tank:=Vector3(2.19,3.056,0)
	vessel(tank,4.29,1.33,TANK,3)
	for s:float in S:
		var w:=Z*s
		var walk:=tank+w*1.421-Y*1.063
		box(walk,Vector3(4.391,.14,.673),IRON)
		stave(walk-X*1.935+w*.278,walk+X*1.89+w*.278,w,.889,5,COPPER)
		var rack:=tank+w*1.307+Y*.645
		beam(rack-X*1.179,rack+X*1.179,.135,.115,IRON)
		for j:float in S:
			var brace:=rack+X*j*.971
			beam(brace,brace-w*.228-Y*.586,.085,.066,IRON)
			beam(brace,brace+w*.495-Y*.076,.094,.088,STEEL)
		var band:=tank+w*1.351
		tally(band,.839,.524,s)
		var pipework:=walk+Y*.356
		hose([pipework-X*2.006-w*.389,pipework-X*1.962,pipework+X*2.09,pipework+X*2.311-w*.181],.095,TEAL)
		for i in 6:
			var at:=pipework+X*(-1.972+i*.801)
			pipe(at-X*.049,at+X*.053,.132,COPPER if i==3 else STEEL)
	guard_plates(tank+Y*.669,1.789,RUST)
	# The metered draw is visible above the doors.
	var gauge:=tank+Y*1.785
	pipe(gauge-Y*.512,gauge+Y*.147,.129,IRON)
	pipe(gauge-X*.15,gauge+X*.161,.421,STEEL,24)
	pipe(gauge-X*.167,gauge-X*.147,.359,IVORY,24)
	pipe(gauge-X*.18,gauge-X*.177,.072,INK)
	beam(gauge-X*.179,gauge-X*.181+Y*.191+Z*.236,.039,.043,RED)
	var stern:=Vector3(4.628,.58,-.073)
	stair(stern,X,3.65,12)
	return_line(Vector3(4.241,3.028,.441),.815)
	for s:float in S:
		var point:=Vector3(4.418,1.89,s*1.421)
		box(point,Vector3(.26,.277,.534),BAR)
		pipe(point+X*.115,point+X*.149,.114,RED)
