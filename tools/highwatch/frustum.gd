extends SceneTree
## Offline attribution only. Never profile with mesh inspection enabled.
## Follow the same High orders as paired.gd at a fixed tenth of a second.
const Compare=preload("res://tools/highwatch/paired.gd")

func _initialize():
	var task:=Tracker.new()
	root.add_child.call_deferred(task)
	task.run.call_deferred()

class Tracker extends Compare.Paired:
	var history:={}
	var ids:={}
	var seen:={}
	var names:={}
	var stop_wave:=0
	const TICK:=.1

	func render_approach(_wave:int,_tick:int)->bool:return false

	func intact()->bool:
		return rig.size==Vector2i(1920,1080) and rig.sun.shadow_enabled and rig.msaa_3d==Viewport.MSAA_4X and is_equal_approx(lens.zoom,1.65) and is_equal_approx(Map.pitch,Map.PITCH)

	func run():
		tree=get_tree()
		window=tree.root
		var args:=OS.get_cmdline_user_args()
		if args.size()!=1 or args[0] not in Field:return stop("Expected a single M3 site ID.")
		site=args[0]
		field=true
		east=true
		gate=load("res://test/season/gate.gd")
		if not gate:return stop("Run in the mounted survey tree.")
		tree.set_script(gate._file(site,"play"))
		tree._boot()
		app=tree
		app.live=false
		app.prefs.shadows=true
		app.prefs.auto_graphics=false
		app.quality.configure(2,false)
		app._apply_preset()
		app.cursor=Vector2(-999.,-999.)
		rig=app.rigs
		rig.size=Vector2i(1920,1080)
		panel=app.board
		lens=app.lens
		lens.tilt(0,true)
		lock(Vector2.ZERO)
		g=app.g
		stop_wave=g.waves.size()
		shot={"wave":ceili(stop_wave*.5),"start":241,"centre":Vector2.ZERO}
		if not await seek():return stop("Midpoint not reached")
		if not await track("midpoint",241,80):return stop("Midpoint shorter than eight seconds")
		var i:=live_controls+80
		while g.phase=="wave" and i<2200:
			act(pilot,g,i)
			g.step(TICK)
			g.events.clear()
			app.elapsed+=TICK
			i+=1
		# Include the real opening and all arrivals in the last wave.
		shot.wave=stop_wave
		shot.start=0
		if not await seek():return stop("Finale not reached at %s %d %s"%[g.phase,g.wave,pilot.failure])
		await track("finale",0,241)
		if not await track("final window",241,80):return stop("Final window shorter than eight seconds")
		await track("last traffic",321,1800)
		if g.phase!="won" or pilot.failure:return stop("Finale incomplete")
		for name in ids:
			print("SHADER ",name," ",ids[name].size())
		print("CLOSED ",site," ",stop_wave," ",g.water)
		tree.quit()

	func track(scope:String,n:int,count:int)->bool:
		seen.clear()
		print("SCAN ",scope," ",shot.wave," ",n*.1)
		for t in count:
			if g.phase!="wave":return false
			observe(t)
			act(pilot,g,n+t)
			advance_scene(TICK)
			await tree.process_frame
		return true

	func observe(t:int):
		var faces: Array[Plane]=rig.stage_camera.get_frustum()
		for part in rig.world.find_children("*","GeometryInstance3D",true,false):
			if not part.is_visible_in_tree():continue
			var mesh:Mesh
			if part is MeshInstance3D:mesh=part.mesh
			elif part is MultiMeshInstance3D and part.multimesh and part.multimesh.visible_instance_count!=0:mesh=part.multimesh.mesh
			if not mesh or not mesh.get_surface_count():continue
			var box:AABB=part.global_transform*part.get_aabb()
			var inside:=true
			for face in faces:
				if face.distance_to(box.get_center())>.5*box.size.dot(face.normal.abs())+part.extra_cull_margin:
					inside=false
					break
			if not inside:continue
			for material in [part.material_override if part.material_override else mesh.surface_get_material(0),part.material_overlay]:
				if not material:continue
				var name_:=label(material)
				var format:=str(mesh.surface_get_format(0)&0xffff) if mesh is ArrayMesh else mesh.get_class()
				var uid:="%s %s %s %d"%[name_,format,part.get_class(),part.cast_shadow]
				if seen.has(uid):continue
				seen[uid]=true
				var owner:=str(part.name)
				if owner.begins_with("@"):owner=str(part.get_parent().name)
				print("NEW ",JSON.stringify([t,uid,owner,not history.has(uid)]))
				history[uid]=true

	func label(material:Material)->String:
		if material is ShaderMaterial and material.shader:
			var id_:int=material.shader.get_instance_id()
			if not names.has(id_):
				var title:String=material.shader.resource_path.get_file()
				if title.is_empty():title="runtime#"+str(material.shader.code.hash())
				names[id_]=title
				if not ids.has(title):ids[title]={}
				ids[title][id_]=true
			return names[id_]
		if material is BaseMaterial3D:
			return "std-%d/%d/%d/%d"%[material.shading_mode,material.transparency,material.cull_mode,int(material.vertex_color_use_as_albedo)]
		return material.get_class()
