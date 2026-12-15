extends SceneTree
## Both registers share the catalogue. The van signs against the live
## dispatch, never the stop currently selected behind it on the route.
const G=preload("res://src/game.gd")
var checks:=0
var failed:=0
var app
var ui

func _initialize():
	call_deferred("run")

func check(value:bool,why:String):
	checks+=1
	if not value:
		failed+=1
		push_error(why)

func paint():
	ui.queue_redraw()
	await process_frame
	await process_frame
	var occupied:=[]
	for key in ui.controls:
		var rect:Rect2=ui.controls[key]
		var valid:bool=Rect2(0,0,1280,720).encloses(rect) and ui.hit(rect.get_center())==key
		for other in occupied:
			if rect.intersects(other):valid=false
		occupied.append(rect)
		check(valid,"%s / %s at %d%%"%[app.modal,key,app.prefs.scale])

func run():
	app=preload("res://main.tscn").instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.sound.mute(true)
	ui=app.overlay
	for stop in G.Map.MAPS.size():
		var cleared:=G.new(stop)
		cleared.phase="won"
		check(app.profile.finish(cleared),"Open transfers")
		app.profile.set_lesson_complete(stop)
	app.action("route")
	app.action("stop3")
	app.action("staff")
	var day:Array=app.profile.shift(3)
	for scale in app.SCALES:
		app.prefs.scale=scale
		await paint()
		check("day" in ui.controls and "night" in ui.controls and "slot5" in ui.controls,"Two shifts and a full register")
	app.action("night")
	app.action("slot1")
	app.action("issue1")
	check(app.profile.shift_index(3)==1 and app.profile.shift(3)[1]=="comb","Night amendment")
	app.action("day")
	check(app.profile.shift(3)==day,"Day keys stay intact")
	for stop in G.Map.MAPS.size():
		app.stop=stop
		for mode in 3:
			app.mode=mode
			check(ui.opening_forecast()==ui.forecast(G.new(stop,mode)),"Opener follows route and mode")
	app.new_run(false,[1,1,G.CREW_VAN])
	app.stop=0
	var g=app.game
	g.wave=7
	check("Crew van" in ui.repair_hint(g),"Repair before first paint uses current fitting")
	await paint()
	check("repair" not in ui.controls and "Crew van" in ui.ledger_rows().back()[0],"No repair bill or button")
	check("van_pause" in ui.controls,"The ready strip is a real control")
	var plate:Vector2=ui.controls.van_pause.get_center()
	check(not app.on_board(plate),"Do not buy a crew behind the ready key")
	app.click(plate)
	check(app.modal=="pause","The ready strip follows P")
	g.wave=G.RELIEF_WAVE-1
	await paint()
	check("van" not in ui.controls,"No early transfer")
	g.wave+=1
	g.phase="wave"
	await paint()
	check("van" not in ui.controls,"No changes on a live road")
	g.phase="build"
	var prior:Array=app.profile.shift(g.stop)
	for scale in app.SCALES:
		app.prefs.scale=scale
		await paint()
		check("van" in ui.controls,"Van at build")
		app.action("van")
		await paint()
		check(app.modal=="relief" and "slot0" not in ui.controls and "slot1" in ui.controls,"Cannot release the gate watch")
		check("issue0" not in ui.controls and "issue1" in ui.controls and "swap" not in ui.controls,"Only relief crews available")
		app.action("issue1")
		await paint()
		check("swap" in ui.controls and app.reserve=="comb" and g.loadout==prior,"Preview is reversible")
		app.action("resume")
		check(app.modal=="pause" and app.reserve=="" and g.loadout==prior,"Back clears the pending pick")
	app.action("van")
	app.action("issue1")
	app.action("swap")
	check(g.relieved and g.loadout[1]=="comb" and app.profile.shift(g.stop)==prior,"One confirmed change on this dispatch only")
	await paint()
	check("van_pause" not in ui.controls,"Strip retires when the shift is covered")
	app.action("pause")
	await paint()
	check("van" not in ui.controls,"No second transfer")
	app.sound._music.stop()
	app.queue_free()
	await process_frame
	print("Register UI: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
