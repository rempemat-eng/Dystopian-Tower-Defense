extends "res://test/grid_capture.gd"
## Hold an actual Bowser under the pointer. Frame the Pass at its opening
## zoom. Give the user a chance to read the amount without stopping play.
func run():
	app=SCENE.instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.overlay.set_process(false)
	app.sound.mute(true)
	app.profile.set_lesson_complete(0)
	app.prefs.graphics=1
	app.prefs.auto_graphics=false
	app.quality.configure(1,false)
	app.new_run()
	var capture:=DisplayServer.get_name()!="headless"
	if capture:root.size=SIZE
	await process_frame
	app._apply_graphics()
	var g:G=app.game
	if not g.build(g.map.sites[2],"mortar") or not g.start_wave():
		error("Opening purchase failed")
		quit(1)
		return
	for i in 600:
		if g.phase!="wave":break
		g.step(.25)
		g.events.clear()
	if g.phase!="build" or g.wave!=2:
		error("Expected the second wave")
		quit(1)
		return
	app.action("launch")
	for i in 32:
		app._process(.1)
		app.overlay._process(.1)
	# Advance the live rig at the same pace while following the first truck.
	var truck:Dictionary={}
	for e in g.enemies:
		if e.type=="hauler":
			truck=e
			break
	if not truck:
		error("No Bowser in sight")
		quit(1)
		return
	for i in 6:
		app.cursor=G.Map.actor(truck)-G.Map.lift(.41*G.Map.vehicle_height())
		app._process(.04)
		app.overlay._process(.04)
		await process_frame
	if app.effects_layer._inspect!=truck.id or "Bowser" not in app.overlay.cab_hint or "−3 water" not in app.overlay.cab_hint:
		error("Pointer missed the first Bowser")
	print("On approach ",app.overlay.cab_hint)
	if capture and not failed:
		var args:=OS.get_cmdline_user_args()
		var folder:String=args[0] if args else ProjectSettings.globalize_path("res://review/inspection")
		DirAccess.make_dir_recursive_absolute(folder)
		await snapshot(folder,"Bowser.png")
	app.cursor=Vector2(-1,-1)
	for i in 3:
		app._process(.02)
		await process_frame
	if app.overlay.cab_hint:
		error("Hover survived moving off the cab")
	app.sound._music.stop()
	app.queue_free()
	await process_frame
	quit(int(failed))
