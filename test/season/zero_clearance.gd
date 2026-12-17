extends SceneTree
## Sweep the real silhouettes of each mill visitor through all three cuts.
## The striped gauge on the station is a fixture, unlike a rectangular
## keep-out zone for placement. Check the actual tank and sight glass.
const Gate=preload("res://test/season/gate.gd")
const Yard=preload("res://src/regional/zero/scenery.gd")
const Visiting=preload("res://src/regional/return/works.gd")
const Shop=preload("res://src/regional/mill/stock.gd")
var hits:={}
var poses:=0
var closest:=INF
var mark:=""

func _initialize():call_deferred("_go")

func rim(body:Node3D)->PackedVector2Array:
	var vertices:=PackedVector2Array()
	for part:MeshInstance3D in body.find_children("*","MeshInstance3D",true,false):
		if not part.visible or not part.mesh or part.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:continue
		var pose:=part.transform
		var parent:=part.get_parent()
		while parent!=body:
			pose=parent.transform*pose
			parent=parent.get_parent()
		for v in pose*part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			vertices.append(Vector2(v.x,v.z))
	assert(not vertices.is_empty())
	return Geometry2D.convex_hull(vertices)

func check(g,key:String,body:Node3D):
	var m=g.map
	var contour:=rim(body)
	var tank:=Vector2(Yard.TANK.x,Yard.TANK.z)
	var glass:=Vector2(Yard.GLASS.x,Yard.GLASS.z)
	for grade in m.grade_count():
		var cab:Dictionary=g._make_enemy(g.convoy[key],120,grade)
		var distances:Array=m.lengths(grade)
		var steps:=ceili((distances.back()-distances.front())/.095)
		for i in steps+1:
			cab.distance=lerpf(distances.front(),distances.back(),float(i)/steps)
			cab.segment=clampi(distances.bsearch(cab.distance)-1,0,distances.size()-2)
			g._position(cab)
			poses+=1
			var p:=Vector2(cab.x,cab.z)
			var heading:=Vector2.from_angle(cab.angle)
			var moving:PackedVector2Array=Transform2D(heading,heading.orthogonal(),p)*contour
			for idx in m.SCENERY.size():
				var block:Array=m.SCENERY[idx]
				var offset:Vector2=(p-block[1]).abs()-block[2]
				if offset.x>2.4 or offset.y>2.4:continue
				var grade_gap:=INF
				for v:Vector2 in moving:
					if not idx:
						grade_gap=minf(grade_gap,minf(v.distance_to(tank)-1.807,v.distance_to(glass)-.21))
					else:
						var gap:Vector2=(v-block[1]).abs()-block[2]
						grade_gap=minf(grade_gap,maxf(gap.x,gap.y))
				if grade_gap<closest:
					closest=grade_gap
					mark="%s, gate %d at %s vs %s"%[cab.type,grade,p,block[0]]
				if grade_gap<=.01:hits[cab.type+"/"+block[0]]=p
		g.enemies.clear()
	body.free()

func _go():
	var g=Gate.issue("zero")
	check(g,"f",Shop.convoy("press",5))
	check(g,"d",Shop.convoy("dray",2))
	check(g,"l",Visiting.issue("carrier",1,-1))
	print("Kilometre zero | ",poses," swept hull poses | minimum ",closest," (",mark,")")
	if hits:push_error("Intersections ",hits)
	quit(int(not hits.is_empty()))
