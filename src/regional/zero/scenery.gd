extends "res://src/regional/site.gd"
## The commissioning yard lies below the rim, still in shade. A belt of
## service buildings separates the three tracks until the last bend.
const B=preload("res://src/fieldworks.gd")
const Rim=preload("res://src/regional/zero/rim.gd")
const Sheds=preload("res://src/regional/zero/sheds.gd")
const Lamp=preload("res://src/regional/zero/search.gd")
const Field=preload("res://src/regional/return/fleet/field_light.gd")
const Haul=preload("res://src/regional/zero/convoy.gd")
const West=preload("res://src/regional/west_plant.gd")
const Yard=preload("res://src/regional/workyards.gd")
const Kit=preload("res://src/regional/regions/site_kit.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const OX=Color("864937")
const INK=Color("303438")
const TIN=Color("867f72")
const BOILER=Color("a0643f")
const WATER=Color("368382")
const PIPE=Color("3c6361")
const BASE=Color("71665a")
const TANK:=Vector3(22.59,0,-1.48)
const GLASS:=Vector3(21.36,0,.114)
const INTAKE:=Vector3(19.84,0,-9.84)
var lamp:Lamp
var local:Haul
var level:MeshInstance3D
var float_shoe:MeshInstance3D
var alarm:MeshInstance3D
var rings:Array[MeshInstance3D]=[]
var axle:MeshInstance3D
var prior:=20
var flash:=-8.

func stock_pin()->Vector3:return GLASS+Y*1.47

func light(sun,camera):
	Field.light(15,camera,sun)

func _mark_road(at:Vector3)->bool:
	return Vector2(at.x-7.26,at.z).length_squared()>5.6

func _fd_finish(batch,path:Array,layer:float):
	# Do not lay a second asphalt patch or an oil decal on the fan.
	var trim:=path.slice(0,path.size()-9) if layer>0. else path
	var scuff:=_FDWear.new(true)
	scuff.slick=Color("393539")
	scuff.tar=Color("2d2a2c")
	scuff.lay(batch,trim,.032+layer,Color("96563a"),Color("ba835e"),1682+int(layer*1000),[36,86,150])

func _pump(b:B):
	# Apron ahead of the storage plinth. The press and the loaded felt
	# truck can both get their noses through the gauge without clipping it.
	for ix in 4:
		for iz in 4:
			var tile:=Vector3(18.69+ix*.688,-.042,-2.55+iz*.761)
			b.block(tile,Vector3(.685,.116,.758),.021,BASE.darkened(.037*((ix+iz*3)%4)))
	var seat:=TANK+Y*.22
	b.pipe(TANK-Y*.05,seat,1.807,BASE,32,1.711)
	b.pipe(seat,seat+Y*2.56,1.42,PIPE,36)
	for i in 5:
		var seam:=seat+Y*(.061+i*.605)
		b.pipe(seam,seam+Y*.073,1.465,TIN if i in [0,4] else INK,36)
	for i in 16:
		var axis:=X.rotated(Y,i*TAU/16.)
		var bar:=seat+axis*1.423
		b.beam(bar+Y*.133,bar+Y*2.48,.036,.03,PIPE.darkened(.13))
		for h in [.21,.81,1.42,2.026,2.401]:
			var pin:Vector3=bar+Y*h
			b.pipe(pin,pin+axis*.035,.022,TIN,6)
	West.cap(b,seat,1.42,2.56,.438,"15",PIPE)
	Kit.tank_access(b,seat,1.42,2.56,1.149,0.,TIN)
	# The main drops into the turnout vault next to the strain gauge.
	level=West.meter(b,GLASS,TANK+Vector3(-.71,0,.993),WATER)
	add_child(level)
	Kit.cage(b,stock_pin()-Y*.15)
	float_shoe=Kit.rider(.083,.016).finish("Level float")
	alarm=Kit.light().finish("Pressure alarm",true)
	add_child(float_shoe)
	add_child(alarm)
	alarm.position=stock_pin()-Y*.15
	var riser:=Vector3(24.09,.57,-.18)
	var wall:=TANK+Vector3(.81,.57,.945)
	b.pipe(wall,riser,.121,PIPE,12)
	b.pipe(riser,riser+Z*.99,.117,PIPE,12)
	b.pipe(riser+Z*.99,riser+Z*.99-Y*.62,.12,TIN,12)
	b.block(riser+Z*.99-Y*.542,Vector3(.586,.159,.405),.053,BASE)
	b.supply(riser+Z*.96,Vector3(29.24,.571,.82),.131,0.,PIPE)
	# Spring water enters through a screened intake, up the head pipe,
	# past a geared lift pump and into the station behind the crown.
	b.pipe(INTAKE-Y*.056,INTAKE+Y*.234,.491,INK,24)
	for i in 18:
		var rib:=INTAKE+X.rotated(Y,i*TAU/18.)*.48
		b.pipe(rib,rib+Y*.366,.032,TIN,7)
	b.pipe(INTAKE+Y*.342,INTAKE+Y*.413,.513,PIPE,24)
	b.pipe(INTAKE+Y*.412,INTAKE+Y*.618,.18,PIPE,12)
	var drive:=Vector3(19.52,.076,-6.08)
	b.pipe(INTAKE+Y*.536,drive+X*.321+Y*.399,.117,PIPE,12)
	b.block(drive-Y*.036,Vector3(1.428,.117,1.318),.089,BASE)
	b.pump_motor(drive)
	b.pipe(drive+X*.321+Y*.419,drive+X*.321+Y*.419+Z*.791,.095,OX,12)
	b.supply(drive+X*.321+Y*.419+Z*.79,TANK+Y*.495-Z*1.37,.113,.0,PIPE)
	# Service-side rotating coupling mounted on the drive shaft.
	var wheel:=B.new()
	for i in 9:
		var v:=Y.rotated(X,TAU*i/9.)
		var next:=Y.rotated(X,TAU*(i+1)/9.)
		wheel.beam(v*.235,next*.235,.034,.044,OX)
		if i%3==0:wheel.beam(Vector3.ZERO,v*.235,.036,.043,TIN)
	wheel.pipe(-X*.058,X*.031,.061,INK,9)
	axle=wheel.finish("Pump coupling")
	add_child(axle)
	axle.position=drive+X*.564+Y*.423
	for k in 2:
		var r:=B.new()
		for i in 34:
			if (i+5*k)%9<2:continue
			var a:=X.rotated(Y,TAU*i/34.)
			var z:=X.rotated(Y,TAU*(i+1)/34.)
			r.quad(a*.97,z*.97,z,a,Color("71867e"))
		var rim:=r.finish("Eddy")
		add_child(rim)
		rim.position=INTAKE-Z*.306+Y*.032
		rings.append(rim)

func _stock(_fixed:B,store:Callable):
	# Portable switchgear and packing lie close to real doors, on
	# disposable skids. They leave with the crew when the site is used.
	for seat:Vector3 in [Vector3(-10.36,0,-7.91),Vector3(-16.75,0,3.64),Vector3(13.46,0,-7.46),
			Vector3(16.73,0,-7.02),Vector3(14.76,0,3.49)]:
		var b:B=store.call()
		Yard.skid(b,seat,1.57,1.14)
		if seat.z>0.:
			for i in 6:
				var tube:=seat+Y*(.285+.225*(i/3))+Z*((i%3-1)*.291)
				b.pipe(tube-X*.72,tube+X*.72,.116,OX if i%2 else PIPE,12)
				for s:float in [-1.,1.]:
					b.pipe(tube+X*.702*s,tube+X*.759*s,.139,TIN,12)
					b.pipe(tube+X*.758*s,tube+X*.767*s,.088,INK,12)
			for x:float in [-.44,.41]:
				var bar:=seat+X*x+Y*.65
				b.beam(bar-Z*.419,bar+Z*.419,.047,.041,INK)
				for s:float in [-1.,1.]:b.beam(bar+Z*.419*s,bar+Z*.419*s-Y*.5,.042,.042,INK)
		else:
			for i in range(2 if seat.x>16. else 3):
				var foot:=seat+Vector3((i-1)*.468,.162,.178*sin(i*4.71))
				var tint:=BOILER if (i%2 or seat.x>16.) else (PIPE if seat.x<0 else OX)
				b.pipe(foot,foot+Y*.683,.198,tint,14)
				for h:float in [.031,.36,.638]:
					b.pipe(foot+Y*h,foot+Y*(h+.032),.21,TIN,14)
				b.pipe(foot+Y*.68-X*.091,foot+Y*.699-X*.091,.033,INK,6)
	var trolley:B=store.call()
	Yard.cloth_skip(trolley,Vector3(-5.84,0,3.72),Color("816553"))
	var service:B=store.call()
	service.park(Vector3(17.66,0,3.09),.56,1,PIPE)
	# Tie-down straps bridge the spools. Chocks stop each reel rolling
	# towards the spring before a truck takes it back to camp.
	var load:B=store.call()
	Yard.skid(load,Vector3(1.27,0,8.01),2.55,1.16)
	for i in 2:
		Sheds.reel(load,Vector3(.64+1.25*i,.18,8.01),.58-.11*i)
	var plain:B=store.call()
	Yard.skid(plain,Vector3(-4.56,0,1.04),1.46,.91)
	Sheds.reel(plain,Vector3(-4.56,.184,1.04),.42)

func build_site(map):
	var b:=B.new()
	var rim:=Rim.new()
	rim.soil(b,map)
	rim.shelves(b)
	rim.source(b)
	Sheds.buildings(b)
	Sheds.wash(b)
	_pump(b)
	var end:int=map.third_distances.bsearch(map.merge)
	_fd_pave(b,map.third.slice(0,end+1),.004)
	_yard_stock(b,_stock)
	lamp=Lamp.new(b,map)
	add_child(lamp)
	fixed_surface.add_child(b.finish("Spring yard"))
	local=Haul.new()
	add_child(local)

func sync_local(g,clock:float):
	_clear_stock(g.towers)
	if raided(g,prior):flash=clock
	prior=g.water
	var amount:=maxf(.001,float(g.water)/g.starting_water())
	level.scale.y=amount
	float_shoe.position=level.position+Y*Kit.GLASS_H*amount
	alarm.visible=clock-flash<1.5 and fmod(clock-flash,.48)<.293
	lamp.follow(g.rules.heading())
	local.update(g,clock)

func advance(time:float):
	axle.rotation.x=time*4.28
	for i in rings.size():
		var k:=.446+.624*fposmod(time*.53+i*.5,1.)
		rings[i].scale=Vector3(k,1.,k*.698)
