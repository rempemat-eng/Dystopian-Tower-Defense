extends RefCounted
## Inspection harness for the production yard and its four direct runners.
const Map=preload("res://src/map.gd")

static func prepare(y):
	var args:=OS.get_cmdline_user_args()
	if not args.is_empty():
		y.folder=args[0]
		if args.size()>=5 and args[1]=="--grid":y.grid=args
		if "--line" in args:
			y.line_issue=func(g,short):preload("res://test/frontier/exposure.gd").new(g.map.id,int(args[2])).issue_line(g,short)
		y.root.unfocusable=true
	y.call_deferred("_boot")

static func capture(y):
	if DirAccess.make_dir_recursive_absolute(y.folder)!=OK:y.quit(1);return
	await y.process_frame
	var grid:PackedStringArray=y.grid
	if grid:
		var proof=preload("res://test/frontier/exposure.gd").new(y.g.map.id,int(grid[2]))
		if "--line" in grid:
			proof.commissioned=true
			proof.job=preload("res://test/frontier/line/east_runs.gd").LABELS[y.g.map.id][0 if proof.rope else 1]
		if "--film" in grid:
			if not proof.drive(y.g,int(grid[4]),int(grid[3]),y):y.quit(1);return
			var ok:bool=await preload("res://test/frontier/line/motion.gd").write(y,y.folder,true)
			y.quit(int(not ok))
			return
		if "--stats" in grid or "--photo" in grid:
			var done:bool=await preload("res://test/frontier/measure.gd").stats(y,proof,int(grid[3]),int(grid[4]))
			if not done:push_error("Incomplete stats sample")
			y.quit(int(not done))
			return
		if "--medium" in grid:
			var complete:bool=await preload("res://test/frontier/measure.gd").run(y,proof,int(grid[3]),int(grid[4]))
			if not complete:push_error("Incomplete Medium sample")
			y.quit(0 if complete else 1)
			return
		if not await proof.capture(y,int(grid[4]),int(grid[3])):
			push_error("Incomplete exposure")
			y.quit(1)
			return
		if "--angles" in grid:
			var prior:String=y.folder
			y.folder=prior+"-tilts"
			if DirAccess.make_dir_recursive_absolute(y.folder)!=OK:y.quit(1);return
			for setting in [0,1,2]:
				y.lens.tilt(setting,true)
				y.goto((Vector2.ZERO-Map.ORIGIN)/Map.pixels(1.),Map.PLAY_ZOOM)
				y.rigs.render_target_update_mode=SubViewport.UPDATE_ONCE
				await y.shot(["Standard","Overhead","Low"][setting]+".png",true)
			y.folder=prior
	elif "--second-proof" in OS.get_cmdline_user_args():
		if not await preload("res://test/frontier/relief/photos.gd").run(y):
			push_error("Missing Second call crew")
			y.quit(1)
			return
	elif "--back-proof" in OS.get_cmdline_user_args():
		if not await preload("res://test/frontier/return/photos.gd").run(y):
			push_error("Missing contract crew")
			y.quit(1)
			return
	else:await y.samples()
	y.quit()

static func shot(y,filename:String,hide_ui:=false):
	y.hud_visible=not hide_ui
	y.air.queue_redraw()
	y.board.queue_redraw()
	await y.process_frame
	await RenderingServer.frame_post_draw
	var image:Image=y.root.get_texture().get_image()
	if image.get_size()!=y.HD or y.rigs.size!=y.HD or image.save_png(y.folder.path_join(filename))!=OK:
		push_error("Missing native field capture")
		y.quit(1)
	print("CAPTURE ",filename," ",y.g.wave," ",y.g.phase," ",y.g.enemies.size()," cabs")
	y.hud_visible=true
