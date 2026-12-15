extends SceneTree
## Workshop source only. Reject a malformed cast before starting Blender.
func _initialize():
	quit(1)
	var args:=OS.get_cmdline_user_args()
	if args.size()<2:return
	for job in args.slice(1):
		for region in ["coast","snow"]:
			var model=load("res://test/frontier/regions/"+job+".gd").new()
			model.winter=region=="snow"
			model.build()
			var p=model.p
			var size:int=p.verts.size()
			if size<3000 or size%3 or size!=p.normals.size() or size!=p.colors.size():return
			var bounds:=AABB(p.verts[0],Vector3.ZERO)
			for i in size:
				var v:Vector3=p.verts[i]
				if not v.is_finite() or not is_equal_approx(p.normals[i].length(),1.):
					push_error("Degenerate face at "+job+region+str(i));return
				bounds=bounds.expand(v)
			var id:String=job+"-"+region
			var file:=FileAccess.open(args[0].path_join(id+".raw"),FileAccess.WRITE)
			if not file:return
			for stream in [p.verts,p.normals,p.colors]:file.store_buffer(stream.to_byte_array())
			file.close()
			print(id," triangles ",size/3," bounds ",bounds)
	quit(0)
