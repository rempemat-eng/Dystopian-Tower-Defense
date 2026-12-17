extends SceneTree
## Export the actual deformed hierarchy from the cycle player. No stand-in
## capsules. Store the rigid surfaces only once per revision, then poses.
const Bench=preload("res://test/frontier/line/cycle_review.gd")
const Hands=preload("res://src/shift_hands.gd")
func _initialize():call_deferred("run")
func run():
	var args:=OS.get_cmdline_user_args()
	var stream:=FileAccess.open(args[0],FileAccess.WRITE)
	for key in Bench.R.WATCH:
		if args.size()>1 and not key in args:continue
		for model in [[-1,1],[0,2],[1,2],[0,3],[1,3]]:
			var option:int=model[0]
			var frame:=Bench.Stand.new()
			root.add_child(frame)
			frame.arrange(key,option,model[1])
			# The highest stage on this carriage includes earlier stock.
			frame.t.stage=[0,3,5,6][model[1]]
			frame.advance(0)
			var parts:=[]
			var people:=[]
			for p in frame.body.find_children("*","Node3D",true,false):
				if p is Hands and p.worker:people.append(p.worker)
			for mesh:MeshInstance3D in frame.body.find_children("*","MeshInstance3D",true,false):
				if mesh.mesh==null or mesh.name in ["Shadow","Contact","Underside","Flash"]:continue
				var owner:=0
				for index in people.size():
					if people[index].is_ancestor_of(mesh):owner=index+1
				var label:=str(mesh.get_meta("component",mesh.name))
				var held:=label.begins_with("Carry_") or label in ["Lever","CrankStand"]
				parts.append([mesh,owner,held])
			stream.store_pascal_string(key+"/"+str(option)+"/"+str(model[1]))
			stream.store_32(parts.size())
			var length:=Bench.STRIKE+ceili(frame.period*Bench.RATE)+12
			stream.store_32(length)
			for part in parts:
				var node:MeshInstance3D=part[0]
				stream.store_pascal_string(str(node.get_meta("component",node.name)))
				stream.store_32(-part[1] if part[2] else part[1])
				var raw:PackedVector3Array=node.mesh.get_faces()
				stream.store_32(raw.size()/3)
				stream.store_buffer(raw.to_byte_array())
			for tick in length:
				if tick:frame.advance(tick)
				var base:Transform3D=frame.body.global_transform.affine_inverse()
				for part in parts:
					var node:MeshInstance3D=part[0]
					stream.store_32(int(node.is_visible_in_tree()))
					var t:Transform3D=base*node.global_transform
					stream.store_buffer(PackedVector3Array([t.basis.x,t.basis.y,t.basis.z,t.origin]).to_byte_array())
			frame.free()
	stream.store_32(0)
	stream.close()
	quit()
