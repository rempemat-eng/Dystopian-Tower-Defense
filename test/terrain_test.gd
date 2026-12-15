extends SceneTree
## Geometry and clock checks without a display or a GPU.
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

func _run():
	quit(1)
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
			var mid := Vector3(Map.road[i].x,.063,Map.road[i].y)
			var rim := wash.edge(i)
			if not (rim.is_normalized() and points.has(mid+rim*.9) and points.has(mid-rim*.9)):
				continuous=false
		_check(continuous,"Wash spans both sides of the dive zone, including its endpoints")
	print("Terrain: %d checks, %d failed"%[checks,failures])
	quit(1 if failures else 0)
