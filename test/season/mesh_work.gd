extends RefCounted
## Diagnostic variant only. Preserve every vertex attribute for the colour pass.
## For an opaque fixed caster only positions enter the directional depth map.
## No simplification, lower shadow resolution, distance swaps or altered scale.
var swaps:=[]
var submitted:=0
var colour_vertices:=0
var shadow_vertices:=0
var load_ms:=0.

func _surface(data:Array)->ArrayMesh:
	var work:=SurfaceTool.new()
	work.create_from_arrays(data)
	work.index()
	return work.commit()

func prepare(road:Node3D)->void:
	var began:=Time.get_ticks_usec()
	for part:MeshInstance3D in road.find_children("*","MeshInstance3D",true,false):
		if not part.mesh is ArrayMesh or not part.material_override is ShaderMaterial:continue
		var source:ArrayMesh=part.mesh
		if source.get_surface_count()!=1 or source.shadow_mesh:continue
		if source.surface_get_array_len(0)<6000 or source.surface_get_array_index_len(0)>0:continue
		if source.surface_get_primitive_type(0)!=Mesh.PRIMITIVE_TRIANGLES:continue
		if part.material_override.shader!=preload("res://src/traffic_paint.gdshader"):continue
		if not part.material_override.get_shader_parameter("site"):continue
		var data:=source.surface_get_arrays(0)
		# Keep opaque batches only. Skip rigs, transparent effects, colour
		# cutouts, moving joints and all surfaces with custom channel data.
		var standard:=true
		for i in data.size():
			if data[i]!=null and i not in [Mesh.ARRAY_VERTEX,Mesh.ARRAY_NORMAL,Mesh.ARRAY_COLOR]:
				standard=false
		if not standard:continue
		var compact:=_surface(data)
		var depth:=[]
		depth.resize(Mesh.ARRAY_MAX)
		depth[Mesh.ARRAY_VERTEX]=data[Mesh.ARRAY_VERTEX]
		var shadow:=_surface(depth)
		var n:=source.surface_get_array_len(0)
		if compact.surface_get_array_index_len(0)!=n or shadow.surface_get_array_index_len(0)!=n:continue
		compact.shadow_mesh=shadow
		compact.resource_name=source.resource_name
		swaps.append([part,source,compact])
		submitted+=n
		colour_vertices+=compact.surface_get_array_len(0)
		shadow_vertices+=shadow.surface_get_array_len(0)
	load_ms=(Time.get_ticks_usec()-began)*.001

func use_indexed(on:bool):
	for row in swaps:row[0].mesh=row[2 if on else 1]
