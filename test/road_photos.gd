extends SceneTree
## In a clean 1920 x 1080 window, run with -s test/road_photos.gd -- /tmp/roads.
## To compare an earlier version, run this same script from that project.
const Station=preload("res://src/regional/line/station.gd")
const Map=preload("res://src/map.gd")
const Pilot=preload("res://test/frontier/line/pass_pilot.gd")
var station:=Station.new(false)
var app
var folder:String
var failed:=false

func _initialize():
	call_deferred("run")

func snap(label:String):
	app._process(0.)
	app.rigs.render_target_update_mode=SubViewport.UPDATE_ONCE
	app.overlay.snap_counters()
	app.overlay.queue_redraw()
	app.ground.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var frame:=root.get_texture().get_image()
	if frame.get_size()!=Vector2i(1920,1080) or frame.save_png(folder.path_join(label+".png"))!=OK:
		push_error("Could not capture "+label)
		failed=true
	print(label," ",app.game.wave," ",app.game.phase," ",app.game.water," ",app.surveyor.zoom," ",Time.get_ticks_msec())

func run():
	folder=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(folder)
	root.add_child(station)
	station.set_process(false)
	for i in 2:await process_frame
	station.records.teach("deadwater")
	station.desk.mode=1
	station.desk.selected_stop(0)
	station.desk.issue()
	for i in 6:
		await process_frame
		if station.active:break
	app=station.active
	app.set_process(false)
	app.set_process_input(false)
	app.overlay.set_process(false)
	app.sound.mute(true)
	app.cursor=Vector2(-999,-999)
	app.quality.configure(2,false)
	app._apply_graphics()
	await snap("Fit")
	var pilot:=Pilot.new()
	var g=app.game
	for wave in range(1,5):
		station.records.learn(Station.Commission.due(g,station.records))
		pilot.prepare(g,true)
		app.action("launch")
		app.wave_intro=0.
		for tick in (100 if wave==4 else 2000):
			if g.phase!="wave":break
			pilot.act(g,true,tick)
			g.step(.1)
			app.clock+=.1
			g.events.clear()
	var valve:int=g.map.SPILL_SITES[1]
	var point:Vector2=g.map.road[valve]
	app.surveyor.goto(point,2.4)
	for i in 14:app.surveyor.advance(.15)
	app.rigs.set_view(app.surveyor.zoom,app.surveyor.offset)
	await snap("Ready")
	var key:=InputEventKey.new()
	key.keycode=KEY_B
	key.pressed=true
	app._input(key)
	app.cursor=Map.screen(point)
	await snap("Aim")
	app.click(app.cursor)
	for i in 4:app._process(.1)
	if g.charged or not g.spill or g.spill.radius!=g.spill_radius(true):
		push_error("The Spillway did not catch the grate.")
		failed=true
	await snap("Spent")
	station.queue_free()
	await process_frame
	quit(int(failed))
