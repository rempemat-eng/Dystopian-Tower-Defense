extends "res://test/frontier/line/crew_reel.gd"
## High, native 1080p, Play 165%. Catch the first release of each fitting.
## The crop is centred at the projected post foot. No image scaling.
const ORDER:=["I","II","III","L1","L2","L3","R1","R2","R3"]
const OUT:=Vector2i(300,252)
func _run():
	var args:=OS.get_cmdline_user_args()
	if args.size()<2 or DisplayServer.get_name()=="headless":return _abort(9)
	var folder:=args[0]
	if DirAccess.make_dir_recursive_absolute(folder)!=OK:return _abort(8)
	root.content_scale_size=Vector2i(1280,720)
	app=Shift.new()
	app.overlay.bind_line(Book.new(false),0)
	root.add_child(app)
	app.set_process(false)
	app.set_process_input(false)
	app.profile.set_lesson_complete(0)
	app.overlay.hide()
	app.overlay.set_process(false)
	app.navigation.hide()
	app.cursor=Vector2(-900,-900)
	app.quality.configure(2,false)
	app.prefs.shadows=true
	app._apply_graphics()
	app.sound.mute(true)
	app.modal=""
	app.speed=1
	var mag:=1.65
	for crew in args.slice(1):
		job=crew
		var strip:=Image.create(3*OUT.x,3*OUT.y,false,Image.FORMAT_RGB8)
		for i in 9:
			purchases=i if i<6 else i-3
			var side:=int(i>=6)
			var take:=scout(job,side)
			if not take:return _abort(3)
			var g=prepare(job,side)
			if not g:return _abort(4)
			for tick in take.start:
				g.step(1./60.)
				g.events.clear()
			app.game=g
			app.effects.clear()
			app.clock=take.start/60.+2.
			app.kick_age=1.
			app.effects_layer.set_stock(g.map.id,app.ink)
			app.surveyor.tilt(0,true)
			Plan.magnification=mag
			Plan.translation=Vector2(640.,360.)-Plan.ORIGIN-take.where*Plan.pixels(mag)
			app.surveyor.zoom=mag
			app.surveyor.offset=Plan.translation
			app.surveyor.stop()
			app.rigs.set_view(mag,Plan.translation)
			app.rigs.sync(g,app.clock-1.)
			app.rigs.sync(g,app.clock)
			await process_frame
			var fired:=false
			for k in 140:
				app._process(.05)
				app.navigation.hide()
				for e in app.effects:
					if e.age<=0. and e.kind in ["act","shot"] and e.get("type","")==job and e.get("target_id",-1)>=0:
						fired=true
				if fired:break
			if not fired:return _abort(5)
			app.navigation.hide()
			await process_frame
			await RenderingServer.frame_post_draw
			if root.size!=Vector2i(1920,1080) or app.rigs.size!=root.size or not app.rigs.sun.shadow_enabled or not is_equal_approx(Plan.magnification,mag):return _abort(7)
			var foot:=Vector2i(Plan.screen(take.where)*1.5)
			var area:=Rect2i(foot-Vector2i(150,170),OUT)
			if not Rect2i(Vector2i.ZERO,root.size).encloses(area):return _abort(10)
			var scene:=root.get_texture().get_image()
			scene.convert(Image.FORMAT_RGB8)
			strip.blit_rect(scene,area,Vector2i(i%3,i/3)*OUT)
			print("Play · ",job," ",ORDER[i]," at ",foot," in ",root.size)
		if strip.save_png(folder.path_join(crew+".png"))!=OK:return _abort(1)
	quit()
