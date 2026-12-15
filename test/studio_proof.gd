extends "res://test/crew_proof.gd"
## -- /tmp/look study 2 0    One fast close sample of issue 2, first row.
## -- review/studio full     Final sheets with both live captures.
## -- /tmp/look close 1 2    Close crops only, for specified crews.
## Run headless to verify the camera and framing of all poses.
const GRADE=preload("res://src/ink.gdshader")
const FONT=preload("res://art/fonts/barlow-condensed.ttf")
const WIDTH:=740
const HEIGHT:=756
const PPM:=142.
const PITCH:=deg_to_rad(29.)
const YAW:=deg_to_rad(25.)
const EYE:=Vector3(sin(YAW)*cos(PITCH),sin(PITCH),cos(YAW)*cos(PITCH))
const BACK:=Color("1a2426")
const TEAL:=Color("94c8c1")
const PAPER:=Color("cdd4cc")
var quick:=false
var drawing:=false
var studio_size:=Vector2i(WIDTH,HEIGHT)
var booth:=SubViewport.new()
var letterbox:=SubViewport.new()
var shots:={}
var headers:Image
var work:Array=[]
var checks:=0

class Bench extends "res://src/rigs.gd":
	func _ready():
		_setup(self,Vector2i(WIDTH,HEIGHT),Vector2(WIDTH,HEIGHT)*.5)
		for item in [pass_world,dust.veils,dust,terrain,contacts,portraits]:item.free()
		finish.set_map("deadwater")
		finish.set_detail(2)
		finish.set_zoom(3.)
		msaa_3d=Viewport.MSAA_4X
		# Re-express the Pass sun in unrotated study coordinates.
		sun.position=sun.position.rotated(Vector3.UP,-depot.SETTING)
		sun.look_at(Vector3.ZERO)
		sun.directional_shadow_max_distance=12.
		# One matte reference floor. It receives the real shadow map and
		# never changes the grade or the albedo of any production mesh.
		var table:=MeshInstance3D.new()
		var ground:=PlaneMesh.new()
		ground.size=Vector2(50,50)
		var paint:=StandardMaterial3D.new()
		paint.albedo_color=Color("6e675d")
		# Flecks belong to the ground stock, never the final picture.
		var grain:=PackedByteArray()
		grain.resize(256*256)
		var fleck:=RandomNumberGenerator.new()
		fleck.seed=6217
		for i in grain.size():grain[i]=fleck.randi_range(232,255)
		paint.albedo_texture=ImageTexture.create_from_image(Image.create_from_data(256,256,false,Image.FORMAT_L8,grain))
		paint.uv1_scale=Vector3(34.,34.,1.)
		paint.roughness=1.
		paint.metallic_specular=0.
		table.mesh=ground
		table.material_override=paint
		table.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		world.add_child(table)

var bench:=Bench.new()
var kit:Node3D

func prepare():
	booth.size=studio_size
	booth.render_target_update_mode=SubViewport.UPDATE_DISABLED
	root.add_child(booth)
	bench.render_target_update_mode=SubViewport.UPDATE_DISABLED
	booth.add_child(bench)
	bench.size=studio_size
	var layer:=Sprite2D.new()
	layer.texture=bench.get_texture()
	layer.centered=false
	layer.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	var material:=ShaderMaterial.new()
	material.shader=GRADE
	material.set_shader_parameter("detail",2)
	layer.material=material
	booth.add_child(layer)

func pose(key:String,j:int)->bool:
	if kit:kit.free()
	kit=Node3D.new()
	bench.world.add_child(kit)
	# Depots.spawn restores each pivot to its original signed study yaw.
	# Leave the crew in that pose instead of assigning a live aim angle.
	var model:=bench.depot.spawn(key+("1" if j==0 else "3"),kit,maxi(0,j-1))
	model.rotation.y=0.
	bench.finish.mount(model,key,true)
	var unit:float=bench.depot.catalog[key+str(j*2)].Head.size
	var camera:=bench.stage_camera
	camera.size=studio_size.x*unit/PPM
	camera.near=1.1
	camera.far=12.
	camera.position=EYE*6.
	camera.look_at(Vector3.ZERO)
	var transform:=camera.global_transform.affine_inverse()
	var lo:=Vector2.INF
	var hi:=-Vector2.INF
	var folder:=OS.get_environment("CREW_MASKS")
	var triangles:=PackedVector2Array()
	for part:MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
		if part.mesh!=part.get_meta("assembly").full:return false
		if part.material_override!=bench.finish.materials[key]:return false
		for i in part.mesh.get_surface_count():
			var geometry:=part.mesh.surface_get_arrays(i)
			var vertices:=PackedVector2Array()
			for point in (transform*part.global_transform)*geometry[Mesh.ARRAY_VERTEX]:
				var px:=Vector2(point.x,-point.y)*PPM/unit
				lo=lo.min(px)
				hi=hi.max(px)
				if not folder.is_empty():vertices.append(px)
			if folder.is_empty():continue
			if geometry[Mesh.ARRAY_INDEX]==null:triangles.append_array(vertices)
			else:
				for v in geometry[Mesh.ARRAY_INDEX]:triangles.append(vertices[v])
	var extent:=hi-lo
	if not lo.is_finite() or not hi.is_finite() or extent.x>studio_size.x-5 or extent.y>studio_size.y-5:
		push_error("%s variant %d overflows frame at %s"%[key,j,extent])
		return false
	var offset:=(lo+hi)*.5*unit/PPM
	camera.translate_object_local(Vector3(offset.x,-offset.y,0.))
	if not is_equal_approx(camera.size*PPM/unit,studio_size.x):return false
	if not folder.is_empty():
		var center:=Transform2D(0.,(Vector2(studio_size)-lo-hi)*.5)
		if not dump_silhouette(folder,center*triangles,key,j):return false
	preload("res://src/crew_shadow.gd").fit(kit,bench.sun,2,.018)
	print("POSE ",key," ",j," ",extent," native pixels")
	checks+=1
	return true

