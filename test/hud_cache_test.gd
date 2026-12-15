extends SceneTree
## Exercise the actual preset switches and retained live HUD. This test uses no save file.
var app
var ui
var checks:=0
var failures:=0
var paints:=0

func _initialize():
	call_deferred("run")

func check(ok:bool,detail:String):
	checks+=1
	if not ok:
		failures+=1
		push_error(detail)

func refresh():
	app._process(0.)
	await process_frame

func run():
	app=preload("res://main.tscn").instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.prefs.muted=true
	app.sound.mute(true)
	for i in 4:app.profile.set_lesson_complete(i)
	ui=app.overlay
	ui.draw.connect(func():paints+=1)
	ui.set_process(false)
	app.cursor=Vector2(-300,-300)
	app.new_run()
	app.action("pause")
	for scale in app.SCALES:
		app.prefs.scale=scale
		for tier in [2,1,0]:
			app.action("settings")
			await refresh()
			for id in ["graphics0","graphics1","graphics2","auto_graphics"]:
				var rect:Rect2=ui.controls[id]
				check(ui.hit(rect.get_center())==id and Rect2(0,0,1280,720).encloses(rect),"Preset control fits and is clickable")
			app.click(ui.controls["graphics"+str(tier)].get_center())
			await refresh()
			check(app.prefs.graphics==tier and app.quality.tier==tier and app.rigs.size==app.quality.DESIGN,"Chosen preset sets scene resolution")
			check(ui.book.get_string_size(ui.DETAIL[tier],HORIZONTAL_ALIGNMENT_LEFT,-1,18).x<=466,"Detail line fits")
			var enabled:bool=app.prefs.auto_graphics
			app.click(ui.controls.auto_graphics.get_center())
			check(app.quality.automatic!=enabled and app.prefs.auto_graphics!=enabled,"Auto switch updates preference and runtime")
			app.action("resume")
			await refresh()
			check(app.modal=="pause" and ui.controls.has("shadows")== (tier==2),"Manual shadows only available on High")
			var old:bool=app.prefs.shadows
			app.action("shadows")
			check((app.prefs.shadows!=old)== (tier==2) and app.rigs.sun.shadow_enabled== (tier==2 and not old),"Shadow hot path respects the preset")
	# Force turnover with a retained canvas still on screen. Compatibility
	# logs "mesh is null" when a queued plate resource has been dropped.
	var on_screen:WeakRef=weakref(ui._visible_plates[0])
	var elsewhere:Array[ArrayMesh]=[]
	for i in ui.PLATE_LIMIT+1:
		ui.plate_mesh(Rect2(110+i,100,45,32),ui.WELL,4,elsewhere)
	check(ui._plates.size()<=ui.PLATE_LIMIT and on_screen.get_ref()!=null,"Live pause meshes survive cache eviction")
	app.action("resume")
	await refresh()
	await refresh()
	check(on_screen.get_ref()==null,"Release old plates when their canvas repaints")
	app.prefs.scale=100
	for stop in 4:
		app.new_run(false,[stop,1,0])
		var g=app.game
		g.wave=10
		g.start_wave()
		ui.snap_counters()
		for i in 3:await refresh()
		var first:=paints
		for i in 8:await refresh()
		check(first==paints,"Idle HUD retains its draw list")
		var plates:int=ui._plates.size()
		app.speed=2
		await refresh()
		check(paints==first+1,"Changing a symbol refreshes the retained HUD")
		app.speed=1
		await refresh()
		check(ui._plates.size()==plates and plates<=ui.PLATE_LIMIT,"A repeated state reuses stamped meshes")
		var at:Vector2=ui.controls.speed.get_center()
		app.cursor=at
		await refresh()
		check(paints==first+3,"Entering a control refreshes its hint")
		app.cursor=Vector2(-300,-300)
		for i in 6:
			g.step(.75)
			await refresh()
			check(g.remaining==ui._remaining,"Cached inbound roster reconciles with simulation")
			if g.enemies:
				g._kill(g.enemies.front())
				await refresh()
				check(g.remaining==ui._remaining,"Roster updates on a kill")
		for choices in ui._plates.values():
			for mesh in choices.values():
				check(mesh.get_surface_count()==1,"One surface per stamped plate")
	print("HUD cache: %d checks, %d failed"%[checks,failures])
	quit(1 if failures else 0)
