extends SceneTree
## Recorded directly at native resolution. No profile, stars or save writes.
const Map=preload("res://src/map.gd")
const Stage=preload("res://src/main.gd")
func _initialize():call_deferred("run")
var app
var folder:String
func shot(file:String):
	for i in 2:await process_frame
	await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	if image.get_size()!=Vector2i(1920,1080) or image.save_png(folder.path_join(file+".png"))!=OK:
		push_error(file)
		quit(1)
		return
	print("Saved ",file)
func key(k:int):
	var e:=InputEventKey.new()
	e.pressed=true
	e.keycode=k
	app._input(e)
func run():
	root.size=Vector2i(1920,1080)
	var args:=OS.get_cmdline_user_args()
	folder=args[0]
	DirAccess.make_dir_recursive_absolute(folder)
	app=Stage.new()
	app.profile_path=""
	root.add_child(app)
	root.size=Vector2i(1920,1080)
	app.quality.automatic=false
	app.prefs.auto_graphics=false
	app.prefs.graphics=2
	app._apply_graphics()
	app.cursor=Vector2(33,321)
	if "title" in args:
		await shot("Title")
		app.action("settings")
		await shot("Settings")
		app.action("resume")
	for i in [3,2]:
		if not ("all" in args or str(i) in args):continue
		app.stop=i
		app.profile.set_lesson_complete(i)
		app.new_run(false,[i,1,0])
		app.tutor.close()
		app.surveyor.reset()
		app.rigs.set_view(1.,Vector2.ZERO)
		app.cursor=Vector2(128,400)
		app.clock=2.
		app.rigs.sync(app.game,app.clock)
		if "pump" in args:
			app.action("launch")
			app.set_process(false)
			for tick in 26:app._process(.1)
			app.action("tool")
			app._process(0.)
			assert(app.lifting)
			await shot("Pump")
			continue
		if "clean" in args and i==3:
			for j in 3:await process_frame
		elif i==3:
			await shot("Works")
			app.action("tool")
			await shot("Banks")
			app.cancel()
		else:
			if not "clean" in args:await shot("Salt")
			app.action("repeater")
			await shot("Footings")
			app.cancel()
		if "fade" in args:
			key(KEY_F8)
			for j in 38:app._process(.1)
			if app.overlay.self_modulate.a!=0. or app.navigation.self_modulate.a!=0.:
				push_error("HUD remained active")
				quit(1)
				return
			await shot("Clear"+str(i))
			key(KEY_F8)
	app.queue_free()
	await process_frame
	quit()
