extends SceneTree
## In a clean 1920 x 1080 window, run with -s test/road_photos.gd -- /tmp/roads.
## Use the 1.4.9 camera station at the north edge of the crossing.
## Scripted input through the first four waves, then a threshold hit on Cut wave six.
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
	if "--refresh-effects" in OS.get_cmdline_user_args() and label not in ["Spent","Dig","Dig-Play"]:return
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

func zoom_to(point:Vector2,zoom:float):
	app.surveyor.goto(point,zoom)
	for i in 14:app.surveyor.advance(.15)
	app.rigs.set_view(app.surveyor.zoom,app.surveyor.offset)

func auger():
	# Issue the real Cut dispatch in memory. The first load on the upper
	# approach is an Auger. Keep the camera fixed across the hit.
	station.records.results.deadwater={"Standard":Vector2i(2,17)}
	station.current=1
	app.profile.set_lesson_complete(1)
	app.new_run(false,[1,1,0])
	var g=app.game
	g.wave=6
	station.records.learn(Station.Commission.due(g,station.records))
	app.action("launch")
	app.wave_intro=0.
	app.cursor=Vector2(-999,-999)
	var drill:Dictionary={}
	for tick in 165:
		g.step(.1)
		app.clock+=.1
		g.events.clear()
		if drill.is_empty():
			for cab in g.enemies:
				if cab.type=="crawler" and cab.grade==0:
					drill=cab
					break
		if drill and drill.x>=-6.:break
	if not drill or drill.x< -6. or drill.hp<=0 or drill.burrowed:
		push_error("Could not reach the upper road with a surfaced Auger.")
		failed=true
		return
	var post:Dictionary=g.towers.front()
	var point:=Vector2(-4.25,-8.35)
	zoom_to(point,2.75)
	await snap("Auger")
	# Use the regular damage hook to guarantee a repeatable health
	# crossing without waiting for a particular refit or training order.
	g._hit(post,drill,drill.hp-roundi(.4*drill.max_hp),false)
	for i in 11:app._process(.1)
	if not drill.burrowed:
		push_error("The Auger did not dig.")
		failed=true
		return
	await snap("Dig")
	zoom_to(point,1.65)
	await snap("Dig-Play")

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
		# Bank the last wave's income for B instead of buying a refit.
		if wave==3:pilot.orders.orders.clear()
		pilot.prepare(g,true)
		app.action("launch")
		app.wave_intro=0.
		for tick in (100 if wave==4 else 2000):
			if g.phase!="wave":break
			pilot.act(g,true,tick)
			g.step(.1)
			app.clock+=.1
			g.events.clear()
	var point:Vector2=g.map.road[190]
	zoom_to(point,2.4)
	await snap("Ready")
	var key:=InputEventKey.new()
	key.keycode=KEY_B
	key.pressed=true
	app._input(key)
	app.cursor=Map.screen(point)
	await snap("Aim")
	var price:int=g.spell_cost("spill")
	var money:int=g.scrap
	app.click(app.cursor)
	if g.scrap!=money-price:
		push_error("The Spillway did not spend the listed scrap.")
		failed=true
	for i in 4:app._process(.1)
	if not g.spill or Vector2(g.spill.x,g.spill.z).distance_to(point)>.05:
		push_error("The Spillway did not land at the selected point on the road.")
		failed=true
	await snap("Spent")
	await auger()
	station.queue_free()
	await process_frame
	quit(int(failed))
