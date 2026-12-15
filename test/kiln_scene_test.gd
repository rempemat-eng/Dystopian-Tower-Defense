extends SceneTree
## Integration smoke test with the same input events and scene used for play.
var Map := preload("res://src/map.gd").new()
var app
var checks := 0
var failed := 0

func _initialize():
	call_deferred("run")

func check(ok:bool,what:String):
	checks += 1
	if not ok:
		failed += 1
		push_error(what)

func tap(point:Vector2):
	var event := InputEventMouseButton.new()
	event.position = point
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	root.push_input(event,true)
	event.pressed = false
	root.push_input(event,true)

func press(code:Key):
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	root.push_input(event,true)
	event.pressed = false
	root.push_input(event,true)

func drag_card(start:Vector2,finish:Vector2):
	var event := InputEventMouseButton.new()
	event.position = start
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	root.push_input(event,true)
	event.position = finish
	event.pressed = false
	root.push_input(event,true)

func refresh():
	app._process(0)
	await process_frame

func center(key:String) -> Vector2:
	return app.overlay.controls[key].get_center()

func run():
	app=preload("res://main.tscn").instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	for i in 4: await process_frame
	app = current_scene
	app.set_process(false)
	tap(center("regional"))
	await process_frame
	await process_frame
	check(app.regional and app.regional.desk.visible,"The line includes a way back to Classic")
	app.regional.desk.request.emit("classic")
	await refresh()
	tap(center("stop1"))
	await refresh()
	tap(center("depart"))
	await refresh()
	var g=app.game
	check(g.stop==1 and app.lesson=="place","Direct quarry entry has its own lesson")
	check("kilns" in app.overlay.behavior(4) and "quarry" in g.map.reason(Vector2(55,55)),"Local flight and placement hints")
	var pivot:=Map.screen(Vector2(g.fan.x,g.fan.z))
	for scale in [90,100,115]:
		app.prefs.scale=scale
		await refresh()
		tap(pivot)
		check(app.aiming,"Fan selects at each scale")
		for i in 36:
			var a:=i*PI/18
			var p:=Map.screen(Vector2(g.fan.x,g.fan.z)+5.*Vector2.from_angle(a))
			check(absf(angle_difference(app.wind.angle(p),a))<.0001,"Cursor bearing follows the road projection")
		tap(pivot+Vector2(0,120))
		check(not app.aiming and is_equal_approx(g.fan.angle,PI/2),"Bearing set")
	check(is_equal_approx(app.profile.restore().fan.angle,g.fan.angle),"Bearing in checkpoint")
	tap(center("repeater"))
	tap(Map.screen(app.tutor.first_site(g.map)))
	check(g.towers.size()==2 and app.lesson=="launch","Suggested Ratchet site is legal")
	# The prompt promises a shot at each slope before either truck joins.
	for grade in 2:
		var driver:Dictionary=g._make_enemy(g.convoy.r,1,grade)
		driver.distance=g.map.merge-2.
		g._position(driver)
		check(g._target(g.towers.back())==driver,"Ratchet sees approach %d above the scales"%grade)
		g.enemies.erase(driver)
	press(KEY_SPACE)
	press(KEY_G)
	check(not app.aiming,"Cannot turn fan during traffic")
	for i in 850:
		app._process(.125)
		if app.tutor.practicing():break
	check(g.phase=="build" and g.wave==2 and app.lesson=="chalk","Rehearsal before wave two")
	var bank:int=g.scrap
	var water:int=g.water
	press(KEY_G)
	press(KEY_SPACE)
	check(not app.aiming and g.phase=="build","Cannot skip the moving demonstration by launching")
	for i in 40:app._process(.125)
	await refresh()
	check(app.lesson=="vent" and app.game.dust.size()>=4,"Moving tipper drops actual dust")
	var before:int=app.game.dust.size()
	# The rehearsal frames the entire map. Hit the fan at its new projection.
	pivot=Map.screen(Vector2(app.game.fan.x,app.game.fan.z))
	tap(pivot)
	tap(pivot-Vector2(0,105))
	check(app.aiming and app.game.dust.size()==before,"Missing the ring leaves the drill open")
	tap(app.tutor.aim)
	check(app.lesson=="swept" and app.game.dust.size()<before and not app.aiming,"Aim through ring clears the cloud")
	for i in 14:app._process(.125)
	await refresh()
	check(app.game==g and g.water==water and g.scrap==bank and g.enemies.is_empty() and g.dust.is_empty(),"Restore original build without extra income or damage")
	check(app.profile.kiln_complete and not app.profile.tutorial_complete,"Independent lesson flags")
	check(g.fan.angle!=PI/2 and is_equal_approx(g.fan.angle,app.profile.restore().fan.angle),"Rehearsal carries the wind into the checkpoint")
	press(KEY_G)
	check(app.aiming,"May freely re-aim")
	press(KEY_ESCAPE)
	press(KEY_SPACE)
	check(g.phase=="wave" and app.lesson=="" and app.game==g,"Dispatch on original board")
	app.profile.kiln_complete=false
	app.new_run(true)
	await refresh()
	check(app.lesson=="chalk","Resume before completing lesson")
	tap(app.tutor.skip_rect().get_center())
	check(app.game.wave==2 and app.game.phase=="build" and app.lesson=="" and app.profile.kiln_complete,"Skip returns to real build")
	app.new_run(false,[0,1,0])
	check(app.lesson=="place" and not app.game.fan and not app.wind.hit(pivot),"Pass never inherits fan")
	app.sound.mute(true)
	await create_timer(.25).timeout
	print("Quarry controls: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)
