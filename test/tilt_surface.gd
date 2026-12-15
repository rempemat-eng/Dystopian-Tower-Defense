extends "res://test/world_cache_test.gd"
## Graphical cross-check. Compare the settled terrain cache against the
## same live meshes at three tilts on both presets that use this path.
func run():
	if DisplayServer.get_name()=="headless":
		push_error("A native graphical viewport is needed")
		quit(1)
		return
	var game=preload("res://main.tscn").instantiate()
	game.profile_path=""
	root.add_child(game)
	current_scene=game
	game.set_process(false)
	game.set_process_input(false)
	game.sound.mute(true)
	game.quality.configure(1,false)
	game.prefs.graphics=1
	game.prefs.auto_graphics=false
	game.prefs.scale=115
	game.profile.set_lesson_complete(0)
	game.new_run()
	game.tutor.finish()
	rigs=game.rigs
	for i in 2:await process_frame
	root.size=Vector2i(1920,1080)
	await process_frame
	game._apply_graphics()
	game._overview()
	game._process(0.)
	game.action("pause")
	game.action("settings")
	game._process(0.)
	game.overlay.queue_redraw()
	for i in 2:await process_frame
	await RenderingServer.frame_post_draw
	check(game.modal=="settings","Settings available over pause")
	var image:=root.get_texture().get_image()
	check(image.get_size()==Vector2i(1920,1080),"Native settings capture")
	if OS.get_cmdline_user_args().size():
		check(image.save_png(OS.get_cmdline_user_args()[0])==OK,"Save settings")
	game.action("resume")
	if game.modal=="pause":game.action("resume")
	game._process(0.)
	for detail in [1,0]:
		game._update_pref("graphics"+str(detail))
		for choice in [1,2,0]:
			game.set_tilt(choice)
			for j in 5:game._process(.08)
			check(rigs.plate!=null and rigs.plate.matches(rigs.stage_camera),"Settled lens has its own plate")
			if not rigs.plate:break
			check(rigs.size==Vector2i(1920,1080) and rigs.plate.resolution==rigs.size,"Full-resolution material")
			await _render(Quality.NAMES[detail]+" "+game.overlay.TILTS[choice])
	print("Tilt surfaces: ",checks," checks, ",failed," failed")
	quit(int(failed>0))
