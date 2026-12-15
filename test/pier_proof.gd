extends SceneTree
# Standard tilt and the legal Play and Close lenses. No actor injections or asset overrides.
const GAME:=preload("res://main.tscn")
func _initialize():
	call_deferred("run")
func run():
	var args:=OS.get_cmdline_user_args()
	if args.is_empty() or DirAccess.make_dir_recursive_absolute(args[0])!=OK:
		push_error("Pass a writable output directory after --")
		quit(1)
		return
	var path:=args[0]
	var app=GAME.instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.set_process_input(false)
	app.sound.mute(true)
	app.profile.set_lesson_complete(3)
	app.prefs.graphics=2
	app.prefs.auto_graphics=false
	app.quality.configure(2,false)
	app.cursor=Vector2(-999,-999)
	app.new_run(false,[3,1,0])
	app.set_tilt(0,true)
	app.overlay.hide()
	app.navigation.hide()
	for j in 2:await process_frame
	root.size=Vector2i(1920,1080)
	await process_frame
	app._apply_graphics()
	for view in [["Play",Vector2(35,25),1.65],["Close",Vector2(3.2,21),3.]]:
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
		if screen.save_png(path.path_join(view[0]+".png"))!=OK:
			push_error("Cannot save the coast frame")
			quit(1)
			return
	app.sound._music.stop()
	quit()
