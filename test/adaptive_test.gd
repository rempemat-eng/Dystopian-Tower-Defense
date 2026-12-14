extends SceneTree
## Optional graphical smoke test. Induce slow presentation on fast hosts.
## This is a controller test, never a frame time measurement.
var checks:=0
var failed:=0

func _initialize():call_deferred("run")

func check(ok:bool,why:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(why)

func run():
	if DisplayServer.get_name()=="headless":
		push_error("Run the adaptive test with a display")
		quit(1)
		return
	var app=preload("res://main.tscn").instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.sound.mute(true)
	app.profile.set_lesson_complete(3,true)
	app.new_run(false,[3,1,0])
	app.action("speed")
	app.action("launch")
	var begun:=Time.get_ticks_usec()
	var tick:=begun
	check(app.quality.automatic and app.quality.tier==2,"Default is adaptive High")
	var phase=app.game
	var old_tier:=2
	while app.quality.tier>0 and Time.get_ticks_usec()-begun<15000000:
		OS.delay_msec(22)
		await process_frame
		if app.quality.tier==old_tier:continue
		var now:=Time.get_ticks_usec()
		print("AUTO ",app.rigs.size," after ",(now-tick)/1000," ms")
		check(now-tick>=2950000,"2x cannot halve the wall-clock threshold")
		check(app.quality.tier==old_tier-1,"Single step")
		old_tier=app.quality.tier
		tick=now
		check(app.game==phase and app.game.phase=="wave" and app.speed==2,"Same live run")
		check(app.rigs.size==app.quality.native_size(root.size) and app.prefs.graphics==2,"World stays native, ceiling stays")
	check(old_tier==0,"Reached Low")
	app.action("pause")
	app.action("settings")
	await process_frame
	await process_frame
	var at:Vector2=app.overlay.controls.graphics2.get_center()
	app.click(at)
	check(app.quality.tier==2 and app.rigs.sun.shadow_enabled,"Click to retry High")
	app.action("resume")
	app.action("resume")
	await process_frame
	check(app.modal.is_empty() and app.game==phase,"Resume after tier change")
	app.sound._music.stop()
	app.set_process(false)
	app.sound.mute(true)
	await create_timer(.35).timeout
	app.queue_free()
	await process_frame
	print("Adaptive display: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