# Optional measurement output. Export projected triangle coordinates before
# adding projected shadows. No manual subject tracing or color-based masks.
func dump_silhouette(folder:String,points:PackedVector2Array,key:String,j:int)->bool:
	if DirAccess.make_dir_recursive_absolute(folder)!=OK:return false
	if points.is_empty() or points.size()%3!=0:return false
	var out:=FileAccess.open(folder.path_join(key+str(j)+".xy"),FileAccess.WRITE)
	if not out:return false
	out.store_buffer(points.to_byte_array())
	out.close()
	return true

func capture(id:int,j:int)->bool:
	if not pose(CREWS[id-1],j):return false
	if not drawing:return true
	bench.render_target_update_mode=SubViewport.UPDATE_ONCE
	booth.render_target_update_mode=SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	var sample:=booth.get_texture().get_image()
	sample.convert(Image.FORMAT_RGB8)
	if sample.get_size()!=studio_size:return false
	var folder:=OS.get_environment("CREW_MASKS")
	if not folder.is_empty():
		var out:=FileAccess.open(folder.path_join("%02d-%d.rgb"%[id,j]),FileAccess.WRITE)
		if not out:return false
		out.store_buffer(sample.get_data())
		out.close()
	if not shots.has(id):shots[id]=[]
	shots[id].append(sample)
	await process_frame
	return true

func letter(panel:Node2D):
	panel.draw_rect(Rect2(0,0,2090,100),Color("10191b"))
	panel.draw_rect(Rect2(0,100,2090,180),BACK)
	panel.draw_string(FONT,Vector2(1400,57),"Deadwater Pass    /    High    /    native crops",HORIZONTAL_ALIGNMENT_RIGHT,650,33,PAPER)
	panel.draw_string(FONT,Vector2(930,145),"02    ENGINE",HORIZONTAL_ALIGNMENT_LEFT,-1,27,TEAL)
	panel.draw_string(FONT,Vector2(1110,145),"29°    /    142 PX PER STUDY METRE",HORIZONTAL_ALIGNMENT_RIGHT,560,26,PAPER)
	panel.draw_string(FONT,Vector2(40,235),"Each centre view uses the live High mesh, paint and shadows. The play column shows the same kit on the Pass with the HUD hidden.",HORIZONTAL_ALIGNMENT_LEFT,-1,27,PAPER)

func layout():
	letterbox.size=Vector2i(2090,280)
	letterbox.render_target_update_mode=SubViewport.UPDATE_ONCE
	root.add_child(letterbox)
	var panel:=Node2D.new()
	panel.draw.connect(letter.bind(panel))
	letterbox.add_child(panel)
	await RenderingServer.frame_post_draw
	headers=letterbox.get_texture().get_image()
	headers.convert(Image.FORMAT_RGB8)
	await process_frame

func publish(id:int)->bool:
	var name:="Crew%02d.png"%id
	var image:=Image.load_from_file("res://review/v1.3/rc/"+name)
	image.convert(Image.FORMAT_RGB8)
	image.blit_rect(headers,Rect2i(1380,0,710,85),Vector2i(1380,95))
	image.blit_rect(headers,Rect2i(930,100,740,67),Vector2i(930,223))
	image.blit_rect(headers,Rect2i(0,191,1850,71),Vector2i(0,2649))
	for j in 3:
		for col in 2:
			var part:Image=shots[id][j] if col==0 else live[id][j]
			var target:=Vector2i(930,300) if col==0 else DEST[0]
			target.y+=j*785
			image.blit_rect(part,Rect2i(Vector2i.ZERO,part.get_size()),target)
			if image.get_region(Rect2i(target,part.get_size())).get_data()!=part.get_data():return false
	if image.save_png(directory.path_join(name))!=OK:return false
	print("PUBLISHED ",name)
	return true

