extends "res://test/rig_motion_test.gd"
## First shift, ordinary starting scrap and traffic, Standard, Medium, 300%.
## godot --windowed --resolution 1920x1080 --audio-driver Dummy -s test/return_frames.gd -- /absolute/path/Return.png
const FRAME:=Vector2i(804,456)

func run():
	var args:=OS.get_cmdline_user_args()
	if args.size():
		output=args[0]
		plate=Image.create(FRAME.x*3+8,FRAME.y*2+4,false,Image.FORMAT_RGB8)
		plate.fill(Color("151f22"))
	root.size=SIZE
	app=SCENE.instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.set_process_input(false)
	app.overlay.set_process(false)
	app.overlay.hide()
	app.sound.mute(true)
	app.cursor=Vector2(-800,-800)
	app.profile.set_lesson_complete(0)
	app.new_run(false,[0,1,0])
	if plate:
		root.size=SIZE
		await process_frame
	app.quality.configure(1,false)
	app._apply_graphics()
	var game:Game=app.game
	site=game.map.sites[1]
	app.surveyor.goto(site,3.)
	for i in 14:tick(.15)
	check(is_equal_approx(Rigs.Map.magnification,3.),"Inspection zoom")
	check(game.build(site,"mortar"),"Open post from the ordinary starting purse")
	if failed:quit(1);return
	var post:Dictionary=game.towers.back()
	for i in 5:tick(.1)
	if plate:
		# Draw the installed post before sampling the first shot. This
		# flushes the initial clear colour from the static ground cache.
		for i in 3:await process_frame
	check(game.start_wave(),"First dispatch")
	for i in 1800:
		tick(Game.TICK)
		if post.shots:break
	check(post.shots==1,"A genuine first shot")
	if failed:quit(1);return
	var rig:Rigs.Rig=app.rigs.instances[-post.id]
	var target:Vector2=site+Vector2.from_angle(post.angle)*post.range
	var center:=Vector2i((Rigs.Map.screen(site.lerp(target,.45))-Rigs.Map.lift(.49))*1.5)
	var crop:=Rect2i(center-FRAME/2,FRAME)
	check(Rect2i(Vector2i.ZERO,SIZE).encloses(crop),"Complete native crop")
	var cycle:=floori(post.cooldown/Game.TICK)
	var count:=0
	var frame:=0
	for at in [0,12,28,43,cycle-19,cycle-2]:
		while count<at:
			tick(Game.TICK)
			count+=1
		if not frame:check(rig.head.rotation.z>.02,"The post moves on launch")
		if frame==3:check(rig.head.rotation.z<-.08,"The post lowers during recovery")
		if frame==5:check(absf(rig.head.rotation.z)<.01 and post.shots==1,"Ready before next shot")
		print("FRAME ",frame," t=",snappedf(count*Game.TICK,.001)," pitch=",rig.head.rotation.z)
		if plate:
			await RenderingServer.frame_post_draw
			var pixels:=root.get_texture().get_image()
			check(app.rigs.size==SIZE and pixels.get_size()==SIZE and app.quality.tier==1,"Native Medium frame %s at %s tier %d"%[pixels.get_size(),app.rigs.size,app.quality.tier])
			var visible:=0
			var corner:=pixels.get_pixelv(crop.position)
			for y in range(17,FRAME.y,43):
				for x in range(17,FRAME.x,47):
					var px:=pixels.get_pixelv(crop.position+Vector2i(x,y))
					if absf(px.r-corner.r)+absf(px.g-corner.g)+absf(px.b-corner.b)>.1:visible+=1
			check(visible>24,"Live ground has replaced the startup clear colour")
			pixels.convert(Image.FORMAT_RGB8)
			var dest:=Vector2i(frame%3,frame/3)*(FRAME+Vector2i(4,4))
			plate.blit_rect(pixels,crop,dest)
			check(plate.get_region(Rect2i(dest,FRAME)).get_data()==pixels.get_region(crop).get_data(),"Unchanged source pixels")
			await process_frame
		frame+=1
	if plate and not failed:check(plate.save_png(output)==OK,"Write return sequence")
	app.sound._music.stop()
	print("Crew return: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
