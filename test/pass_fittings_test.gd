extends SceneTree
# Test real mesh edges against the opposite assembly. Ignore designed
# connections only inside their actual joint envelope in machine space.
const Works=preload("res://src/pass_works.gd")
const Frame=preload("res://src/scenery.gd")
const Flag=preload("res://src/mainline.gd")
const Map=preload("res://src/map.gd")
const Receiving=preload("res://src/receiving.gd")
var checks:=0
var failed:=0

func _initialize():call_deferred("run")

func check(ok:bool,note:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(note)

func triangles(data:PackedVector3Array)->TriangleMesh:
	var mesh:=TriangleMesh.new()
	mesh.create_from_faces(data)
	return mesh

func joint(id:String,p:Vector3)->bool:
	match id:
		"Beam":return Vector2(p.x,p.y-Works.PIVOT.y).length()<.116
		"Crank":return Vector2(p.x-Works.AXLE.x,p.y-Works.AXLE.y).length()<.093
		"Rotor":return Vector2(p.x,p.y-Works.WIND_HUB.y).length()<.067
		"Bridle":return Vector2(p.x-Works.CABLE_X,p.z).length()<.041 and p.y<1.19
	return false

func obstruction(data:PackedVector3Array,surface:TriangleMesh,id:String)->Vector3:
	for i in range(0,data.size(),3):
		for j in 3:
			var a:=data[i+j]
			var b:=data[i+(j+1)%3]
			if a==b:continue
			var hit=surface.intersect_segment(a,b)
			if hit and not joint(id,hit.position):return hit.position
	return Vector3.INF

func sweep(kind:String,fixed_name:String):
	var machine:=Works.new().build(kind)
	var base:=machine.get_node(fixed_name) as MeshInstance3D
	var fixed:=triangles(base.mesh.get_faces())
	for sample in 48:
		var theta:=sample*TAU/48.
		if kind=="pump":Works.stroke(machine.get_node("Beam"),theta)
		else:machine.get_node("Rotor").rotation.z=theta
		for moving:MeshInstance3D in machine.get_children():
			if moving==base:continue
			var hit:=obstruction(moving.transform*moving.mesh.get_faces(),fixed,String(moving.name))
			check(hit==Vector3.INF,"%s obstructed at pose %d at %s"%[moving.name,sample,hit])
	machine.free()

func run():
	sweep("pump","Wellhead")
	sweep("mill","WindPump")
	print("Pass fittings: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)
