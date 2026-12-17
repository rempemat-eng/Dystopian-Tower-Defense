extends SceneTree
## Run with an actual display, e.g. xvfb-run. Resource parsing alone never
## reaches draw submission. This test does not start a game or touch a save.
const Primer=preload("res://src/start_draw.gd")

func _initialize():
	call_deferred("test_draw")

func test_draw():
	if DisplayServer.get_name()=="headless":
		push_error("A rendering backend is required")
		quit(1)
		return
	var stage:=SubViewport.new()
	stage.own_world_3d=true
	stage.size=Vector2i(96,96)
	stage.msaa_3d=Viewport.MSAA_4X
	root.add_child(stage)
	var light:=DirectionalLight3D.new()
	light.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	stage.add_child(light)
	var cam:=Camera3D.new()
	cam.environment=Environment.new()
	stage.add_child(cam)
	for shadow:bool in [false,true]:
		light.shadow_enabled=shadow
		var initial:=stage.get_child_count()
		var local:=preload("res://src/trial_enamel.gdshader")
		for i in 2:Primer.prime(stage,light,cam,local)
		if stage.get_child_count()!=initial+1:return fail("Double warm")
		var view:SubViewport=stage.get_child(-1)
		if view.msaa_3d!=stage.msaa_3d or view.find_world_3d()==stage.find_world_3d():return fail("Incorrect render target")
		await RenderingServer.frame_post_draw
		var shots:=view.get_children().filter(func(n):return n is Primer.FirstShot)
		if shots.size()!=1 or shots[0].is_processing() or shots[0].flights.visible:return fail("Primer used live effects")
		if shots[0]._particles<=0:return fail("Tracer was never drawn")
		var calls:=view.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)
		if calls<16:return fail("Primer did not draw all material families")
		for i in 3:
			await RenderingServer.frame_post_draw
			if not is_instance_valid(view):return fail("Lost in-flight primer")
		await process_frame
		await process_frame
		if is_instance_valid(view):return fail("Primer survived on the playing field")
		print("Shadows ",shadow,", private draws ",calls)
	quit()

func fail(message:String):
	push_error(message)
	quit(1)
