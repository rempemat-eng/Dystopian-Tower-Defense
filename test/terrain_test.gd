extends SceneTree
## Geometry and clock checks without a display or a GPU.
const Works=preload("res://src/pass_works.gd")
const Terrain = preload("res://src/terrain.gd")
const Ambient = preload("res://src/ambient.gd")
var Map := preload("res://src/map.gd").new()
var checks := 0
var failures := 0

func _initialize():
	call_deferred("_run")

func _check(ok:bool, description:String):
	checks += 1
	if not ok:
		failures += 1
		push_error(description)

func _ridge(lime:bool):
	var geology:=preload("res://src/geology.gd").new(736)
	var edge:=Terrain.Batch.new()
	geology.escarpment(edge,Vector3(-12,-.07,0),Vector3(12,-.07,0),
		1.41 if lime else 1.03,[Color.BLACK,Color.GRAY,Color.SILVER,Color.WHITE],lime)
	# Every metre of the foreground edge should slope into actual ground.
	var buried:={}
	var continuous:=true
	var bedded:=true
	for i in edge.verts.size():
		var point:=edge.verts[i]
		if edge.colors[i].a!=0.:bedded=false
		if point.z>7.25 and edge.normals[i].abs().max_axis_index()!=Vector3.AXIS_Y:
			continuous=false
		if point.z>7. and point.y<-.09:
			buried[floori(point.x)]=true
	_check(bedded,"Both faces of the ridge carry the rock finish")
	var concrete:=Terrain.Batch.new()
	concrete.box(Vector3.ZERO,Vector3.ONE,Color.WHITE)
	_check(concrete.colors[0].a==1.,"The rock mask does not cover buildings")
	_check(continuous,"No switch to vertical texture coordinates across the scree")
	for metre in range(-9,9):
		_check(buried.has(metre),"Foreground backslope reaches the floor at %d, lime=%s"%[metre,lime])

# Native grid review, Deadwater Pass. Check the emitted geometry rather
# than just the anchors. A displaced post can still block an empty verge.
func _pass_grid(vertices:PackedVector3Array):
	for station in [60,622,408,412,416,420]:
		var center:Vector2=Map.road[station]
		var side:Vector2=-Map.road[station-1].direction_to(Map.road[station+1]).orthogonal()
		for bank in ([1.] if station in [408,412,416,420] else [-1.,1.]):
			var point:=center+side*float(bank)*1.54
			var clear:=true
			for v in vertices:
				# Ignore the overhanging limbs of the snag at the eastern lip.
				if v.y>.21 and v.y<.42 and Vector2(v.x,v.z).distance_squared_to(point)<.04:
					clear=false
					break
			_check(clear,"No orphan post or guardrail at "+str(point))
	var landing:=Terrain.Service.new()
	landing._landing(Map)
	var flat:=true
	var strip:=true
	var end:Vector2=Map.sky[-1]
	var limit:=-INF
	for v in landing.verts:
		var p:=Vector2(v.x,v.z)
		flat=flat and v.y<.075 and absf(p.y-end.y)<.96
		strip=strip and not Map.buildable(p)
		limit=maxf(limit,v.x)
	_check(flat and absf(limit-Terrain.Service.MAT.end.x)<.03,"Low runout follows the Gliders' final approach")
	_check(strip and Map.reason(Terrain.Service.MAT.get_center())=="Glider strip","The complete landing mat is reserved")
	var bay:=Terrain.Service.new()
	bay._van(Terrain.Service.METER_BAY)
	var gaps:=[INF,INF]
	for v in bay.verts:
		if v.y<.01 or v.y>.023:continue
		var side:=int(v.x>Terrain.Service.METER_BAY.x)
		gaps[side]=minf(gaps[side],Map.distance_to_road(Vector2(v.x,v.z)))
	_check(gaps.max()<.83,"Both ends of the meter apron tuck under the asphalt")
	# The east louvres belong on the new motor collar, with air over
	# the vents. Measure both sockets and coverage in motor space.
	var shade:=Works.new()
	shade._motor_shade()
	var anchors:={}
	var edges:={}
	for p in shade.verts:
		var r:Vector3=p-Works.MOTOR
		if absf(r.y-.453)<.036 and absf(r.x)<.22 and absf(r.z)<.05:
			anchors[r.x>0.]=true
		if r.y>.73 and absf(r.x)>.25 and absf(r.z)>.24:
			edges[Vector2(signf(r.x),signf(r.z))]=true
	_check(anchors.size()==2 and edges.size()==4,"Intake louvres mount on both sides and shade all four motor corners")
	_check(Works.HAND_CENTRE.y>.90 and Works.HAND_CENTRE.y<1.2,"Aisle shutoff at waist height")
	for prop in Map.SCENERY:
		if prop[0]!="valve":continue
		var pump:=Works.new()
		pump._isolator(prop[1].x)
		var radius:=0.
		var reach:=INF
		var hits:=0
		var space:=INF
		var span:=1.22 if prop[1].x>0 else 1.54
		var shell:=.50 if prop[1].x>0 else .956
		for i in pump.verts.size():
			var p:=pump.verts[i]
			if prop[1].x<6. and p.y>.68:
				space=minf(space,Vector2(absf(p.x)-span,p.z).length()-shell)
			if not pump.colors[i].is_equal_approx(Works.RED) or p.x>.30:continue # Ignore the two red starter buttons.
			var r:=p-Works.HAND_CENTRE
			radius=maxf(radius,Vector2(r.x,r.z).length())
			reach=minf(reach,p.z)
			hits+=1
		_check(hits>70 and radius>.16 and radius<.22,"Small four-spoke rim on the service aisle")
		_check(reach>.29,"The wheel stays in front of the drive")
		if prop[1].x<6.:
			_check(space>.075,"Switchgear and drive clear both shells at "+str(prop[1]))
		if prop[1].x==Map.SCENERY[16][1].x:
			var at:=Vector3(prop[1].x,0.,prop[1].y)+Works.STARTER
			var offset:=Terrain.Service.TERMINALS[2]-at
			_check(offset.abs().x<.094 and absf(offset.y)<.152 and absf(offset.z)<.061,"Starter accepts the buried service riser")

