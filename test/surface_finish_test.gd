extends SceneTree
# Confirm the deposit colour survives changing maps on a single live
# surface. With a display, measure the final canvas resolve on swatches.
const Paint=preload("res://src/traffic_paint.gd")
const Ink=preload("res://src/ink.gdshader")
const LUMA=Vector3(.2126,.7152,.0722)
var checks:=0
var failed:=0

func _initialize():
	call_deferred("run")

func check(ok:bool,what:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(what)

func run():
	var paint:=Paint.new()
	var stage:=Node3D.new()
	paint.set_map("salt")
	paint.surface(stage)
	check(paint.site.get_shader_parameter("sediment")==Paint.DEPOSITS.salt,"Bind before the first frame")
	for tier in 3:
		paint.set_detail(tier)
		for stop in ["deadwater","limekiln","salt","coast","dock","thaw","mill","canal","deadwater"]:
			paint.set_map(stop)
			var expected:Vector3=Paint.DEPOSITS.get(stop,Paint.DEPOSITS.deadwater)
			check(paint.site.get_shader_parameter("sediment")==expected and paint.site.get_shader_parameter("detail")==tier,"Reset deposits on "+stop)
	stage.free()
	if DisplayServer.get_name()!="headless":
		await swatches()
	print("Surface finish: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)

func swatches():
	# Use an 8-bit image to exercise the same framebuffer colour space.
	var colours:=[Color("494949"),Color("644833"),Color("335c63"),Color("344655"),Color("9e4935")]
	var source:=Image.create(320,48,false,Image.FORMAT_RGBA8)
	for i in colours.size():source.fill_rect(Rect2i(i*64,0,64,48),colours[i])
	var stage:=SubViewport.new()
	stage.size=source.get_size()
	stage.disable_3d=true
	stage.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(stage)
	var rect:=Sprite2D.new()
	rect.texture=ImageTexture.create_from_image(source)
	rect.centered=false
	rect.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	var grade:=ShaderMaterial.new()
	grade.shader=Ink
	rect.material=grade
	stage.add_child(rect)
	for tier in 3:
		grade.set_shader_parameter("detail",tier)
		await process_frame
		await RenderingServer.frame_post_draw
		var frame:=stage.get_texture().get_image()
		for i in colours.size():
			var x:=i*64+32
			var raw:Color=source.get_pixel(x,24)
			var lit:=Vector3(sqrt(raw.r),sqrt(raw.g),sqrt(raw.b))
			var k:=lit.dot(Vector3(.26,.63,.11))
			var spread:=lit[lit.max_axis_index()]-lit[lit.min_axis_index()]
			var c:=Vector3.ONE*k
			c=c.lerp(lit,.66+.26*smoothstep(.16,.42,spread))
			c=c*(Vector3(.79,.81,.85)+c*Vector3(.26,.23,.15))-Vector3(.018,.011,.003)
			var p:=Vector2((x+.5)/320.-.5,24.5/48.-.5)
			c*=1.013-p.length_squared()*(.13 if tier==0 else .16)
			var pixel:=frame.get_pixel(x,24)
			var out_rgb:=Vector3(pixel.r,pixel.g,pixel.b)
			var y:=LUMA.dot(c)
			var printed:Vector3=1.10*(c-Vector3.ONE*y)
			var pigment:=printed[printed.max_axis_index()]-printed[printed.min_axis_index()]
			y+=.048*(y-.53)*4.*y*(1.-y)
			var expect:Vector3=Vector3.ONE*y+(1.+.08*(1.-smoothstep(.40,.78,pigment)))*printed
			check(absf(LUMA.dot(out_rgb)-y)<.005,"Follow the new print curve, swatch %d tier %d"%[i,tier])
			check((out_rgb-expect).length()<.009,"Lift muted pigments without clipping, swatch %d tier %d"%[i,tier])
	stage.free()
