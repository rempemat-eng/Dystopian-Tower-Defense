extends SceneTree
## Audit the physical mesh against the live map, including the handedness
## of every Tender lane, all pump states, and deterministic squalls.
const Coast:=preload("res://src/coast.gd")
const MapDef:=preload("res://src/map.gd")
const Signs:=preload("res://src/soft_ground.gd")
var checks:=0
var failed:=0

func _initialize():
	call_deferred("_run")

func _check(ok:bool,label:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(label)

func _geometry(coast:Coast):
	var map:=coast.map
	var valid:=true
	for node in coast.find_children("*","MeshInstance3D",true,false):
		var data:Array=node.mesh.surface_get_arrays(0)
		var points:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
		for i in range(0,points.size(),3):
			var a:=(points[i+1]-points[i]).cross(points[i+2]-points[i])
			if not a.is_finite() or a.length_squared()<1e-15:
				valid=false
				break
	_check(valid,"All machinery, weather and channel triangles have finite area")
	var world:=coast.get_node("SeaWall") as MeshInstance3D
	var lane:={}
	var penstock:Vector3=coast.machine.penstock
	var returns:={}
	for p in world.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		lane[Vector2(p.x,p.z)]=p.y
		var delta:Vector3=p-penstock
		if p.y<Coast.SEA_LEVEL and absf(absf(delta.x)-4.11)<.12 and absf(absf(delta.z)-1.892)<.5:
			returns[Vector2(signf(delta.x),signf(delta.z))]=true
	_check(returns.size()==4,"All penstock feet seat into the basin walls below water level")
	# Test actual roof, stacks and lamps, including the unshaded batch.
	# The lane behind P04 must be visible all the way to the near tyre.
	var hall:Vector3=coast.machine.hall
	var gap:=INF
	var count:=0
	for part in [world,coast.get_node("WorkLights")]:
		for point:Vector3 in part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			if absf(point.x-hall.x)>2.19 or absf(point.z-hall.z)>1.819 or point.y<.31:continue
			var projected:=MapDef.projected_foot(point)
			var u:=inverse_lerp(map.road[54].x,map.road[72].x,point.x)
			var segment:=clampi(54+floori(18*u),54,71)
			var a:Vector2=map.road[segment]
			var z:Vector2=map.road[segment+1]
			var road:=lerpf(a.y,z.y,inverse_lerp(a.x,z.x,point.x))
			gap=minf(gap,projected.y-road)
			count+=1
	_check(count>1200 and gap>.71,"P04 keeps the lane clear at play pitch, measured margin "+str(gap))
	var follows:=true
	for i in map.road.size():
		var p:=map.road[i]
		if not lane.has(p) or absf(lane[p]-map.rules.elevation(map,map.distances[i])-.024)>.0001:
			follows=false
	_check(follows,"Tyres and dry lane follow every sample, including both ramps")
	_check(lane[map.road[317]]-lane[map.road[120]]>2.4,"Deck clears the storm channel")
	for entry in map.SCENERY:
		var p:Vector3=coast.machine[entry[0]]
		_check(Vector2(p.x,p.z)==entry[1] and not map.buildable(entry[1]),"Reserved site for "+entry[0])
	# Both flight levels are at apron height near landing and launch.
	# All low flight samples need lateral clearance at those ends.
	for route in [map.sky,map.ridge]:
		for end in [0,-1]:
			var margin:=INF
			for point:Vector2 in route:
				if point.distance_to(route[end])>3.71:continue
				margin=minf(margin,map.distance_to_road(point))
				for entry in map.SCENERY:
					var local:Vector2=(point-entry[1]).rotated(entry[3])
					margin=minf(margin,(local.abs()-entry[2]).max(Vector2.ZERO).length())
			_check(margin>=.93,"Low wing clears the vehicle lanes and storage cradles")
	var signs:Signs
	for child in coast.get_children():
		if child is Signs: signs=child
	var guides:=(signs.get_child(0) as MeshInstance3D).mesh.surface_get_arrays(0)
	for i in map.SPILL_SITES:
		var anchor:=Signs.spill_anchor(i,map)
		var found:=false
		var clickable:=true
		for p in guides[Mesh.ARRAY_VERTEX]:
			if p.distance_squared_to(anchor)>.95*.95:continue
			found=true
			var projected:=MapDef.projected_foot(p)
			if map.valve(projected)!=i: clickable=false
		_check(found and clickable,"Valve projects to the same spill site")
	for zone in map.SOFT_ZONES:
		var anchor:=Signs.warning_anchor(zone,map.road,map)
		var found:=false
		for p in guides[Mesh.ARRAY_VERTEX]:
			if p.distance_to(anchor+Vector3.UP*.67)<.51:
				found=true
				break
		_check(found,"Signed stretch begins with a warning marker")

# Verify the built surface rather than comparing tint or spacing constants.
func _visibility(coast:Coast):
	var data:=coast.fixed_surface.mesh.surface_get_arrays(0)
	var vertices:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
	var colors:PackedColorArray=data[Mesh.ARRAY_COLOR]
	var corners:={}
	var slabs:=0
	var bad:=0
	var ink:=Color.BLACK
	var samples:=0
	for i in range(0,vertices.size(),3):
		var a:=vertices[i]
		var z:=vertices[i+1]
		var q:=vertices[i+2]
		if absf(a.y-(Coast.DECK+.004))<.00001 and a.y==z.y and a.y==q.y:
			# Each 5 × 4 pour must share exact vertex locations across the
			# entire quay. Coplanar overlap was visible during a slow pan.
			for node in [a,z,q]:
				var key:=Vector2i(roundi(node.x*5./1.945),roundi(node.z*4./1.554))
				if corners.has(key) and corners[key]!=node:bad+=1
				corners[key]=node
			slabs+=1
		# Measure both wheel tracks on the long low straight. Wet slate
		# needs enough value above black for a tyre to read in silhouette.
		if absf(a.y-.024)<.00001 and a.x>=-7. and a.x<1. and a.z>10.16 and a.z<11.21:
			ink+=colors[i]
			samples+=1
	_check(slabs>2000 and not bad,"Adjacent quay slabs share corners without overlap")
	ink/=maxi(1,samples)
	_check(samples>50 and ink.b>ink.r and ink.get_luminance()>.05,"Cool low road, clear of tyre black")
	var ocean:Color=coast.water[0].get_shader_parameter("crest")
	var trough:Color=coast.water[0].get_shader_parameter("deep")
	var crest:Color=coast.water[1].get_shader_parameter("crest")
	var deep:Color=coast.water[1].get_shader_parameter("deep")
	_check(ocean.get_luminance()<crest.get_luminance() and trough.get_luminance()<deep.get_luminance(),
		"Both highlights and troughs on flooded banks separate from the sea")
	_check(crest.get_luminance()<Coast.HARD.srgb_to_linear().get_luminance(),
		"Wave crests stay below the bank markers")

func _channels(coast:Coast):
	var map:=coast.map
	_check(coast.pools.size()==3 and coast.pumps.size()==3 and coast.signals.size()==3,"One surface, impeller and lamp per tidal pocket")
	for k in 3:
		var zone:Vector2i=map.equipment.pockets[k]
		var water:=coast.pools[k]
		var points:PackedVector3Array=water.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		_check(points.size()==(zone.y-zone.x)*6,"Water starts and stops at the signed range for pocket %d"%(k+1))
		var covers:=true
		for i in range(zone.x,zone.y):
			var p:=map.road[i]
			var n:Vector2=p.direction_to(map.road[i+1]).orthogonal()*map.equipment.sides[k]
			var a:=points[(i-zone.x)*6]
			var z:=points[(i-zone.x)*6+4]
			# The inner edge must stay outside tyres on the main lane,
			# but extend under a Tender at the 1.36 m offset.
			var near:=n.dot(Vector2(a.x,a.z)-p)
			var far:=n.dot(Vector2(z.x,z.z)-p)
			if near<.91 or near>1.36 or far<1.9: covers=false
		_check(covers,"Flood lies on the Tender side, clear of the running lane")
		var site:int=map.SPILL_SITES[k]
		var rotor:=coast.pumps[k].position
		var offset:=Vector2(rotor.x,rotor.z)-map.road[site]
		_check(offset.length()>2.5 and offset.length()<3.1,"Pump clears the Tender while staying on the reserved bank")

func _states(coast:Coast):
	coast.tide([0.,0.,0.],-1)
	for i in 3:
		_check(not coast.pools[i].visible and not coast.signals[i].visible,"Low water exposes a dry bed")
	coast.tide([1.,.35,.72],1)
	_check(coast.pools[0].position.y>coast.pools[2].position.y and coast.pools[2].position.y>coast.pools[1].position.y,"Independent levels displace the three meshes")
	_check(coast.pools[0].position.y>.024 and coast.pools[0].position.y<.069,"High tide reaches the shoulder below contact shadows")
	for choice in [-1,0,1,2]:
		coast.tide([1.,1.,1.],choice)
		coast.advance(.5)
		var before:=[coast.pumps[0].basis,coast.pumps[1].basis,coast.pumps[2].basis]
		coast.advance(.75)
		var ok:=true
		for i in 3:
			var on:bool=i==choice
			if coast.signals[i].visible!=on or coast.water[i+1].get_shader_parameter("pumping")!=on: ok=false
			if (coast.pumps[i].basis!=before[i])!=on:ok=false
		_check(ok,"Exactly the requested pump lights and spins (%d)"%choice)
	coast.advance(2.3)
	var moving:=coast.pumps[2].basis
	var parked:=coast.pumps[0].basis
	coast.tide([.15,.62,.2],0)
	_check(moving.is_equal_approx(coast.pumps[2].basis) and parked==coast.pumps[0].basis,"Switching the sump leaves both blades at their last angle")
	coast.advance(2.32)
	var first:=parked.x.angle_to(coast.pumps[0].basis.x)
	coast.advance(2.62)
	parked=coast.pumps[0].basis
	coast.advance(2.64)
	_check(first>0. and first<parked.x.angle_to(coast.pumps[0].basis.x)*.3,"Newly engaged sump spins up under load")
	_check(moving.is_equal_approx(coast.pumps[2].basis),"Stopped shaft holds its angle")
	var works:=coast.works
	coast.advance(3.4)
	var frame:=[works.lamps[0].transform,works.impellers[0].basis,works.sluice.position]
	coast.advance(5.6)
	_check(frame[0]!=works.lamps[0].transform and frame[1]!=works.impellers[0].basis and frame[2]!=works.sluice.position,"Work lights, intake and gate move with the simulation")
	coast.advance(3.4)
	_check(frame==[works.lamps[0].transform,works.impellers[0].basis,works.sluice.position],"Seeking the same time restores the machinery")
	var sync:=true
	for mat in coast.water:
		if not is_equal_approx(mat.get_shader_parameter("clock"),3.4): sync=false
	_check(sync and is_equal_approx(coast.shower.get_shader_parameter("clock"),3.4),"Ocean, channels and rain share that clock")

func _civil(coast:Coast):
	var map:=coast.map
	var rules=map.rules
	var span:=preload("res://src/bank_span.gd")
	var last:=0.
	var profile:=true
	for i in range(1,141):
		var rise:=span.ramp_metres(i)
		if rise<last or rise-last>.060001:profile=false
		last=rise
	_check(profile and is_equal_approx(last,7.2),"20/100/20 approach reaches 7.20 m without exceeding six percent in survey chainage")
	_check(is_equal_approx(span.height(span.LEFT),span.RISE) and is_zero_approx(span.height(span.WEST)) and is_zero_approx(span.height(span.EAST)),"Joints and toes share a smooth wheel profile")
	var levels:=true
	for i in range(288,361):
		var p:=map.road[i]
		if absf(p.y-.4)>.001 or absf(span.height(p.x)-span.above(map,map.distances[i]))>.001:levels=false
	_check(levels,"Straight girder and both approaches under the same wheel axis")
	for track in map.equipment.tracks:
		_check(map.distance_to_road(track[0])<.54,"Service track reaches the haul road")
		for j in track.size()-1:
			_check(not map.buildable(track[j].lerp(track[j+1],.5)),"No crew footing in a service gate")
	var storm:=true
	for i in range(108,133):
		var p:=map.road[i]
		if absf(p.y-.4)<1.42 and p.x+Coast.OUTSIDE+.19>span.CROSS+3.53-.38:storm=false
	_check(storm,"The east foundation clears the full tidal channel")
	_check(not map.buildable(Vector2(23,11)) and map.buildable(Vector2(14,10)),"Build follows the dry projection of the inlet")
	var under:={"x":span.CROSS,"z":.4,"segment":120,"type":"hauler"}
	_check(rules.under_deck(null,under),"Steel occludes the lower carriageway")
	under.segment=317
	_check(not rules.under_deck(null,under),"Upper traffic remains in open air")
	coast.tide([1.,1.,1.],-1)
	var lifted:=coast.outfall_gates[1].position.y
	coast.tide([1.,0.,1.],1)
	_check(coast.outfall_gates[1].position.y<lifted and coast.outfall_gates[2].position.y==lifted,"Pumping shuts the correct drain and preserves adjacent flow")

# Trace through the actual deck mesh, including the turns on both south
# landings. An unbroken handrail or a pump in a doorway blocks these runs.
func _walks(coast:Coast):
	var surface:=coast.fixed_surface.mesh.surface_get_arrays(0)
	var points:PackedVector3Array=surface[Mesh.ARRAY_VERTEX]
	points.append_array(coast.get_node("PierEdges").mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])
	var paths:=[
		[Vector2(-8.68,-15.38),Vector2(5.41,-15.38)],
		[Vector2(-15.87,15.17),Vector2(4.974,15.17)],
		[Vector2(4.974,15.17),Vector2(19.65,12.66)],
		[Vector2(19.65,12.66),Vector2(21.04,12.66)],
		[Vector2(21.04,12.66),Vector2(21.04,7.56)]]
	var height:=.512
	var obstacles:=PackedVector3Array()
	for i in range(0,points.size(),3):
		var a:=points[i]
		var b:=points[i+1]
		var c:=points[i+2]
		if absf(a.z)<6. or minf(minf(a.y,b.y),c.y)>height or maxf(maxf(a.y,b.y),c.y)<height:continue
		obstacles.append(a)
		obstacles.append(b)
		obstacles.append(c)
	for path in paths:
		var step:Vector2=path[0].direction_to(path[1]).orthogonal()
		for offset:float in [-.29,0.,.29]:
			var a:=coast._at(path[0]+step*offset,height)
			var b:=coast._at(path[1]+step*offset,height)
			var hit=null
			for i in range(0,obstacles.size(),3):
				hit=Geometry3D.segment_intersects_triangle(a,b,obstacles[i],obstacles[i+1],obstacles[i+2])
				if hit!=null:break
			_check(hit==null,"Clear catwalk "+str(path)+" at "+str(offset)+", obstruction "+str(hit))
	# The lamps on the old sea wall sit below the handrails. Check
	# their actual lit caps against both catwalks crossing that wall.
	var lamps:PackedVector3Array=coast.get_node("WorkLights").mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	for walk in coast.map.rules.WALKS:
		var gap:=INF
		for p in lamps:
			if p.y<.27 or p.y>.45:continue
			var q:=Vector2(p.x,p.z)
			gap=minf(gap,q.distance_to(Geometry2D.get_closest_point_to_segment(q,walk[0],walk[1])))
		_check(gap>.51,"Quay light clear of catwalk and steps, margin "+str(gap))
	# Transparent edge vertices must agree across both faces of each
	# worklight. A hard triangle appeared over the harbour during a sweep.
	for lamp in coast.works.lamps:
		var sweep:MeshInstance3D=lamp.get_node("Sweep")
		var data:=sweep.mesh.surface_get_arrays(0)
		var vertices:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
		var colors:PackedColorArray=data[Mesh.ARRAY_COLOR]
		var seams:={}
		var soft:=true
		for i in vertices.size():
			var p:=vertices[i]
			if p.x<1.:continue
			if absf(p.z)>.1 and colors[i].a>.004:soft=false
			if seams.has(p) and seams[p]!=colors[i].a:soft=false
			seams[p]=colors[i].a
		_check(soft and seams.size()>=6,"No visible light seam or hard outer edge")

func _run():
	quit(1)
	var coast:=Coast.new(MapDef.new(3))
	root.add_child(coast)
	_geometry(coast)
	_civil(coast)
	_walks(coast)
	_visibility(coast)
	_channels(coast)
	_states(coast)
	print("Coast art: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)
