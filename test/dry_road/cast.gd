extends SceneTree
## Triangles in full-size metres. Keep every seam for independent cavity shading.
func _initialize():
	var args:=OS.get_cmdline_user_args()
	quit(1)
	for id in args.slice(1):
		var model=load("res://test/dry_road/"+id+".gd").new()
		model.build()
		var p=model.p
		var n:int=p.verts.size()
		if n<3000 or p.normals.size()!=n or p.colors.size()!=n:return
		var data:=FileAccess.open(args[0].path_join(id+".raw"),FileAccess.WRITE)
		for a in [p.verts,p.normals,p.colors]:data.store_buffer(a.to_byte_array())
		data.close()
		print(id," ",n/3)
	quit(0)
