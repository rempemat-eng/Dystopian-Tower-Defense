extends SceneTree
## Capture the Road comb by the central service cover. Run without
## arguments on the current build. A comparison uses the same scene and
## click sequence from the previous revision in a second working tree.
const SCENE=preload("res://main.tscn")
const Map=preload("res://src/map.gd")
const SIZE=Vector2i(1920,1080)
var app
var tag:="After"

func _initialize():
	call_deferred("run")

func snap(label:String):
	app.overlay.snap_counters()
	app._process(0.)
	for i in 3:await process_frame
	await RenderingServer.frame_post_draw
	var frame:=root.get_texture().get_image()
	if frame.get_size()!=SIZE or app.rigs.size!=SIZE or frame.save_png("res://review/survey/"+label+tag+".png")!=OK:
		push_error("Cannot capture native frame")
		quit(1)
	print(label," / ",tag," ",app.surveyor.zoom,"  ",app.selected," ",app.chosen)

func pan(zoom:float):
	var lens=app.surveyor
	lens.goto(Vector2(.35,-1.1),zoom)
	for j in 12:lens.advance(.15)
	app.rigs.set_view(lens.zoom,lens.offset)
	app.overlay.queue_redraw()

func run():
	if "before" in OS.get_cmdline_user_args():tag="Before"
	app=SCENE.instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.set_process_input(false)
	for n in 2:await process_frame
	root.size=SIZE
	app.prefs.shadows=true
	app.quality.configure(2,false)
	app._apply_graphics()
	app.sound.mute(true)
	app.profile.set_lesson_complete(0)
	app.new_run(false,[0,1,0])
	pan(1.65)
	app.chosen="comb"
	app.cursor=Map.screen(app.game.map.sites[4])
	await snap("Place")
	app.click(app.cursor)
	if app.game.towers.size()!=2:
		push_error("Placement rejected")
		quit(1)
		return
	for i in 9:app._process(.125)
	app.click(app.cursor)
	if app.selected!=2:
		push_error("Expected Road comb selection")
		quit(1)
		return
	app.cursor=Vector2(-99,-99)
	await snap("Play")
	pan(3.)
	await snap("Clamp")
	app.cancel()
	await snap("Unselected")
	quit()
