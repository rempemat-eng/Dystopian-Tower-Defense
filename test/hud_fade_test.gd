extends SceneTree
## Exercise real Settings, playing, and pointer routing without a save file.
var checks:=0
var failures:=0
var app
var ui
func _initialize():call_deferred("run")
func check(test:bool,what:String):
	checks+=1
	if not test:
		failures+=1
		push_error(what)
func key(code:int,echo:=false):
	var k:=InputEventKey.new()
	k.keycode=code
	k.pressed=true
	k.echo=echo
	app._input(k)
func wait_for_bars():
	app.cursor=Vector2(458,391)
	for i in 20:ui.fold(.1)
func run():
	app=preload("res://main.tscn").instantiate()
	app.profile_path=""
	root.add_child(app)
	app.set_process(false)
	ui=app.overlay
	app.sound.mute(true)
	for i in 4:app.profile.set_lesson_complete(i)
	app.new_run()
	app.tutor.close()
	app.action("pause")
	app.action("settings")
	for scale in app.SCALES:
		app.prefs.scale=scale
		app._process(0.)
		await process_frame
		var p:Vector2=ui.controls.fade_hud.get_center()
		check(ui.hit(p)=="fade_hud","Unique Settings switch at %d"%scale)
		app.click(p)
		check(app.prefs.fade_hud and app.modal=="settings","Setting takes effect without closing")
		wait_for_bars()
		check(ui.self_modulate.a==1.,"Never fade Settings")
		key(KEY_F8)
		check(not app.prefs.fade_hud,"Key and switch share state")
	app.action("resume")
	if app.modal=="pause":app.action("resume")
	app.cancel()
	app.duration=0.
	ui.snap_counters()
	wait_for_bars()
	check(ui.self_modulate.a==1.,"Off by default")
	key(KEY_F8)
	key(KEY_F8,true)
	check(app.prefs.fade_hud,"Ignore key repeats")
	app.cursor=Vector2(620,400)
	ui.fold(1.52)
	check(ui.self_modulate.a>0. and ui.self_modulate.a<1.,"Gradual alpha change")
	for scale in app.SCALES:
		app.prefs.scale=scale
		for y in [41,690]:
			wait_for_bars()
			check(ui.self_modulate.a==0.,"Full fade at %d"%scale)
			var motion:=InputEventMouseMotion.new()
			motion.position=Vector2(324,y)
			app._input(motion)
			check(ui.self_modulate.a==1.,"Immediate edge wake")
			for i in 20:ui.fold(.1)
			check(ui.self_modulate.a==1.,"Never fade a hovered control")
	wait_for_bars()
	app._process(.02)
	check(app.navigation.self_modulate.a==0. and app.ground.self_modulate.a==0. and app.wind.self_modulate.a==0.,"Zoom and planning marks leave a clean board")
	app.cursor=app.navigation._frame.get_center()
	app._process(.02)
	check(app.navigation.self_modulate.a==1.,"Zoom rocker wakes on hover at every screen position")
	wait_for_bars()
	key(KEY_SHIFT)
	check(ui.self_modulate.a==1.,"A key wakes the HUD")
	app.chosen="repeater"
	wait_for_bars()
	check(ui.self_modulate.a==1.,"Placement retains price and cancel")
	app.cancel()
	wait_for_bars()
	app.game.water-=1
	ui.fold(.01)
	check(ui.self_modulate.a==1.,"Immediate loss wake")
	ui.snap_counters()
	app.game.phase="wave"
	app.game.water=3
	wait_for_bars()
	check(ui.self_modulate.a==1.,"Always show a critical reserve")
	app.game.water=8
	app.game.enemies.append({"warning":.8})
	wait_for_bars()
	check(ui.self_modulate.a==1.,"Keep machine warning visible")
	app.game.enemies.clear()
	app.queue_free()
	await process_frame
	print("HUD fade: %d checks, %d failed"%[checks,failures])
	quit(int(failures>0))
