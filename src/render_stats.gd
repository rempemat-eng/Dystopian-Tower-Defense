extends RefCounted
## Read after frame_post_draw. Do the mesh census outside the measured interval.
static func sample(port:SubViewport)->Dictionary:
	var r:={
		"calls":int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		"objects":int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)),
		"primitives":int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)),
		"video":int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)),
		"sun_count":0,"atlas":0,"particle_slots":0
	}
	for node in port.find_children("*","Light3D",true,false):
		if node.is_visible_in_tree() and node.shadow_enabled:
			r.sun_count+=1
			if node is DirectionalLight3D:
				r.atlas=ProjectSettings.get_setting_with_override("rendering/lights_and_shadows/directional_shadow/size")
	for cls in ["GPUParticles3D","CPUParticles3D","GPUParticles2D","CPUParticles2D"]:
		for node in port.find_children("*",cls,true,false):
			if node.is_visible_in_tree() and node.emitting:r.particle_slots+=node.amount
	for view in [Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_TYPE_SHADOW]:
		var prefix:="visible_" if view==Viewport.RENDER_INFO_TYPE_VISIBLE else "shadow_"
		r[prefix+"calls"]=port.get_render_info(view,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)
		r[prefix+"tri"]=port.get_render_info(view,Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME)
	return r

static func census(port,g,tier:int):
	var r:=sample(port)
	r.map=g.map.id
	r.tier=tier
	r.actors=g.enemies.size()
	r.posts=g.towers.size()
	var totals:={}
	var cam:Camera3D=port.stage_camera
	var planes:=cam.get_frustum()
	for obj in port.find_children("*","MeshInstance3D",true,false):
		var mesh:=obj.mesh as ArrayMesh
		if not mesh or not obj.is_visible_in_tree() or obj.get_viewport()!=port:continue
		var box:AABB=obj.global_transform*obj.get_aabb()
		var outside:=false
		for plane in planes:
			if plane.is_point_over(box.get_support(-plane.normal)):
				outside=true
				break
		if outside:continue
		var category:="Environment"
		if port.world.is_ancestor_of(obj):category="Traffic and posts"
		if port.scenery and port.scenery.is_ancestor_of(obj):category="Plant and ground"
		var label:=mesh.resource_name
		if label.is_empty():label=mesh.resource_path.get_file()
		if label.is_empty():label=obj.get_parent().name
		var k:String=category+" "+label.split("@")[0]
		for i in mesh.get_surface_count():
			if mesh.surface_get_primitive_type(i)!=Mesh.PRIMITIVE_TRIANGLES:continue
			var n:=maxi(mesh.surface_get_array_len(i),mesh.surface_get_array_index_len(i))
			totals[k]=totals.get(k,0)+floori(n/3.)
	var keys:=totals.keys()
	keys.sort_custom(func(a,b):return totals[a]>totals[b])
	r.meshes={}
	for k in keys.slice(0,8):r.meshes[k]=totals[k]
	print("STAT ",JSON.stringify(r))
