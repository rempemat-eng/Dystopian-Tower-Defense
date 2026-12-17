extends "res://src/regional/site.gd"
## Two public standpipes take water from the last gravity tank.
## Market and baths keep warm windows while daylight leaves the slates.
const Yard=preload("res://src/regional/taps/yard.gd")
const B=preload("res://src/fieldworks.gd")
const Q=preload("res://src/regional/taps/quarter.gd")
const A=preload("res://src/regional/taps/aqueduct.gd")
const Patch=preload("res://src/regional/mill/patch.gd")
const Finish=preload("res://src/regional/return/fleet/field_light.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
var gauge:MeshInstance3D
var handle:MeshInstance3D
var sockets:=[]
var balloons:=[]
var windows:MeshInstance3D
var rng:=RandomNumberGenerator.new()
var previous:=20
var flood:=-10.
var stamp:=-1.
var step:=0.

func light(sun,camera):
	var row:Array=Finish.BOOK[16]
	camera.environment.ambient_light_color=Color(row[1])
	camera.environment.ambient_light_energy=row[5]
	sun.position=row[3]
	sun.light_color=Color("ffbe81")
	sun.light_energy=row[4]

func stock_pin()->Vector3:return A.GAUGE+Y*A.H

func _floor(b:B):
	b.box(-Y*.202,Vector3(112.,.294,84.),Color("544d56"))
	# Irregular courses of limestone. Warm repair mortar near the baths.
	var z:=-18.
	while z<19.:
		var x:=rng.randf_range(-36.,-34.)
		var depth:=rng.randf_range(.977,1.691)
		while x<35.:
			var width:=rng.randf_range(1.699,3.449)
			var left:=X*x+Z*z-Y*.032
			var c:=Color("806f6b").lerp(Color("726d73"),smoothstep(-22.,14.,x))
			c=c.darkened(rng.randf_range(.0,.056)+.037*cos(z*.77+x*.43))
			var dx:=(width-.014)*X
			var dz:=(depth-.014)*Z
			b.quad(left,left+dx,left+dx+dz,left+dz,c)
			if rng.randf()<.23:
				var a:=left+Y*.002+Z*rng.randf_range(.33,.65)
				for j in 3:
					var end:=a+X*rng.randf_range(.11,.36)+Z*rng.randf_range(-.09,.16)
					b.line(a,end,.016,Q.ASH)
					a=end
			x+=width
		z+=depth
	var yard:=Vector3(.04,-.026,5.856)
	b.block(yard-Y*.029,Vector3(6.767,.061,8.833),.326,Q.GRITSTONE)
	for j in 10:
		for k in 8:
			var slab:=yard+X*(k-3.5)*.817+Z*(j-4.5)*.854
			b.box(slab,Vector3(.805,.021,.839),Q.STONE.darkened(.294+.046*sin(j*4.+k)))
	# A horse cart runs the market from the south edge. Small brick lanes
	# join the workshop entrances, never crossing the live surfaces.
	var alleys:=[
		[Vector2(25.7,.81),Vector2(13.14,.88),Vector2(12.65,8.35),Vector2(24.23,8.313),Vector2(24.3,15.83)],
		[Vector2(-24.,12.21),Vector2(-13.17,12.39),Vector2(-13.27,7.997),Vector2(-24.067,7.707)],
		[Vector2(-14.86,-6.273),Vector2(-6.922,-6.151),Vector2(-6.977,-12.9)],
		[Vector2(3.63,-13.48),Vector2(3.745,-6.964),Vector2(9.99,-6.923),Vector2(10.373,-11.771)]]
	for lane in alleys:
		for i in lane.size()-1:
			var a:=Vector3(lane[i].x,-.014,lane[i].y)
			var end:=Vector3(lane[i+1].x,-.014,lane[i+1].y)
			var path:=a.direction_to(end)
			var normal:=path.cross(Y)
			var n:=ceili(a.distance_to(end)/.631)
			for j in n:
				var p:=a.lerp(end,j/float(n))+path*.006
				var q:=a.lerp(end,(j+1.)/n)-path*.006
				b.line(p,q,.917,Q.STONE.darkened(.053+.026*cos(j*.891)))
				for side:float in [-1.,1.]:
					var d:=normal*.543*side
					b.line(p+d,q+d,.136,Q.GRITSTONE)
				if j%5==2:b.line(p+Y*.002+normal*.225,q+Y*.002+normal*.241,.017,Q.ASH)

func _street_edge(b:B,road:Array):
	for s:float in [-1.,1.]:
		var a:Vector3
		var cumulative:=0.
		for i in road.size()-1:
			var forward:Vector2=road[i].direction_to(road[i+1])
			var length:float=road[i].distance_to(road[i+1])
			var p:Vector2=road[i]+forward.orthogonal()*(1.342+verge(cumulative,s))*s
			var q:=Vector3(p.x,-.021,p.y)
			if not i:a=q
			cumulative+=length
			if a.distance_to(q)<.454:continue
			if rng.randf()>.075:
				b.line(a,a.lerp(q,.983),.114,Q.STONE.darkened(rng.randf_range(.049,.235)))
			a=q

func _stocks(_b:B,store:Callable):
	Yard.handcart(store.call(),Vector3(-8.14,0.,-4.527),-.612,Q.TIMBER)
	Yard.handcart(store.call(),Vector3(15.982,0.,.639),.212,Q.JADE)
	Yard.handcart(store.call(),Vector3(-14.14,0.,3.969),-1.761,Q.IRON)
	Yard.handcart(store.call(),Vector3(5.282,0.,-.619),1.142,Q.BRICK)
	Yard.handcart(store.call(),Vector3(11.413,0.,9.234),-.419,Q.TIMBER)
	Yard.laundry(store.call(),Vector3(-19.417,0.,1.596))
	for pos:Vector3 in [Vector3(-4.269,0.,-3.438),Vector3(-22.162,0.,8.76),Vector3(20.257,0.,-1.841),Vector3(10.547,0.,-10.075)]:
		var load_mesh:B=store.call()
		for i in 3:
			var axis:=pos+X*(i-1)*.324
			load_mesh.box(axis,Vector3(.115,.126,.781),Q.STRAP)
		for i in 6:
			var beam:=pos+Y*.093+Z*(i-2.5)*.133
			load_mesh.box(beam,Vector3(.898,.066,.128),Q.TIMBER.lightened(i*.02))
		for side:float in [-1.,1.]:
			var q:=pos+X*.206*side+Y*.123
			var top:=q+Y*(.549+.092*sin(pos.x+side))
			var paint:=Q.JADE if sin(pos.x+side)>0 else Q.BRICK
			load_mesh.pipe(q,top,.181,paint,12)
			for t in [.121,.688,.982]:
				var base:=q.lerp(top,t)
				load_mesh.pipe(base,base+Y*.022,.191,Q.IRON,12)
			var lid:=top+Z*.054
			load_mesh.pipe(lid,lid+Y*.069,.061,Q.TEA,9)

func build_site(m):
	rng.seed=650831
	var b:=B.new()
	b.fixed_upright=true
	_floor(b)
	_street_edge(b,m.road)
	_street_edge(b,m.lower)
	var amber:=B.new()
	Yard.court(b,amber)
	Yard.skyline(b,amber)
	Yard.backlot(b,amber)
	Yard.dividing_bay(b,amber)
	A.gallery(b)
	A.tank(b)
	gauge=A.gauge()
	add_child(gauge)
	handle=A.stopcock(b)
	add_child(handle)
	for side:float in [-1.,1.]:A.standpipe(b,side)
	for grade in 2:
		var pair:=[]
		for p:Vector2 in m.rules.outlets(m,grade):
			var base:=Vector3(p.x,.0,p.y)
			A.recess(b,base)
			var pipe:=A.cylinder()
			pipe.position=base
			pipe.visible=false
			add_child(pipe)
			pair.append(pipe)
		sockets.append(pair)
	for i in m.SCENERY.size():
		var zone:Array=m.SCENERY[i]
		var p:=Vector3(zone[1].x,0.,zone[1].y)
		match zone[0]:
			"bath":Q.baths(b,p)
			"market":Q.market(b,p)
			"dwellings":Q.dwelling(b,p,zone[2],i)
			"cistern":Q.cistern(b,p)
	var bath:=Vector3(-18.84,0.,5.09)
	Yard.nameplate(b,bath+Vector3(.073,1.938,1.319),"BATH",1.313)
	Yard.nameplate(b,Vector3(5.43,1.956,-8.018),"WASH",1.069)
	for mark in [[bath+Vector3(-2.2,0.,1.162),X], [Vector3(-13.89,0.,-7.23),X], [Vector3(22.548,0.,6.977),-X], [Vector3(14.445,0.,2.253),X], [Vector3(-23.186,0.,-4.41),-X], [Vector3(8.77,0.,-7.837),-X], [Vector3(18.93,0.,10.883),-X]]:
		Yard.pole(b,amber,mark[0],2.38,mark[1])
	windows=amber.finish("TapLanterns",true)
	add_child(windows)
	_yard_stock(b,_stocks)
	fixed_surface.add_child(b.finish("TapQuarter"))
	for j in 2:_reserve_balloon()

func _reserve_balloon():
	var rig:=Patch.make()
	add_child(rig)
	Finish.finish(rig,16,"service")
	rig.visible=false
	balloons.append(rig)

func advance(time:float):
	if not windows:return
	var fire:=.867+.022*sin(time*4.1)+.012*sin(time*7.9+.47)
	var age:=time-flood
	if age>=0. and age<1.14:fire+=.39*absf(sin(age*9.7))*(1.-age*.83)
	var glass:=windows.material_override as StandardMaterial3D
	glass.albedo_color=Color(1.,1.,1.,fire)

func sync_local(g,time:float):
	_clear_stock(g.towers)
	var dt:=clampf(time-stamp,0.,.16)
	stamp=time
	if g.water<previous:flood=time
	var desired:float=maxf(.001,g.water*.05)
	if g.water>previous:gauge.scale.y=desired
	gauge.scale.y=move_toward(gauge.scale.y,desired,dt*.368)
	previous=g.water
	step=move_toward(step,1. if g.phase=="wave" else 0.,dt*1.48)
	handle.rotation.y=smoothstep(0.,1.,step)*PI*.85
	var active:=0
	var heights:=[0.,0.]
	for e in g.enemies:
		if e.type=="manifold":
			heights[e.grade]=maxf(heights[e.grade],smoothstep(.49,.867,e.link))
		if e.type!="service":continue
		if active==balloons.size():_reserve_balloon()
		var rig:Node3D=balloons[active]
		active+=1
		rig.visible=true
		rig.position=Vector3(e.x,e.height+.004*sin(e.distance*5.31),e.z)
		rig.rotation.y=-e.angle
		Patch.drift(rig,g,e,time)
	for j in range(active,balloons.size()):balloons[j].visible=false
	for grade in 2:
		for pipe in sockets[grade]:
			pipe.visible=heights[grade]>.009
			pipe.position.y=.021+.604*heights[grade]
