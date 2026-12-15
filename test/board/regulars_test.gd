extends SceneTree
## godot --headless -s test/board/regulars_test.gd
## Exercise each modified work rig in motion, independent of the proof
## photographer. A pose must never slip back to a stock cached surface.
const Kit:=preload("res://test/board/regulars.gd")
const Rigs:=preload("res://src/rigs.gd")
var fleet:=Rigs.Fleet.new()
var exchange:=Rigs.Exchange.new()
var quarry:=Rigs.Kiln.new()
var coast:=Rigs.Final.new(exchange)
var cache:={}

func spawn(key:String)->Node3D:
	if key=="tipper":return quarry.tipper()
	if key=="flatbed":return exchange.flatbed()
	if key=="tender":return coast.make("tender")
	if key=="buggy":
		var truck:=Rigs.Buggy.new()
		truck.setup(cache)
		return truck
	return fleet.make(key)

var checks:=0
var failed:=0

func check(ok:bool,where:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(where)

func fingerprint(mesh:Mesh)->int:
	var data:=mesh.surface_get_arrays(0)
	return hash([data[Mesh.ARRAY_VERTEX],data[Mesh.ARRAY_COLOR],data[Mesh.ARRAY_INDEX]])

func _initialize():
	quit(1)
	var count:=0
	for key:String in Kit.ENTRIES:
		var shapes:=[]
		var donor:=spawn(key)
		var original:Mesh=donor.get_node("Paint").mesh
		var before:=fingerprint(original)
		var old_vertices:=original.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size() as int
		for job in 3:
			count+=1
			var model:=spawn(key)
			var body:MeshInstance3D=model.get_node("Paint")
			var title:String=Kit.ENTRIES[key][2][job]
			var parts:=model.find_children("*","MeshInstance3D",true,false)
			Kit.fit(key,job,model)
			check(parts==model.find_children("*","MeshInstance3D",true,false),title+" does not add a draw call")
			check(body.mesh.get_surface_count()==1,title+" shared paint")
			check(fingerprint(original)==before,title+" changed a cached donor")
			var data:=body.mesh.surface_get_arrays(0)
			var digest:=hash(data[Mesh.ARRAY_VERTEX])
			check(not digest in shapes,title+" lacks distinct geometry")
			shapes.append(digest)
			var vc:int=data[Mesh.ARRAY_VERTEX].size()
			check(vc>old_vertices and vc<old_vertices+5000,title+" additions "+str(vc-old_vertices))
			var box:=body.mesh.get_aabb()
			check(box.is_finite() and box.position.y>-.05 and box.end.y<1.22,title+" vertical clearance "+str(box))
			check(box.position.x> -1.081 and box.end.x<1.106,title+" overhang "+str(box))
			if model is Rigs.Fleet.Drive:
				var issued:=model as Rigs.Fleet.Drive
				for step in Rigs.Fleet.STEPS:
					issued.advance(step*TAU/Rigs.Fleet.STEPS*issued.radius,step*TAU/Rigs.Fleet.STEPS/12.9)
					# Indexed boring-head poses can have different vertex counts.
					# Compare the added tail against that pose's actual donor.
					var original_pose:Mesh=donor.frames[step]
					var first:int=original_pose.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size()
					var points:PackedVector3Array=issued.paint.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
					check(issued.pose==step and points.slice(first)==data[Mesh.ARRAY_VERTEX].slice(old_vertices),title+" lost its kit on pose "+str(step))
			elif key=="buggy":
				model.advance(1.,.7,.1)
				check(model.brake.visible and model.brake.rotation.z>-.1,title+" tailboard")
			elif key=="flatbed":
				model.advance(2.,true,.4,.5)
				check(model.ramp.rotation.z>.6 and model.beacon.visible,title+" load slide")
			elif key=="tipper":
				model.advance(1.,.6)
				check(model.bed.rotation.z>.1 and model.gate.rotation.z<0,title+" chalk gate")
			elif key=="tender":
				model.advance({"afloat":true},1.,.5)
				check(model.floats[0].position.z>.6 and model.running.position.y>.16,title+" pontoons")
			print(title," +",vc-old_vertices," vertices")
			model.free()
		donor.free()
	check(count==27,"All 27 issued")
	print("Regular vehicles: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)
