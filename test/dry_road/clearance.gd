extends SceneTree
## Extract physical geometry and game poses for the offline clearance study.
const Game:=preload("res://src/game.gd")
const Rigs:=preload("res://src/rigs.gd")
const Study:=preload("res://test/dry_road/road.gd")
const Queue:=preload("res://src/grade_traffic.gd")
const Rail:=preload("res://src/rules/rail.gd")
const JOBS:={"runner":"b","breaker":"r","picker":"s","auger":"c","bowser":"h","chief":""}

func _initialize():
	call_deferred("_run")

func _run():
	var directory:=OS.get_cmdline_user_args()[0]
	var specs:={}
	var sites:=[]
	var base:=Game.new()
	for job in JOBS:
		var model=load("res://test/dry_road/"+job+".gd").new()
		model.build()
		var out:=FileAccess.open(directory.path_join(job+".bin"),FileAccess.WRITE)
		out.store_buffer(model.p.verts.to_byte_array())
		out.close()
		# The Road boss has no live traffic slot. Reserve 1.80 m in the study.
		var slot:float=base.convoy[JOBS[job]].length if JOBS[job] else 1.80
		specs[job]=[Study.LENGTHS[job], Game._gap({"length":slot},{"length":slot})]
	var scene:=Rigs.new()
	root.add_child(scene)
	for stop in 3:
		var g:=Game.new(stop)
		scene.sync(g,0.)
		var m:=g.map
		var routes:=[]
		for grade in (2 if m.merge>0. else 1):
			var e:={"type":"bike","distance":0.,"segment":0,"grade":grade,"weave":0.}
			var lengths:=m.lengths(grade)
			var poses:=[]
			for i in range(1,lengths.size()):
				var steps:=ceili((lengths[i]-lengths[i-1])/.04)
				# Both incoming and outgoing tangent at each polyline joint.
				for j in steps+1:
					e.distance=lerpf(lengths[i-1],lengths[i],clampf(float(j)/steps,.0001,.9999))
					g._position(e)
					var lane:=m.shoulder
					if m.merge>0. and e.distance<=m.merge+Queue.SCALE_EXIT:
						# Allow two metres for a rider to fold in at the throat.
						lane*=1.-clampf((e.distance-m.merge+Queue.THROAT)/2.,0.,1.)
					poses.append([e.x,e.z,e.angle,lane,e.distance])
			routes.append(poses)
		sites.append([m.id,routes])
		var site:Node3D=scene.scenery if stop else scene.pass_world
		var out:=FileAccess.open(directory.path_join(m.id+".bin"),FileAccess.WRITE)
		var inverse:=scene.world.global_transform.affine_inverse()
		for node:MeshInstance3D in site.find_children("*","MeshInstance3D",true,false):
			if not node.visible or not node.mesh:continue
			if node.name in [&"Sweep",&"CrossRain",&"FurnaceLight",&"OreTrain"]:continue
			for surface in node.mesh.get_surface_count():
				var data:=node.mesh.surface_get_arrays(surface)
				var verts:PackedVector3Array=(inverse*node.global_transform)*data[Mesh.ARRAY_VERTEX]
				if data[Mesh.ARRAY_INDEX]!=null:
					var indexed:=PackedVector3Array()
					for index in data[Mesh.ARRAY_INDEX]:indexed.append(verts[index])
					verts=indexed
				assert(verts.size()%3==0)
				out.store_buffer(verts.to_byte_array())
		out.close()
	scene.free()
	var manifest:=FileAccess.open(directory.path_join("study.json"),FileAccess.WRITE)
	manifest.store_string(JSON.stringify([specs,sites,Rail.LINE-Rail.GATE_OFFSET]))
	manifest.close()
	quit()
