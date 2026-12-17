extends SceneTree
## Open all return-line plates without changing a campaign record.
var done:=0

func _initialize():
	check.call_deferred()

func check():
	var screen:=preload("res://src/regional/line/taps_ending.gd").new()
	screen.finished.connect(func():done+=1)
	root.add_child(screen)
	screen.set_process(false)
	if DisplayServer.get_name()!="headless":
		var out:=OS.get_cmdline_user_args()[0]
		root.content_scale_size=Vector2i(1280,720)
		for page in 4:
			screen.age=[3.9,2.96,3.4,2.][page]
			screen.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			var img:=root.get_texture().get_image()
			var filename:String=["Gravity","East","Clinic","Credits"][page]
			if img.get_size()!=Vector2i(1920,1080) or img.save_png(out.path_join(filename+".png"))!=OK:
				push_error("No 1080p plate for "+filename)
				quit(2)
				return
			screen.advance()
	else:
		screen.advance()
		screen.advance()
		screen.show_credits()
		screen.advance()
	screen.advance()
	print("Tap street credits closed ",done," time")
	quit(int(done!=1 or screen.page!=3))
