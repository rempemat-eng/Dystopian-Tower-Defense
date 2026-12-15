extends SceneTree
## Real game camera, map, light, material finish and 4x coverage. Staged turns.
const MAP=preload("res://src/map.gd")
const GAME=preload("res://main.tscn")
const SHADE=preload("res://test/dry_road/enamel.gdshader")
const SURFACE=preload("res://art/surface.png")
const LENGTHS={"runner":1.20,"breaker":1.51,"picker":1.47,"auger":2.05,"bowser":2.05,"chief":1.80,"train":6.55}
const SIZE=Vector2i(1920,1080)
const CENTER=Vector2(960.,540.)
const PLAY=1.65
var app
var folder:String
var bad:=false
var play_only:=false
func _initialize():call_deferred("run")
func err(msg):
	push_error(msg)
	bad=true
	quit(1)

func model(id:String)->MeshInstance3D:
	var file:=FileAccess.open(folder.path_join(id+".stock"),FileAccess.READ)
	if not file:return null
	var n:=file.get_length()/52
	if n<3000 or n%3 or n*52!=file.get_length():return null
	var data:=[]
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX]=file.get_buffer(n*12).to_vector3_array()
	data[Mesh.ARRAY_NORMAL]=file.get_buffer(n*12).to_vector3_array()
	data[Mesh.ARRAY_COLOR]=file.get_buffer(n*16).to_color_array()
	var edges:=file.get_buffer(n*12).to_vector3_array()
	var a:=PackedVector2Array()
	var b:=PackedVector2Array()
	for v in edges:
		a.append(Vector2(v.x,v.y))
		b.append(Vector2(v.z,0))
	data[Mesh.ARRAY_TEX_UV]=a
	data[Mesh.ARRAY_TEX_UV2]=b
	var body:=MeshInstance3D.new()
	body.mesh=ArrayMesh.new()
	body.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	var paint:=ShaderMaterial.new()
	paint.shader=SHADE
	paint.set_shader_parameter("surface",SURFACE)
	body.material_override=paint
	return body

func take(id:String):
	var truck:=model(id)
	if not truck:return err("Missing stock for "+id)
	var aabb:=truck.get_aabb()
	var sc:float=LENGTHS[id]/aabb.size.x
	var road=app.game.map.road
	# 27 to 28, down the eastern cut towards the crossing.
	var index:=27*MAP.STEP+9
	var at:Vector2=road[index]
	var dir:Vector2=road[index-1].direction_to(road[index+1])
	truck.rotation.y=atan2(dir.y,-dir.x)
	truck.scale=Vector3.ONE*sc
	truck.position=Vector3(at.x,.041-aabb.position.y*sc,at.y)-truck.basis*Vector3(aabb.get_center().x,0.,aabb.get_center().z)
	app.rigs.world.add_child(truck)
	var cam:Camera3D=app.rigs.stage_camera
	var pos:=cam.position
	var width:=cam.size
	var area:=Rect2()
	var points:=truck.mesh.surface_get_arrays(0)[0] as PackedVector3Array
	var u:=cam.global_basis.x
	var v:=-cam.global_basis.y
	var o:=cam.global_position
	for j in points.size():
		var q:Vector3=truck.global_transform*points[j]-o
		var screen:=Vector2(q.dot(u),q.dot(v))
		area=area.expand(screen) if j else Rect2(screen,Vector2.ZERO)
	var measured:=area.size*SIZE.x/width
	print(id," road ",at," heading ",dir," metres ",aabb.size*sc," play px ",measured," triangles ",points.size()/3)
	for close in ([false] if play_only else [true,false]):
		var dims:=Vector2i(1120,758) if close else Vector2i(400,264)
		var size:=maxf(area.size.x/(dims.x-146.),area.size.y/(dims.y-109.))*SIZE.x if close else width
		var center:=area.get_center()
		cam.size=size
		cam.position=pos+center.x*u+center.y*v
		if not close:
			cam.position=pos
			if (cam.unproject_position(MAP.stage(Vector3(at.x,0.,at.y)))-MAP.screen(at)*1.5).length()>.25:
				return err("Play projection drift "+id)
		await RenderingServer.frame_post_draw
		var scene:=root.get_texture().get_image()
		var pixel:=CENTER if close else CENTER+center*SIZE.x/size
		var crop:=Rect2i(Vector2i((pixel-Vector2(dims)*.5).round()),dims)
		if measured.y>dims.y-4. or measured.x>dims.x-4.:return err("Vehicle cropped "+id)
		if scene.get_size()!=SIZE or app.rigs.size!=SIZE or not Rect2i(Vector2i.ZERO,SIZE).encloses(crop):
			return err("Wrong native size or crop "+id+" "+str(crop))
		if scene.get_region(crop).save_png(folder.path_join(id+("-detail.png" if close else "-play.png")))!=OK:
			return err("Image write failed")
		await process_frame
	truck.free()

func run():
	var args:=OS.get_cmdline_user_args()
	play_only=args.has("--play-only")
	if play_only:args.remove_at(args.find("--play-only"))
	if args.size()<2:return err("Pass stock folder and job names")
	folder=args[0]
	app=GAME.instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.set_process_input(false)
	app.sound.mute(true)
	app.profile.set_lesson_complete(0)
	app.prefs.graphics=2
	app.prefs.auto_graphics=false
	app.quality.configure(2,false)
	app.cursor=Vector2(-999,-999)
	app.new_run()
	app.overlay.hide()
	app.navigation.hide()
	for j in 2:await process_frame
	root.size=SIZE
	await process_frame
	app._apply_graphics()
	app.surveyor.goto(Vector2(8.5,-3.5),PLAY)
	for i in 12:app.surveyor.advance(.15)
	app._process(0.)
	app.rigs.set_view(PLAY,app.surveyor.offset)
	app.rigs.sun.shadow_enabled=true
	app.rigs.set_quality(2)
	if not is_equal_approx(MAP.magnification,PLAY):return err("Wrong play view")
	for j in 2:await process_frame
	for id in args.slice(1):
		await take(id)
		if bad:return
	app.sound._music.stop()
	await process_frame
	print("Complete ",args.slice(1))
	quit()
