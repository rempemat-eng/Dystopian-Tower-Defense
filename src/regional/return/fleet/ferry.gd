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
const TARGET:=Vector3(3.53,.52,2.65)
const B=preload("res://src/quarry_mesh.gd")
const Hand=preload("res://src/shift_hands.gd")
const Finish=preload("res://src/district_finish.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const IRON:=Color("333e40")
const TAR:=Color("1d2020")
const PINE:=Color("725338")
const RUST:=Color("89452d")
const GALV:=Color("69736a")
const CHALK:=Color("b7ae90")
const ORANGE:=Color("ad5323")
const BRASS:=Color("a27436")
const SEA:=Color("294e4b")
const SIDE:=[-1.,1.]
const HEIGHT:=1.41
const DECK:=.372
const TRAVEL:=.981
const ENDS:=1.359
const WIRE:= -.312
const SHOTS:=[.50,1.17,4.83,5.58]
var refit:int
var winch:Node3D
# The survey subclass also drives this hand. Register the stock pose
# before the shared elbow and glove solve, including the reload stroke.
class DeckHand extends Hand:
	func pose(kick:float,pull:float,idle:float):
		if carried_lmg:
			var feed:=pull/.27
			carried_lmg.position=Vector3(.004-.037*kick,.435+.012*kick-.007*feed,.163)
			carried_lmg.rotation.z=.075*kick-.049*feed
		super(kick,pull,idle)

var rider:=DeckHand.new()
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
		# A pair of old quay derricks. Heavy web, flanges, rusty fish
		# plates and a bolted knee hold the dead end of the carrying wire.
		var heel:=mast+Y*HEIGHT-X*.11
		var nose:=edge+Y*HEIGHT+X*(WIRE+.073)
		b.beam(heel,nose,.095,.104,SEA)
		for f:float in SIDE:
			b.beam(heel+Y*.058*f,nose+Y*.058*f,.135,.016,IRON)
			for j in 3:
				var fish:=heel+X*(.104+.421*j)+Z*.054*f
				b.block(fish,Vector3(.103,.122,.016),.008,RUST)
				for row:float in SIDE:
					b.pipe(fish+Y*.029*row,fish+Y*.029*row+Z*.018*f,.014,GALV,6)
		b.beam(mast+Y*.844,nose-X*.109-Y*.065,.072,.078,IRON)
		b.beam(mast+Y*.91,nose-X*.522-Y*.069,.051,.052,SEA)
		b.block(nose-X*.075,Vector3(.139,.19,.118),.018,ORANGE)
		b.pipe(nose-X*.074,nose-X*.074+Z*.084*s,.055,TAR,16)
		b.pipe(nose-X*.074+Z*.084*s,nose-X*.074+Z*.101*s,.028,BRASS,8)
		# The shore-side ladder is fixed into two steel soles. The dented
		# apron and small sacrificial bumper guard its bottom cleats.
		for d:float in SIDE:
			var toe:=mast+X*.29*d+Y*.256
			b.block(toe,Vector3(.145,.201,.119),.018,SEA)
			b.pipe(toe,toe+Z*.083*s,.027,IRON,8)
			b.pipe(toe+Z*.083*s,toe+Z*.092*s,.017,BRASS,6)
		b.pipe(mast+Y*1.5,mast+Y*1.38,.041,GALV,10)
		b.pipe(mast+Y*1.47,mast+Y*1.53,.034,CHALK,10)
		for i in 2:
			var j:=mast+Y*(1.32+.044*i)
			b.block(j,Vector3(.192,.024,.077),.006,CHALK)
		# Return rope passes over the redirection sheave and runs down
		# the rear truss to the winding engine at the centre.
		_roller(self,edge+Vector3(-1.178,1.247,0),.064,.026,"End")
		var from:=edge+Vector3(-1.18,1.247,.065*s)
		var end:=Vector3(-1.191,.449,.141*s)
		_rope(b,from,end,.017)
		var clamp:=from.lerp(end,.226)
		b.pipe(clamp,clamp+end.direction_to(from)*.076,.024,RUST,10)
		b.beam(mast+Y*1.21,Vector3(-1.448,.091,.441*s),.047,.045,GALV)
	_rope(b,Vector3(-1.178,1.311,-ENDS),Vector3(-1.178,1.311,ENDS),.017)
	b.pipe(Vector3(WIRE,HEIGHT,-ENDS),Vector3(WIRE,HEIGHT,ENDS),.027,IRON,14)
	for z in SIDE:
		b.pipe(Vector3(WIRE,HEIGHT,1.269*z),Vector3(WIRE,HEIGHT,1.324*z),.052,BRASS,12)
	# Diesel capstan house with exposed cable drum, gearbox, patch roof,
	# through bolts on the feet and one vent to each end of the lean-to.
	_house()
	_metal(self,b,"Bank")

func _rope(b:B,a:Vector3,c:Vector3,r:float):
	b.pipe(a,c,r,TAR,10)
	var along:=a.direction_to(c)
	var right:=along.cross(X).normalized()
	var length:=a.distance_to(c)
	var turns:=ceili(length/.03)
	var p:=a+right*r*.87
	for i in range(1,turns+1):
		var q:=a.lerp(c,i/float(turns))+right.rotated(along,i*PI*.56)*r*.87
		b.pipe(p,q,.0048,BRASS if i%5 else PINE,5)
		p=q

func _house():
	# The brake house keeps the diesel and brake bands dry. Leave the
	# capstan face open. The two leads meet its cheeks at matching height.
	var b:=B.new()
	var foot:=Vector3(-1.578,0.,0.)
	b.block(foot+Vector3(.032,.048,0),Vector3(.815,.101,1.071),.03,IRON)
	for s:float in SIDE:
		var sole:=foot+Vector3(.116,.127,.377*s)
		b.block(sole,Vector3(.936,.079,.139),.011,PINE)
		for d:float in SIDE:
			var head:=sole+X*.419*d
			b.pipe(head,head+Y*.053,.02,GALV,6)
	b.block(foot+Y*.427,Vector3(.488,.529,.856),.023,SEA)
	for d:float in SIDE:
		var wall:=foot+Z*.435*d
		b.block(wall+Y*.438,Vector3(.436,.419,.025),.012,Color("4a6054"))
		b.block(wall+Y*.516+Z*.017*d,Vector3(.37,.166,.024),.007,TAR)
		for i in 4:
			var fin:=wall+Y*(.459+.041*i)+Z*.033*d
			b.beam(fin-X*.174,fin+X*.174,.041,.013,GALV if i==3 else SEA)
		for x:float in SIDE:
			var column:=wall+X*.217*x
			b.beam(column+Y*.158,column+Y*.694,.034,.046,RUST)
			b.pipe(column+Y*.413,column+Y*.413+Z*.032*d,.011,GALV)
		var wheel:=wall+Y*.32+Z*.045*d
		for i in 16:
			b.pipe(wheel+X.rotated(Z,float(i)*PI/8)*.081,wheel+X.rotated(Z,float(i+1)*PI/8)*.081,.012,ORANGE,7)
			if i%4==0:b.beam(wheel,wheel+X.rotated(Z,float(i)*PI/8)*.08,.016,.016,IRON)
		b.pipe(wheel-Z*.066*d,wheel+Z*.022*d,.021,BRASS,9)
		for j in 5:
			var p:=foot+Z*(.535*d)+Y*.709+X*(.133*j-.261)
			var ridge:=p-Z*.535*d+Y*.081
			b.beam(p,ridge,.138,.028,RUST if j==1 else Color("485b55"))
			b.pipe(p+Y*.017,ridge+Y*.017,.014,IRON,9)
			b.pipe(p+Y*.012-Z*.064*d,p+Y*.044-Z*.064*d,.009,BRASS,6)
	b.pipe(foot-X*.333+Y*.798,foot+X*.329+Y*.798,.026,GALV,10)
	var stack:=foot-X*.174+Y*.581-Z*.246
	b.pipe(stack,stack+Y*.445,.044,IRON,12)
	b.pipe(stack+Y*.24,stack+Y*.356,.066,RUST,12)
	b.pipe(stack+Y*.441,stack+Y*.451,.036,TAR,12)
	b.pipe(stack+Y*.47,stack+Y*.494,.069,IRON,12,.03)
	b.beam(stack+Y*.433,stack+Y*.482,.014,.014,GALV)
	var axle:=Vector3(-1.191,.366,0.)
	for d:float in SIDE:
		var mount:=axle+X*.159*d
		b.beam(mount-Y*.201,mount,.061,.073,IRON)
		b.beam(mount-Y*.201+Z*.166,mount,.046,.041,RUST)
		b.pipe(mount,mount+X*.052*d,.057,BRASS,9)
	winch=_roller(self,axle,.148,.114,"Capstan")
	_metal(self,b,"Station")
	b=B.new()
	for i in 10:
		var line:=X*(.021*i-.106)
		b.pipe(line,line+X*.019,.157,PINE if i%3 else RUST,24)
	_metal(winch,b,"Braided")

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
		var back:=X*(offset.x-length+.018)
		if s>0:b.beam(Vector3.ZERO,back,.098,.065,SEA)
		b.beam(back,heel,.067,.075,IRON)
		b.beam(heel,heel+X*length*2.,.053,.06,GALV)
		b.pipe(heel+Y*.114,heel+X*.154,.014,BRASS)
		if refit!=0:
			b.pipe(back,heel+X*.222,.016,IRON)
	# The leading side is open. A triangular rear yoke carries the
	# overhang like a dockside lift fork, clear of the gun's sweep.
	var yoke:=offset-X*(length-.021)
	for d:float in SIDE:
		var knee:=yoke+Z*half*d
		b.beam(knee+Y*.304,knee+X*.362-Y*.051,.047,.046,SEA)
		b.beam(knee-Y*.048,knee+Y*.161,.052,.06,IRON)
		b.pipe(knee+Y*.111,knee+Y*.111+Z*.052*d,.025,BRASS,8)
	b.beam(yoke+Z*half,yoke-Z*half,.088,.073,IRON)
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
		# It protects the ammunition, leaving the gunner in the open.
		for i in 6:
			var a:=Vector3(.018,-.074,-.245+.082*i)
			var c:=Vector3(a.x,-.074,a.z+.082)
			a.y-=.456*a.z*a.z
			c.y-=.456*c.z*c.z
			for s:float in SIDE:
				b.pipe(a+X*.216*s,c+X*.216*s,.015,IRON,8)
			b.beam(a,c,.436,.026,PINE if i==0 else Color("47534b"))
		for s:float in SIDE:
			b.pipe(X*.074,-Y*.077+X*.218*s,.015,GALV)
			var hem:=Vector3(.018,-.104,.246*s)
			b.beam(hem-X*.213,hem+X*.213,.031,.028,BRASS)
	var badge:=offset+Vector3(-.277,.084,half+.048)
	b.block(badge,Vector3(.256,.216,.015),.014,IRON)
	b.block(badge+Z*.01,Vector3(.229,.19,.013),.015,ORANGE)
	for s:float in SIDE:
		b.pipe(badge+Vector3(-.008,.075*s,.018),badge+Vector3(-.008,.046*s,.018),.039,CHALK)
		b.pipe(badge+Vector3(-.088,0,.018),badge+Vector3(.038,.076*s,.018),.012,CHALK)
	for i in refit+1:
		var mark:=badge+Vector3(.092-.027*i,-.069,.017)
		b.pipe(mark,mark+.124*Y,.007,CHALK)
	# Welded bulwark plates, bolt heads, coaming and a lowered entry
	# between the plates. Keep the gunner visible above the planked floor.
	for d:float in SIDE:
		var edge:=offset+Z*half*d
		for u:float in SIDE:
			var panel:=edge+Z*.024*d+X*(length-.154)*u+Y*.088
			b.block(panel,Vector3(.219,.184,.038),.017,SEA if u>0 else RUST)
			b.beam(panel+Vector3(.113,.095,0),panel+Vector3(-.113,.095,0),.056,.023,IRON)
			for x:float in SIDE:
				for y:float in SIDE:
					var pin:=panel+X*.075*x+Y*.051*y
					b.pipe(pin,pin+Z*.029*d,.011,BRASS,6)
		if refit==0:
			b.pipe(edge+Y*.023+X*.192,edge+Y*.115+X*.163,.018,IRON)
	var box:=offset-X*(.383 if refit!=1 else .065)
	b.block(box+Y*.089,Vector3(.216,.178,.243),.02,Color("5a543b"))
	b.block(box+Y*.178,Vector3(.219,.025,.251),.008,IRON)
	for d:float in SIDE:
		b.block(box+X*.079*d+Y*.086,Vector3(.018,.192,.249),.005,RUST)
	# Set the gunner forward of the fork at full rear traverse. On
	# the two-hand punt the firing step clears the seated brake hand.
	var footing:=offset+X*(.360 if refit==1 else .296 if refit==-1 else .159)
	if refit==1:
		for d:float in SIDE:
			for s:float in SIDE:
				var foot:=footing+X*.173*d+Z*.171*s
				b.pipe(foot,foot+Y*.181,.029,IRON,10)
				b.pipe(foot,foot+Y*.026,.043,RUST,10)
			b.beam(footing+Z*.171*d+X*.173,footing+Z*.171*d-X*.173+Y*.177,.036,.035,GALV)
		footing+=Y*.208
		for i in 6:
			var plank:=footing+X*.074*(i-2.5)-Y*.016
			b.block(plank,Vector3(.071,.032,.444),.005,PINE.lightened(.047*(i%3)))
			for d:float in SIDE:
				b.pipe(plank+Z*.193*d,plank+Z*.193*d+Y*.016,.009,GALV,6)
	_metal(cage,b,"Deck")
	aim=_node(cage,footing)
	aim.add_child(rider)
	rider.task="nest"
	rider.uniform=2 if refit==1 else 1
	rider.person(rider,Vector3.ZERO,false,false)
	rider.worker.scale=Vector3.ONE
	# A tarred cork life collar and high-vis shoulder patches against
	# the dark gunmetal give the firing hand a distinct top silhouette.
	b=B.new()
	for s:float in SIDE:
		var neck:=Y*.171+Z*s*.052
		b.beam(neck-X*.061,neck+X*.049,.061,.053,Color("eda64b"))
		b.beam(neck+X*.067,neck+X*.075-Y*.09,.042,.034,Color("d68839"))
		b.pipe(neck+X*.081-Y*.019,neck+X*.081-Y*.034,.021,CHALK)
	b.beam(Y*.156-X*.073+Z*.078,Y*.156-X*.073-Z*.078,.057,.048,Color("b5752c"))
	# A battered pale harbour hard hat carries a crown rib and a
	# narrow rubber brim. The gunner stays legible under a dark boom.
	var crown:=Y*.263+X*.041
	var shell:=Color("f2dd9d")
	Hand.Tailor.section(b,crown,X,Y,[[.018,.064,.06,0.],[.027,.063,.058,0.],[.032,.054,.05,0.],[.052,.047,.044,-.002],[.067,.031,.026,-.002],[.069,.016,.013,-.002]],shell,14)
	b.beam(crown+Vector3(-.047,.052,0),crown+Vector3(.019,.07,0),.015,.009,BRASS)
	b.beam(crown+Vector3(.019,.07,0),crown+Vector3(.045,.048,0),.015,.009,BRASS)
	b.pipe(crown+Y*.026,crown+Y*.035,.052,ORANGE,14)
	_metal(rider.coat,b,"Cork")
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
	# Salvaged deck gun. The short single tube travels light. The punt
	# carries the three-tube breech assembly and a side drum.
	gun=_node(rider.worker,Vector3(.004,.435,.163))
	rider.carried_lmg=gun
	var b:=B.new()
	b.beam(-X*.021-Y*.032,X*.123,.056,.068,PINE)
	b.block(-X*.015-Y*.038,Vector3(.019,.089,.062),.008,TAR)
	b.beam(.017*X,.103*X+.011*Y,.051,.026,Color("915331"))
	b.block(X*.207,Vector3(.211,.089,.087),.012,IRON)
	b.block(X*.212+Y*.045,Vector3(.209,.018,.079),.005,Color("a09e88"))
	b.block(X*.211+Z*.044,Vector3(.084,.034,.009),.004,TAR)
	b.pipe(X*.198+Z*.044,X*.198+Z*.08,.012,BRASS)
	for d:float in SIDE:
		for x:float in [.123,.288]:
			var pin:=X*x+Z*.042*d
			b.pipe(pin,pin+Z*.011*d,.011,GALV,7)
	b.beam(X*.14-Y*.022,X*.112-Y*.106,.037,.038,PINE)
	b.beam(X*.183-Y*.036,X*.177-Y*.075,.01,.01,IRON)
	b.beam(X*.177-Y*.075,X*.129-Y*.075,.01,.01,IRON)
	b.pipe(X*.271-Y*.023,X*.278-Y*.114,.025,IRON)
	b.block(X*.329-Y*.047,Vector3(.119,.044,.076),.012,PINE)
	b.block(X*.119+Y*.066,Vector3(.034,.033,.037),.006,IRON)
	var length:=.747 if refit==1 else .606 if refit==0 else .672
	var tubes:=3 if refit==1 else 1 if refit==0 else 2
	for i in tubes:
		var bore:=Y*.005+Z*(i-(tubes-1)*.5)*.05
		b.pipe(bore+X*.281,bore+X*length,.025,IRON,12,.02)
		b.pipe(bore+X*(length-.067),bore+X*length,.029,Color("989e92"),14)
		b.pipe(bore+X*(length-.043),bore+X*(length-.032),.03,IRON,14)
		b.pipe(bore+X*length,bore+X*(length+.002),.018,TAR,12)
	var width:=.058+tubes*.049
	for x:float in [.323,length-.173]:
		b.block(X*x+Y*.006,Vector3(.041,.092,width),.009,BRASS if x<.4 else IRON)
	b.block(X*(length-.173)+Y*.063,Vector3(.019,.043,.011),.003,GALV)
	for s:float in SIDE:
		var a:=X*.32+Y*.013+Z*s*(width*.5-.009)
		var c:=a+X*(length-.49)
		b.beam(a,c,.016,.058,GALV)
		for i in 6:
			var vent:=a.lerp(c,(i+.52)/6.)
			b.pipe(vent,vent+Z*s*.01,.009,TAR)
	var loop:=X*.193-Y*.152-Z*.049
	b.pipe(X*.033-Y*.046,loop,.01,PINE)
	b.pipe(loop,.384*X-.043*Y,.01,PINE)
	if refit==1:
		b.pipe(X*.225-Y*.025-Z*.129,X*.225-Y*.025-Z*.023,.078,SEA,16)
		b.pipe(X*.225-Y*.025-Z*.135,X*.225-Y*.025-Z*.127,.063,BRASS,16)
	else:
		b.block(X*.227-Y*.068-Z*.038,Vector3(.064,.119,.049),.009,SEA)
	_metal(gun,b,"Gun")
	# The cap projects 2 mm. Start the 8 mm tracer at the lip's
	# outer edge so an angled shot clears it on the release frame.
	muzzle=_node(gun,X*(length+.011)+Y*.005)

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
	# Clear the receiver and carry handle on the ejector side.
	cartridge.position=Vector3(.207-age*.479,.44+age*1.13-age*age*6.5,.232+age*.723)
	cartridge.rotation.z=age*17.
	before=t
