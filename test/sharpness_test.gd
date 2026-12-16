extends SceneTree
## Native pixels are a contract of the game, independent of the art preset.
## Run with a display as well as headlessly to exercise the actual resizing.
const Quality=preload("res://src/quality.gd")
const Surveyor=preload("res://src/surveyor.gd")
const Paint=preload("res://src/traffic_paint.gd")
var checks:=0
var failed:=0
var app

func _initialize():
	call_deferred("run")

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(label)

func inspect(tier:int,world:SubViewport):
	var samples:=Viewport.MSAA_4X if tier>0 else Viewport.MSAA_2X
	check(world.msaa_3d==samples,"Geometry coverage on "+Quality.NAMES[tier])
	check(world.scaling_3d_scale==1. and world.screen_space_aa==Viewport.SCREEN_SPACE_AA_DISABLED,"No internal scaling or screen filter")
	check(app.layer.texture_filter==CanvasItem.TEXTURE_FILTER_NEAREST,"Native presentation")
	var span:Vector2=app.layer.scale*Vector2(world.size)
	check(span.is_equal_approx(Vector2(Quality.DESIGN)),"One world pixel per window pixel")
	if DisplayServer.get_name()!="headless":
		check(world.size==Quality.native_size(root.size),"Window and render target agree")
	if world.plate:
		check(world.plate.matches(world.stage_camera),"Capture uses this exact camera")
		var colour:SubViewport=world.plate.get_child(0)
		var depth:SubViewport=world.plate.get_child(1)
		check(colour.size==world.size and depth.size==world.size,"No scaled scene plate")
		check(colour.msaa_3d==samples and depth.msaa_3d==Viewport.MSAA_DISABLED,"Resolve coverage only on colour")

func run():
	check(root.content_scale_mode==Window.CONTENT_SCALE_MODE_CANVAS_ITEMS and root.oversampling,"Native text coverage")
	check(ProjectSettings.get_setting("display/window/dpi/allow_hidpi"),"High DPI is enabled")
	check(Paint.STOCK.get_width()>=2048 and Paint.STOCK.get_height()>=2048,"Sheet density at maximum zoom")
	if DisplayServer.get_name()!="headless":check(Paint.STOCK.get_image().has_mipmaps(),"Surface mipmaps")
	app=preload("res://main.tscn").instantiate()
	app.profile_path=""
	root.add_child(app)
	app.set_process(false)
	app.sound.mute(true)
	app.prefs.shadows=true
	check(app.title_scene.view.msaa_3d==Viewport.MSAA_4X,"Title uses geometry AA")
	check(app.title_scene.view.size==app.rigs.size,"Title and world share the same pixel dimensions")
	app.prefs.zoom=165
	for stop in 4:
		app.profile.set_lesson_complete(stop,true)
		app.new_run(false,[stop,1,0])
		for tier in [0,1,2]:
			app.quality.configure(tier,false)
			app._apply_graphics()
			app._play_view()
			var position:Vector2=app.surveyor.offset
			check(app.surveyor.zoom==Surveyor.PLAY_ZOOM,"Start on the defence")
			inspect(tier,app.rigs)
			check((app.rigs.plate!=null)==(tier<2),"Stable play camera can reuse static surfaces")
			var origin:Vector2=app.game.map.start_site
			app.rigs.set_view(Surveyor.PLAY_ZOOM,position+Vector2.ONE)
			check(not app.rigs.plate,"Even one pixel of pan invalidates the capture")
			for zoom in [1.375,1.85,2.5,3.]:
				app.rigs.set_view(zoom,Vector2.ZERO)
				check(not app.rigs.plate,"Pan and zoom use current geometry")
				inspect(tier,app.rigs)
			for i in app.rigs.REST_FRAMES:app.rigs.sync(app.game,app.clock)
			check((app.rigs.plate!=null)==(tier<2),"A stopped custom view caches only without dynamic shadows")
			inspect(tier,app.rigs)
			var active=app.rigs.plate
			app.rigs.set_view(3.,Vector2.ZERO)
			check(active==app.rigs.plate,"No second capture for the identical view")
			app.rigs.set_view(3.,Vector2(.5,0))
			check(not app.rigs.plate,"Half-pixel motion releases both custom attachments")
			app._overview()
			inspect(tier,app.rigs)
			check(app.game.map.start_site==origin,"View changes leave sites alone")
			await process_frame
	print("Sharpness: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
