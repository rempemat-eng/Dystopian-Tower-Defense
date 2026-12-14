extends SceneTree
## Final indexing and compression for tools/bake_shed.py.

func _initialize():
	var path:=OS.get_cmdline_user_args()[0]
	var data:=FileAccess.get_file_as_bytes(path).to_float32_array()
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(0,data.size(),9):
		st.set_normal(Vector3(data[i+3],data[i+4],data[i+5]))
		st.set_color(Color(data[i+6],data[i+7],data[i+8]))
		st.add_vertex(Vector3(data[i],data[i+1],data[i+2]))
	st.index()
	var model:=st.commit()
	print("MAIN 06  ",model.surface_get_array_len(0)," vertices, ",model.surface_get_array_index_len(0)/3," triangles")
	quit(ResourceSaver.save(model,"res://art/main_06.res",ResourceSaver.FLAG_COMPRESS))
