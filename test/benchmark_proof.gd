extends SceneTree
## Run the actual title action and collect the completed on-screen report.
## Do not read back the framebuffer inside any measured interval.
const Scene=preload("res://main.tscn")
var output:=""
var failed:=false
var output_size:=Vector2i(1920,1080)

func _initialize():
	call_deferred("run")

func shot(file:String):
	await RenderingServer.frame_post_draw
	var view:=root.get_texture().get_image()
	if view.get_size()!=output_size or view.save_png(output.path_join(file))!=OK:
		push_error("Capture failed "+file)
		failed=true

func run():
	var args:=OS.get_cmdline_user_args()
	var free_run:="--uncapped" in args
	args.erase("--uncapped")
	if args.size()==2 and args[1]=="--native":
		output_size=root.size
		args.remove_at(1)
	if args.size()!=1 or DirAccess.make_dir_recursive_absolute(args[0])!=OK or DisplayServer.get_name()=="headless":
		quit(2)
		return
	output=args[0]
	var app=Scene.instantiate()
	app.profile_path=""
	root.add_child(app)
	await process_frame
	root.size=output_size
	await process_frame
	await shot("Title.png")
	app.action("settings")
	await process_frame
	await shot("Settings.png")
	var press:=InputEventMouseButton.new()
	press.button_index=MOUSE_BUTTON_LEFT
	press.pressed=true
	press.position=app.overlay.controls["uncapped" if free_run else "benchmark"].get_center()
	app._input(press)
	var b=root.get_node_or_null("Benchmark")
	if not b:
		quit(1)
		return
	var last:=-1
	while b.stage not in [b.Stage.DONE,b.Stage.ERROR]:
		await process_frame
		if b.stage==b.Stage.WARM and last!=b.quality.tier and b.warming==6:
			last=b.quality.tier
			print("Warming ",b.quality.NAMES[last])
			await shot(b.quality.NAMES[last]+".png")
	for i in 4:await process_frame
	await shot("Results.png")
	if b.stage!=b.Stage.DONE or b.readings.size()!=3 or b.samples.size()!=24 or "1% low FPS" not in b.paper or not b.saved or FileAccess.get_file_as_string(b.output_file())!=b.paper:
		push_error("No complete report. "+b.status)
		quit(1)
		return
	print(b.paper)
	if DirAccess.copy_absolute(ProjectSettings.globalize_path(b.output_file()),output.path_join("Linux.txt"))!=OK:
		quit(1)
		return
	press.position=b.overlay.controls.exit.get_center()
	b._input(press)
	for i in 3:await process_frame
	if not app.visible or app.modal!="menu" or not app.can_process():failed=true
	quit(1 if failed else 0)
