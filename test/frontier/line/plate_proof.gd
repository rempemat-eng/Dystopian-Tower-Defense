extends SceneTree
## In-memory opening shift. Grant the test budget once, then use legal sites
## and real purchases. Pass a second argument "busy" to dispatch the
## actual late-wave convoy. Only the view changes between its six frames.
const Stage=preload("res://src/regional/line/linked.gd")
const Issue=preload("res://src/regional/line/commission.gd")
const Shifts=preload("res://src/regional/line/shifts.gd")
const Map=preload("res://src/map.gd")
const Plate=preload("res://src/stage_plate.gd")
const Labels=["I","II","III","L1","L2","L3","R1","R2","R3"]
var failures:=0

func check(ok:bool,why:String):
	if not ok:
		failures+=1
		push_error(why)

func _initialize():call_deferred("run")

func run():
	var args:=OS.get_cmdline_user_args()
	var busy:="busy" in args
	var render:=DisplayServer.get_name()!="headless" and not args.is_empty()
	var path:=args[0] if render else ""
	if render:DirAccess.make_dir_recursive_absolute(path)
	root.size=Vector2i(1920,1080)
	var records=Issue.Book.new(false)
	records.teach("deadwater")
	var app=Stage.new()
	app.commission=func(g,short):
		Issue.issue(g,records,0,short)
		Shifts.apply(g,0,0)
	app.overlay.bind_line(records,0)
	root.add_child(app)
	app.set_process(false)
	app.sound.mute(true)
	app.profile.set_lesson_complete(0)
	app.quality.configure(2,false)
	app._apply_graphics()
	app.new_run(false,[0,0,0])
	app.overlay.set_process(false)
	var g=app.game
	g.scrap=3100
	for i in [1,11,14,15,3,2,4,5,16,17,13,6,9]:
		if g.towers.size()==Labels.size():break
		var job:String=["repeater","winch","mortar"][g.towers.size()%3]
		g.build(g.map.sites[i],job)
	check(g.towers.size()==9,"Nine legal sites")
	for i in g.towers.size():
		var t:Dictionary=g.towers[i]
		for step in (i if i<6 else i-3):
			check(g.upgrade(t.id,int(i>=6)),"Buy "+Labels[i])
		check(Plate.Refits.tag(t.stage,t.branch)==Labels[i],"Installed "+Labels[i])
		print(Labels[i]," ",t.type," ",t.x," ",t.z)
	g.events.clear()
	app.clock=1.
	app.rigs.sync(g,app.clock)
	app.clock+=1.
	if busy:
		g.wave=18
		check(g.start_wave(),"Dispatch late convoy")
		# Keep the final two seconds of all normal smoke, projectile and
		# impact callbacks. The earlier ticks need only the simulation.
		for tick in 1277:
			if tick<1157:
				g.step(1./60.)
				g.events.clear()
				app.clock+=1./60.
			else:
				app._process(1./60.)
		check(g.phase=="wave" and g.enemies.size()>=8,"Crowded active road")
		check(app.effects.any(func(e):return e.kind=="impact"),"Live impacts")
		print("Wave ",g.wave," / traffic ",g.enemies.size()," / effects ",app.effects.size())
	app.overlay.snap_counters()
	var target:Dictionary=g.towers[5]
	for zoom in [100,165]:
		app._play_view(zoom)
		for mode in [0,1,2]:
			app.cursor=Map.screen(Vector2(target.x,target.z)) if mode==1 else Vector2(-900,-900)
			app.prefs.tag_mode=mode
			app._process(0.)
			app.rigs.sync(g,app.clock)
			var count:=0
			for t in g.towers:
				if Plate.displayed(g,t):count+=1
			check(count==[9,1,0][mode],"Plate count %d at mode %d (%d%%)"%[count,mode,zoom])
			check(get_nodes_in_group(Plate.SILL).size()==9,"Nine actual shield anchors")
			if not render:continue
			app.rigs.render_target_update_mode=SubViewport.UPDATE_ONCE
			app.effects_layer.queue_redraw()
			app.overlay.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			var shot:=root.get_texture().get_image()
			check(shot.get_size()==Vector2i(1920,1080),"Native output")
			var filename:="%s%d-%s.png"%["Busy" if busy else "Plate",zoom,["Always","Hover","Off"][mode]]
			check(shot.save_png(path.path_join(filename))==OK,"Write "+filename)
			print(filename)
	app.queue_free()
	await process_frame
	check(get_nodes_in_group(Plate.SILL).is_empty(),"Remove anchors on departure")
	print("Stage plates / failures ",failures)
	quit(int(failures>0))
