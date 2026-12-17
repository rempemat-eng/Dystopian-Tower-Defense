extends Node3D

## Quay runner, a two-landing study. A winch in the brake house moves an
## old shipyard paint cradle. She travels inside the service strip, keeping
## the two inbound roads clear even when the punt replaces the cradle.
signal cue(name:String)
const TITLE:="Quay runner"
const KIND:="crew"
const PEER:="gang"
const RULE:="When one slip clears, a gunner rides to the busy ramp. He cannot shoot on the crossing."
const REACH:=2.65
const WIDTH:=9.0
const STOP:="coast"
const STILL:=.89
const TARGET:=Vector3(1.31,.52,2.65)
const B=preload("res://src/quarry_mesh.gd")
const Hand=preload("res://src/shift_hands.gd")
const Finish=preload("res://src/district_finish.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const IRON:=Color("424847")
const TAR:=Color("282a25")
const PINE:=Color("997957")
const RUST:=Color("7e4932")
const GALV:=Color("869186")
const CHALK:=Color("cfccb7")
const ORANGE:=Color("c67133")
const BRASS:=Color("b7954a")
const SEA:=Color("476763")
const SIDE:=[-1.,1.]
const HEIGHT:=1.41
const DECK:=.372
const TRAVEL:=.981
const ENDS:=1.359
const WIRE:= -.085
const SHOTS:=[.50,1.17,4.83,5.58]
var refit:int
var winch:Node3D
var rider:=Hand.new()
var brake:Hand
var car:Node3D
var cage:Node3D
var aim:Node3D
var gun:Node3D
var muzzle:Node3D
var flash:MeshInstance3D
var pellets:Array[MeshInstance3D]=[]
var cartridge:MeshInstance3D
var wheels:Array[Node3D]=[]
var before:=-.01

func _node(host:Node3D,at:Vector3)->Node3D:
	var n:=Node3D.new()
	host.add_child(n)
	n.position=at
	return n

func _metal(host:Node3D,b:B,id:String):
	return Hand.piece(host,b,"Quay"+id+str(refit))

func _init(branch:int=-1,stage:int=0):
	refit=branch
	if not stage:stage=1 if branch<0 else 6
	_shore()
	_cradle()
	_gun()
	if stage>1:_landing(stage)
	Finish.dress(self,PEER,"",true)
	_spray()
	pose(0.,TARGET)

func _landing(stage:int):
	# All new weight is mounted on shore. The carriage and its tow
	# remain free along both fixed wires, even with the broad gunwale.
	var b:=B.new()
	var heel:=Vector3(-2.253,.067,.590)
	b.block(heel,Vector3(.513,.137,.574),.024,GALV)
	var drum:=heel+.248*Y
	for d:float in SIDE:
		var rim:=drum+Z*.137*d
		b.pipe(rim,rim+Z*.019*d,.165,SEA,18)
		var leg:=rim+Z*.043*d
		b.beam(leg,leg-Y*.184,.058,.067,IRON)
		b.pipe(rim,rim+Z*d*.086,.044,ORANGE,8)
	for i in 12:
		var p:=drum+Z*(i*.022-.132)
		b.pipe(p,p+.02*Z,.132,Color("ad8b59"),16)
	b.pipe(drum-X*.129,drum-X*.129+Z*.054-Y*.162,.013,PINE)
	if stage>=3:
		var rail:=Vector3(-2.286,.136,.014)
		for s:float in SIDE:
			var foot:=rail+X*.172*s
			b.block(foot-Y*.066,Vector3(.122,.142,.449),.02,PINE)
			b.block(foot+Y*.006,Vector3(.097,.043,.52),.007,IRON)
		for i in 2:
			var p:=rail+Y*(.121+i*.188)
			b.block(p,Vector3(.438,.173,.349),.016,SEA if i==0 else PINE)
			b.block(p+Y*.081,Vector3(.453,.025,.357),.008,ORANGE)
			for s:float in SIDE:
				b.block(p+X*.13*s,Vector3(.039,.197,.36),.006,IRON)
			b.block(p-X*.228,Vector3(.015,.052,.119),.006,CHALK)
		var cleat:=rail+Y*.404
		for s:float in SIDE:
			b.beam(cleat+Z*.066*s,cleat+Z*.066*s+Y*.068,.015,.013,IRON)
		b.pipe(cleat+Y*.068-Z*.073,cleat+Y*.068+Z*.073,.014,GALV)
	if stage>=5:
		if refit==0:
			# Cover the return drum with a trimmed spray hood.
			for side:float in SIDE:
				var p:=heel+X*.207*side+Z*.232
				b.pipe(p,p+.646*Y,.021,IRON)
				b.beam(p+Y*.614,p+Y*.592-Z*.507,.049,.04,GALV)
				b.beam(p+Y*.341,p+Y*.593-Z*.182,.026,.033,IRON)
			for i in 6:
				var x:=heel+Y*.646+X*(i*.081-.203)+Z*.235
				b.beam(x,x-Z*.529-Y*.022,.083,.026,SEA if i<5 else ORANGE)
				b.pipe(x,x-Z*.529-Y*.022,.015,GALV,8)
		else:
			# A load hook swings out over the ammunition staging crib.
			var p:=heel-X*.203+Z*.193
			b.pipe(p,p+Y*.956,.041,IRON)
			b.pipe(p+Y*.274,p+Y*.508,.057,ORANGE)
			var tip:=p+Y*.897-Z*.737
			b.beam(p+Y*.899,tip,.057,.06,SEA)
			b.beam(p+Y*.412,tip+Z*.247,.041,.041,GALV)
			b.pipe(tip-X*.044,tip+X*.044,.067,BRASS,12)
			b.pipe(tip,tip-Y*.273,.012,TAR)
			b.pipe(tip-Y*.273,tip-Y*.323+Z*.049,.02,GALV)
			b.pipe(tip-Y*.323+Z*.049,tip-Y*.286+Z*.089,.019,GALV)
	if stage==6:
		for s:float in SIDE:
			var foot:=Vector3(-1.29,.17,ENDS*s)
			if refit==0:
				# Twin end brakes absorb the carriage at full speed, letting
				# the gun fire as soon as it reaches the landing.
				var hub:=foot+Y*1.435+Z*.145*s
				b.beam(foot+Y*1.21,hub,.078,.075,SEA)
				b.beam(foot+Y*1.24+X*.207,hub,.066,.049,GALV)
				b.pipe(hub-Z*.122*s,hub+Z*.081*s,.144,IRON,18)
				for j in 5:
					var lip:=hub+Z*(j*.04-.093)*s
					b.pipe(lip,lip+Z*.016*s,.16,SEA,20)
				var face:=hub+Z*.077*s
				b.pipe(face,face+.019*Z*s,.173,ORANGE,20)
				b.pipe(face+Z*.019*s,face+.027*Z*s,.131,TAR,20)
				for j in 5:
					var end:=face+Y.rotated(Z,j*TAU/5.)*.131+Z*.028*s
					b.beam(face+Z*.028*s,end,.025,.023,GALV)
				b.pipe(face,face+Z*.063*s,.055,BRASS,10)
			else:
				# Keep the rungs open. A cantilevered shell tray sits to the
				# outside of each ladder, clear of the moving carriage.
				var tray:=foot+Y*.302-X*.458+Z*.045*s
				for d:float in SIDE:
					var bolt:=foot+Z*.075*d*s-X*.267
					var edge:=tray+Z*.075*d*s-X*.139
					b.beam(bolt,edge,.038,.036,IRON)
					b.beam(edge,bolt+.304*Y,.044,.038,GALV)
				b.block(tray,Vector3(.359,.052,.255),.013,IRON)
				b.block(tray+.116*Y,Vector3(.325,.195,.213),.013,SEA)
				for i in 3:
					var shell:=tray+X*(i-1)*.096+.196*Y
					b.pipe(shell,shell+.148*Y,.041,BRASS,11)
					b.pipe(shell+.144*Y,shell+.205*Y,.041,IRON,11,.019)
					b.pipe(shell+.088*Y,shell+.123*Y,.042,ORANGE,11)
				for side:float in SIDE:
					var rail:=tray+Z*.105*side
					for dx:float in SIDE:
						b.pipe(rail+X*.145*dx,rail+X*.145*dx+Y*.271,.013,IRON)
					b.pipe(rail-X*.145+Y*.26,rail+X*.145+Y*.26,.019,GALV)
	_metal(self,b,"Tender"+str(stage))

func _roller(host:Node3D,at:Vector3,r:float,w:float,id:String)->Node3D:
	# Axis along X. A groove between the two cheeks traps the cable.
	var n:=_node(host,at)
	var b:=B.new()
	b.pipe(-X*w,X*w,r,IRON,22)
	for s:float in SIDE:
		var rim:=X*w*s
		b.pipe(rim,rim+X*.018*s,r+.023,GALV,24)
		b.pipe(rim+.018*X*s,rim+.021*X*s,r*.78,TAR,20)
		for i in 5:
			var face:=rim+.023*X*s
			b.beam(face,face+Y.rotated(X,TAU*i/5.)*r*.88,.012,.014,ORANGE)
	b.pipe(-X*(w+.038),X*(w+.038),r*.28,IRON,10)
	_metal(n,b,id)
	return n

func _shore():
	var b:=B.new()
	for s:float in SIDE:
		var edge:=Z*ENDS*s
		var mast:=edge-X*1.29
		# Bolted through a pair of timber crib steps into the old quay.
		b.block(mast+Y*.059,Vector3(.774,.128,.214),.038,PINE)
		b.block(mast+Y*.145,Vector3(.69,.055,.219),.016,GALV)
		for d:float in SIDE:
			var at:=mast+X*d*.29
			b.beam(at+Y*.162,mast+X*d*.049+Y*1.41,.066,.063,IRON)
			b.beam(at+Y*.162,mast+X*d*.231+Y*.437,.084,.068,ORANGE)
			for dz:float in SIDE:
				b.pipe(at+Y*.17+Z*.071*dz,at+Y*.201+Z*.071*dz,.024,TAR,6)
		for i in 6:
			var y:=.31+i*.17
			var reach:=.333-y*.193
			b.pipe(mast+Y*y-X*reach,mast+Y*y+X*reach,.014,GALV)
		b.beam(mast+Y*HEIGHT-X*.11,edge+Y*HEIGHT+X*(WIRE+.089),.089,.082,ORANGE)
		b.beam(mast+Y*.949,edge+Y*HEIGHT+X*(WIRE-.025),.044,.045,IRON)
		b.pipe(mast+Y*1.5,mast+Y*1.38,.041,GALV,10)
		b.pipe(mast+Y*1.47,mast+Y*1.53,.034,CHALK,10)
		for i in 2:
			var j:=mast+Y*(1.32+.044*i)
			b.block(j,Vector3(.192,.024,.077),.006,CHALK)
		# Return rope passes over the redirection sheave and runs down
		# the rear truss to the winding engine at the centre.
		_roller(self,edge+Vector3(-1.178,1.247,0),.064,.026,"End")
		b.pipe(edge+Vector3(-1.18,1.247,.065*s),Vector3(-1.182,.446,.151*s),.012,IRON)
		b.beam(mast+Y*1.21,Vector3(-1.448,.091,.441*s),.047,.045,GALV)
	b.pipe(Vector3(-1.178,1.311,-ENDS),Vector3(-1.178,1.311,ENDS),.013,IRON)
	b.pipe(Vector3(WIRE,HEIGHT,-ENDS),Vector3(WIRE,HEIGHT,ENDS),.027,IRON,14)
	for z in SIDE:
		b.pipe(Vector3(WIRE,HEIGHT,1.269*z),Vector3(WIRE,HEIGHT,1.324*z),.052,BRASS,12)
	# Diesel capstan house with exposed cable drum, gearbox, patch roof,
	# through bolts on the feet and one vent to each end of the lean-to.
	_house()
	_metal(self,b,"Bank")

func _house():
	var b:=B.new()
	b.block(Vector3(-1.098,.054,0),Vector3(.96,.124,.96),.048,GALV)
	b.block(Vector3(-1.16,.297,0),Vector3(.509,.363,.834),.041,SEA)
	b.block(Vector3(-1.16,.46,0),Vector3(.524,.051,.845),.036,ORANGE)
	for s:float in SIDE:
		for i in 5:
			b.block(Vector3(-1.32+i*.077,.298,.419*s),Vector3(.041,.149,.015),.003,IRON)
	for i in 9:
		var x:float=-1.485+i*.072
		b.beam(Vector3(x,.596,-.49),Vector3(x,.502,.49),.078,.026,RUST if i==3 else GALV)
		b.pipe(Vector3(x,.611,-.493),Vector3(x,.514,.49),.013,IRON)
		b.beam(Vector3(x,.471,-.39),Vector3(x,.584,-.39),.042,.037,PINE)
	var chimney:=Vector3(-1.337,.524,-.275)
	b.pipe(chimney,chimney+.284*Y,.038,IRON,12)
	b.pipe(chimney+.265*Y,chimney+.299*Y,.064,RUST,12,.028)
	b.block(Vector3(-.756,.179,0),Vector3(.32,.128,.403),.047,IRON)
	b.beam(Vector3(-.618,.181,0),Vector3(-.618,.389,0),.057,.075,GALV)
	var house:=_node(self,-.434*X)
	winch=_roller(house,Vector3(-.757,.366,0),.148,.114,"Capstan")
	_metal(house,b,"Station")

func _cradle():
	car=_node(self,Vector3.ZERO)
	var b:=B.new()
	var distance:=.152 if refit==0 else .206
	var hinge:=Vector3(WIRE,HEIGHT-.142,0)
	for s:float in SIDE:
		var axle:=Vector3(WIRE,HEIGHT+.082,distance*s)
		wheels.append(_roller(car,axle,.059,.028,"Trolley"))
		for d:float in SIDE:
			b.beam(axle+X*.062*d,hinge+X*.062*d,.031,.031,GALV)
		b.pipe(axle-X*.077,axle+X*.077,.022,TAR)
		b.pipe(axle+X*.079,axle+X*.082,.019,CHALK,6)
	b.beam(hinge,Vector3(-1.178,1.311,0),.052,.046,IRON)
	b.beam(hinge+Vector3(0,.08,0),Vector3(-.944,1.296,0),.03,.023,GALV)
	b.block(Vector3(-1.178,1.311,0),Vector3(.072,.06,.129),.007,ORANGE)
	b.pipe(hinge-X*.084,hinge+X*.074,.044,ORANGE,16)
	_metal(car,b,"TrolleyFrame")
	cage=_node(car,hinge)
	b=B.new()
	var offset:=Vector3(-.036,DECK,0.)-hinge
	var half:=.396 if refit==1 else .256 if refit==-1 else .188
	var length:=.785 if refit==1 else .605 if refit==-1 else .539
	# Cantilever hangers keep the two outward fields of fire open. Each
	# strut runs down the back and under the platform like a lift fork.
	for s:float in SIDE:
		var heel:=offset-X*(length-.018)+Z*half*s-Y*.081
		var back:=-X*(length-.063)
		b.beam(Vector3.ZERO,back,.044,.041,IRON)
		b.beam(back,heel,.044,.041,IRON)
		b.beam(heel,heel+X*length*2.,.053,.06,GALV)
		b.pipe(heel+Y*.114,heel+X*.154,.014,BRASS)
		if refit!=0:
			b.pipe(back,heel+X*.222,.016,IRON)
	var bow:=X*(offset.x+length-.003)
	b.beam(Vector3.ZERO,bow,.042,.038,IRON)
	b.beam(bow,offset+X*(length-.003)+Y*.295,.033,.033,IRON)
	b.beam(offset+X*(length-.003)-Y*.072,offset+X*(length-.003)+Y*.295,.034,.042,IRON)
	for i in (8 if refit==1 else 5):
		var n:=8 if refit==1 else 5
		var z:=2.*half/n
		var at:=offset+Vector3(0,-.023,-half+(i+.5)*z)
		b.block(at,Vector3(length*2.,.048,z-.005),.008,PINE.lightened(.052*(i%3)))
	for s:float in SIDE:
		var side:=offset+Z*half*s
		b.block(side-Y*.033,Vector3(length*2+.008,.084,.033),.013,ORANGE)
		if refit==-1:
			b.block(side+Y*.064,Vector3(1.172,.128,.022),.016,SEA)
			b.pipe(side+Y*.135-X*.586,side+Y*.135+X*.586,.021,GALV)
		elif refit==1:
			# Boat-shaped landing shoe, fender tyres and rubbed gunwale.
			b.block(side+Y*.051,Vector3(1.311,.172,.042),.018,SEA)
			b.pipe(side-X*.648+Y*.14,side+X*.651+Y*.14,.024,CHALK)
			for end:float in SIDE:
				var tip:=X*.642*end+side
				b.beam(tip-Y*.012,tip+X*.103*end+Y*.156,.093,.079,SEA)
				var loop:=tip-X*.149*end+Z*.043*s
				b.pipe(loop+.121*Y,loop+.143*Y-Z*.045*s,.016,PINE)
				for k in 14:
					b.pipe(loop+X.rotated(Z,k*TAU/14.)*.101,loop+X.rotated(Z,(k+1)*TAU/14.)*.101,.029,TAR,7)
		else:
			b.pipe(side-X*length,side-X*length+Y*.102,.019,IRON)
			b.pipe(side-X*length+Y*.096,side+X*.101,.012,CHALK)
	if refit==0:
		# A close-woven spray hood is lighter than the missing gunwales.
		# The leading edge hangs above the gunner’s cap on the return.
		for i in 6:
			var a:=Vector3(.029,-.134,-.303+.101*i)
			var c:=Vector3(a.x,-.134,a.z+.101)
			a.y-=.456*a.z*a.z
			c.y-=.456*c.z*c.z
			for s:float in SIDE:
				b.pipe(a+X*.346*s,c+X*.346*s,.015,IRON,8)
			b.beam(a,c,.687,.018,CHALK if i==0 else Color("627f84"))
		for s:float in SIDE:
			b.pipe(X*.074,-Y*.132+X*.345*s,.015,GALV)
			var hem:=Vector3(.029,-.176,.306*s)
			b.beam(hem-X*.35,hem+X*.35,.031,.028,BRASS)
	var badge:=offset+Vector3(-.277,.084,half+.048)
	b.block(badge,Vector3(.256,.216,.015),.014,IRON)
	b.block(badge+Z*.01,Vector3(.229,.19,.013),.015,ORANGE)
	for s:float in SIDE:
		b.pipe(badge+Vector3(-.008,.075*s,.018),badge+Vector3(-.008,.046*s,.018),.039,CHALK)
		b.pipe(badge+Vector3(-.088,0,.018),badge+Vector3(.038,.076*s,.018),.012,CHALK)
	for i in refit+1:
		var mark:=badge+Vector3(.092-.027*i,-.069,.017)
		b.pipe(mark,mark+.124*Y,.007,CHALK)
	_metal(cage,b,"Deck")
	aim=_node(cage,offset+X*(.182 if refit==1 else .02))
	aim.add_child(rider)
	rider.task="nest"
	rider.uniform=2 if refit==1 else 1
	rider.person(rider,Vector3.ZERO,false,false)
	if refit==1:
		var stool:=offset-X*.6
		b=B.new()
		b.block(stool-X*.03+.127*Y,Vector3(.117,.028,.172),.018,PINE)
		b.pipe(stool,stool+.132*Y,.041,IRON)
		b.pipe(stool+Vector3(.242,.07,.137),stool+Vector3(.242,.07,.365),.017,BRASS)
		_metal(cage,b,"MotorSeat")
		brake=Hand.new()
		cage.add_child(brake)
		brake.task="gang"
		brake.person(brake,stool)
		for part:Node3D in brake.worker.get_children():
			if part.name=="Quadrantgang":part.position.x+=.031

func _gun():
	gun=_node(rider.worker,Vector3(.004,.435,.163))
	var b:=B.new()
	b.beam(-X*.021-Y*.029,X*.14,.048,.052,PINE)
	b.beam(X*.115,X*.121-Y*.071,.029,.03,RUST)
	b.block(X*.195,Vector3(.165,.073,.063),.015,GALV)
	b.block(X*.206+Z*.033,Vector3(.061,.026,.008),.005,TAR)
	b.block(X*.208+Z*.039,Vector3(.013,.016,.028),.004,BRASS)
	b.block(X*.324-Y*.039,Vector3(.136,.032,.053),.018,PINE)
	var length:=.561 if refit==1 else .44 if refit==0 else .502
	for i in (3 if refit==1 else 1 if refit==0 else 2):
		var pt:=Y*(i*.034-.013 if refit!=0 else .005)
		b.pipe(pt+X*.265,pt+X*length,.02,IRON,10,.016)
		b.pipe(pt+X*(length-.041),pt+X*length,.021,GALV,12)
		b.pipe(pt+X*length,pt+X*(length+.002),.011,TAR,10)
	if refit==1:
		b.pipe(X*.219-Y*.018-Z*.081,X*.219-Y*.018-Z*.024,.066,SEA,12)
		b.pipe(X*.219-Y*.018-Z*.09,X*.219-Y*.018-Z*.079,.039,ORANGE,10)
	for i in 4:
		var x:=.299+i*.015
		b.pipe(X*x-Y*.033+Z*.026,X*x-Y*.048+Z*.026,.005,TAR)
	_metal(gun,b,"Gun")
	muzzle=_node(gun,X*length+Y*.005)

func _spray():
	var b:=B.new()
	b.pipe(Vector3.ZERO,X*.173,.041,Color("f0b949"),7,.008)
	b.pipe(X*.043,X*.238,.021,Color("ffcc76"),6,.002)
	flash=b.finish("Shot",true)
	muzzle.add_child(flash)
	for i in 7:
		b=B.new()
		b.pipe(Vector3.ZERO,X*.164,.008,Color("ffb467"),6,.003)
		var trace:=b.finish("Shot",true)
		add_child(trace)
		pellets.append(trace)
	b=B.new()
	b.pipe(-X*.018,X*.018,.011,RUST)
	b.pipe(X*.01,X*.022,.013,BRASS)
	cartridge=b.finish("Hull")
	aim.add_child(cartridge)

func pose(seconds:float,target:Vector3):
	var t:=seconds
	var start:=2.48
	var end:=start+(.72 if refit==0 else 1.60 if refit==1 else 1.37)
	var progress:=smoothstep(start,end,t)
	var crossing:=clampf((t-start)/(end-start),0.,1.)
	car.position.z=TRAVEL*(1.-2.*progress)
	for wheel in wheels:wheel.rotation.x=car.position.z/.059
	winch.rotation.x=-car.position.z/.148
	var pendulum:=sin(crossing*TAU)*.095+sin(t*3.)*.012
	if t>end:pendulum+=sin((t-end)*9.)*.076*exp(-3.3*(t-end))
	cage.rotation.x=pendulum
	var shoulder:=car.position+cage.position+cage.basis*aim.position
	var line:=target-shoulder
	var lock:=1.-smoothstep(1.24,1.49,t)+smoothstep(end-.11,end+.29,t)
	var offset:=asin(clampf(.157/maxf(.16,Vector2(line.x,line.z).length()),0.,1.))
	aim.rotation.y=(-atan2(line.z,line.x)+offset)*lock
	var age:=10.
	for shot:float in SHOTS:
		if t>=shot:
			age=t-shot
			if before<shot:cue.emit("flak")
		if before<shot+.1 and t>=shot+.1:cue.emit("impact")
	if before<start and t>=start:cue.emit("winch")
	if before<end and t>=end:cue.emit("tow")
	var kick:float=exp(-10.*age)
	var feed:=smoothstep(.073,.26,age)-smoothstep(.31,.44,age)
	rider.pose(kick,.27*feed,sin(t*3.))
	if refit==1:
		brake.crank=progress*TAU*3.
		brake.pose(.31*kick,sin(progress*TAU),sin(t*4.))
	gun.position=Vector3(.004-.037*kick,.435+.012*kick-.007*feed,.163)
	gun.rotation.z=.075*kick-.049*feed
	flash.visible=age<.069
	var origin:=shoulder+cage.basis*aim.basis*(rider.worker.transform*gun.transform*muzzle.position)
	# Each stroke is short. Fan out as the column crosses the lane.
	for i in pellets.size():
		var streak:=pellets[i]
		var u:=age*9.-i*.016
		streak.visible=u>=0. and u<1.
		if not streak.visible:continue
		var endpt:=target+Vector3(sin(i*3.7),cos(i*4.1),sin(i))*.144
		var axis:=origin.direction_to(endpt)
		streak.basis=Basis(Quaternion(X,axis))
		streak.position=origin.lerp(endpt,u)
	cartridge.visible=age<.32 and age>.046
	cartridge.position=Vector3(.184-age*.479,.44+age*1.13-age*age*6.5,.184+age*.723)
	cartridge.rotation.z=age*17.
	before=t