func _flanges():
	var field:=Terrain.new()
	field._filter_connections()
	var tank:=Vector2(6.07,4.65)
	for pair in Terrain.FILTER_ELBOWS:
		var root:=false
		var enters:=false
		var foot:=false
		var toe:=Vector2(pair[1].x,pair[1].z)
		for p in field.b.verts:
			var point:=Vector2(p.x,p.z)
			if point.distance_to(toe)<.27 and p.y<-.06:foot=true
			if point.distance_to(toe)<.12 and p.y<.22 and p.y>.13:root=true
			if point.distance_to(tank)<.48 and p.y>.36 and p.distance_to(pair[0])<.11:enters=true
		_check(foot and root and enters,"Foot and side connection at "+str(toe))
	var header:=preload("res://src/pass_works.gd").new()
	header._tanks(false)
	for s:float in [-1.,1.]:
		var buried:=false
		for point in header.verts:
			if point.y<-.17 and absf(point.x-s*2.623)<.1:buried=true
		_check(buried,"West header downpipe reaches below its apron")
	field.free()

func _intake():
	var pier:=Terrain.new()
	pier._intake_walk()
	var v:=pier.b.verts
	var toes:={}
	var deep:=false
	for p in v:
		if p.y<-.8:
			for x:float in [7.061,8.52,9.78]:
				for z:float in [4.26,5.29]:
					if Vector2(p.x,p.z).distance_to(Vector2(x,z))<.08:toes[Vector2(x,z)]=true
		if p.y<-.75 and Vector2(p.x,p.z).distance_to(Terrain.Service.MAIN[3][-1])<.2:deep=true
	_check(deep,"Intake reaches below water")
	_check(toes.size()==6,"Both ends of all three bents reach the bed")
	for x:float in [7.167,7.384,7.605]:
		var last:=-.045
		var climb:=true
		for z:float in [3.45,3.664,3.878,4.092,4.334]:
			var top:=-INF
			for i in range(0,v.size(),3):
				var hit=Geometry3D.segment_intersects_triangle(Vector3(x,1.4,z),Vector3(x,-.1,z),v[i],v[i+1],v[i+2])
				if hit!=null:top=maxf(top,hit.y)
			if top<=last or top>last+.185:climb=false
			last=top
		_check(climb and absf(last-.648)<.02,"Four usable treads to the pier at "+str(x))
	var gate:=false
	for i in range(0,v.size(),3):
		if Geometry3D.segment_intersects_triangle(Vector3(9.68,1.168,4.8),Vector3(10.,1.168,4.8),v[i],v[i+1],v[i+2])!=null:gate=true
	_check(gate,"Rail returns across the water end")
	pier.free()

