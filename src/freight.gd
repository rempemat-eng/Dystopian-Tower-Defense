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
const STEEL:=Color("948979")
const RUST:=Color("874630")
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
		var tip:=X*(.711+.048*sin(i*3.13+.9))+Z*.013*cos(i*4.11)
		var seat:=rail+Y*.011
		b.line(seat-tip,seat+tip,.18,RUST.lerp(SHALE,.55+.434*sin(i*1.93)))
		b.quad(seat-tip+Z*.091,seat+tip+Z*.091,seat+tip+Z*.091-Y*.11,seat-tip+Z*.091-Y*.11,IRON)
		for s:float in [-1.,1.]:
			var clip:=seat+X*.533*s+Y*.013
			b.line(clip-X*.058,clip+X*.058,.081,INK)
			var stone:=seat+X*s*(.75+.033*sin(i))+Z*.048
			b.triangle(stone+X*.104,stone-Z*.122,stone+Y*.058,STEEL)
			b.triangle(stone-X*.087,stone+Z*.137,stone+Y*.058,SHALE)
	for side in [-1.,1.]:
		var s:Vector3=X*side
		b.box(s*.42+Y*.018,Vector3(.142,.072,52.),INK)
		b.box(s*.42+Y*.061,Vector3(.083,.018,52.),CREAM)
		b.box(s*.881-Y*.233,Vector3(.081,.232,52.),IRON)
		for i in 12:
			var joint:=s*.42+Z*(i*4.2-23.07)
			b.box(joint+Y*.027,Vector3(.186,.043,.329),STEEL)
			b.line(joint-X*.061+Y*.073,joint+X*.061+Y*.073,.022,IRON)

func _crossing(b:MeshBatch,z:float,sign_x:float):
	var center:=Z*z
	var stop:=center-X*sign_x*Rail.GATE_OFFSET
	# Leave two black wheel channels; orange chevrons point up the track.
	for x in [-.768,0.,.768]:
		b.box(center+X*x+Y*.041,Vector3(.66 if x==0. else .491,.015,2.79),IRON)
	for i in 3:
		var q:=center+Y*.051+Z*(i*.656-.83)
		for k in [-1.,1.]:
			b.line(q,q+X*k*.298+Z*.258,.091,GOLD)
	b.line(stop-Z*1.345+Y*.056,stop+Z*1.345+Y*.056,.141,CREAM)
	var light_mesh:=MeshBatch.new()
	for side in [-1.,1.]:
		var a:Vector3=stop+Z*side*1.692
		b.block(a-Y*.302,Vector3(.421,1.039,.384),.076,IRON)
		b.block(a+Y*.174,Vector3(.431,.135,.358),.031,GOLD)
		b.pipe(a+Y*.212,a+Y*.773,.096,RUST,8,.076)
		b.pipe(a+Y*.438,a+Y*.536,.105,CREAM)
		var box_at:=a+Y*.364+X*.186*sign_x
		b.block(box_at,Vector3(.193,.336,.263),.041,STEEL)
		b.box(box_at+Z*.137,Vector3(.134,.246,.019),INK)
		b.pipe(a+Y*.68,a+Y*.787,.261,INK,10)
		b.pipe(a+Y*.774,a+Y*.876,.251,IRON,10,.218)
		b.pipe(a+Y*.87,a+Y*.921,.239,INK,10)
		b.pipe(a+Y*.903,a+Y*.974,.161,OXIDE,10,.119)
		for s:float in [-1.,1.]:
			var bar:=a+X*.174*s
			b.beam(bar+Y*.74,bar+Y*.933,.031,.031,STEEL)
		light_mesh.pipe(a+Y*.94,a+Y*1.077,.209,Color("ff3009"))
		light_mesh.pipe(a+Y*1.076,a+Y*1.124,.123,LIGHT)
		light_mesh.pool(a+Y*1.1,Vector2(.56,.56),Color("ff290083"))
	var lamps_on:=light_mesh.finish("RedAspect",true)
	add_child(lamps_on)
	lamps.append(lamps_on)
	var gate:=MeshBatch.new()
	gate.box(Vector3.ZERO,Vector3(.121,.23,3.226),INK)
	for i in 11:
		gate.box(Y*.087+Z*((i-5.)*.29),Vector3(.174,.176,.291),RED if i%2 else CREAM)
	for s:float in [-1.,1.]:
		var lug:=Z*s*1.573
		gate.pipe(lug-X*.114,lug+X*.114,.106,STEEL)
		gate.box(lug+Y*.174,Vector3(.193,.047,.142),GOLD)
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
		# A double-ended maintenance diesel. The louvred engine hood
		# stands aft of a narrow glazed cab, offset for the service walk.
		b.block(p+Y*.547,Vector3(1.364,.135,2.551),.081,OXIDE)
		b.block(p+Y*.641,Vector3(1.425,.078,2.548),.073,IRON)
		var frame:=p+Y*.716
		var cab:=frame-Z*.301
		b.block(cab+Y*.125,Vector3(1.126,.387,.916),.072,OXIDE)
		var belt:=b.rim(cab+Y*.274,.57,.479,.061,0.)
		var crown:=b.rim(cab+Y*.731,.522,.421,.093,0.)
		for j in 8:
			var k:=(j+1)%8
			var a:=belt[j]
			var z:=belt[k]
			var c:=crown[k]
			var d:=crown[j]
			if j%2:
				b.quad(a,z,c,d,OXIDE)
			else:
				b.quad(a,z,z.lerp(c,.821),a.lerp(d,.684),INK)
				b.quad(a.lerp(d,.684),z.lerp(c,.821),c,d,Color("4e6874"))
				b.beam(a.lerp(z,.5),c.lerp(d,.5),.048,.054,IRON)
		var eave:=b.rim(cab+Y*.692,.642,.537,.063,0.)
		var cap:=b.rim(cab+Y*.783,.547,.449,.092,0.)
		b.band(eave,cap,OXIDE)
		b.cap(cap,Color("bb5936"))
		var top:=cab+Y*.792
		b.line(top-X*.525,top+X*.528,.117,CREAM)
		b.block(top+Z*.236-X*.232,Vector3(.299,.047,.236),.026,IRON)
		for j in 4:
			var seam:=top+Z*(.152+j*.049)-X*.241+Y*.03
			b.line(seam-X*.11,seam+X*.11,.024,SHALE)
		b.pipe(top+X*.363+Z*.201,top+X*.363+Z*.201+Y*.096,.062,GOLD,7)
		var hood:=frame+Z*.692
		b.block(hood+Y*.142,Vector3(.882,.406,1.009),.058,BLUE)
		b.block(hood+Y*.352,Vector3(.927,.079,1.017),.049,TEAL)
		var fan:=hood+Y*.407+Z*.18
		b.pipe(fan-Y*.026,fan+Y*.012,.297,IRON,14)
		b.pipe(fan+Y*.007,fan+Y*.024,.264,INK,14)
		for j in 5:
			var slat:=fan+Z*(j-2)*.087+Y*.03
			var span:=X*sqrt(.067-pow((j-2)*.087,2))
			b.line(slat-span,slat+span,.034,STEEL)
		var stack:=frame+Z*.381-X*.153
		b.pipe(stack+Y*.376,stack+Y*.696,.078,IRON,10)
		b.pipe(stack+Y*.678,stack+Y*.74,.105,SHALE,10)
		b.pipe(stack+Y*.738,stack+Y*.747,.071,INK,10)
		var nose:=frame-Z*.967
		b.block(nose+Y*.099,Vector3(.958,.341,.471),.095,OXIDE)
		b.box(nose-Z*.238+Y*.119,Vector3(.471,.169,.041),INK)
		for s:float in [-1.,1.]:
			var light:=nose+X*.359*s-Z*.201+Y*.125
			b.pipe(light,light-Z*.064,.091,IRON,10)
			b.pipe(light-Z*.052,light-Z*.073,.066,LIGHT,10)
			var step:=frame+X*s*.671
			b.beam(step-Z*1.213,step+Z*1.199,.084,.046,GOLD)
			for j in 3:
				var rail:=step+Z*(j*.471+.195)
				b.beam(rail,rail+Y*.314,.028,.03,STEEL)
			b.beam(step+Y*.306+Z*.191,step+Y*.306+Z*1.146,.03,.028,STEEL)
			for j in 6:
				var a:=hood+X*.447*s+Z*(j*.141-.354)
				b.quad(a,a+Z*.069,a+Z*.069+Y*.274,a+Y*.274,INK)
			b.box(cab+X*s*.569+Y*.167,Vector3(.025,.048,.723),CREAM)
			b.box(nose+X*.557*s-Z*.257-Y*.179,Vector3(.141,.189,.124),IRON)
	loco=b.finish("NorthboundOre")
	add_child(loco)

