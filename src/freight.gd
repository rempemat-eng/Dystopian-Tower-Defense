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

# Both railheads and all three inset deck panels use this running plane.
# The transition shoes take out 26 mm between the iron and the blacktop.
const LEVEL:=.05
const PLATE_END:=1.005
const TOE:=1.274
const SEAT:=-.058
const ROCK:=-.905
const TREAD:=.214
const SIDES:=14

func _embankment(b:MeshBatch):
	# Crushed salt and cinders above a retained core. The exposed banks
	# drop to the pan floor. Every sleeper has four sides and bears on fill.
	b.box(-Y*.49,Vector3(1.724,.816,52.),IRON)
	for i in 104:
		var p:=Z*(i*.5-25.75)
		var tie:=p+Y*SEAT
		var end:=.718+.036*sin(i*3.13+.9)
		b.box(tie-Y*.047,Vector3(2.*end,.094,.177),RUST.lerp(SHALE,.55+.434*sin(i*1.93)),.014*cos(i*4.11))
		for s:float in [-1.,1.]:
			var clip:=tie+X*.533*s
			b.box(clip+Y*.01,Vector3(.12,.032,.08),INK)
			var edge:=X*s
			var a:=p-Z*.25*s
			var z:=p+Z*.25*s
			var toe:=edge*TOE+Y*ROCK
			var curb:=edge*1.224-Y*.462
			var foot:=edge*.862-Y*.082
			var neck:=edge*.968-Y*.175
			var shade:=.087*sin(i*3.3+s)
			b.quad(a+foot,a+neck,z+neck,z+foot,STEEL.darkened(.13+shade))
			b.quad(a+neck,a+curb,z+curb,z+neck,SHALE.darkened(.07+shade))
			b.quad(a+curb,a+toe,z+toe,z+curb,INK.lightened(.06+shade*.3))
			# Chips of ballast sit in the sloped bank below the sleepers.

			for j in 3:
				var offset:=Z*(.159*(j-1)+.031*sin(i+j*2.35))
				var ridge:=p+offset+neck.lerp(curb,.5+.311*sin(j*4.1+s+i*.97))-Y*.007
				var span:=Vector3(.043*s,-.049,0)
				var span_z:=Z*(.049+.018*cos(j+i))
				var lip:=ridge+Y*.036
				b.quad(ridge-span_z-span,ridge-span_z+span,lip+span*.4,lip-span*.43,STEEL.darkened(.14+shade))
				b.quad(lip-span*.43,lip+span*.4,ridge+span_z+span,ridge+span_z-span,IRON)
	for side:float in [-1.,1.]:
		var s:=X*side
		b.box(s*.42+Y*((SEAT+LEVEL-.018)*.5),Vector3(.142,LEVEL-.018-SEAT,52.),INK)
		b.box(s*.42+Y*(LEVEL-.009),Vector3(.083,.018,52.),CREAM)
		# The weathered stringer on the return continues right up to
		# each abutment, the same section along both banks.
		b.box(s*1.174-Y*.372,Vector3(.092,.107,52.),IRON)
		for i in 26:
			var at:=s*1.212+Z*(i*2.-25.)
			b.block(at-Y*.606,Vector3(.176,.626,.142),.025,IRON)
			b.box(at-Y*.315,Vector3(.19,.09,.161),STEEL)
		for i in 12:
			var joint:=s*.42+Z*(i*4.2-23.07)
			b.box(joint-Y*.018,Vector3(.186,.047,.329),STEEL)
			b.line(joint-X*.061+Y*(LEVEL+.002),joint+X*.061+Y*(LEVEL+.002),.022,IRON)

func _crossing(b:MeshBatch,z:float,sign_x:float):
	var center:=Z*z
	var stop:=center-X*sign_x*Rail.GATE_OFFSET
	# Leave two black wheel channels; orange chevrons point up the track.
	for x:float in [-.763,0.,.763]:
		b.box(center+X*x+Y*(LEVEL-.027),Vector3(.66 if x==0. else .484,.054,3.017),IRON)
	for s:float in [-1.,1.]:
		# A paved ramp on each approach meets the flush crossing, with
		# a cast return joining the old red parapet at all four corners.
		var a:=center+X*(PLATE_END*s)+Y*LEVEL
		var toe:=a+X*(.215*s)-Y*.026
		var reach:=Z*1.366*s
		b.quad(a-reach,toe-reach,toe+reach,a+reach,STEEL)
		for bank:float in [-1.,1.]:
			var at:=center+X*.989*s+Z*1.473*bank
			b.box(at-Y*.431,Vector3(.327,.902,.128),IRON)
			b.box(at+Y*.025,Vector3(.325,.04,.149),RUST)
			b.box(at+Y*.037+X*.108*s,Vector3(.073,.024,.15),CREAM)
	for i in 3:
		var q:=center+Y*(LEVEL+.004)+Z*(i*.656-.83)
		for k in [-1.,1.]:
			b.line(q,q+X*k*.298+Z*.258,.091,GOLD)
	b.line(stop-Z*1.345+Y*.056,stop+Z*1.345+Y*.056,.141,CREAM)
	var light_mesh:=MeshBatch.new()
	for side in [-1.,1.]:
		var a:Vector3=stop+Z*side*1.692
		b.block(a-Y*.35,Vector3(.421,1.135,.384),.076,IRON)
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
				# The flat of each polygonal tyre touches the railhead.
				var axis:Vector3=p+Z*axle+Y*(LEVEL+TREAD*cos(PI/SIDES))
				b.pipe(axis+X*side*.349,axis+X*side*.491,TREAD,INK,SIDES)
				b.pipe(axis+X*side*.48,axis+X*side*.68,.122,SHALE)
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
