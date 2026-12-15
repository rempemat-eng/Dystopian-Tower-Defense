extends "res://test/rig_motion_test.gd"
## One native Medium pair per site. No change to the machinery, lights
## or traffic. The only equipment order is the Works sump in wave one.
const Map=Rigs.Map
const FRAME:=Vector2i(880,500)
const YARD:="res://review/yard/"
const NAMES:=["Pass","Cut","Exchange","Works"]
const DELAYS:=[.61,.43,4.21,.23]

func focus(stop:int)->Vector3:
	match stop:
		0:return app.rigs.dust.vats[1]+Vector3.UP*.58
		1:return app.rigs.scenery.belt_base.lerp(app.rigs.scenery.belt_top,.5)
		2:return app.rigs.scenery.tracks[0]-Vector3.UP*1.42
	return app.rigs.scenery.pumps[1].position

func sample_motion(stop:int)->Transform3D:
	match stop:
		0:return app.rigs.dust.veils.multimesh.get_instance_transform(2)
		1:return app.rigs.scenery.loads[0].transform
		2:return app.rigs.scenery.trolleys[0].transform
	return app.rigs.scenery.pumps[1].transform

func pair(stop:int):
	app.profile.set_lesson_complete(stop)
	app.new_run(false,[stop,1,0])
	var mark:=focus(stop)
	app.surveyor.goto(Vector2(mark.x,mark.z-mark.y/tan(Map.pitch)),3.)
	for i in 16:
		if not app.surveyor.advance(.15):break
	app.rigs.set_view(app.surveyor.zoom,app.surveyor.offset)
	check(app.game.start_wave(),"Regular wave one")
	tick(.12)
	# Free zoom settles according to rig syncs. Keep both exposures on
	# one terrain plate without advancing a single simulation tick.
	for i in Rigs.REST_FRAMES:tick(0.)
	var plate_at_rest:Rigs.StaticStage
	check(is_equal_approx(Map.magnification,3.) and Map.pitch==Map.PITCH,"Inspection lens at Standard tilt")
	var center:=Vector2i((Map.screen(Vector2(mark.x,mark.z))-Map.lift(mark.y))*1.5)
	var crop:=Rect2i(center-FRAME/2,FRAME)
	crop.position=crop.position.clamp(Vector2i.ZERO,SIZE-FRAME)
	check(crop.has_point(center),"Subject in the native frame")
	var first:=sample_motion(stop)
	var strip:=Image.create(FRAME.x*2+4,FRAME.y,false,Image.FORMAT_RGB8)
	strip.fill(Color("151f22"))
	for moment in 2:
		if moment:
			if stop==3:
				check(app.game.rules.pump(app.game,1),"Issue the second bank's sump")
				tick(0.)
			var elapsed:float=DELAYS[stop]
			while elapsed>.00001:
				tick(minf(.15,elapsed))
				elapsed-=.15
			check(not first.is_equal_approx(sample_motion(stop)),"Mechanism moved at "+NAMES[stop])
		if not moment:
			# Capture the settled plate after the window's final resize event.
			for i in 3:await process_frame
			plate_at_rest=app.rigs.plate
			check(plate_at_rest!=null and plate_at_rest.matches(app.rigs.stage_camera),"Free camera is stationary")
		await RenderingServer.frame_post_draw
		check(plate_at_rest!=null and plate_at_rest==app.rigs.plate and plate_at_rest.matches(app.rigs.stage_camera),"Identical live and cached ground projection")
		var shot:=root.get_texture().get_image()
		check(app.rigs.size==SIZE and shot.get_size()==SIZE and app.quality.tier==1,"Native 1920 x 1080 Medium")
		shot.convert(Image.FORMAT_RGB8)
		var dest:=Vector2i(moment*(FRAME.x+4),0)
		strip.blit_rect(shot,crop,dest)
		check(strip.get_region(Rect2i(dest,FRAME)).get_data()==shot.get_region(crop).get_data(),"Unscaled source pixels")
		print(NAMES[stop]," t=",snappedf(app.clock,.01),"s  source ",crop,"  mount ",center)
		await process_frame
	check(strip.get_region(Rect2i(Vector2i.ZERO,FRAME)).get_data()!=strip.get_region(Rect2i(Vector2i(FRAME.x+4,0),FRAME)).get_data(),"Two distinct exposures")
	if not failed:check(strip.save_png(YARD+NAMES[stop]+".png")==OK,"Save native pair")

func run():
	if DisplayServer.get_name()=="headless":
		push_error("Use a display for the native yard pairs")
		quit(1)
		return
	root.size=SIZE
	app=SCENE.instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.set_process_input(false)
	app.overlay.set_process(false)
	app.overlay.hide()
	app.navigation.hide()
	app.sound.mute(true)
	app.cursor=Vector2(-800,-800)
	for i in 2:await process_frame
	root.size=SIZE
	await process_frame
	app.quality.configure(1,false)
	app._apply_graphics()
	var args:=OS.get_cmdline_user_args()
	if args.is_empty():
		for stop in 4:await pair(stop)
	elif args.size()==1 and args[0] in NAMES:
		await pair(NAMES.find(args[0]))
	else:check(false,"Use one of "+str(NAMES))
	app.sound._music.stop()
	print("Yard frames: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