func _skip(b:MeshBatch,p:Vector3,index:int):
	# Sloping hopper sheets sit inside a riveted frame. Individual
	# irregular loads break the rim line and hide the sloping floor.
	var paint:=TEAL if index==1 else BLUE
	var sill:=b.rim(p+Y*.481,.434,.91,.106,0.)
	var edge:=b.rim(p+Y*1.172,.638,1.199,.082,0.)
	var throat:=b.rim(p+Y*1.172,.566,1.12,.078,0.)
	b.band(sill,edge,paint)
	b.band(edge,throat,IRON)
	b.cap(b.rim(p+Y*1.009,.564,1.117,.088,0.),SHALE)
	for j in 12:
		var x:=(j%2-.5)*.514+.048*sin(j*3.71)
		var z:=(floorf(j/2.)-2.5)*.358+.053*sin(j*2.11)
		var q:=p+Y*1.005+X*x+Z*z
		var angle:=1.742*j+index
		var toe:=b.rim(q,.309,.251,.148,angle)
		var ridge:=b.rim(q+Y*(.236+.071*sin(j*7.31+index))+X*.024,.165,.143,.063,angle+.18)
		var color:=Color("9c8170").lerp(Color("cebca2"),.45+.425*sin(j+index))
		b.band(toe,ridge,color.darkened(.131))
		b.cap(ridge,color)
	for side:float in [-1.,1.]:
		var girder:=p+X*.666*side+Y*1.177
		b.beam(girder-Z*1.176,girder+Z*1.176,.044,.068,IRON)
		for j in 4:
			var at:=girder+Z*(j-1.5)*.688
			b.beam(at-Y*.024,at-Y*.701-X*.206*side,.061,.069,STEEL if j==1 else IRON)
		var rung:=p+Z*1.19+X*.194*side
		b.beam(rung+Y*.43,rung+Y*1.214,.044,.047,RUST)
	for j in 5:
		var at:=p+Z*1.207+Y*(.538+j*.151)
		b.beam(at-X*.186,at+X*.186,.036,.031,STEEL)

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
		gates[i].visible=closed and not traffic.occupied&(1<<i)
