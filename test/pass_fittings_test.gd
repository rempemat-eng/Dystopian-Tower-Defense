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
	if id.begins_with("service/") and p.y<.14:return true
	match id:
		"tap":return AABB(Vector3(-22.25,.245,4.58),Vector3(.14,.18,.24)).has_point(p)
		"service/receiving":return p.distance_to(Vector3(-22.128,.326,6.488))<.171
		"service/depot":return p.distance_to(Vector3(-21.126,.974,5.55))<.064 or p.distance_to(Vector3(-21.07,.204,5.55))<.021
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


# Record the plinth dimensions straight from the kiln builder, checking
# the whole closest edge of each support against the insulated vessel.
class Kiln extends Frame:
	var supports:Array[Rect2]=[]
	func _box(c:Color,pos:Vector3,size:Vector3,turn:=Vector3.ZERO,bevel:=.04)->void:
		if c in [WOOD,STEEL]:
			var span:=Vector2(size.x,size.z)
			supports.append(Rect2(Vector2(pos.x,pos.z)-span*.5,span))
		super(c,pos,size,turn,bevel)

func clearance():
	var kiln:=Kiln.new()
	kiln.make("boiler")
	check(kiln.supports.size()>=2,"Kiln plinths exercised")
	for rect:Rect2 in kiln.supports:
		var centre:=Vector2(-.18,.28)
		check(centre.distance_to(centre.clamp(rect.position,rect.end))>.64,"Flue support inside vat %s"%rect)
	kiln.free()

func faces(n:Node3D)->PackedVector3Array:
	var pts:=PackedVector3Array()
	var children=n.find_children("*","MeshInstance3D",true,false)
	if n is MeshInstance3D:children.append(n)
	for piece:MeshInstance3D in children:
		if piece.mesh:pts.append_array(piece.global_transform*piece.mesh.get_faces())
	return pts

# Test the working space in front of the rungs and the step through the
# handrail. A sign can miss the steel but still make a ladder unusable.
func ladder(bay:TriangleMesh,meter:TriangleMesh):
	var out:=(Vector3.BACK-Vector3.RIGHT).normalized()
	var along:=(Vector3.BACK+Vector3.RIGHT).normalized()
	var tank:=Vector3(-23.232,0.,4.703)
	for i in 9:
		var step:=tank+Vector3.UP*(.114+(i+.44)*1.774/9.)
		var rung=bay.intersect_segment(step+out*1.302,step+out*1.183)
		check(rung!=null,"Missing rung at %s"%step)
	for i in 21:
		for j in 7:
			var p:=tank+along*((j-3)*.094)+Vector3.UP*(.176+.095*i)
			for shape:TriangleMesh in [bay,meter]:
				var hit=shape.intersect_segment(p+out*1.289,p+out*1.984)
				check(not hit,"Reservoir ladder approach at %s"%p)
	for i in 5:
		for j in 5:
			var p:=tank+along*((j-2)*.079)+Vector3.UP*(1.558+.081*i)
			check(not bay.intersect_segment(p+out*1.33,p+out*1.013),"Guard over landing at %s"%p)

# Compare both ways. A thin rail can pierce a large wall without crossing
# a single edge of the wall's mesh. The depot tap is the sole shared pipe.
func yards():
	var map:=Map.new()
	var terrain:=preload("res://src/terrain.gd").new()
	root.add_child(terrain)
	var ground:=triangles(terrain.fixed_surface.mesh.get_faces())
	var pieces:=[]
	for i in map.SCENERY.size()+1:
		var n:Node3D
		var kind:String
		if i==map.SCENERY.size():
			n=Receiving.new(map,"water")
			root.add_child(n)
			kind="receiving"
		else:
			var row:Array=map.SCENERY[i]
			kind=row[0]
			match kind:
				"flag":n=Flag.spawn(kind,root)
				"mill","pump","depot":
					n=Works.new().build(kind)
					root.add_child(n)
				_:
					n=Frame.new()
					n.make(kind,row[1].x)
					root.add_child(n)
			n.position=Vector3(row[1].x,0.,row[1].y)
			n.rotation.y=row[3]
		var data:=faces(n)
		n.free()
		check(not data.is_empty(),"No mesh for "+kind)
		if data.is_empty():continue
		var bounds:=AABB(data[0],Vector3.ZERO)
		for p in data:bounds=bounds.expand(p)
		if kind in ["depot","yard","wreck","boiler","receiving"]:
			var hit:=obstruction(data,ground,"service/"+kind)
			check(hit==Vector3.INF,"%s pierced by static dressing at %s"%[kind,hit])
		var surface:=triangles(data)
		for other in pieces:
			var connection:bool=kind=="receiving" and other.kind=="depot"
			if connection:ladder(other.surface,surface)
			if not bounds.intersects(other.bounds):continue
			var key:="tap" if connection else ""
			var hit:=obstruction(data,other.surface,key)
			if hit==Vector3.INF:hit=obstruction(other.data,surface,key)
			check(hit==Vector3.INF,"%s crossed %s at %s"%[kind,other.kind,hit])
		pieces.append({"kind":kind,"surface":surface,"data":data,"bounds":bounds})
	terrain.free()

func run():
	clearance()
	yards()
	sweep("pump","Wellhead")
	sweep("mill","WindPump")
	print("Pass fittings: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)
