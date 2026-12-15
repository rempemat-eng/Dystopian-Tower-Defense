extends SceneTree
## Small graphics check on a real display. Only Low and Medium cache the stage.
const Plate=preload("res://src/static_stage.gd")
var checks:=0
var errors:=0

func _initialize():
	call_deferred("run")

func check(ok:bool,why:String):
	checks+=1
	if not ok:
		push_error(why)
		errors+=1

func strip(parent:Node3D,x:float,y:float,z:float,color:Color)->MeshInstance3D:
	var p:=MeshInstance3D.new()
	var plane:=QuadMesh.new()
	plane.size=Vector2(.03125,.5)
	p.mesh=plane
	p.position=Vector3(x,y,z)
	var m:=StandardMaterial3D.new()
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color=color
	p.material_override=m
	parent.add_child(p)
	return p

func grab(view:SubViewport)->Image:
	await process_frame
	await RenderingServer.frame_post_draw
	var img:=view.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	return img

func verify(aa:Viewport.MSAA):
	var view:=SubViewport.new()
	view.size=Vector2i(256,64)
	view.own_world_3d=true
	view.msaa_3d=aa
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var camera:=Camera3D.new()
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.keep_aspect=Camera3D.KEEP_WIDTH
	camera.size=2.
	camera.far=90.
	view.add_child(camera)
	var sun:=DirectionalLight3D.new()
	view.add_child(sun)
	var world:=Node3D.new()
	var cards:=Node3D.new()
	view.add_child(world)
	view.add_child(cards)
	var surface:MeshInstance3D
	# One strip per base-64 digit. A pair of red cards sits 1 mm
	# either side of each strip. Keep the first and last clear of the lens.
	for i in 64:
		var x:float=(float(i)-31.5)/32.
		var code:=clampi(i,1,62)*4096.+float(i)*65.
		var z:=lerpf(-camera.far,-camera.near,code/262143.)
		var p:=strip(world,x,0.,z,Color.WHITE)
		if not surface:surface=p
		else:p.reparent(surface)
		strip(cards,x,.25,z+.001,Color.RED)
		strip(cards,x,-.25,z-.001,Color.RED)
	var live:=await grab(view)
	var plate:=Plate.new(surface,camera,sun,view.size,aa)
	view.add_child(plate)
	var cached:=await grab(view)
	var masks_ok:=true
	var misses:=[]
	for i in 64:
		var x:=i*4+1
		masks_ok=masks_ok and live.get_pixel(x,16)==Color.RED and live.get_pixel(x,48)==Color.WHITE
		if live.get_pixel(x,16)!=cached.get_pixel(x,16) or live.get_pixel(x,48)!=cached.get_pixel(x,48):misses.append(i)
	check(masks_ok,"Front card visible and rear card hidden in the live view")
	check(misses.is_empty(),"Occlusion changed at "+str(misses))
	cards.hide()
	# Feed every 8-bit value to the cached colour pass directly. A
	# change of a single byte near black is obvious after the world grade.
	var ramp:=Image.create(256,64,false,Image.FORMAT_RGB8)
	for i in 256:ramp.fill_rect(Rect2i(i,0,1,64),Color8(i,i,i))
	plate.material_override.set_shader_parameter("paint",ImageTexture.create_from_image(ramp))
	var out:=await grab(view)
	check(out.get_data()==ramp.get_data(),"8-bit terrain colour changed at rest")
	view.queue_free()

func run():
	if DisplayServer.get_name()=="headless":
		push_error("Use a display for this test")
		quit(1)
		return
	for aa in [Viewport.MSAA_2X,Viewport.MSAA_4X]:await verify(aa)
	print("Stage bytes: ",checks," checks, ",errors," failed")
	quit(int(errors>0))
