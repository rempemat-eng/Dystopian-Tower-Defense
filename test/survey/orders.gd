extends "res://test/grid_capture.gd"
## A controlled encounter on the real approach. No changes to speed, health,
## reach, cadence, damage or chosen target. Only the dispatch is supplied here.
func issue_line(g,_short:=false):
	if not Commission.Crews.apply(g,["repeater","comb","mortar","winch","nest"]):error("Roster")

func play(_target:Dictionary)->Dictionary:
	app.profile.set_lesson_complete(0)
	return {"map":"orders"}

func record(_live:Dictionary,path:String):
	DirAccess.make_dir_recursive_absolute(path)
	for job in ["mortar","nest"]:
		if OS.get_environment("DUSTLINE_REEL") and OS.get_environment("DUSTLINE_REEL")!=job:continue
		var targets:=arrange(job)
		if not targets:return
		var g=app.game
		for i in 2:
			app._process(0.)
			await RenderingServer.frame_post_draw
		var centre=app.rigs.stage_camera.unproject_position(G.Map.stage(Vector3(-21.5,0,-1.)))
		var box:=Rect2i(clampi(roundi(centre.x)-480,0,SIZE.x-960),clampi(roundi(centre.y)-270,0,SIZE.y-540),960,540)
		print("CROP ",job," ",box," zoom ",app.surveyor.zoom)
		var movie:=FileAccess.open(path.path_join(job+".rgb"),FileAccess.WRITE)
		var picked:={}
		for i in (52 if job=="mortar" else 32):
			app._process(1./20.)
			for fx in app.effects:
				if fx.age==0. and fx.kind=="shot":
					var key=fx.get("seat",0)
					if not picked.has(key):
						picked[key]=targets.get(fx.target_id,"unknown")
						print("PICK ",job," ",i," ",key," ",picked[key])
			await RenderingServer.frame_post_draw
			var im:=root.get_texture().get_image().get_region(box)
			im.convert(Image.FORMAT_RGB8)
			movie.store_buffer(im.get_data())
		movie.close()
		if job=="nest" and (not picked.values().has("bike") or not picked.values().has("hauler") or not picked.values().has("buggy")):error("Did not split "+str(picked))
		if job=="mortar" and picked.get(0)!="hauler":error("Did not lead on tanker "+str(picked))

func arrange(job:String)->Dictionary:
	app.new_run(false,[0,1,0])
	app.overlay.visible=false
	var g=app.game
	g.towers.clear()
	g._place(g.map.start_site,job)
	if not g.start_wave():
		error("Road closed")
		return {}
	g._spawn_in=100.
	var targets:={}
	var station:=0
	for j in g.map.road.size():
		if g.map.road[j].distance_squared_to(Vector2(-21,-2.2))<g.map.road[station].distance_squared_to(Vector2(-21,-2.2)):station=j
	for i in 3:
		var unit=g.convoy[["r","h","b"][i]]
		var e=g._make_enemy(unit,unit.hp)
		e.distance=g.map.distances[station]+.72-i*1.94
		g._position(e)
		targets[e.id]=unit.type
	app.surveyor.goto(Vector2(-21.5,-1.),1.65)
	for j in 12:app.surveyor.advance(.15)
	app.rigs.play_offset=app.surveyor.offset
	app.rigs.set_view(app.surveyor.zoom,app.surveyor.offset)
	app.quality.configure(1,false)
	app._apply_graphics()
	return targets
