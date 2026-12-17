extends SceneTree
## The angle used for a portrait changes its framing. Measure actual vertices
## on the road axes before the camera is allowed to centre or crop a subject.
const Stock=preload("res://src/regional/line/portrait_stock.gd")
const Cards=preload("res://src/regional/line/field_cards.gd")
const TRIALS=["shutter","lineboat","clearing","manifold","salvage","ballast","cornice","mainhead"]
var lines:=PackedStringArray(["ID,Vehicle,Length,Beam,Height,Footprint"])
var sizes:={}
var failed:=false

func _initialize():
	call_deferred("measure")

func inspect(body:Node3D,key:String,title:String):
	var lo:=Vector3.INF
	var hi:=-Vector3.INF
	for part:MeshInstance3D in body.find_children("*","MeshInstance3D",true,false):
		if not part.mesh or not part.is_visible_in_tree() or String(part.name).to_lower() in ["shadow","contact","underside","stackheat","flash"]:continue
		var placement:=part.global_transform
		for surface in part.mesh.get_surface_count():
			if part.mesh is ImmediateMesh:continue
			var vertices:PackedVector3Array=part.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]
			for v in vertices:
				var world:=placement*v
				lo=lo.min(world)
				hi=hi.max(world)
	var span:=hi-lo
	if not span.is_finite() or span.x<=0. or span.z<=0.:
		failed=true
		push_error("No parked geometry for "+key)
	sizes[key]=span
	lines.append("%s,%s,%.3f,%.3f,%.3f,%.3f"%[key,title,span.x,span.z,span.y,span.x*span.z])
	body.free()

func measure():
	var stock:=Stock.new()
	for tag:String in Cards.CARDS:
		if not tag.begins_with("v:"):continue
		var key:=tag.substr(2)
		var unit:=stock.rolling(key)
		root.add_child(unit)
		inspect(unit,key,Cards.CARDS[tag][0])
	for key in TRIALS:
		var model=load("res://test/concepts/"+key+".gd")
		var info:Dictionary=model.get_script_constant_map()
		var unit=model.new(-1)
		unit.set_meta("action",false)
		root.add_child(unit)
		unit.pose(info.get("STILL",0.),info.get("TARGET",Vector3(info.get("REACH",2.5),.52,0.)))
		inspect(unit,key,info.TITLE)
	if sizes.size()!=38:
		push_error("Expected 30 current vehicles and 8 studies.")
		failed=true
	for line in lines:print(line)
	var head:Vector3=sizes.mainhead
	for key in sizes:
		if key=="mainhead":continue
		var other:Vector3=sizes[key]
		if head.x<=other.x or head.x*head.z<=other.x*other.z:
			push_error("Check overall length and plan area against "+key)
			failed=true
	if OS.get_cmdline_user_args().size()==1 and not failed:
		var log=FileAccess.open(OS.get_cmdline_user_args()[0],FileAccess.WRITE)
		log.store_string("\n".join(lines)+"\n")
		log.close()
	quit(int(failed))
