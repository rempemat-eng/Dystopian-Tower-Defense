extends SceneTree
## See menu_capture.sh. Use the script unchanged on both checkouts.
## Temporary profiles, route unlocks and duty results remain strictly in memory.
const Stage=preload("res://src/regional/line/linked.gd")
const Station=preload("res://src/regional/line/station.gd")
const Issue=preload("res://src/regional/line/commission.gd")
const Matrix=preload("res://test/frontier/line/west_matrix.gd")
const Scene=preload("res://main.tscn")
const Cards=preload("res://src/regional/line/field_cards.gd")
var folder:String
var size:Vector2i
var live
var failures:=0
var args:PackedStringArray
var rendered:=0

func _initialize():
	root.unfocusable=true
	call_deferred("run")

func snap(file:String):
	var target=folder.path_join(file+".png")
	await RenderingServer.frame_post_draw
	var frame:Image
	if size.x==3456:
		# Capture the complete window, including any bars the game draws.
		# Do not resize the viewport or alter the project's aspect policy.
		if OS.get_environment("DUSTLINE_ISOLATED")!="1" or DisplayServer.screen_get_size()!=size:
			push_error("Need isolated 3456 display")
			quit(1)
			return
		await process_frame
		var screen=DisplayServer.screen_get_image(0)
		if not screen or screen.get_size()!=size:
			failures+=1
			push_error("No complete native window")
			quit(1)
			return
		frame=screen
	else:frame=root.get_texture().get_image()
	if frame.get_size()!=size or frame.save_png(target)!=OK:
		failures+=1
		push_error("Failed to capture "+target+" "+str(frame.get_size()))
	else:
		rendered+=1
		print("Saved ",file,"  ",frame.get_size()," t=",Time.get_ticks_msec()*.001)

func set_app(app):
	app.profile_path=""
	root.add_child(app)
	freeze(app)

func freeze(app):
	app.set_process(false)
	app.set_process_input(false)
	app.cursor=Vector2(-999,-999)
	app.sound.mute(true)
	app.prefs.graphics=2
	app.quality.configure(2,false)
	app._apply_graphics()

func issue(g,short:=false):
	var r=Station.Book.new(false)
	if not Issue.issue(g,r,g.stop,short):
		failures+=1
		push_error("Duty missing")

func title():
	var app=Scene.instantiate()
	set_app(app)
	app.profile.seen_intro=true
	app.prefs.line_stop=1
	app.overlay.queue_redraw()
	app.title_scene.set_process(false)
	app.title_scene._process(.05)
	app.title_scene.view.render_target_update_mode=SubViewport.UPDATE_ONCE
	await process_frame
	if "classic-only" not in args:
		await snap("Title")
		if "1.4.9" in args:
			app.queue_free()
			await process_frame
			return
		app.action("settings")
		app.overlay.queue_redraw()
		await process_frame
		await snap("Settings")
		app.action("resume")
	app.action("catalog")
	app.overlay.queue_redraw()
	await process_frame
	await snap("ClassicGuide")
	app.queue_free()
	await process_frame

func route():
	var s=Station.new(false)
	root.add_child(s)
	for i in 3:await process_frame
	var book=s.records
	for i in 6:
		book.results[book.IDS[i]]={"Standard":Vector2i(2+i%2,13+i)}
	book.learn(Cards.CARDS.keys())
	s.desk.stop=6
	s.desk.show_map()
	await process_frame
	await snap("Route")
	s._page("archive")
	var guide=s.panel
	guide.select_card(guide.listing.find("t:repeater"))
	await process_frame
	await snap("Guide")
	guide.dismiss()
	await process_frame
	s._page("training")
	await process_frame
	await snap("Training")
	s.panel.close()
	await process_frame
	s._page("roster")
	await process_frame
	if s.panel:await snap("Loadout")
	s.queue_free()
	await process_frame

