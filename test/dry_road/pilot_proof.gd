extends "res://test/fleet_proof.gd"
## Eight bearings over the real Pass at Play. Compare the unmodified model
## against a second exposure hiding only the moving head. The opposing shots
## are only used for testing, never as review pictures.
const COUNT:=8

func run():
	var folder:=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(folder)
	app=Main.instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.sound.mute(true)
	app.profile.set_lesson_complete(0)
	app.prefs.graphics=1
	app.prefs.auto_graphics=false
	app.quality.configure(1,false)
	app.new_run()
	app.overlay.hide()
	app.navigation.hide()
	app.effects_layer.hide()
	app.cursor=Vector2(-999,-999)
	root.size=Vector2i(1920,1080)
	await process_frame
	app._apply_graphics()
	var g:Game=app.game
	for i in COUNT:
		var e:=g._make_enemy(g.convoy.k,g.convoy.k.hp)
		e.x=(i-3.5)*3.77
		e.z=2.15
		e.angle=i*TAU/COUNT
		e.flight=1.
		e.height=2.55
	app.surveyor.goto(Vector2.ZERO,1.65)
	for n in 12:app.surveyor.advance(.15)
	app.rigs.set_view(1.65,app.surveyor.offset)
	for n in app.rigs.REST_FRAMES+1:app.rigs.sync(g,.86)
	for n in 2:await process_frame
	var page:=Image.create(COUNT*220,3*220,false,Image.FORMAT_RGB8)
	for tilt in 3:
		app.set_tilt(tilt,true)
		var images:=[]
		for on in [true,false]:
			for e in g.enemies:app.rigs.instances[e.id].van.parts("look")[0].visible=on
			app.rigs.render_target_update_mode=SubViewport.UPDATE_ONCE
			await RenderingServer.frame_post_draw
			var frame:=root.get_texture().get_image()
			frame.convert(Image.FORMAT_RGB8)
			images.append(frame)
			await process_frame
		var changed:=[]
		for i in COUNT:
			var pos:Vector3=app.rigs.instances[g.enemies[i].id].position
			var q:=Road.screen(Road.projected_foot(pos+Vector3.UP*.48))
			var r:=Rect2i(Vector2i((q*1.5).round())-Vector2i(110,110),Vector2i(220,220))
			if not Rect2i(0,0,1920,1080).encloses(r):return fail("Outside the film "+str(r))
			page.blit_rect(images[0],r,Vector2i(i*220,tilt*220))
			var pixels:=0
			for y in range(r.position.y+45,r.end.y-45):
				for x in range(r.position.x+42,r.end.x-42):
					var d:Color=images[0].get_pixel(x,y)-images[1].get_pixel(x,y)
					if maxf(absf(d.r),maxf(absf(d.g),absf(d.b)))>.065:pixels+=1
			changed.append(pixels)
		print("PILOT ",roundi(rad_to_deg(Road.pitch))," ",changed)
		for i in 5:
			if changed[i]<12:return fail("Pilot hidden on bearing "+str(i*45))
	if page.save_png(folder.path_join("Pilot.png"))!=OK:return fail("Write failed")
	app.sound._music.stop()
	quit()
