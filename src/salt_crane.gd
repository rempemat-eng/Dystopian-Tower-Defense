extends Node3D
## The yard winch pulls a loose wreck to the scrap hopper. The carriage,
## cable and overturned Bowser are built once and follow the same phase.
const Batch:=preload("res://src/quarry_mesh.gd")
const MapDef:=preload("res://src/map.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const INK:=Color("26292a")
const PLATE:=Color("605c53")
const GOLD:=Color("d29a39")
const RUST:=Color("984d33")
const CAP:=Color("dacea8")
const TEAL:=Color("396964")
const JOINT:=Vector3(0,1.52,-.71)
const TIP:=Vector3(3.51,1.494,0)
const REST:=-.36
var map: MapDef
var arm:MeshInstance3D
var wire:MeshInstance3D
var magnet:MeshInstance3D
var wreck:Node3D
# Salvage is booked at the road, then handled at the east transfer slab.
# A fixed jib cannot reach fifty metres across a live freight line.
const TRANSFER:=Vector3(3.22,-.157,.118)
const HOPPER:=Vector3(0.,.554,.548)
# The heel is pinned to the outriggers at the front of the cab. Only
# the lattice and the moving end of the stays pitch around this pin.
const HEEL:=Vector3(.691,.204,0)
const HEAD:=Vector3(-.323,1.926,0)
const CHORD:=Vector3(-.095,.339,0)
var stays:Array[MeshInstance3D]=[]
var carriage:MeshInstance3D
var _active:=false
var _time:=0.

func _init(layout:MapDef):
	map=layout

func _ready():
	_platform()
	_jib()
	_hook()
	# Match the overturned hauler in Rigs, including its vertex paint.
	wreck=preload("res://src/fleet.gd").new().make("hauler")
	wreck.scale=Vector3(.68,.52,.80)
	add_child(wreck)
	preload("res://src/regulars.gd").fit("hauler",0,wreck)
	hoist(Vector2.ZERO,-1.)

func _platform():
	var b:=Batch.new()
	b.block(-Y*.643,Vector3(3.85,.56,3.08),.231,INK)
	for side in [-1.,1.]:
		var track:Vector3=X*1.41*side-Y*.365
		b.beam(track-Z*1.461,track+Z*1.461,.302,.153,PLATE)
		b.beam(track-Z*1.431+Y*.09,track+Z*1.431+Y*.09,.123,.095,CAP)
		b.beam(track-Z*1.211+Y*.26,track+Z*1.194+Y*.26,.437,.249,INK)
		b.beam(track-Z*1.188+Y*.38,track+Z*1.171+Y*.38,.406,.102,RUST)
	var foot:=-Z*.71
	b.block(foot+Y*.086,Vector3(3.34,.33,1.2),.076,GOLD)
	b.pipe(foot+Y*.16,foot+Y*1.316,.651,PLATE,12,.452)
	for h in [.33,.761,1.271]:
		var p:Vector3=foot+Y*h
		b.pipe(p,p+Y*.123,.685,INK,12)
	b.pipe(foot+Y*1.321,foot+Y*1.433,.742,GOLD,12)
	# Riveted skip. Angle each cheek around the opening to keep a
	# visible cavity under a suspended or partially discharged load.
	var skip:=Z*.517
	var foot_ring:=b.rim(skip-Y*.344,1.021,.517,.117,0.)
	var rim:=b.rim(skip+Y*.538,1.258,.884,.155,0.)
	var inner:=b.rim(skip+Y*.538,1.151,.779,.129,0.)
	var trough:=b.rim(skip-Y*.191,.943,.427,.177,0.)
	b.band(foot_ring,rim,RUST)
	b.band(rim,inner,GOLD)
	b.band(trough,inner,INK)
	b.cap(trough,PLATE)
	# A folded door skin, cut pipe, one buckled rim and a coil of cable.
	for j in 7:
		var p:=skip+Vector3(.255*j-.738,-.01+.017*j,.16*sin(j*2.51))
		var edge:=X*.206+Z*(.131*cos(j))
		b.beam(p-edge,p+Y*.082,.39,.06,RUST if j%2 else PLATE)
		b.beam(p+Y*.082,p+edge+Y*.033,.38,.05,TEAL if j%3 else INK)
	for j in 2:
		var a:=skip+Vector3(.23,.193+j*.096,-.33+j*.19)
		var z:=a+Vector3(.584,.078,.155)
		b.pipe(a,z,.09,RUST,12)
		b.pipe(z,z+(z-a)*.014,.068,INK,12)
	for j in 38:
		var phi:=TAU*j/16.
		var p:=skip+Vector3(-.513,.241,-.04)+Vector3(.252*cos(phi),.005*j,.199*sin(phi))
		var q:=p+Vector3(-.252*sin(phi),0,.199*cos(phi))*.412
		b.pipe(p,q,.022,INK,6)
	var hub:=skip+Vector3(.018,.204,.218)
	for j in 16:
		var a:=TAU*j/16.
		var p:=hub+X*.19*cos(a)+Z*.19*sin(a)
		var q:=hub+X*.19*cos(a+.4)+Z*.19*sin(a+.4)
		b.pipe(p,q,.047,INK,7)
		if j%4==0:b.pipe(hub,p,.017,PLATE,6)
	var lip:=skip+Z*.891+Y*.509
	b.beam(lip-X*1.081,lip+X*1.081,.052,.093,GOLD)
	for j in 10:
		var q:=lip-X*(1.021-.214*j)+Z*.032
		b.quad(q-X*.014-Y*.044,q+X*.046+Y*.047,q+X*.148+Y*.047,q+X*.088-Y*.044,INK)
	for i in 6:
		var q:=lip+X*(i-2.5)*.391
		b.beam(q-Y*.034,q-Z*.344-Y*.833,.074,.081,PLATE)
	for s:float in [-1.,1.]:
		var main:=foot+X*1.315*s
		b.block(main+Y*.259,Vector3(.512,.154,.714),.064,PLATE)
		var motor:=main+Y*.467
		b.pipe(motor-Z*.213,motor+Z*.264,.169,TEAL)
		b.pipe(motor+Z*.201,motor+Z*.277,.19,INK)
		b.pipe(motor+Z*.262,motor+Z*.313,.128,PLATE)
		var rail:=main+X*.312*s
		for dz:float in [-.431,.0,.466]: b.beam(rail+Z*dz,rail+Z*dz+Y*.593,.038,.038,INK)
		b.beam(rail-Z*.441+Y*.594,rail+Z*.499+Y*.594,.041,.032,CAP)
		for j in 5:
			var a:=rail+X*.042*s+Z*.476-Y*(j*.139-.036)
			b.beam(a-X*.312*s,a,.071,.048,PLATE)
		for j in 10:
			var bolt:=foot+Y*1.441+X.rotated(Y,(j+5.*s)*TAU/20)*.59
			b.quad(bolt-X*.034-Z*.028,bolt+X*.034-Z*.028,bolt+X*.034+Z*.028,bolt-X*.034+Z*.028,CAP)
	add_child(b.finish("ScrapHopper"))

func _jib():
	var b:=Batch.new()
	# Slewing deck. A small glazed operator pod shares the pivot with
	# the counterweight, motor and overhead hoist.
	b.block(-X*.334,Vector3(2.122,.174,1.152),.122,INK)
	b.block(-X*.343+Y*.086,Vector3(2.063,.064,1.11),.093,PLATE)
	var mass:=Vector3(-1.082,.194,-.028)
	b.block(mass,Vector3(.635,.353,1.146),.093,RUST)
	for j in 3:
		var slab:=mass+Y*(.117*j+.197)
		b.block(slab,Vector3(.541,.113,1.095),.064,PLATE if j==2 else INK)
		var strap:=slab-X*.275
		b.quad(strap-Z*.307,strap-Z*.314+Y*.043,strap+Z*.377+Y*.043,strap+Z*.373,GOLD)
	var cab:=Vector3(-.324,.134,.15)
	b.block(cab+Y*.194,Vector3(.883,.391,.781),.089,GOLD)
	var rim:=b.rim(cab+Y*.383,.434,.374,.063,0.)
	var visor:=b.rim(cab+Y*.84+X*.056,.465,.358,.066,0.)
	for j in 8:
		var k:=(j+1)%8
		var a:=rim[j]
		var c:=rim[k]
		var u:=visor[j]
		var v:=visor[k]
		if j%2==1 or j==6:
			b.quad(a,c,v,u,GOLD)
		else:
			b.quad(a,c,c.lerp(v,.69),a.lerp(u,.806),Color("1e343b"))
			b.quad(a.lerp(u,.806),c.lerp(v,.69),v,u,Color("6c8585"))
			b.beam(a.lerp(c,.32),u.lerp(v,.32),.042,.037,PLATE)
	var roof:=cab+X*.066+Y*.926
	var upper:=b.rim(roof,.487,.405,.081,0.)
	b.band(b.rim(roof-Y*.121,.543,.46,.076,0.),upper,GOLD)
	b.cap(upper,Color("d2973e"))
	b.line(roof-X*.394+Y*.011,roof+X*.394+Y*.011,.104,CAP)
	b.block(roof-X*.167-Z*.17+Y*.019,Vector3(.287,.064,.221),.043,INK)
	for i in 4:
		var vane:=roof+Y*.059-X*(.274-i*.07)
		b.line(vane-Z*.267,vane-Z*.088,.03,PLATE)
	b.pipe(roof+Z*.241+X*.268,roof+Z*.241+X*.268+Y*.107,.067,RUST)
	b.pipe(roof+Z*.241+X*.268+Y*.088,roof+Z*.241+X*.268+Y*.159,.051,CAP)
	# Hinged plant hatch. A sun-faded white lip follows the cab when slewing.
	b.block(roof+X*.118+Y*.066,Vector3(.334,.031,.342),.012,PLATE)
	b.beam(roof+Vector3(-.048,.086,.12),roof+Vector3(.283,.086,.12),.037,.026,CAP)
	for x:float in [.018,.219]:
		var lug:=roof+Vector3(x,.08,-.161)
		b.pipe(lug-X*.037,lug+X*.037,.023,INK,8)
	var door:=cab+Y*.219+Z*.407
	b.box(door,Vector3(.634,.309,.038),TEAL)
	b.box(door-X*.19+Y*.072+Z*.023,Vector3(.128,.038,.027),INK)
	preload("res://src/buggy.gd").union_stamp(b,door+X*.137+Z*.033,Z,Y,.156)
	# An outboard footway wraps the cabin and the braked cable drum.
	var walk:=cab+Z*.538
	b.beam(walk-X*.774,walk+X*.46,.318,.052,PLATE)
	for i in 8:
		var q:=walk+X*(.139*i-.662)+Y*.031
		b.line(q-Z*.088,q+Z*.089,.037,INK)
	for delta:float in [-.719,.043,.419]:
		var post:=walk+X*delta+Z*.146
		b.beam(post,post+Y*.298,.026,.028,INK)
	b.beam(walk-X*.731+Z*.147+Y*.298,walk+X*.434+Z*.147+Y*.298,.022,.027,CAP)
	var drive:=Vector3(-.392,.367,-.427)
	b.pipe(drive-X*.339,drive+X*.359,.182,TEAL,10)
	for i in 5:
		var coil:=drive-X*(.283-i*.131)
		b.pipe(coil,coil+X*.049,.201,PLATE,8)
	for s:float in [-1.,1.]:
		var side:=Z*.319*s
		var apex:=side+HEAD
		b.beam(apex,side-X*.591+Y*1.036,.079,.125,GOLD)
		b.pipe(apex,side-X*1.243+Y*.529,.036,INK)
		b.pipe(apex-side*.23,apex+side*.23,.112,PLATE,8)
		b.pipe(apex+side*.23,apex+side*.291,.078,RUST,8)
		b.block(HEEL+side-Y*.072,Vector3(.177,.214,.115),.036,RUST)
	b.pipe(HEAD-Z*.332,HEAD+Z*.332,.044,INK)
	carriage=b.finish("SlewingDeck")
	carriage.position=JOINT
	add_child(carriage)
	b=Batch.new()
	for s in [-1.,1.]:
		var side:Vector3=Z*.319*s
		var heel:=HEEL+side
		var end:=TIP+side*.68
		var chord:=CHORD
		b.beam(heel,end,.087,.113,GOLD)
		b.beam(heel+chord,end+chord,.068,.067,GOLD)
		b.pipe(heel-Z*.083,heel+Z*.083,.103,PLATE,8)
		for i in 9:
			var a:=heel.lerp(end,i/9.)
			var z:=heel.lerp(end,(i+1)/9.)
			b.beam(a,z+chord,.051,.054,GOLD)
			b.beam(a+chord,z,.032,.039,RUST)
	for j in 10:
		var at:=HEEL+CHORD
		var cross:=at.lerp(TIP+Y*.339-X*.095,j/9.)
		var span:=Z*lerpf(.319,.216,j/9.)
		b.beam(cross-span,cross+span,.054,.041,PLATE if j%2 else GOLD)
	b.pipe(TIP+CHORD-Z*.369,TIP+CHORD+Z*.369,.048,PLATE,8)
	b.pipe(TIP-Z*.316,TIP+Z*.316,.241,INK)
	b.pipe(TIP-Z*.34,TIP+Z*.34,.148,GOLD)
	b.pipe(TIP-Z*.355,TIP+Z*.355,.066,PLATE)
	arm=b.finish("RecoveryJib")
	arm.position=JOINT
	add_child(arm)
	for i in 2:
		b=Batch.new()
		b.pipe(Vector3.ZERO,X,.033,INK,6)
		var stay:=b.finish("Stay%d"%i)
		stays.append(stay)
		add_child(stay)

func _hook():
	var b:=Batch.new()
	b.pipe(Vector3.ZERO,X,.031,INK,5)
	wire=b.finish("Cable")
	wire.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(wire)
	b=Batch.new()
	b.pipe(-Y*.174,Y*.11,.416,INK,10,.316)
	b.pipe(-Y*.111,Y*.037,.433,GOLD,10,.392)
	b.pipe(Y*.08,Y*.203,.161,INK)
	for i in 3:
		var pick:=X.rotated(Y,i*TAU/3.)*.318
		b.beam(pick+Y*.068,Y*.166,.043,.061,PLATE)
	for i in 6:
		var dir:=X.rotated(Y,i*TAU/6.)
		b.beam(dir*.418-Y*.103,dir*.406+Y*.021+dir.cross(Y)*.127,.067,.092,INK)
	magnet=b.finish("LiftingMagnet")
	add_child(magnet)

static func _tension(link:MeshInstance3D,from:Vector3,to:Vector3):
	var axis:=to-from
	var side:=axis.cross(Y if absf(axis.normalized().y)<.95 else Z).normalized()
	link.transform=Transform3D(Basis(axis,side,axis.normalized().cross(side)),from)

func _connect():
	arm.position=carriage.transform*HEEL-arm.basis*HEEL
	_tension(wire,arm.transform*TIP,magnet.position+Y*.194)
	for i in 2:
		var side:=Z*(.399 if i else -.399)
		_tension(stays[i],carriage.transform*(HEAD+side),arm.transform*(TIP+CHORD+side*.84))

func _parked() -> Vector3:
	var tip:=JOINT+TIP.rotated(Y,REST+.049*sin(_time*.35))
	# The parked cable hangs at fixed payout even as the hook follows
	# the slewing head and swings across the receiving slab.
	return tip+Vector3(.009*sin(_time*1.03),-1.,.034*sin(_time*1.21)+.019*sin(_time*.35-.84)).normalized()*2.139

func advance(time:float):
	_time=time
	if not _active:
		arm.rotation=Vector3(0,REST+.049*sin(time*.35),0)
		carriage.rotation.y=arm.rotation.y
		magnet.position=_parked()
		_connect()

func hoist(_source:Vector2,phase:float):
	_active=phase>=0. and phase<=1.
	wreck.visible=_active
	if not _active:
		advance(_time)
		return
	# Lift vertically off the transfer slab before traversing the hopper.
	# The arm pitches around its trunnion, independently of the level cab.
	var shift:=smoothstep(.283,.712,phase)
	var lift:=smoothstep(.086,.277,phase)*(1.-smoothstep(.727,.91,phase))
	var swing:=sin(phase*TAU)*lift
	var contact:=smoothstep(0.,.086,phase)*(1.-smoothstep(.91,1.,phase))
	wreck.position=TRANSFER.lerp(HOPPER,shift)+Y*(lift*1.74)+Z*.068*swing
	wreck.rotation=Vector3(.075+.056*swing,lerp_angle(-.31,0.,shift),PI-.069*swing)
	var hand:=wreck.position+Y*.17
	var aim:=hand-JOINT
	var reach:=Vector2(aim.x,aim.z).length()
	var span:=TIP-HEEL
	var pitch:=acos(clampf((reach-HEEL.x)/span.length(),0.,1.))-atan2(span.y,span.x)
	var rest_angle:=REST+.049*sin(_time*.35)
	arm.rotation=Vector3(0,lerp_angle(rest_angle,-atan2(aim.z,aim.x),contact),pitch*contact)
	carriage.rotation.y=arm.rotation.y
	magnet.position=_parked().lerp(hand,contact)
	_connect()
