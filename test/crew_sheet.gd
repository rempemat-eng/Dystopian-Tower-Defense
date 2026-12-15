extends "res://test/crew_proof.gd"
## Render all 50 purchases at Medium on the actual Pass. Each sample is
## an unscaled crop from a 1920 × 1080 game frame, with the HUD hidden.
## godot --audio-driver Dummy --resolution 1920x1080 --windowed -s test/crew_sheet.gd
const LOCATIONS := [2,3,4,5,6]
const CELL := Vector2i(214,174)

func run():
	var args:=OS.get_cmdline_user_args()
	directory=args[0] if args else "res://review/inspection/crews"
	if DirAccess.make_dir_recursive_absolute(directory)!=OK:return fail("Invalid output directory")
	app=SCENE.instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.sound.mute(true)
	app.profile.set_lesson_complete(0)
	app.prefs.graphics=1
	app.prefs.auto_graphics=false
	app.quality.configure(1,false)
	app.cursor=Vector2(-999,-999)
	app.new_run()
	app.overlay.hide()
	app.navigation.hide()
	root.size=SIZES[0]
	await process_frame
	app._apply_graphics()
	app.surveyor.goto(Vector2.ZERO,1.65)
	for i in 12:app.surveyor.advance(.15)
	app.rigs.set_view(1.65,app.surveyor.offset)
	for i in app.rigs.REST_FRAMES+1:app.rigs.sync(app.game,app.clock)
	for i in 2:await process_frame
	var plate:=Image.create(CELL.x*5,CELL.y*10,false,Image.FORMAT_RGB8)
	for n in CREWS.size():
		var key:String=CREWS[n]
		var g:=GAME.new()
		var keys:Array=g.loadout.duplicate()
		if key not in keys:keys[-1]=key
		if not g.set_loadout(keys,true):return fail("Cannot issue "+key)
		g.scrap=5000
		for i in LOCATIONS.size():
			if not g.build(g.map.sites[LOCATIONS[i]],key):return fail("Cannot place "+key)
			var t:Dictionary=g.towers.back()
			if key!="comb":t.angle=.22
			if i>0 and not g.upgrade(t.id,int(i>2)):return fail("Cannot upgrade "+key)
			if i in [2,4] and not g.upgrade(t.id):return fail("Cannot finish "+key)
		app.game=g
		app.clock=1.25
		app._process(0.)
		await process_frame
		await RenderingServer.frame_post_draw
		var frame:Image=root.get_texture().get_image()
		if frame.get_size()!=SIZES[0] or app.rigs.size!=SIZES[0] or app.quality.tier!=1 or ROAD.magnification!=1.65:
			return fail("Unexpected output scale or preset")
		frame.convert(Image.FORMAT_RGB8)
		for i in LOCATIONS.size():
			var center:=ROAD.screen(g.map.sites[LOCATIONS[i]])-ROAD.lift(.7*ROAD.tower_scale())
			var pos:=Vector2i((center*1.5-Vector2(CELL)*.5).round())
			plate.blit_rect(frame,Rect2i(pos,CELL),Vector2i(i*CELL.x,n*CELL.y))
		print("Crew row ",n+1," ",key)
		await process_frame
	if plate.save_png(directory.path_join("Play.png"))!=OK:return fail("Cannot save crew sheet")
	app.sound._music.stop()
	quit()
