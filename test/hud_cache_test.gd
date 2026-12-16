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
	check(ui.TILTS.size()==3 and ui.CAMERA_KEYS.contains("K   /   Tilt"),"Quick help identifies the tilt key")
	check(ui.font.get_string_size(ui.CAMERA_KEYS,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x<=880,"Camera keys fit the quick help footer")
	for i in ui.TILTS.size():
		var caption:String=ui.TILTS[i]
		check(caption.ends_with("%d°"%roundi(rad_to_deg(ui.Map.TILTS[i]))),"Settings mark agrees with camera pitch")
		check(ui.font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x<=140,"Camera label fits its preset")
		check(ui.help_hint(i).contains(caption) and ui.help_hint(i).contains("K    /    Cycle camera tilt"),"Help hover names the shortcut and active setting")
	check(ui.heavy.get_string_size("FULL SCREEN",HORIZONTAL_ALIGNMENT_LEFT,-1,21).x<140 and ui.heavy.get_string_size("CAMERA TILT",HORIZONTAL_ALIGNMENT_LEFT,-1,21).x<155,"Display labels leave room for shortcuts")
	for scale in app.SCALES:
		app.prefs.scale=scale
		for tier in [2,1,0]:
			app.action("settings")
			await refresh()
			for id in ["graphics0","graphics1","graphics2","auto_graphics","tilt0","tilt1","tilt2","fullscreen","scale_up","scale_down"]:
				var rect:Rect2=ui.controls[id]
				check(ui.hit(rect.get_center())==id and Rect2(0,0,1280,720).encloses(rect),"Preset control fits and is clickable")
			app.click(ui.controls["graphics"+str(tier)].get_center())
			await refresh()
			check(app.prefs.graphics==tier and app.quality.tier==tier and app.rigs.size==app.quality.DESIGN,"Chosen preset sets scene resolution")
			check(ui.book.get_string_size(ui.DETAIL[tier],HORIZONTAL_ALIGNMENT_LEFT,-1,18).x<=466,"Detail line fits")
			var angle:int=[0,2,1][tier]
			app.click(ui.controls["tilt"+str(angle)].get_center())
			app._process(app.surveyor.TILT_TIME)
			await refresh()
			check(is_equal_approx(ui.Map.pitch,ui.Map.TILTS[angle]),"Paused board reaches the selected angle")
			check(app.prefs.tilt==angle and app.prefs.graphics==tier and app.prefs.scale==scale,"Tilt click is independent of detail and interface scale")
			check(app.modal=="settings" and ui.controls.has("tilt"+str(angle)),"Selecting tilt keeps Settings open")
			var enabled:bool=app.prefs.auto_graphics
			app.click(ui.controls.auto_graphics.get_center())
			check(app.quality.automatic!=enabled and app.prefs.auto_graphics!=enabled,"Auto switch updates preference and runtime")
			await refresh()
			check(app.modal=="settings" and ui.controls.has("shadows")== (tier==2),"Manual shadows only available on High")
			var old:bool=app.prefs.shadows
			app.action("shadows")
			check((app.prefs.shadows!=old)== (tier==2) and app.rigs.sun.shadow_enabled== (tier==2 and not old),"Shadow hot path respects the preset")
			app.action("resume")
			await refresh()
		var key:=InputEventKey.new()
		key.keycode=KEY_K
		key.pressed=true
		for expected in [1,2,0]:
			app._input(key)
			app._process(app.surveyor.TILT_TIME)
			check(app.modal=="pause" and app.prefs.tilt==expected and is_equal_approx(ui.Map.pitch,ui.Map.TILTS[expected]),"K cycles all three camera settings without unpausing")
		await refresh()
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
