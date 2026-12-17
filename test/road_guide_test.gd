extends SceneTree
## Glider aprons stay. There is no second road mesh for tunnel markings,
## Spillway fittings, drop stencils or shoulder sign foundations.
const Map=preload("res://src/map.gd")
const Survey=preload("res://src/road_survey.gd")
const Strip=preload("res://src/air_strip.gd")
const Site=preload("res://src/regional/site.gd")
const Desks=preload("res://test/frontier/relief/order.gd").DESKS
var checks:=0
var failed:=0

func _check(ok:bool,label:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(label)

func _initialize():
	call_deferred("_run")

func _run():
	for i in 4:
		var map:=Map.new(i)
		var fixture:=Survey.new(map)
		var expected:=Strip.Batch.new()
		for launch in [true,false]:Strip.strip(expected,map,launch)
		var mesh:Mesh=fixture.get_child(0).mesh
		var verts:PackedVector3Array=mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		_check(fixture.get_child_count()==1 and mesh.get_surface_count()==1 and verts==expected.verts,
			map.id+" only launch and recovery decks outside the base paving")
		var sound:=verts.size()>0
		for index in range(0,verts.size(),3):
			var n:=(verts[index+1]-verts[index]).cross(verts[index+2]-verts[index])
			if not n.is_finite() or n.length_squared()<1.e-11:sound=false
		_check(sound,map.id+" has finite, joined aprons")
		fixture.free()
	# Surveyed sites behind the old yellow signs must now take a post.
	# The lane itself retains the same clearance as the rest of the road.
	for row in [[0,Vector2(-17.987,-1.162),48],[0,Vector2(20.617,4.119),353],
			[0,Vector2(9.58,-8.057),480],[1,Vector2(-17.251,-11.591),47],
			[1,Vector2(-7.23,1.463),250],[1,Vector2(3.939,6.283),419]]:
		var map:=Map.new(row[0])
		_check(map.buildable(row[1]) and not map.buildable(map.road[row[2]]),map.id+" release the sign footprint only "+str(row[1]))
	for id in Desks:
		var game=Desks[id].make(1)
		var road:=Site.new(game.map)
		var box:=road.fixed_surface.get_aabb()
		_check(box.size.x>20. and box.end.y<.054,id+" no cast hardware above the finished road surface")
		road.free()
	print("Road guides: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
