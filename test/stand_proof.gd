extends SceneTree
## Commissioned depots at the normal maximum zoom and Standard tilt.
const Main:=preload("res://main.tscn")
func _initialize():call_deferred("review")
func review():
	var args:=OS.get_cmdline_user_args()
	if args.is_empty() or DirAccess.make_dir_recursive_absolute(args[0])!=OK:
		quit(1)
		return
	var host=Main.instantiate()
	host.profile_path=""
	root.add_child(host)
	host.set_process(false)
	host.set_process_input(false)
	host.sound.mute(true)
	host.prefs.auto_graphics=false
	host.prefs.graphics=2
	host.quality.configure(2,false)
	host.cursor=Vector2(-300,-300)
	host.overlay.hide()
	host.navigation.hide()
	root.size=Vector2i(1920,1080)
	await process_frame
	host._apply_graphics()
	for stop in 4:
		if args.size()>1 and stop!=int(args[1]):continue
		host.profile.set_lesson_complete(stop)
		host.new_run(false,[stop,1,0])
		host.set_tilt(0,true)
		var at:Vector3=host.rigs.receiving.foot
		host.surveyor.goto(Vector2(at.x,at.z),3.)
		for i in 12:host.surveyor.advance(.15)
		host._process(0.)
		host.rigs.set_view(3.,host.surveyor.offset)
		await process_frame
		await RenderingServer.frame_post_draw
		var screen:=root.get_texture().get_image()
		var path:String=args[0].path_join(host.game.map.id+".png")
		if screen.get_size()!=Vector2i(1920,1080) or screen.save_png(path)!=OK:
			push_error("Missing native viewport")
			quit(1)
			return
		print("Depot ",host.game.map.id," ",host.rigs.receiving.gauge_area())
	host.sound._music.stop()
	quit()
