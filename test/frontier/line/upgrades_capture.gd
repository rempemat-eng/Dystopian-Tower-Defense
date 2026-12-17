extends SceneTree
## Real opening duty, frozen at the first build. Grant the review budget once,
## then exercise each displayed action. The campaign profile stays in memory.
const Stage=preload("res://src/regional/line/linked.gd")
const Issue=preload("res://src/regional/line/commission.gd")
const Shifts=preload("res://src/regional/line/shifts.gd")
func _initialize():
	if "east" in OS.get_cmdline_user_args():
		var probe:=DockDesk.new()
		root.add_child(probe)
		probe.call_deferred("run")
	else:call_deferred("run")
func run():
	var args:=OS.get_cmdline_user_args()
	var path:=args[0]
	DirAccess.make_dir_recursive_absolute(path)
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
	var t:Dictionary=g.towers.front()
	g.scrap=500
	app.selected=t.id
	app.cursor=Vector2(-900,-900)
	app.clock=1.
	app.rigs.sync(g,app.clock)
	for i in (6 if t.has("stage") else 3):
		app.clock+=1.
		app._process(0.)
		app.rigs.sync(g,app.clock)
		app.rigs.render_target_update_mode=SubViewport.UPDATE_ONCE
		app.overlay.snap_counters()
		app.overlay.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var image=root.get_texture().get_image()
		if image.get_size()!=Vector2i(1920,1080) or image.save_png(path.path_join("Step%d.png"%(i+1)))!=OK:
			push_error("Expected a native 1080p window, got "+str(image.get_size()))
			quit(1)
			return
		print("Dock ",i+1,"  ",t.type,"  ",t.level,"  ",g.scrap)
		if t.upgrade_cost:app.action("upgrade")
		app.cancel()
		app.selected=t.id
	app.queue_free()
	await process_frame
	quit()

# Eastern shifts mount their own scene tree script. The witness node
# survives that swap and uses a temporary route book for its three stamps.
class DockDesk extends Node:
	const Station=preload("res://src/regional/line/station.gd")
	func run():
		var path:=OS.get_cmdline_user_args()[0]
		DirAccess.make_dir_recursive_absolute(path)
		var line=get_tree()
		line.root.size=Vector2i(1920,1080)
		var station=Station.new(false)
		line.root.add_child(station)
		for i in 3:await line.process_frame
		var r=station.records
		for i in 6:r.results[r.IDS[i]]={r.CAMPAIGN:Vector2i(3,18)}
		r.learn(Station.Book.Fields.CARDS.keys().filter(Station.Book._known_card))
		for rank in 3:
			if not r.buy("scale",rank):
				push_error("Missing training rank")
				line.quit(1)
				return
		station.desk.stop=6
		station.begin()
		for i in 5:await line.process_frame
		if station.panel:station.panel.dismiss()
		line.live=false
		var g=line.g
		var at:Vector2=g.map.sites[4]
		if not g.build(at,"scale"):
			push_error("Checkweigher refused at "+str(at))
			line.quit(1)
			return
		var t:Dictionary=g.towers.back()
		if t.get("training",0)!=3:
			push_error("Missing witness stripes")
			line.quit(1)
			return
		line.selected=t.id
		line.goto(at,3.)
		line.cursor=Vector2(-800,-800)
		line.rigs.render_target_update_mode=SubViewport.UPDATE_ONCE
		line.tick(0.)
		line.tick(1.)
		for i in (2 if t.has("stage") else 1):
			line.tick(0.)
			line.rigs.render_target_update_mode=SubViewport.UPDATE_ONCE
			line.board.snap_counters()
			line.board.queue_redraw()
			await line.process_frame
			await RenderingServer.frame_post_draw
			var image=line.root.get_texture().get_image()
			if image.get_size()!=Vector2i(1920,1080) or image.save_png(path.path_join("East%d.png"%(i+1)))!=OK:
				push_error("Failed native dock capture")
				line.quit(1)
				return
			print("Dock ",t.type,"  ",t.get("stage",1),"  training ",t.training,"  ",g.scrap)
			if not i and t.has("stage"):
				line.key(KEY_U)
				line.tick(1.)
				line.tick(1.)
		station.home()
		for i in 2:await line.process_frame
		line.quit()
