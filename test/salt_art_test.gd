extends SceneTree
## Check the installed Salt Exchange world and its live visual state
## against map geometry. Headless rendering does not read pixels.
const Salt:=preload("res://src/salt.gd")
const Signs:=preload("res://src/soft_ground.gd")
const MapDef:=preload("res://src/map.gd")
var checks:=0
var failed:=0

func _initialize():
	call_deferred("_run")

func _check(ok:bool,label:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(label)

func _geometry(s:Salt):
	var stages:=0
	var valid:=true
	for node in s.find_children("*","MeshInstance3D",true,false):
		if s.crane.wreck.is_ancestor_of(node): continue
		var data:Array=node.mesh.surface_get_arrays(0)
		var points:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
		for i in range(0,points.size(),3):
			var area:=(points[i+1]-points[i]).cross(points[i+2]-points[i])
			if not area.is_finite() or area.length_squared()<1e-15:
				valid=false
				break
		stages+=1
	_check(valid and stages>0,"All generated salt, road, yard and stencil faces have finite area")
	var world:=s.get_node("SaltAndIron") as MeshInstance3D
	var asphalt:={}
	for p in world.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		if absf(p.y-.024)<.0001:
			asphalt[Vector2(p.x,p.z)]=true
	_check(asphalt.has_all(s.map.road),"Asphalt follows every sample of the simulated causeway")
	var signs:Signs
	for child in s.get_children():
		if child is Signs: signs=child
	var data:=(signs.get_child(0) as MeshInstance3D).mesh.surface_get_arrays(0)
	for i in s.map.SPILL_SITES:
		var anchor:=Signs.spill_anchor(i,s.map)
		var clickable:=true
		var nearby:=0
		for p in data[Mesh.ARRAY_VERTEX]:
			if p.distance_squared_to(anchor)>.95*.95: continue
			nearby+=1
			var at:=MapDef.projected_foot(p)
			if s.map.valve(at)!=i: clickable=false
		_check(nearby>0 and clickable,"Every projected valve surface selects its own grate")
	for zone in s.map.SOFT_ZONES:
		var anchor:=Signs.warning_anchor(zone,s.map.road,s.map)
		var painted:=false
		for p in data[Mesh.ARRAY_VERTEX]:
			if p.distance_to(anchor+Vector3.UP*.67)<.51:
				painted=true
				break
		_check(painted,"Each signed soft stretch has a warning marker")

func _pads(s:Salt):
	_check(s.numbers.size()==11 and s.plaques.size()==11,"Eleven pad stencils with one matching front plate each")
	var patterns:={}
	var positions:=[]
	for i in s.map.sites.size():
		var site:Vector2=s.map.sites[i]
		var center:=s.numbers[i].get_aabb().get_center()
		_check(s.map.buildable(site) and site.distance_to(Vector2(center.x,center.z))<.1,"The stencil is centred on legal pad %d"%(i+1))
		patterns[hash(Salt.STENCILS[i])]=true
		positions.append({"x":site.x,"z":site.y})
		s.occupancy(positions)
		var correct:=true
		for j in s.map.sites.size():
			if s.numbers[j].visible!=(j>i) or s.plaques[j].visible!=(j<=i): correct=false
		_check(correct,"Each tower moves just its own number to the front plate")
	_check(patterns.size()==11,"Each pad has a distinct stencil")
	s.occupancy([])
	for i in s.map.sites.size():
		_check(s.numbers[i].visible and not s.plaques[i].visible,"Emptying pad %d restores the stencil"%(i+1))

func _recovery(s:Salt):
	var c:=s.crane
	var count:=c.get_child_count()
	_check(not c.wreck.visible,"Idle magnet has no cargo")
	var rest:=c.magnet.position
	s.hoist(s.map.road[56],0.)
	_check(c.magnet.position.is_equal_approx(rest),"Magnet departs from the resting pose")
	s.hoist(s.map.road[56],1.)
	_check(c.magnet.position.is_equal_approx(rest),"Magnet returns without a jump after release")
	var linked:=true
	var sweep:=true
	for point in s.map.road:
		s.hoist(point,0.)
		if not c.wreck.visible or not c.wreck.position.is_equal_approx(c.TRANSFER):
			sweep=false
		for phase in [.0,.25,.54,.85,1.]:
			s.hoist(point,phase)
			var head:=c.arm.transform*c.TIP
			var hand:=c.magnet.position+Vector3.UP*.194
			if not c.wire.transform.origin.is_equal_approx(head) or not (c.wire.transform*Vector3.RIGHT).is_equal_approx(hand):
				linked=false
			if not c.wire.transform.is_finite() or c.wire.transform.basis.determinant()<=.0001: linked=false
			if phase==.54 and c.wreck.position.y<2.: sweep=false
			if phase>0. and phase<1.:
				if head.y<hand.y or Vector2(head.x-hand.x,head.z-hand.z).length()>.01:sweep=false
			if c.wire.transform.basis.x.length()>4.5:sweep=false
			if absf(c.carriage.rotation.z)>.001:sweep=false
		if c.wreck.position.distance_to(c.HOPPER)>.001: sweep=false
	_check(sweep,"All site requests hand over at the dry bench, lift clear and finish in the hopper")
	_check(linked,"Cable spans the moving boom and magnet at all phases")
	s.hoist(s.map.road[168],.36)
	var now:=[c.wreck.transform,c.magnet.transform,c.wire.transform]
	s.advance(50.)
	_check(now==[c.wreck.transform,c.magnet.transform,c.wire.transform],"Ambient motion cannot overwrite a paused hoist")
	s.hoist(s.map.road[24],.66)
	s.hoist(s.map.road[168],.36)
	_check(now==[c.wreck.transform,c.magnet.transform,c.wire.transform],"Seeking back to an active lift restores its exact pose")
	s.hoist(Vector2.ZERO,-1.)
	_check(not c.wreck.visible and count==c.get_child_count(),"Reset hides the wreck without accumulating models")

func _weather(s:Salt):
	var camera:=Camera3D.new()
	camera.environment=Environment.new()
	var sun:=DirectionalLight3D.new()
	s.add_child(camera)
	s.add_child(sun)
	s.light(sun,camera)
	_check(sun.light_color.r>sun.light_color.b and absf(sun.position.x)>sun.position.y,"Low warm sun throws long shadows")
	camera.free()
	sun.free()
	s.advance(.234)
	var origin:=[s.trolleys[0].position,s.trolleys[1].position,s.crane.magnet.position]
	s.advance(2.34)
	_check(s.trolleys[0].position!=origin[0] and s.trolleys[1].position!=origin[1] and s.crane.magnet.position!=origin[2],"Both rail gantries and the parked magnet move")
	s.advance(.234)
	_check(origin==[s.trolleys[0].position,s.trolleys[1].position,s.crane.magnet.position],"The simulation clock also resets the yard motion")
	var clear:=true
	for i in Salt.DRIFTS.size():
		var a:=Salt._crosswind(i,0.)
		var z:=Salt._crosswind(i,1.)
		if z.x<=a.x or maxf(a.y,z.y)>=0.: clear=false
	_check(clear and s.wind.multimesh.instance_count==Salt.DRIFTS.size()*4,"Crosswind travels across the salt below the causeway deck")

func _run():
	quit(1)
	var s:=Salt.new(MapDef.new(2))
	root.add_child(s)
	_geometry(s)
	_clearances(s)
	_drives(s)
	_rail_level(s)
	_open_drives(s)
	_pads(s)
	_recovery(s)
	_weather(s)
	_freight(s)
	print("Salt art: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)

func _drives(s:Salt):
	var fill:Array[Vector2]=[]
	for p in s.fixed_surface.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		if absf(p.y-(Salt.BED-.066))<.0001:
			fill.append(Vector2(p.x,p.z))
	for route in [Salt.NORTH_DRIVE,Salt.WEST_DRIVE,Salt.EAST_DRIVE,Salt.SOUTH_DRIVE]:
		var start:Vector3=route.front()
		var end:Vector3=route.back()
		_check(maxf(absf(start.x),absf(start.z))>=30.,"Service road clears the Fit frame")
		_check(s.map.distance_to_road(Vector2(end.x,end.z))<1.28 and end.y==route[-2].y,"Level apron runs into the causeway")
		for i in range(1,route.size()):
			var a:Vector3=route[i-1]
			var z:Vector3=route[i]
			var run:=Vector2(z.x-a.x,z.z-a.z)
			_check(absf(z.y-a.y)<run.length()*.2,"Service grade under one in five")
			if z.y<=Salt.ACCESS:continue
			var foot:=Vector2(z.x,z.z)+run.normalized()*.118
			for side:float in [-1.,1.]:
				var point:=foot+run.orthogonal().normalized()*.735*side
				_check(fill.any(func(v):return v.distance_to(point)<.11),"Fill reaches salt bed under each approach wall")

# The three crossings share one level and one set of wheels. Exercise the
# generated mesh so the timetable cannot hide a step or a floating tyre.
func _rail_level(s:Salt):
	const F=Salt.Freight
	var floor:={}
	var area:PackedVector3Array=s.fixed_surface.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	for v in area:
		if absf(v.x)<=1.3:floor[Vector3i((v*10000.).round())]=true
	for sign_:float in [-1.,1.]:
		for z:float in [-26.,26.]:
			var head:=Vector3(.3785*sign_,F.LEVEL,z)
			_check(floor.has(Vector3i((head*10000.).round())),"Railhead follows the crossing plane at both ends")
		var bedded:=true
		for j in range(-52,53):
			var foot:=Vector3(F.TOE*sign_,F.ROCK,j*.5)
			if not floor.has(Vector3i((foot*10000.).round())):bedded=false
		_check(bedded and F.ROCK<Salt.BED,"Continuous retained bank down to the pan floor")
		for index in s.map.equipment.crossings:
			var center:=s.map.road[index]
			var joined:=true
			for point in [Vector2(.33,F.LEVEL),Vector2(.521,F.LEVEL),Vector2(1.005,F.LEVEL),Vector2(1.22,.024)]:
				var v:=Vector3(point.x*sign_,point.y,center.y+(1.5085 if point.x<1. else 1.366))
				if not floor.has(Vector3i((v*10000.).round())):joined=false
			_check(joined,"Inset crossing and bevel to the blacktop at "+str(center))
	var wheels:={}
	var low:=INF
	for v:Vector3 in s.freight.loco.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		low=minf(low,v.y)
		if absf(v.y-F.LEVEL)>.0001:continue
		var id:=Vector2i(signi(roundi(100.*v.x)),floori(v.z/1.43))
		var reach:Vector2=wheels.get(id,Vector2(INF,-INF))
		wheels[id]=Vector2(minf(reach.x,absf(v.x)),maxf(reach.y,absf(v.x)))
	var seated:=absf(low-F.LEVEL)<.0001 and wheels.size()==12
	for band:Vector2 in wheels.values():
		seated=seated and band.x<.3785 and band.y>.4615
	_check(seated,"All twelve shunter and hopper wheels bear across the full railhead")

func _open_drives(s:Salt):
	var points:PackedVector3Array=s.fixed_surface.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	for record in [[Salt.WEST_DRIVE,.42,1.716],[Salt.EAST_DRIVE,.33,1.513]]:
		var a:Vector3=record[0][0]
		var z:Vector3=record[0][1]
		var gate:=a.lerp(z,record[1])
		var t:=a.direction_to(z)
		var n:=t.cross(Vector3.UP)
		var closest:=INF
		var arms:={}
		for point in points:
			var d:=point-gate
			if d.y<.115 or d.y>.71 or absf(d.dot(t))>.92 or absf(d.dot(n))>1.28:continue
			closest=minf(closest,absf(d.dot(n)))
			if d.dot(t)>.701:arms[d.dot(n)>0.]=true
		_check(arms.size()==2 and closest>record[2]*.5+.05,"Open striped arms and concrete shoes clear the full service road at "+str(gate))

func _freight(s:Salt):
	var f:=s.freight
	var r:=f.traffic
	_check(f.gates.size()==3 and f.lamps.size()==3 and not f.loco.visible,"Freight waits beyond the yard before a wave")
	for i in 3:
		var p:Vector2=s.map.road[s.map.equipment.crossings[i]]
		r.rail_tick=r.FIRST+i*r.STRIDE-61
		s.advance(2.)
		_check(f.lamps[i].visible and not f.gates[i].visible,"Both warning lamps precede their raised gate")
		r.rail_tick+=61+r.APPROACH
		r.down=1<<i
		s.advance(.4)
		var dir:=1. if i==1 else -1.
		_check(f.gates[i].visible and is_equal_approx(f.gates[i].position.x*dir,r.GATE_OFFSET) and r.LINE-r.GATE_OFFSET>1.39 and f.gates[i].position.z==p.y,"Barrier rises across the correct approach")
		_check(f.loco.visible and is_equal_approx(f.loco.position.z,p.y+2.4),"Shunter nose stops short of occupied deck")
		var old:=f.loco.position
		s.advance(15.)
		_check(f.loco.position==old,"Ambient motion never moves the shunter while gameplay is paused")
	var next:=MapDef.new(2)
	s.bind_traffic(next.traffic)
	s.advance(.4)
	_check(not f.loco.visible and f.gates.all(func(a):return not a.visible),"Cached scenery drops the last run's gate and train state")
	s.bind_traffic(r)
	r.reset()
	s.advance(0.)

# The causeway and the two service sidings have independent datums.
# Sample the actual cubic road at game resolution, including the outside
# corners of a 2.6 m machine, the 0.98 m shoulder and a trailing load.
func _clearances(s:Salt):
	var m:=s.map
	var passable:=true
	var dry:=true
	var open:=true
	for i in range(1,m.road.size()-1):
		var here:=m.road[i]
		var tangent:=m.road[i-1].direction_to(m.road[i+1])
		var outside:=Vector2(-tangent.y,tangent.x)
		for offset:Vector2 in [Vector2(1.30,.65),Vector2(1.30,-.65),Vector2(-1.30,.65),Vector2(-1.30,-.65),Vector2(.46,1.19),Vector2(-.46,1.19)]:
			var p:=here+tangent*offset.x+outside*offset.y
			for site in m.sites:
				if maxf(absf(p.x-site.x),absf(p.y-site.y))<=1.3:passable=false
			for item in m.SCENERY:
				var v:Vector2=(p-item[1]).abs()-item[2]
				if maxf(v.x,v.y)<.04:passable=false
		for pan in Salt.SaltMap.PANS:
			var q:Vector2=(here-Vector2(pan[0],pan[1])).rotated(pan[4]).abs()-Vector2(pan[2],pan[3])
			if q.max(Vector2.ZERO).length()<1.45:dry=false
		if m.soft(i):
			if absf(here.x)<2.8 or absf(here.x)>11.99 and here.y>-4.7:open=false
	_check(passable,"Machine corners and shoulder wheels miss piles and structures through both turns")
	_check(dry,"Every causeway station has a continuous dry margin to each pan")
	_check(open,"No gallery mouths or soft ground under the shunter or at the bend apices")
	for site in m.sites:
		var clear:=true
		for pan in Salt.SaltMap.PANS:
			var d:Vector2=(site-Vector2(pan[0],pan[1])).rotated(pan[4]).abs()-Vector2(pan[2],pan[3])
			if maxf(d.x,d.y)<1.21:clear=false
		_check(clear,"Dry numbered footing at "+str(site))
	for i in s.trolleys.size():
		var shoe:=INF
		var carriage:=s.trolleys[i] as MeshInstance3D
		for point:Vector3 in carriage.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			if point.y>.2:shoe=minf(shoe,(carriage.transform*point).y)
		_check(absf(shoe-(Salt.BED+2.59+Salt.RAIL_TOP))<.0005,"Spreader shoes touch the top flange")
		var at:=s.trolleys[i].position
		s.advance(1.33+i*.87)
		var moved:=s.trolleys[i].position
		_check(is_equal_approx(at.x,moved.x) and not is_equal_approx(at.z,moved.z),"Spreader traverses across a siding")
	for j in 31:
		s.hoist(m.road[j],j/30.)
		var at:=s.crane.wreck.global_position
		_check(m.distance_to_road(Vector2(at.x,at.z))>2.52 and absf(at.x)>1.8,"Transfer swing stays off road and rail")
	s.hoist(Vector2.ZERO,-1.)
