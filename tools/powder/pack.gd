extends SceneTree
func _initialize():
	var r:=Resource.new()
	for code in ["bike","hauler","scrapper","buggy"]:
		var f:=FileAccess.open("res://casts/"+code+".cast",FileAccess.READ)
		var n:=f.get_32()
		var rows:=f.get_buffer(n*16).to_float32_array()
		var indices:=f.get_buffer(f.get_length()-f.get_position()).to_int32_array()
		var pos:=PackedVector3Array()
		var groups:=PackedVector2Array()
		for k in n:
			pos.append(Vector3(rows[4*k],rows[4*k+1],rows[4*k+2]))
			groups.append(Vector2(rows[4*k+3],0))
		var m:=ArrayMesh.new()
		var a:=[]
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX]=pos
		a[Mesh.ARRAY_TEX_UV]=groups
		a[Mesh.ARRAY_INDEX]=indices
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
		r.set_meta(code,m)
	assert(ResourceSaver.save(r,"res://src/regional/gallery/powder_casts.res",ResourceSaver.FLAG_COMPRESS)==OK)
	quit()
