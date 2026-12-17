extends "res://src/regional/site.gd"
## Survey geometry. The survey pegs are flush with the verge; no hardware
## projects into the truck lane. Sand blows south across the north shoulder.
const B=preload("res://src/fieldworks.gd")
const Geology=preload("res://src/geology.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const CLAY:=[Color("53473d"),Color("736965"),Color("968e7b"),Color("c3bba7")]
const TANK:=Vector3(23.61,0,6.5925)
const MILL:=Vector3(-19.2,0,-6.2375)
const SHED:=Vector3(-23.,0,-6.0475)
const PUMP:=Vector3(22.97,0,2.2725)
var sand:MeshInstance3D
var flag:MeshInstance3D
var level:MeshInstance3D
var fill:=0.

func stock_pin()->Vector3:return TANK-X*1.24+Y*1.74

func light(sun,camera):
	preload("res://test/concepts/field_light.gd").light(11,camera,sun)

func _fd_pave(batch,path:Array,layer:float):
	# The two manifests share the western entrance. Pave it only once.
	super._fd_pave(batch,path.slice(3*18) if layer>0. else path,layer)

func _windhead(b:B):
	var top:=MILL+Y*3.55
	var hub:=top+Z*.67
	var wheel:=PackedVector3Array()
	for side in [-1.,1.]:
		for rear in [-1.,1.]:
			var delta:=Vector3(.91*side,0,.85*rear)
			var foot:=MILL+delta
			b.block(foot+Y*.08,Vector3(.41,.2,.39),.03,B.CAST)
			b.beam(foot,top+delta*.19,.102,.092,B.PINE)
			b.beam(foot,top+Vector3(-delta.x,0,delta.z)*.19,.055,.066,B.TIMBER)
			b.beam(foot,top+Vector3(delta.x,0,-delta.z)*.19,.055,.066,B.TIMBER)
	b.block(top-Y*.63,Vector3(1.14,.14,1.12),.036,B.TIMBER)
	b.pipe(hub-Z*1.6,hub+Z*.12,.13,B.CAST,12)
	b.pipe(hub,hub+Z*.23,.205,B.RUST,12)
	for i in 18:
		var radius:=X.rotated(Z,TAU*i/18.+.078)
		var tangent:=radius.rotated(Z,PI*.5)
		var spoke:=hub+radius*1.21
		wheel.append(spoke)
		b.beam(hub,spoke,.039,.028,B.CAST)
		if i in [4,5,11,16]:continue
		var root:=hub+radius*.59
		var tip:=hub+radius*(1.33 if i!=14 else 1.)
		var side:=tangent*.16+Z*.051
		b.quad(root,root+side*.5,tip+side,tip-side*.44,B.ZINC if i%3 else B.RUST)
	for i in wheel.size():b.beam(wheel[i-1],wheel[i],.041,.041,B.CAST)
	b.pipe(MILL,MILL+Y*1.06,.355,B.PATINA,14)
	b.pipe(MILL+Y*1.06,top,.068,B.CAST,10)
	b.supply(MILL+Y*.31,SHED+X*1.78+Y*.31,.088,0.)
	# Wind sleeve on the instrument tower. It lifts as the drift arrives.
	var mast:=MILL-X*1.35-Z*.72
	b.pipe(mast,mast+Y*2.37,.055,B.CAST,9)
	var sock:=B.new()
	for i in 5:
		sock.pipe(X*(i*.22),X*((i+1)*.22),.23-i*.03,B.RUST if i%2==0 else B.LINEN,10,.20-i*.03)
	flag=sock.finish("Windsock")
	flag.position=mast+Y*2.35
	add_child(flag)

func _station(b:B):
	var stock:=[B.CAST,B.ZINC,B.PATINA,B.ZINC,B.RUST,B.ZINC]
	b.bay(PUMP,stock)
	b.bay(SHED,stock)
	b.block(TANK-X*1.77,Vector3(2.61,.036,2.5),.131,Color("786a56"))
	b.block(TANK-X*1.84+Y*.015,Vector3(1.01,.048,1.29),.045,B.CAST)
	b.pipe(TANK-Y*.04,TANK+Y*.16,1.6,B.CAST,32)
	b.pipe(TANK+Y*.16,TANK+Y*2.22,1.42,B.PATINA,32)
	for h in [.19,.76,1.53,2.17]:
		b.pipe(TANK+Y*h,TANK+Y*(h+.054),1.464,B.CAST,32)
	b.pipe(TANK+Y*2.22,TANK+Y*2.63,1.5,B.ZINC,32,.39)
	b.pipe(TANK+Y*2.63,TANK+Y*2.71,.42,B.RUST,22)
	b.supply(PUMP+X*.64+Y*.32+Z*.88,TANK-Z*1.28+Y*.32,.172,0.)
	var foot:=TANK+Z*1.426+Y*.31
	b.block(foot+Y*.84,Vector3(.38,1.83,.1),.011,B.CAST)
	for i in 6:b.block(foot+Y*(.34*i)+X*.126+Z*.067,Vector3(.096,.029,.04),0.,B.LINEN)
	var gauge:=B.new()
	gauge.box(Y*.854,Vector3(.177,1.708,.066),Color("88b4a9"))
	level=gauge.finish("BoreLevel")
	level.position=foot+Z*.065-X*.058
	add_child(level)

func _drifts(b:B,map):
	var brush:=B.new()
	var prev:Array=[]
	# The shoulder fills with one continuous windrow. Short pointed
	# triangles laid separately at road samples left a toothed kerb.
	for i in range(1,map.lower.size()-1):
		var p:Vector2=map.lower[i]
		if p.x < -11.2 or p.x>10.3 or p.y>0.:continue
		var n:Vector2=map.lower[i-1].direction_to(map.lower[i+1]).orthogonal()
		var end:=smoothstep(-11.2,-9.9,p.x)*(1.-smoothstep(8.85,10.3,p.x))
		var crest:=1.062+.06*sin(p.x*3.1)+.043*cos(p.y*5.1)
		var spill:=end*(.33+.14*sin(.92*p.x+1.2*p.y)+.053*cos(p.x*4.7-p.y))
		var width:=end*(.35+.13*sin(1.43*p.x-.89*p.y))
		var rise:=end*(.087+.02*cos(p.x*2.37)+.014*sin(p.x*1.31))
		var side:=[-spill,-spill*.42,0.,width*.38,width]
		var heights:=[.025,.035+rise*.43,.037+rise,.021+rise*.58,.002]
		var tints:=[Color("836448"),Color("c49761"),Color("d6af73"),Color("d4b583"),Color("b8a482")]
		var row:=[]
		for j in 5:
			var q:=p+n*(crest+float(side[j]))
			row.append([Vector3(q.x,heights[j],q.y),tints[j].darkened(.05+.05*sin(p.x*2.64+float(j)))])
			if prev and j:
				var bank:=[prev[j-1],prev[j],row[j],row[j-1]]
				brush.quad(bank[0][0],bank[1][0],bank[2][0],bank[3][0],tints[j])
				var k:=brush.colors.size()-6
				for slot in [0,1,2,2,3,0]:
					brush.colors[k]=bank[slot][1]
					k+=1
		prev=row
	sand=brush.finish("Shoulder drift")
	sand.visible=false
	add_child(sand)
	for i in range(78,map.road.size()-54,12):
		var p:Vector2=map.road[i]
		var side:Vector2=map.road[i].direction_to(map.road[i+1]).orthogonal()
		var at:=Vector3(p.x,0,p.y)+Vector3(side.x,0,side.y)*1.27
		b.beam(at,at+Y*.18,.055,.055,B.TIMBER)
		b.beam(at+Y*.18,at+Y*.265,.065,.065,B.LINEN)

func build_site(map):
	var b:=B.new()
	b.block(Vector3(0,-.143,0),Vector3(80,.28,54),.12,Color("b1aa9b"))
	var geo:=Geology.new(881)
	geo.escarpment(b,Vector3(31,-.065,-12.68),Vector3(-32,-.065,-12.84),2.04,CLAY)
	var dice:=RandomNumberGenerator.new()
	dice.seed=771
	# Sediment colours are sampled on shared vertices so neither individual
	# flecks nor a circular outline read as marked pads at Fit.
	var dry:=Vector3(-2.,.003,.4125)
	var prev:=[]
	var row:=[]
	var noise:=FastNoiseLite.new()
	noise.seed=1103
	noise.frequency=.27
	for j in 91:
		prev=row
		row=[]
		for i in 137:
			var p:=Vector3((i-68)*.5+dice.randf_range(-.109,.113),.001,(j-45)*.44+dice.randf_range(-.098,.094))
			var tint:=noise.get_noise_2d(p.x,p.z*1.86)
			var layer:=noise.get_noise_2d(p.x*.51,p.z*.95)
			# Broad banks of pale evaporite rise and fall through the older
			# clay. Drift tails follow the crosswind, without raised collision
			# geometry or a transparent weather layer over the travelling cabs.
			var crust:=Vector2((p.x-dry.x)/16.,(p.z-dry.z)/7.6).length()
			crust+=.56*layer+.22*tint+.11*sin(.63*p.x+.17*p.z)
			var soil:=Color("867962").lerp(Color("c4b79a"),clampf(.48+tint+.83*layer,0.,1.))
			var salt:=Color("b6b5ab").lerp(Color("dfded2"),clampf(.51+.94*tint+.66*layer,0.,1.))
			soil=soil.lerp(salt,1.-smoothstep(.57,1.65,crust))
			var lines:=noise.get_noise_2d(p.x*.53+.6*tint,(p.z+p.x*.23)*2.11+layer*2.7)
			var drift:=smoothstep(.22,.65,lines-.26*layer)*(.45+.40*smoothstep(.4,1.6,crust))
			soil=soil.lerp(Color("c38c4c"),drift)
			row.append([p,soil])
			if i and j:
				var corners:=[prev[i-1],prev[i],row[i],row[i-1]]
				b.quad(corners[0][0],corners[1][0],p,corners[3][0],soil)
				var k:=b.colors.size()-6
				for slot in [0,1,2,2,3,0]:
					b.colors[k]=corners[slot][1]
					k+=1
	# Broken crust seams stop below the paving. Occasional small forks
	# have a chalk lip on the sunward side.
	for i in 363:
		var crack:=dry+Vector3(dice.randf_range(-11.75,13.3),.001,dice.randf_range(-4.98,5.14))
		var axis:=X.rotated(Y,dice.randf_range(-1.,2.1))
		var turn:=crack+axis*dice.randf_range(.08,.41)
		var tip:=turn+axis.rotated(Y,dice.randf_range(-1.17,1.06))*.23
		var lip:=axis.cross(Y)*.022
		b.triangle(crack,turn,turn+lip,Color("aaa38a"))
		b.triangle(turn,tip,turn+lip,Color("aba590"))
		if i%3==0:
			b.triangle(turn,turn+lip,turn+lip*10.-axis*.16,Color("9b988b"))
			b.triangle(crack,turn-lip*2.,turn,Color("f1e9d0"))
	# Two seams of sandstone rise through the southern clay. Their long faces
	# follow the survey markers and leave an open notch between the two arcs.
	for slot in map.SCENERY:
		if slot[0]!="spine":continue
		var base:=Vector3(slot[1].x,-.03,slot[1].y)
		var yaw:float=slot[3]
		for i in 9:
			var rock:=base+X.rotated(Y,yaw)*(i-4.)*.366
			geo.stone(b,rock,.31,.234,1.05+.26*sin(i*1.84),yaw,CLAY[0],CLAY[1],CLAY[2])
	_station(b)
	_windhead(b)
	_drifts(b,map)
	add_child(b.finish("Survey bank"))

func sync_local(g,_time:float):
	# Slide the drift away during the lull, without leaving a sand-coloured
	# UI stripe on the lane when the shoulder is usable.
	var phase:=fmod(g.rules.clock,g.rules.CYCLE)
	fill=0. if g.rules.ploughed>0. else smoothstep(7.5,9.,phase)*(1.-smoothstep(16.4,17.,phase))
	level.scale.y=clampf(g.water/20.,.002,1.)

func advance(time:float):
	flag.rotation.z=lerpf(-.94,-.08,fill)+.042*sin(time*5.2)
	flag.rotation.y=lerpf(.014,-.64,fill)+.038*sin(time*3.17)
	sand.visible=fill>.02
	sand.position.z=lerpf(-.91,0.,fill)
