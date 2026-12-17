extends SceneTree
## Confirm the painted guide marks line up with the simulated road.
const Guide = preload("res://src/soft_ground.gd")
var Map := preload("res://src/map.gd").new()
var checks := 0
var failed := 0
var points:PackedVector3Array
var colors:PackedColorArray

func _initialize():
	call_deferred("_run")

func _check(ok:bool, label:String):
	checks += 1
	if not ok:
		failed += 1
		push_error(label)

# ArrayMesh stores vertex colors in eight-bit channels.
func _paint_near(p:Vector3,radius:float,paint:Color) -> int:
	var tint := paint.srgb_to_linear()
	var count := 0
	for index in points.size():
		if points[index].distance_squared_to(p)>radius*radius: continue
		var delta := colors[index]-tint
		if maxf(absf(delta.r),maxf(absf(delta.g),absf(delta.b))) < .005:
			count += 1
	return count

func _clickable(index:int,valve:Vector3) -> bool:
	# Project the valve and its couplings to the ground with the same
	# pitch as the game camera, then check every visible corner.
	for vertex in points:
		if valve.distance_squared_to(vertex)>.95*.95: continue
		var projected := Map.projected_foot(vertex)
		if Map.valve(projected)!=index: return false
	return true

func _grate(p:Vector3)->bool:
	# The central stencil occupies the old middle slot. Look for open
	# iron channels on the two sides, just outside its painted hub.
	return _paint_near(p,.3,Guide.DROP)>0 and _paint_near(p,.51,Guide.DRAIN)>=12

func _linked_pass():
	const Issue=preload("res://src/regional/line/commission.gd")
	var game:=preload("res://src/game.gd").new()
	_check(Issue.issue(game,Issue.Book.new(false),0),"Issue the campaign road")
	var guide:=Guide.new(game.map)
	root.add_child(guide)
	var data: Array=guide.get_child(0).mesh.surface_get_arrays(0)
	points=data[Mesh.ARRAY_VERTEX]
	colors=data[Mesh.ARRAY_COLOR]
	for zone in Map.SOFT_ZONES:
		var sign:=Guide.warning_anchor(zone)+Vector3.UP*.67
		_check(_paint_near(sign,.55,Guide.AMBER)==0,"No chevron at former entrance "+str(zone.x))
		for i:int in [zone.x,zone.y]:
			_check(_paint_near(Guide._point(i),1.,Guide.INK)==0,"No dark ramp on open road "+str(i))
		for i in range(zone.x,zone.y):
			_check(_paint_near(Guide._point(i),1.12,Guide.AMBER)==0,"No warning stripes on open road "+str(i))
	for i in game.map.SPILL_SITES:
		_check(_grate(Guide._point(i)),"The linked Pass keeps its spill grates")
	guide.free()

func _run():
	quit(1)
	var guide := Guide.new()
	root.add_child(guide)
	var model := guide.get_child(0) as MeshInstance3D
	_check(guide.get_child_count()==1 and model.mesh.get_surface_count()==1,"Guide uses one static world mesh")
	var data := model.mesh.surface_get_arrays(0)
	points = data[Mesh.ARRAY_VERTEX]
	colors = data[Mesh.ARRAY_COLOR]
	var sound_geometry := true
	for i in range(0,points.size(),3):
		var normal := (points[i+1]-points[i]).cross(points[i+2]-points[i])
		if not normal.is_finite() or normal.length_squared()<.00000000001:
			sound_geometry=false
			break
	_check(sound_geometry,"Finite triangles on every bend and pipe coupling")
	for zone in Map.SOFT_ZONES:
		var p := Guide.warning_anchor(zone)
		_check(Map.soft(zone.x) and not Map.soft(zone.y),"Sign starts inside the dive zone")
		_check(_paint_near(p+Vector3.UP*.67,.55,Guide.AMBER)>0,"Yellow sign at soft-ground entrance")
		_check(_paint_near(p+Vector3.UP*.67,.34,Guide.INK)>=24,"Two black dive chevrons on the warning sign")
		var i:int = (zone.x+zone.y)/2
		for side in [-1,1]:
			var q:Vector3 = Guide._point(i)+Guide.edge(i)*side
			_check(_paint_near(q,.85,Guide.INK)>0 and _paint_near(q,.85,Guide.AMBER)>0,"Black and amber bands down both shoulders")
	for i in Map.SPILL_SITES:
		var p := Guide._point(i)
		var valve := Guide.spill_anchor(i)
		_check(not Map.soft(i) and _grate(p),"Blue drain across the spill site on clear asphalt")
		_check(_paint_near(valve,.85,Guide.PIPE)>0,"Feed pipe on the correct shoulder")
		_check(_paint_near(valve,.42,Guide.ENAMEL)==0 and _paint_near(valve,.42,Guide.DROP)==0,"No drop at the end of a crossing")
		_check(_paint_near(valve,.42,Guide.SLAT)>=24,"Four recessed cover bolts")
		_check(not Map.buildable(Vector2(valve.x,valve.z)),"A tower cannot be built on the water feed")
		_check(_clickable(i,valve),"Clicks on raised valve also snap to the spill center")
	_linked_pass()
	print("Road guides: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)
