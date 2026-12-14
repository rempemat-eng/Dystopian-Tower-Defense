extends Node3D
## All three crossings, the loaded wagons and the lamps use the simulation
## timetable. Pausing, 2× and rewinding a lesson cannot desynchronise them.
const MeshBatch:=preload("res://src/quarry_mesh.gd")
const Rail:=preload("res://src/rules/rail.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const INK:=Color("162033")
const IRON:=Color("454357")
const SHALE:=Color("84605d")
const BLUE:=Color("225271")
const TEAL:=Color("297f81")
const OXIDE:=Color("9c3e2d")
const RED:=Color("ee4c21")
const GOLD:=Color("ffad23")
const CREAM:=Color("fff1cc")
const LIGHT:=Color("fffbd5")
var loco:MeshInstance3D
var gates:Array[MeshInstance3D]=[]
var lamps:Array[MeshInstance3D]=[]
var traffic:Rail
var first_z:float

func _init(layout,world:MeshBatch):
	traffic=layout.traffic
	first_z=layout.road[layout.equipment.crossings[0]].y
	_embankment(world)
	for index in layout.equipment.crossings:
		var p:Vector2=layout.road[index]
		var direction:=signf(layout.road[index+1].x-p.x)
		_crossing(world,p.y,direction)
	_train()
	update()

func _embankment(b:MeshBatch):
	# A low pink ballast bank. The rails run flush through all three decks.
	b.box(-Y*.47,Vector3(1.76,.76,52),SHALE)
	b.box(-Y*.15,Vector3(1.61,.156,52),IRON)
	for i in 104:
		var rail:=Z*(i*.5-25.75)
		b.box(rail-Y*.047,Vector3(1.42,.114,.18),OXIDE if i%4 else SHALE)
		b.box(rail+X*(.777 if i%2 else -.751)-Y*.051,Vector3(.159,.103,.117),SHALE,i*.66)
	for side in [-1.,1.]:
		var s:Vector3=X*side
		b.box(s*.42+Y*.018,Vector3(.142,.072,52.),INK)
		b.box(s*.42+Y*.061,Vector3(.083,.018,52.),CREAM)
		b.box(s*.881-Y*.233,Vector3(.081,.232,52.),IRON)

func _crossing(b:MeshBatch,z:float,sign_x:float):
	var center:=Z*z
	var stop:=center-X*sign_x*(Rail.LINE-.96)
	# Leave two black wheel channels; orange chevrons point up the track.
	for x in [-.768,0.,.768]:
		b.box(center+X*x+Y*.041,Vector3(.66 if x==0. else .491,.015,2.32),IRON)
	for i in 3:
		var q:=center+Y*.051+Z*(i*.656-.83)
		for k in [-1.,1.]:
			b.line(q,q+X*k*.298+Z*.258,.091,GOLD)
	b.line(stop-Z*1.01+Y*.056,stop+Z*1.01+Y*.056,.141,CREAM)
	var light_mesh:=MeshBatch.new()
	for side in [-1.,1.]:
		var a:Vector3=stop+Z*side*1.431
		b.block(a-Y*.29,Vector3(.44,1.028,.382),.072,INK)
		b.block(a+Y*.159,Vector3(.381,.171,.356),.031,GOLD)
		b.box(a+Y*.431,Vector3(.242,.565,.226),OXIDE)
		b.block(a+Y*.751,Vector3(.519,.289,.456),.059,INK)
		b.pipe(a+Y*.883,a+Y*.942,.169,RED)
		light_mesh.pipe(a+Y*.94,a+Y*1.077,.209,Color("ff3009"))
		light_mesh.pipe(a+Y*1.076,a+Y*1.124,.123,LIGHT)
		light_mesh.pool(a+Y*1.1,Vector2(.56,.56),Color("ff290083"))
	var lamps_on:=light_mesh.finish("RedAspect",true)
	add_child(lamps_on)
	lamps.append(lamps_on)
	var gate:=MeshBatch.new()
	gate.box(Vector3.ZERO,Vector3(.121,.23,2.669),INK)
	for i in 9:
		gate.box(Y*.087+Z*((i-4.)*.29),Vector3(.174,.176,.291),RED if i%2 else CREAM)
	var arm:=gate.finish("LiftingGate")
	add_child(arm)
	arm.position=stop
	gates.append(arm)

func _train():
	var b:=MeshBatch.new()
	# An industrial yard shunter and twin loaded skips. The front of the
	# cab is local z=0, used for the interlock stop position.
	for i in 3:
		var p:=Z*(1.295+i*2.861)
		b.block(p+Y*.33,Vector3(1.275,.314,2.588),.099,INK)
		b.box(p+Y*.385,Vector3(.274,.147,2.89),IRON)
		for side in [-1.,1.]:
			for axle in [-.868,.868]:
				var hub:Vector3=p+Z*axle+X*side*.444+Y*.286
				b.pipe(hub,hub+X*side*.26,.214,INK)
				b.pipe(hub+X*side*.26,hub+X*side*.31,.122,SHALE)
		if i:
			_skip(b,p,i)
			continue
		b.block(p+Y*.61,Vector3(1.42,.27,2.609),.101,RED)
		b.block(p+Y*.71,Vector3(1.445,.085,2.412),.081,GOLD)
		b.block(p+Y*1.03,Vector3(1.108,.713,2.321),.069,OXIDE)
		b.block(p+Y*1.322-Z*.207,Vector3(1.269,.387,.926),.096,BLUE)
		b.block(p+Y*1.556-Z*.207,Vector3(1.437,.144,1.061),.119,GOLD)
		b.block(p+Y*1.622-Z*.207,Vector3(.728,.148,.512),.065,CREAM)
		b.pipe(p+Y*1.17-Z*.917,p+Y*1.609-Z*.917,.147,INK)
		b.pipe(p+Y*1.606-Z*.917,p+Y*1.688-Z*.917,.203,IRON)
		for j in 4:
			b.box(p+Y*1.404+Z*(.417+j*.196),Vector3(.721,.059,.107),INK)
		for side in [-1.,1.]:
			var light:Vector3=p+Y*.911+X*side*.37-Z*1.109
			b.pipe(light,light-Z*.182,.128,LIGHT)
			b.box(p+Y*1.31-X*side*.633-Z*.207,Vector3(.048,.345,.137),RED)
	loco=b.finish("NorthboundOre")
	add_child(loco)

func _skip(b:MeshBatch,p:Vector3,index:int):
	var color:=TEAL if index==1 else BLUE
	b.block(p+Y*.799,Vector3(1.322,.743,2.486),.144,color)
	b.block(p+Y*1.111,Vector3(1.398,.155,2.546),.099,INK)
	b.block(p+Y*1.194,Vector3(1.251,.031,2.371),.091,SHALE)
	for i in 9:
		var q:=p+Y*1.201+X*(i%3-1)*.334+Z*(floorf(i/3.)-1.)*.695
		b.block(q,Vector3(.38,.23+.19*sin(i+index),.72),.127,SHALE if i%3 else OXIDE,i*.316)
	for side in [-1.,1.]:
		for j in 4:
			b.box(p+Y*.846+Z*(j-1.5)*.696+X*side*.688,Vector3(.079,.642,.105),GOLD if j==1 else IRON)

func update():
	var progress:float=(traffic.rail_tick-Rail.FIRST-Rail.APPROACH)*7./Rail.STRIDE
	loco.position=Z*(first_z+2.4-progress)
	loco.visible=loco.position.z<26. and loco.position.z>-35.
	for i in gates.size():
		var left:=traffic.until(i)
		var closed:=bool(traffic.down&(1<<i))
		lamps[i].visible=closed or (not traffic.retreat and left>0 and left<144 and left%30<17)
		var t:=1. if traffic.retreat else smoothstep(0.,22.,minf(-left,Rail.CLOSED+left))
		gates[i].position.y=.588*t
		gates[i].visible=closed