# Project the live joints after their actual aim, build and view transforms.
# A 3D bounding box is conservative. Move a crop only if the requested
# centre would lose a fitting. No scaling or restaging of the crew.
func play_window(id:int,corner:Vector2i)->Rect2i:
	var rig:Node3D=app.rigs.instances.get(-id)
	if not rig:return Rect2i()
	var camera:Camera3D=app.rigs.stage_camera
	var lo:=Vector2.INF
	var hi:=-Vector2.INF
	for part:MeshInstance3D in rig.find_children("*","MeshInstance3D",true,false):
		if not part.has_meta("assembly"):continue
		if part.mesh!=part.get_meta("assembly").full:return Rect2i()
		var box:=part.mesh.get_aabb()
		for i in 8:
			var px:=camera.unproject_position(part.global_transform*box.get_endpoint(i))
			lo=lo.min(px)
			hi=hi.max(px)
	if not lo.is_finite() or not hi.is_finite():return Rect2i()
	var first:Vector2i=(Vector2i(hi.ceil())+Vector2i(8,8)-CROPS[0]).max(Vector2i.ZERO)
	var last:Vector2i=(Vector2i(lo.floor())-Vector2i(8,8)).min(SIZES[0]-CROPS[0])
	if first.x>last.x or first.y>last.y:return Rect2i()
	return Rect2i(corner.clamp(first,last),CROPS[0])

func play():
	# All close renders are finished. Release their shadow buffers and
	# switch to the native play window before constructing the game.
	booth.free()
	letterbox.free()
	root.size=SIZES[0]
	await process_frame
	app=SCENE.instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.sound.mute(true)
	app.profile.set_lesson_complete(0)
	app.prefs.graphics=2
	app.prefs.shadows=true
	app.prefs.auto_graphics=false
	app.quality.configure(2,false)
	app.cursor=Vector2(-999,-999)
	app.new_run()
	app.overlay.hide()
	app.navigation.hide()
	root.size=SIZES[0]
	await process_frame
	app._apply_graphics()
	app.surveyor.goto(Vector2.ZERO,1.65)
	for i in 12:app.surveyor.advance(.15)
	app.rigs.set_view(1.65,app.surveyor.offset)
	for i in 2:await process_frame
	for id in work:
		if not stage(CREWS[id-1]):return fail("Missing crew")
		await RenderingServer.frame_post_draw
		var image:=root.get_texture().get_image()
		if image.get_size()!=SIZES[0] or app.rigs.size!=SIZES[0] or app.quality.tier!=2:return fail("Missing native play frame %s/%s tier %d"%[image.get_size(),app.rigs.size,app.quality.tier])
		if not app.rigs.sun.shadow_enabled or app.rigs.msaa_3d!=Viewport.MSAA_4X:return fail("Missing High shadows or MSAA")
		if not is_equal_approx(ROAD.magnification,1.65):return fail("Wrong play zoom")
		live[id]=[]
		for j in 3:
			var pos:=ROAD.screen(app.game.map.sites[SITES[j]])-ROAD.lift(.72*ROAD.tower_scale())
			var corner:=Vector2i((pos*1.5-Vector2(CROPS[0])*.5).round())
			# Keep the neighbouring north-west deck above this frame.
			if j==0:corner.y+=34
			var bounds:=play_window(app.game.towers[j+1].id,corner)
			if bounds.size!=CROPS[0]:return fail("Incomplete live model in row %d of crew %d"%[j,id])
			var crop:=image.get_region(bounds)
			crop.convert(Image.FORMAT_RGB8)
			live[id].append(crop)
		if not publish(id):return fail("Publish failed")
		await process_frame
	app.sound._music.stop()
	return true

func run():
	var args:=OS.get_cmdline_user_args()
	drawing=DisplayServer.get_name()!="headless"
	directory=args[0] if args.size() else "review/studio"
	var mode:=args[1] if args.size()>1 else "full"
	quick=mode=="study"
	if quick:studio_size.y=650
	if args.size()<3:work=range(1,11)
	elif quick:work=[int(args[2])]
	else:
		for arg in args.slice(2):work.append(int(arg))
	if drawing and DirAccess.make_dir_recursive_absolute(directory)!=OK:return fail("Bad folder")
	prepare()
	await process_frame
	for id in work:
		var rows:=[int(args[3]) if args.size()>3 else 0] if quick else [0,1,2]
		for j in rows:
			if not await capture(id,j):return fail("Bad studio sample")
			if drawing and mode!="full":
				var path:=directory.path_join("Sample%02d-%d.png"%[id,j])
				if shots[id].back().save_png(path)!=OK:return fail("Bad sample path")
	if drawing and mode=="full":
		await layout()
		if not await play():return
	else:letterbox.free()
	print("Studio: %d checks, 0 failed"%checks)
	quit()
