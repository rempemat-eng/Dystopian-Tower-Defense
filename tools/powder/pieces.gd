extends SceneTree
const Vehicle=preload("res://src/line_vehicle.gd")
const Issue=preload("res://src/regional/regions/issue.gd")
func _initialize():
	for code in ["bike","hauler","scrapper","buggy"]:
		var v:=Vehicle.new(code,0)
		if code!="buggy":assert(Issue.fit(v,"snow"))
		var joints=[v.bed.paint]+v.bed.joints
		print(code," ",v.unit," ",joints.size())
		for i in joints.size():
			var n=joints[i]
			var f:=FileAccess.open("res://casts/%s_%02d.geom"%[code,i],FileAccess.WRITE)
			var mesh:Mesh=n.mesh
			assert(mesh.get_surface_count()==1)
			var a=mesh.surface_get_arrays(0)
			var points:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
			f.store_32(points.size())
			f.store_buffer(points.to_byte_array())
			if a[Mesh.ARRAY_INDEX]!=null:f.store_buffer(a[Mesh.ARRAY_INDEX].to_byte_array())
			print(" ",i," ",n.kind if i else "body"," ",points.size()," ",n.visible)
		v.free()
	quit()
