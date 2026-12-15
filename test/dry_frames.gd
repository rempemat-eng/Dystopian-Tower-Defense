extends "res://test/performance.gd"
## Play through every shift. Fresh instance, first wave, no free resources.
## Shorten wall time by drawing only at actual points of interest.
var folder:String
var seen:={}
var ran:={}
var taken:=0
const PLAY:=1.65

func snap(id:String,at:Vector2,zoom:=PLAY):
	app.surveyor.goto(at,zoom)
	# Move the lens between photographs without advancing any vehicle.
	for _i in 8:app.surveyor.advance(.15)
	if absf(app.surveyor.zoom-zoom)>.0001:error("Unsettled trial camera")
	app.rigs.set_view(app.surveyor.zoom,app.surveyor.offset)
	app.overlay.snap_counters()
	app.overlay.queue_redraw()
	app._process(0.)
	app.overlay._process(0.)
	if not dry:
		await process_frame
		await RenderingServer.frame_post_draw
		var frame:=root.get_texture().get_image()
		if frame.get_size()!=Vector2i(1920,1080) or app.rigs.size!=frame.get_size():error("Wrong viewport")
		if frame.save_png(folder.path_join(id+".png"))!=OK:error("Cannot save "+id)
	seen[id]=true
	var g=app.game
	print(id," wave ",g.wave," t=",snappedf(app.clock,.01)," ",g.water,"/",g.scrap," at ",at," zoom ",app.surveyor.zoom)
	taken+=1

func run():
	var args:=OS.get_cmdline_user_args()
	if args.is_empty():
		error("Supply output path")
		quit(1)
		return
	folder=args[0]
	dry=DisplayServer.get_name()=="headless"
	DirAccess.make_dir_recursive_absolute(folder)
	root.unfocusable=true
	app=SCENE.instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.set_process_input(false)
	app.overlay.set_process(false)
	app.sound.mute(true)
	app.cursor=Vector2(-400,-400)
	if not dry:
		for j in 2:await process_frame
	root.size=Vector2i(1920,1080)
	app.quality.configure(2,false)
	app.prefs.auto_graphics=false
	app._apply_graphics()
	app.action("settings")
	app.action("dry_road")
	app.action("resume")
	app.action("trial")
	var pilot:=D.new(args[1] if args.size()>1 else "Tow",true)
	pilot.sign_out()
	app.trial_ticket.order=pilot.g.loadout.duplicate()
	app.action("depart")
	pilot.g=app.game
	var g=pilot.g
	if not g.has_method("is_field_trial"):error("Trial was not launched")
	await snap("Order",Vector2(-8.85,.75))
	app.action("help")
	await snap("Counters",Vector2(-8.85,.75))
	app.action("resume")
	for wave in range(1,11):
		pilot.prepare()
		if g.wave!=wave or not g.start_wave():
			error("No dispatch "+str(wave))
			break
		while g.phase=="wave" and pilot.clock<150.:
			pilot.act()
			# Real 60 Hz simulation. Show 20 Hz poses for the features
			# being photographed. Keep every pilot action on its own tick.
			var detailed:bool=(wave==6 and (not seen.has("Escort") or not seen.has("Buffer"))) or (wave==10 and not seen.has("OneLoad") and not g.tractor.is_empty())
			if detailed:
				app.clock=pilot.elapsed
				for step in 5:
					app._process(3.*G.TICK)
					app.overlay._process(3.*G.TICK)
					for e in g.enemies:
						if e.has("trial"):ran[e.trial]=true
						if e.get("flag",0.)>0. and e.flag<1.5 and not seen.has("Escort"):
							await snap("Escort",Vector2(e.x,e.z))
						if e.get("compression",0.)>.5 and not seen.has("Buffer"):
							await snap("Buffer",Vector2(e.x,e.z),3.)
					if g.tractor and g.tractor.distance>12.:
						var truck:Dictionary=g.tractor
						var point:=Vector2(truck.x,truck.z)
						if not seen.has("LastDraw") and truck.tanks==2:
							await snap("LastDraw",point)
							await snap("Pins",point,3.)
						if truck.tanks==1 and not seen.has("OneLoad"):await snap("OneLoad",point)
					if g.phase!="wave":break
			else:
				g.step(.25)
				g.events.clear()
			pilot.clock+=.25
			pilot.elapsed+=.25
		clear_wrecks(pilot)
		print("Completed ",wave," ",g.phase," ",g.water,"/",g.scrap)
		if g.phase!="build":break
	if taken!=7 or not seen.has("LastDraw") or g.phase not in ["won","lost"]:error("Incomplete trial")
	print("Dry fleet ",ran.keys(),"  frames ",taken)
	app.sound._music.stop()
	quit(int(failed))