func play_image(file:String):
	# Refresh navigation and selection exactly as a live frame would.
	# The reference pilot has already advanced the simulation.
	if "1.4.9" in args:live._process(0.)
	live.rigs.sync(live.game,live.clock)
	live.rigs.render_target_update_mode=SubViewport.UPDATE_ONCE
	live.overlay.snap_counters()
	live.overlay.queue_redraw()
	live.tutor.queue_redraw()
	await process_frame
	if live.modal in ["won","lost"]:
		live.overlay._process(1.1)
		live.overlay.queue_redraw()
		await process_frame
	await snap(file)

# Enter through the campaign itself. Its ordinary settlement routine must
# award the result and open Limekiln Cut before either screen is captured.
func campaign():
	await title()
	var station=Station.new(false)
	root.add_child(station)
	station.set_process(false)
	await process_frame
	await process_frame
	station.records.teach("deadwater")
	station.desk.mode=1
	station.desk.selected_stop(0)
	station.desk.issue()
	for i in 6:
		await process_frame
		if station.active:break
	live=station.active
	if not live:
		failures+=1
		push_error("No campaign watch")
		return
	freeze(live)
	live.overlay.set_process(false)
	live.rigs.render_target_update_mode=SubViewport.UPDATE_DISABLED
	if not await watch(false,station.records):return
	live.action("restart")
	if live.modal!="" or live.game.wave!=1:
		failures+=1
		push_error("Deadwater restart failed")
		return
	if not await watch(true,station.records):return
	if not station.records.cleared(0) or not station.records.available(1) or not live.overlay.controls.has("next_stop"):
		failures+=1
		push_error("No next stop on the campaign victory screen")
		return
	live.action("route")
	for i in 8:
		await process_frame
		if not station.starting and station.desk.visible:break
	if station.desk.stop!=1 or not station.desk.visible:
		failures+=1
		push_error("Campaign did not return to Limekiln Cut")
		return
	await snap("Route")
	station.queue_free()

# Replay both Standard reference orders, including the actual final leak.
# Never substitute the 1.4.8 layout examples for these dispatches.
func watch(good:bool,records)->bool:
	# Load on demand. The earlier comparison checkout predates the pilots.
	var pilot=load("res://test/frontier/line/pass_pilot.gd").new()
	var g=live.game
	if good:
		live.selected=g.towers.front().id
		await play_image("Refit")
		live.selected=-1
	for wave in range(1,11):
		if g.phase!="build":break
		# Acknowledge each first-appearance card without a blocking input.
		records.learn(Issue.due(g,records))
		pilot.prepare(g,good)
		live.action("launch")
		live.wave_intro=0.
		for tick in 2000:
			if g.phase!="wave":break
			pilot.act(g,good,tick)
			g.step(.1)
			live.clock+=.1
			for e in g.events:
				if e.kind=="leak":
					live.overlay.pressure_loss(e.get("lost",e.value),e.get("unit",""),e.get("forfeit",0))
			g.events.clear()
			if good and wave==1 and tick==179:
				live.action("pause")
				await play_image("Pause")
				live.action("route")
				if live.modal!="leave":
					push_error("Missing Leave confirmation")
					return false
				await play_image("Leave")
				live.action("resume")
				if live.modal=="pause":live.action("resume")
				if live.modal!="":
					push_error("Could not resume after cancelling Leave")
					return false
		print("Standard ", "GOOD" if good else "WEAK", " wave ",wave," ",g.water,"/",g.scrap," ",g.phase)
	if g.phase!=("won" if good else "lost"):
		push_error("Unexpected Standard result "+g.phase)
		return false
	live._close_shift()
	await play_image("Victory" if good else "Defeat")
	return true

