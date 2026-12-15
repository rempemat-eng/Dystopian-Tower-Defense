extends SceneTree
const MAP=preload("res://src/map.gd")
const GAME=preload("res://main.tscn")
const FOCUS=Vector2(-2.19,-3.48)
var app
func _initialize():
	call_deferred("run")
func run():
	var path:=OS.get_cmdline_user_args()[0]
	app=GAME.instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.set_process_input(false)
	app.sound.mute(true)
	app.profile.set_lesson_complete(1)
	app.prefs.graphics=2
	app.prefs.auto_graphics=false
	app.quality.configure(2,false)
	app.cursor=Vector2(-999,-999)
	app.new_run(false,[1,1,0])
	app.overlay.hide()
	app.navigation.hide()
	for j in 2:await process_frame
	root.size=Vector2i(1920,1080)
	await process_frame
	app._apply_graphics()
	app.surveyor.goto(FOCUS,3.)
	for i in 12:app.surveyor.advance(.15)
	app._process(0.)
	app.rigs.set_view(3.,app.surveyor.offset)
	app.rigs.sun.shadow_enabled=true
	app.rigs.set_quality(2)
	for j in 2:await process_frame
	var cam:Camera3D=app.rigs.stage_camera
	var point:=Vector3(FOCUS.x,.023,FOCUS.y)
	cam.position=point+MAP.eye()*cam.position.distance_to(point)
	cam.size=8.8
	await RenderingServer.frame_post_draw
	var screen:=root.get_texture().get_image()
	var target:=Vector2i(cam.unproject_position(point))
	print("map=",app.game.map.id," point=",target," size=",screen.get_size())
	screen.get_region(Rect2i(target-Vector2i(400,225),Vector2i(800,450))).save_png(path)
	app.sound._music.stop()
	await process_frame
	quit()
