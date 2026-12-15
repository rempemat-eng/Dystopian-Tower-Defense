extends SceneTree
## Drive the actual HUD, map projection, directional light and live view.
const Map=preload("res://src/map.gd")
const Lens=preload("res://src/surveyor.gd")
const CENTER=Lens.CENTER
var app
var checks:=0
var failed:=0

func check(ok:bool,why:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(why)

func _initialize():call_deferred("run")

func project(at:Vector2,h:=0.) -> Vector2:
	var point:Vector3=app.rigs.world.to_global(Vector3(at.x,h,at.y))
	return app.rigs.stage_camera.unproject_position(point)*Lens.FRAME/Vector2(app.rigs.size)

func geometry(label:String):
	var sun:Vector3=app.rigs.sun.position
	var ray:Vector3=app.rigs.world.global_basis.inverse()*app.rigs.sun.global_basis.z
	check(ray.normalized().distance_to(sun.normalized())<.00001,"Cast and contact shadow rays "+label)
	var start:Vector2=app.game.map.start_site
	var end:Vector2=app.game.map.DEPOT
	for p in [start,Map.ground(CENTER),end]:
		check(project(p).distance_to(Map.screen(p))<.003,"Map alignment "+label)
		for h in [.12,1.31,2.55]:
			check(project(p,h).distance_to(Map.screen(p)-Map.lift(h))<.003,"Height alignment "+label)
		check(Map.ground(project(p)).distance_to(p)<.001,"Reverse projection "+label)
	if app.surveyor.zoom==1.:
		var centre:=project(start,1.31)
		var radius:=centre.distance_to(project(start+Vector2.RIGHT,1.31))
		for i in 16:
			var p:=project(start+Vector2.from_angle(i*TAU/16.),1.31)
			check(absf(p.distance_to(centre)-radius)<.003,"Round roof "+label)
		var a:=Vector2(-13.4,6.05)
		var b:=Vector2(15.8,-8.27)
		for i in 13:
			var t:=i/12.
			check(project(a.lerp(b,t)).distance_to(project(a).lerp(project(b),t))<.003,"Straight diagonal "+label)
		for site:Vector2 in app.game.map.sites:
			check(Rect2(Vector2.ZERO,Lens.FRAME).has_point(project(site)),"Build site visible at Fit "+label)

func key():
	var e:=InputEventKey.new()
	e.keycode=KEY_K
	e.pressed=true
	app._input(e)

func change(index:int,paused:bool):
	var here:=Map.ground(CENTER)
	var stamp:float=app.clock
	var before:=Map.pitch
	var label:="%s / %s / %s"%[app.game.map.id,app.surveyor.zoom,index]
	key()
	check(app.prefs.tilt==index and Map.pitch==before,"Change starts at the visible angle "+label)
	for i in 4:
		app._process(.08)
		check(project(here).distance_to(CENTER)<.005,"Centre tracked "+label)
		check((app.modal=="pause")==paused,"Preserve pause "+label)
		if i==1:check(is_equal_approx(Map.pitch,(before+Map.TILTS[index])*.5),"Smooth midpoint "+label)
	check(is_equal_approx(Map.pitch,Map.TILTS[index]) and not app.surveyor.tilting(),"Settles in 320 ms "+label)
	check(is_equal_approx(stamp,app.clock)==paused,"Independent of simulation time "+label)
	check(absf(asin(app.rigs.stage_camera.global_basis.z.y)-Map.TILTS[index])<.00001,"Measured pitch "+label)
	if app.rigs.plate:
		check(app.rigs.plate.matches(app.rigs.stage_camera),"No stale plate "+label)
	geometry(label)

func placement():
	# A live card drag must land at the real survey point, including on the
	# numbered pads. Move the mouse to the same spot after each rotation.
	var map=app.game.map
	var crew:Dictionary=app.game.towers[0]
	var post:=Vector2(crew.x,crew.z)
	var kit:=preload("res://src/depots.gd")
	var top:=kit.height(crew.type,crew.level,crew.branch)
	app.chosen="repeater"
	app.dragging=true
	for zoom in [1.,Lens.PLAY_ZOOM,3.]:
		for index in [1,2,0]:
			app.set_tilt(index,true)
			var site:Vector2=map.sites[1]
			app.surveyor.goto(site,zoom)
			for i in 12:app.surveyor.advance(.15)
			app.rigs.set_view(app.surveyor.zoom,app.surveyor.offset)
			app.cursor=project(site)
			app._process(0.)
			var label:="%s / %s / %s"%[map.id,zoom,index]
			check(app.on_board(app.cursor) and app.rigs.ghost_type=="repeater","Drag reaches surveyed ground "+label)
			var snapped:Vector2=app.game.rules.snap(map,site)
			var mesh:Vector3=app.rigs.ghost.global_position
			check(mesh.distance_to(Map.stage(Vector3(snapped.x,.12,snapped.y)))<.001,"Ghost anchors to cursor "+label)
			for i in 8:
				var reach:=Vector2.from_angle(TAU*i/8.)*float(crew.range)
				var tip:=Map.screen(post)+Map.pixels()*reach
				check(project(post+reach).distance_to(tip)<.005,"Range projection "+label)
			if zoom==1.:
				check(app.tower_at_pixel(project(post))==crew.id,"Foot picking "+label)
				check(app.tower_at_pixel(project(post,top*Map.tower_scale()))==crew.id,"Raised picking "+label)
	app.dragging=false
	app.cancel()
	app._play_view()

func run():
	app=preload("res://main.tscn").instantiate()
	app.profile_path=""
	root.add_child(app)
	app.set_process(false)
	app.prefs.muted=true
	app.sound.mute(true)
	app.profile.prefs.auto_graphics=false
	for stop in 4:
		app.new_run(false,[stop,1,0])
		app.tutor.finish()
		app._update_pref("graphics"+str(stop%3))
		placement()
		var screened:=Vector2(4.96,-2.21)
		app.rigs.preview("repeater",screened,true)
		check(app.rigs.green.no_depth_test==(stop==3),"Only the Works return can mask a preview")
		if stop==3:
			var post:Dictionary=app.game.towers[0].duplicate()
			post.x=screened.x
			post.z=screened.y
			app.rigs.survey(post,false)
			check(app.rigs._survey.material_override.no_depth_test,"Survey corners remain visible on the low road")
			app.rigs.survey(app.game.towers[0],false)
			check(not app.rigs._survey.material_override.no_depth_test,"Unmasked selection keeps ground depth")
			app.rigs.preview("repeater",Vector2(4.9,2.9),true)
			check(not app.rigs.green.no_depth_test,"The near bank needs no depth exception")
		app.rigs.preview("",Vector2.ZERO,false)
		app.action("launch")
		check(app.game.phase=="wave","Mid-wave")
		app._process(.01)
		change(1,false)
		change(2,false)
		change(0,false)
		app.action("pause")
		for z in [1.,1.65,2.17,3.]:
			app.surveyor.goto(Vector2(25.,-12.),z)
			for i in 12:app.surveyor.advance(.15)
			app.rigs.set_view(app.surveyor.zoom,app.surveyor.offset)
			change(1,true)
			change(2,true)
			change(0,true)
		app.action("resume")
		app._play_view()
		var before:=Map.ground(CENTER)
		key()
		app._process(.095)
		var interim:=Map.pitch
		key()
		check(interim==Map.pitch,"No jump on interruption")
		app._process(.33)
		check(project(before).distance_to(CENTER)<.005 and Map.pitch==Map.TILTS[2],"Interrupt and finish")
		app.set_tilt(0,true)
	app.queue_free()
	await process_frame
	await process_frame
	print("Tilt: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
