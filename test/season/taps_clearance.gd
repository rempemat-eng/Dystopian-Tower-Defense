extends SceneTree
## Move the four real pump-train pins and the two hose trucks right through
## the dispensing court. The paving is flush. Check stone, iron and posts.
const Taps=preload("res://src/regional/taps/register.gd")
const Head=preload("res://src/regional/return/fleet/mainhead.gd")
const Hose=preload("res://src/regional/return/fleet/manifold.gd")
var checks:=0
var least:=INF
var where:=""
var faults:={}
var fixed:=[]
var berths:=[]

func perimeter(root_part:Node3D)->PackedVector2Array:
	var pts:=PackedVector2Array()
	for layer:MeshInstance3D in root_part.find_children("*","MeshInstance3D",true,false):
		if not layer.mesh or layer.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:continue
		var t:=layer.transform
		var parent:Node3D=layer
		var show:=true
		while parent!=root_part:
			if not parent.visible:
				show=false
				break
			parent=parent.get_parent_node_3d()
			if parent!=root_part:t=parent.transform*t
		if not show:continue
		var source:PackedVector3Array=layer.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for v:Vector3 in t*source:pts.append(Vector2(v.x,v.z))
	assert(not pts.is_empty())
	return Geometry2D.convex_hull(pts)

func sweep(piece:String,hull:PackedVector2Array,p:Vector2,axis:Vector2):
	var polygon:=Transform2D(axis,Vector2(-axis.y,axis.x),p)*hull
	checks+=1
	for target in fixed:
		if target[0]=="forecourt":continue
		var offset:Vector2=(p-target[1]).abs()-target[2]
		if maxf(offset.x,offset.y)>2.41:continue
		var gap:=INF
		for v in polygon:
			var d:Vector2=(v-target[1]).abs()-target[2]
			gap=minf(gap,maxf(d.x,d.y))
		if gap<least:
			least=gap
			where="%s at %s near %s"%[piece,p,target[0]]
		if gap<=.01:faults[piece+" in "+target[0]]=p
	for post in berths:
		if post.distance_squared_to(p)>7.6:continue
		for i in polygon.size()-1:
			var close:=Geometry2D.get_closest_point_to_segment(post,polygon[i],polygon[i+1])
			var gap:float=post.distance_to(close)-.913
			if gap<least:
				least=gap
				where="%s at %s vs post %s"%[piece,p,post]
			if gap<.005:faults[piece+" in post "+str(post)]=p

func _initialize():
	var g=Taps.make()
	berths=g.map.sites
	fixed=g.map.SCENERY
	var head:=Head.new()
	var rig:=Hose.new()
	var company=g._make_enemy(g.convoy.w,500,0)
	head.run(company,g.map)
	var shapes:=[]
	for part in head.trailers:shapes.append(perimeter(part))
	var cab:=perimeter(rig)
	for stage in 3:
		company.stage=stage
		for i in 420:
			company.distance=lerpf(.001,g.map.distances.back()-.002,i/419.)
			g._position(company)
			for j in 3-stage:
				var a:Vector2=company.pins[j]
				var b:Vector2=company.pins[j+1]
				sweep("Module %d"%j,shapes[j],(a+b)*.5,b.direction_to(a))
	for grade in 2:
		var truck=g._make_enemy(g.convoy.m,200,grade)
		var line:Array=g.map.lengths(grade)
		for i in 405:
			truck.distance=lerpf(line.front()+.001,line.back()-.001,i/404.)
			g._position(truck)
			sweep("Hose truck",cab,Vector2(truck.x,truck.z),Vector2.from_angle(truck.angle))
	head.free()
	rig.free()
	print("Tap street | %d poses | %.3f minimum at %s"%[checks,least,where])
	if faults:push_error("Taps clearance: ",faults)
	quit(int(not faults.is_empty()))