func do_shift(win:bool):
	live.profile.set_lesson_complete(0)
	live.new_run(false,[0,1,0])
	var g=live.game
	var d=Matrix.Driver.new(Matrix.ORDERS[0] if win else "",win)
	d.orders=Matrix.ORDERS[0].split(" ",false) if win else PackedStringArray()
	d.g=g
	d.signed_out=true
	d.field_orders=3
	d.use_repairs=win and args[0]=="after"
	d.use_spills=win and args[0]=="after"
	if win and "pause-only" not in args:
		live.rigs.sync(g,live.clock)
		live.rigs.render_target_update_mode=SubViewport.UPDATE_ONCE
		var card=Cards.new()
		root.add_child(card)
		card.show_cards(["t:repeater","t:mortar","t:winch"],false)
		await process_frame
		await snap("Crew")
		card.queue_free()
		await process_frame
		live.selected=g.towers.front().id
		await play_image("Refit")
		live.selected=-1
	for wave in range(1,11):
		# Optional layout fixture. Exercise the real result screens without
		# waiting for another shift. Never used for balance evidence.
		if "layout" in args and (not win or wave>1):
			g.wave=10 if win else 9
			g.water=15 if win else 3
			if win:
				g.pickups.saved=22
				g.ledger.salvage=672
			live.action("launch")
			live.wave_intro=0.
			if not win:
				g.last_leak="Bowser"
				g.water=0
			g._finish_wave()
			break
		if g.phase!="build":break
		d.prepare_profile("Second crossing")
		live.action("launch")
		live.wave_intro=0.
		if g.phase!="wave":
			push_error("No dispatch")
			failures+=1
			return
		while g.phase=="wave" and d.clock<150.:
			d.act()
			g.step(.25)
			d.clock+=.25
			d.elapsed+=.25
			g.events.clear()
			if win and wave==1 and d.clock==18.:
				live.clock=d.elapsed
				live.action("pause")
				await play_image("Pause")
				if "pause-only" in args:return
				live.action("resume")
		live.clock=d.elapsed
		if g.phase=="build":
			live.paid=live.earned()-live.wave_income
			live.wave_clear=1.12
			if wave==1 and win:await play_image("Clear")
			for w in g.wrecks.duplicate():
				if win:g.collect(w.id)
			live.wave_clear=0.
		print("Wave ",wave,"  ",g.water,"/",g.scrap," ",g.phase)
	if g.phase!=("won" if win else "lost"):
		failures+=1
		push_error("Unexpected result "+g.phase)
		return
	live._close_shift()
	await play_image("Victory" if win else "Defeat")

func run():
	args=OS.get_cmdline_user_args()
	if args.size()<2 or args[0] not in ["before","after"] or args[1] not in ["1920","3456"] or OS.get_environment("DUSTLINE_SCREENSHOT_DIR").is_empty():
		push_error("Use menu_capture.sh before|after 1920|3456 [desk|play]")
		quit(2)
		return
	size=Vector2i(3456,2168) if args[1]=="3456" else Vector2i(1920,1080)
	folder=OS.get_environment("DUSTLINE_SCREENSHOT_DIR").path_join(args[0]).path_join(str(size.x))
	DirAccess.make_dir_recursive_absolute(folder)
	root.mode=Window.MODE_WINDOWED
	root.size=size
	root.position=Vector2i.ZERO
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	for i in 2:await process_frame
	print("Root ",root.size, " target ",size," ",folder)
	if root.size!=size:quit(3);return
	var full:="1.4.9" in args
	if full:
		await campaign()
	elif "play" not in args and "pause-only" not in args:
		await title()
		if "classic-only" not in args:await route()
	if not full and "desk" not in args and "classic-only" not in args:
		live=Stage.new()
		live.commission=issue
		set_app(live)
		live.overlay.set_process(false)
		live.rigs.render_target_update_mode=SubViewport.UPDATE_DISABLED
		await process_frame
		await do_shift(true)
		if "pause-only" not in args:await do_shift(false)
	var expected:int=13
	if "desk" in args:expected=7
	if "play" in args:expected=6
	if "pause-only" in args or "classic-only" in args:expected=1
	if full:expected=7
	if rendered!=expected:
		push_error("Rendered %d of %d expected panels"%[rendered,expected])
		failures+=1
	print("Completed ",failures," failures")
	quit(int(failures>0))
