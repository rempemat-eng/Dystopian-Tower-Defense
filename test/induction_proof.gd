extends SceneTree
## One first shift from the title into a live, lightly defended convoy.
## Follow the first approaching cab into the gate. No stats or
## effects are written by the photographer.
const SCENE=preload("res://main.tscn")
const Map=preload("res://src/map.gd")
const SIZE=Vector2i(1920,1080)
const OUT:="res://review/induction/"
var app
var dry:=false

func _initialize():
	root.unfocusable=true
	dry=DisplayServer.get_name()=="headless"
	call_deferred("run")

func fail(reason:String):
	push_error(reason)
	quit(1)

func snap(label:String):
	app.overlay.queue_redraw()
	app._process(0.)
	for i in 3:await process_frame
	if not dry:
		await RenderingServer.frame_post_draw
		var frame:=root.get_texture().get_image()
		if frame.get_size()!=SIZE or app.rigs.size!=SIZE or frame.save_png(OUT+label+".png")!=OK:
			fail("Expected native induction frame")
			return
	print(label," W",app.game.wave," ",app.game.water," water, ",app.game.scrap," scrap. ",app.lesson," ",app.notice if app.duration>0 else "")

func run():
	if not dry:DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	app=SCENE.instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.set_process_input(false)
	app.overlay.set_process(false)
	root.size=SIZE
	app.prefs.shadows=true
	app.quality.configure(2,false)
	app._apply_graphics()
	app.sound.mute(true)
	app.cursor=Vector2(560,410)
	app.action("play")
	app.overlay.snap_counters()
	if app.lesson!="place":
		fail("First shift missing")
		return
	await snap("01-Opening")
	app.action("mortar")
	app.cursor=Map.screen(Vector2.ZERO)
	app.click(app.cursor)
	if app.game.towers.size()!=1 or app.notice!="Keep the road clear" or not app.tutor.refused_site().begins_with(app.notice):
		fail("Expected a refused order on the crossing")
		return
	await snap("02-Refusal")
	if "opening" in OS.get_cmdline_user_args():
		quit()
		return
	# Dismiss the drill and launch with just the installed night watch.
	app.click(app.tutor.skip_rect().get_center())
	app.cancel()
	app.cursor=app.overlay.controls.launch.get_center()
	if app.lesson or app.overlay.hit(app.cursor)!="launch":
		fail("Launch forecast unavailable")
		return
	await snap("03-Dispatch")
	app.cursor=Vector2(-90,-90)
	var before:int=app.game.water
	var following:=false
	for i in 2700:
		if app.game.phase=="build":app.action("launch")
		if app.game.phase!="wave":break
		if not following and app.game.enemies and app.game.map.distances.back()-app.game.enemies[0].distance<16.:
			app.surveyor.goto(app.game.map.DEPOT,app.surveyor.PLAY_ZOOM)
			following=true
		app._process(.12)
		app.overlay._process(.12)
		if app.game.water<before:break
	if app.game.water>=before or not following or not app.overlay._lost:
		fail("Could not reach the first gate debit")
		return
	app._process(.12)
	app.overlay._process(.12)
	if not Rect2(0,96,1280,520).has_point(Map.screen(app.game.map.DEPOT)) or app.game.water+app.overlay._lost!=before:
		fail("Debit and gate must be visible on the same frame")
		return
	await snap("04-Breach")
	print(app.overlay.breach_receipt())
	quit()