func _run():
	quit(1)
	_intake()
	_flanges()
	_ridge(false)
	_ridge(true)
	var field := Terrain.new()
	root.add_child(field)
	var model := field.get_child(0) as MeshInstance3D
	_check(model.mesh.get_surface_count()==1,"Terrain and cliff faces share one surface")
	var box := model.get_aabb()
	_check(box.has_point(Vector3(-30,0,-22)) and box.has_point(Vector3(30,0,24)),"Sand covers the playing area")
	var data := model.mesh.surface_get_arrays(0)
	var vertices:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
	_check(vertices.size()%3==0 and vertices.size()==data[Mesh.ARRAY_COLOR].size(),"Each triangle has vertex paint")
	var finite := true
	# SE D4 and E4 at Play. Reject a post or prop anywhere on these two
	# pieces of carriageway, while allowing the tar patches and grit.
	var clear:=true
	for vertex in vertices:
		if not vertex.is_finite():
			finite=false
			break
		if vertex.y>.12 and ((absf(vertex.x-1.49)<.59 and absf(vertex.z)<.92) or (absf(vertex.x)<.92 and absf(vertex.z-4.5)<.73)):
			clear=false
	_check(clear,"No raised hardware in the eastbound or southbound lanes at the box junction")
	_check(finite,"Baked surface has no invalid coordinates")
	_pass_grid(vertices)
	var east:Vector2=Terrain.Service.MAIN[1][-1]
	var west:Vector2=Terrain.Service.MAIN[2][0]
	for box_at:Vector2 in [east,west]:
		_check(not Terrain.Service.near(box_at,Terrain.Service.WASH,.92),"Access box rests on the dry bank")
	var plates:=0
	for point in vertices:
		if absf(point.y-.006)<.0001 and point.x>west.x and point.x<east.x and absf(point.z-east.y)<.07:
			plates+=1
	_check(plates==6*ceili(east.distance_to(west)/.48),"A marked cover for every panel under the wash")
	_check(field._earth(Map.LAKE).get_luminance()>field._earth(Vector2(-18,-11)).get_luminance(),"Pale salt against a darker rim")
	var again := Terrain.new()
	root.add_child(again)
	_check(again.get_child(0).mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]==vertices,"A restart preserves the same rock and tread positions")
	var dust := Ambient.new()
	root.add_child(dust)
	dust.advance(3.0)
	_check(dust.veils.multimesh.instance_count==Ambient.WINDBEDS.size()*3,"Three layers per drift")
	var boiler:=0
	for prop in Map.SCENERY:
		if prop[0]!="boiler":continue
		var base:=Transform3D(Basis(Vector3.UP,prop[3]),Vector3(prop[1].x,0.,prop[1].y))
		var mouth:=base*Vector3(-.99,2.705,-.51)
		var tail:=dust._steam(boiler,1.,3.).origin
		_check(dust._steam(boiler,0.,3.).origin.is_equal_approx(mouth) and tail.x>mouth.x and tail.y>mouth.y,"Steam rises from the turned stack and follows the prevailing wind")
		_check(dust.vats[boiler].is_equal_approx(base*Vector3(-.18,1.26,.28)),"Sparks start at the slag tray")
		boiler+=1
	for tier in 3:
		dust.set_quality(tier)
		dust.advance(1.71)
		var sheet:=dust.veils.multimesh.get_instance_transform(0)
		dust.advance(2.87)
		dust.advance(1.71)
		_check(sheet==dust.veils.multimesh.get_instance_transform(0) and dust.veils.multimesh.visible_instance_count==12*(tier+1),"Fixed weather budget and repeatable clock at tier "+str(tier))
	var before := Ambient._drift(0,Ambient._phase(0,3.0))
	_check(Ambient._drift(0,Ambient._phase(0,3.25)).x>before.x,"Wind advances in the sand layer")
	_check(Ambient._drift(0,Ambient._phase(0,3.0))==before,"Replaying the same clock restores dust positions")
	_check(Ambient._drift(1,Ambient._phase(1,3.0))!=before,"Drifts are staggered")
	var wash := preload("res://src/soft_ground.gd").new()
	root.add_child(wash)
	var points:PackedVector3Array=wash.get_child(0).mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	for zone in Map.SOFT_ZONES:
		var continuous := true
		for i in range(zone.x,zone.y+1):
			var mid := Vector3(Map.road[i].x,wash.KERB_TOP,Map.road[i].y)
			var rim := wash.edge(i)
			if not (rim.is_normalized() and points.has(mid+rim*.9) and points.has(mid-rim*.9)):
				continuous=false
		_check(continuous,"Wash spans both sides of the dive zone, including its endpoints")
	print("Terrain: %d checks, %d failed"%[checks,failures])
	quit(1 if failures else 0)
