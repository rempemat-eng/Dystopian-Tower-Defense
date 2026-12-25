extends SceneTree
## Daylight comparison on the real Deadwater crossing. Replay the first two
## convoys for the purchase money. No grants, borrowed rigs or saved progress.
## godot --windowed --resolution 1920x1080 --audio-driver Dummy -s tools/crews/road_play203.gd -- /tmp/Play.png
const Stage=preload("res://src/regional/line/linked.gd")
const Issue=preload("res://src/regional/line/commission.gd")
const Shifts=preload("res://src/regional/line/shifts.gd")
const SIZE:=Vector2i(1920,1080)

func _initialize():call_deferred("capture")

func fail(why:String):
	push_error(why)
	quit(1)

func capture():
	var args:=OS.get_cmdline_user_args()
	if args.size()!=1 or not args[0].ends_with(".png") or root.size!=SIZE:
		return fail("Pass a PNG path and use --resolution 1920x1080")
	root.unfocusable=true
	root.content_scale_size=Vector2i(1280,720)
	var book=Issue.Book.new(false)
	# Road comb unlocks on arrival at the Cut. Return to the Pass with
	# the normal unlocked roster, no stamps and an untouched opening budget.
	book.results["deadwater"]={Issue.Book.CAMPAIGN:Vector2i(1,7)}
	book.teach("deadwater")
	var app=Stage.new()
	app.commission=func(g,short):
		Issue.issue(g,book,0,short)
		Shifts.apply(g,0,0)
		Issue.open_ground(g)
	app.overlay.bind_line(book,0)
	root.add_child(app)
	app.set_process(false)
	app.set_process_input(false)
	app.overlay.set_process(false)
	app.cursor=Vector2(-999,-999)
	app.profile.set_lesson_complete(0)
	app.sound.mute(true)
	app.prefs.shadows=true
	app.quality.configure(2,false)
	app._apply_graphics()
	app.new_run(false,[0,Shifts.mode(0,0),0])
	app._play_view(100)
	var g=app.game
	if not g.sell(1) or not g.build(g.map.sites[4],"repeater") or not g.build(g.map.sites[2],"comb"):
		return fail("Opening purchases")
	for wave in [1,2]:
		if g.wave!=wave or not g.start_wave():return fail("Opening convoy")
		for step in 1800:
			if g.phase!="wave":break
			g.step(.1)
			app.clock+=.1
			g.events.clear()
	if g.wave!=3 or not g.build(g.map.sites[3],"mortar") or not g.build(g.map.sites[5],"pitch"):
		return fail("Crossing purchases")
	app.wave_income=app.earned()
	if not g.start_wave():return fail("Hook and haul")
	for tick in 258:
		g.step(.1)
		app.clock+=.1
		g.events.clear()
	app.rigs.sync(g,app.clock)
	for tick in 18:app._process(.1)
	if g.phase!="wave" or g.enemies.is_empty() or g.towers.size()!=4 or app.surveyor.zoom!=1.:
		return fail("No live 100% crossing view")
	for t in g.towers:
		var rig=app.rigs.instances.get(-t.id)
		if not rig or rig.temporary or t.stage!=1 or not rig.head or not rig.head.is_visible_in_tree():
			return fail("Incomplete post")
		if t.type=="comb" and (t.strip.is_empty() or t.deploy<.99):return fail("Strip has not deployed")
	app.overlay.snap_counters()
	app.overlay.queue_redraw()
	app.rigs.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	for settle in 3:await process_frame
	await RenderingServer.frame_post_draw
	var frame:=root.get_texture().get_image()
	if app.rigs.size!=SIZE or frame.get_size()!=SIZE or frame.save_png(args[0])!=OK:
		return fail("Native capture")
	print("Deadwater wave ",g.wave," / ",g.enemies.size()," live raiders / ",g.scrap," scrap / ",g.water," water / ",frame.get_size())
	app.queue_free()
	await process_frame
	quit()
