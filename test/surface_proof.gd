extends SceneTree
# Fixed lighting, real campaign cameras and game materials. Pass output path, stop index and optional graphics tier.
const GAME:=preload("res://main.tscn")
func _initialize():
	call_deferred("run")
func run():
	var args:=OS.get_cmdline_user_args()
	if args.size()<2 or DirAccess.make_dir_recursive_absolute(args[0])!=OK:
		push_error("Pass a writable output directory after --")
		quit(1)
		return
	var path:=args[0]
	var stop:=int(args[1])
	var tier:=int(args[2]) if args.size()>2 else 1
	var centres:=[Vector2(-12.2,-2.),Vector2(-5.3,-1.7),Vector2(17.,-.8),Vector2(-7.3,-4.1)]
	var app=GAME.instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.set_process_input(false)
	app.sound.mute(true)
	app.profile.set_lesson_complete(stop)
	app.prefs.graphics=tier
	app.prefs.auto_graphics=false
	app.quality.configure(tier,false)
	app.cursor=Vector2(-999,-999)
	app.new_run(false,[stop,1,0])
	app.set_tilt(0,true)
	app.overlay.hide()
	app.navigation.hide()
	for j in 2:await process_frame
	root.size=Vector2i(1920,1080)
	await process_frame
	app._apply_graphics()
	for view in [["Play",centres[stop],1.65],["Close",centres[stop],3.]]:
		app.surveyor.goto(view[1],view[2])
		for i in 12:app.surveyor.advance(.15)
		app._process(0.)
		app.rigs.set_view(view[2],app.surveyor.offset)
		await process_frame
		await RenderingServer.frame_post_draw
		var screen:=root.get_texture().get_image()
		print("map=",app.game.map.id," ",view[0]," size=",screen.get_size()," zoom=",app.surveyor.zoom)
		if screen.get_size()!=Vector2i(1920,1080) or not is_equal_approx(app.surveyor.zoom,view[2]):
			push_error("Unexpected resolution or zoom")
			quit(1)
			return
		if screen.save_png(path.path_join(app.game.map.id+"-"+view[0]+".png"))!=OK:
			push_error("Cannot save the surface frame")
			quit(1)
			return
	app.sound._music.stop()
	quit()
