extends SceneTree
## Focused-render checks, optional PNGs with -- /absolute/output/directory.
const Rigs=preload("res://src/rigs.gd")
const Map=preload("res://src/map.gd")
const Stamp=preload("res://src/crew_shadow.gd")
const SIZE=Vector2i(1000,560)
var checks:=0
var failed:=0
var canvas:=SubViewport.new()
var stage:=SubViewport.new()
var actor:=Node3D.new()
var floor_mesh:=MeshInstance3D.new()
var sun:DirectionalLight3D
var camera:Camera3D
var model:Node3D
var output:=""

func _initialize():
	call_deferred("run")

func check(ok:bool,what:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(what)

func setup():
	canvas.size=SIZE
	canvas.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(canvas)
	canvas.add_child(stage)
	var rigs:=Rigs.new()
	rigs._setup(stage,SIZE,Vector2(SIZE)*.5)
	stage.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	stage.msaa_3d=Viewport.MSAA_4X
	sun=stage.find_children("*","DirectionalLight3D",true,false)[0]
	camera=stage.get_camera_3d()
	camera.size=5.1
	var at:=Vector3(1.,.57,0.)
	camera.position=at+Map.EYE*10.
	camera.look_at(at)
	floor_mesh.mesh=PlaneMesh.new()
	floor_mesh.scale*=7.
	var stone:=StandardMaterial3D.new()
	stone.albedo_color=Color("a67d58").srgb_to_linear()
	stone.roughness=.94
	floor_mesh.material_override=stone
	stage.add_child(floor_mesh)
	stage.add_child(actor)
	model=rigs.depot.spawn("pitch3",actor,0)
	model.get_node("Head").rotation.y=-.125
	rigs.finish.set_detail(1)
	rigs.finish.set_map("deadwater")
	rigs.finish.set_zoom(3.)
	rigs.finish.mount(model,"pitch",true)
	var layer:=Sprite2D.new()
	layer.centered=false
	layer.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	layer.texture=stage.get_texture()
	var grade:=ShaderMaterial.new()
	grade.shader=preload("res://src/ink.gdshader")
	grade.set_shader_parameter("detail",1)
	layer.material=grade
	canvas.add_child(layer)
	for unused in [rigs.pass_world,rigs.dust.veils,rigs.dust,rigs.terrain,rigs.contacts,rigs.portraits,rigs.world]:
		unused.free()
	rigs.free()

func shot(name:String)->Image:
	for i in 2:await process_frame
	await RenderingServer.frame_post_draw
	var image:=canvas.get_texture().get_image()
	check(image.get_size()==SIZE,"Native resolution")
	if output:check(image.save_png(output.path_join(name+".png"))==OK,"Save "+name)
	return image

func pixels(a:Image,b:Image,from:int,until:int)->int:
	var changed:=0
	for y in range(0,SIZE.y,3):
		for x in range(from,until,3):
			if a.get_pixel(x,y).r-b.get_pixel(x,y).r>.034:changed+=1
	return changed

func run():
	var graphics:=DisplayServer.get_name()!="headless"
	if OS.get_cmdline_user_args().size():
		output=OS.get_cmdline_user_args()[0]
		check(graphics and DirAccess.make_dir_recursive_absolute(output)==OK,"Capture directory and display")
	setup()
	var head:=model.get_node("Head") as MeshInstance3D
	var pose:=head.transform
	Stamp.fit(actor,sun,0)
	check(not actor.has_node(Stamp.KEY),"Low allocates no mask")
	sun.shadow_enabled=false
	Stamp.fit(actor,sun,1)
	var shadow:Stamp=actor.get_node(Stamp.KEY)
	check(shadow.visible and shadow.revisions==1,"Create one local projection")
	check(shadow.mask.size.x>=512 and shadow.mask.size.x==shadow.mask.size.y,"Square source mask")
	check(shadow._copies.size()==3 and shadow._copies[0].mesh==head.mesh,"All three pieces use their live mesh")
	check(shadow.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"Receiver cannot cast")
	check(shadow.mask.own_world_3d and head.transform==pose,"No changes to production pose")
	for i in 20:Stamp.fit(actor,sun,1)
	check(shadow.revisions==1,"Static projection is retained")
	for light:Vector3 in [Vector3(13,9,-5),Vector3(-15,8.4,-8.5),Vector3(-10.8,9.2,-8.1),Vector3(-15,9,5)]:
		sun.position=light
		sun.look_at(Vector3.ZERO)
		Stamp.fit(actor,sun,1)
		var r:=Stamp.ray(sun)
		check((r*light.y).is_equal_approx(-Vector2(light.x,light.z)),"Slope follows the sun")
		check(r.dot(Vector2(shadow.position.x,shadow.position.z))>0,"Shadow falls away from source")
		for copy in shadow._copies:
			var box:AABB=copy.transform*copy.mesh.get_aabb()
			var half:=shadow.span*.5
			check(box.position.x>shadow.position.x-half and box.end.x<shadow.position.x+half and
				box.position.z>shadow.position.z-half and box.end.z<shadow.position.z+half,"Projected mesh fits with a margin")
	head.rotation.y+=.01
	Stamp.fit(actor,sun,1)
	check(shadow.revisions==5,"Small tracking changes do not refill the mask")
	head.rotation.y+=.4
	Stamp.fit(actor,sun,1)
	check(shadow.revisions==6,"A turn updates the cast")
	head.transform=pose
	Stamp.fit(actor,sun,1)
	if graphics:
		var cast:=await shot("Medium")
		# The rendering server consumes UPDATE_ONCE internally. Read back
		# the retained pixels after hiding all casters inside the mask.
		var stored:=shadow.mask.get_texture().get_image().get_data()
		for part in shadow._copies:part.hide()
		shadow.hide()
		var clean:=await shot("Bare")
		check(stored==shadow.mask.get_texture().get_image().get_data(),"Offscreen pass sleeps after one update")
		for part in shadow._copies:part.show()
		check(pixels(clean,cast,520,940)>160,"Outboard hardware casts beyond the deck")
		check(pixels(clean,cast,0,110)<4,"The clear side stays clear")
		floor_mesh.position.y=-.72
		var low:=await shot("Basin")
		shadow.show()
		check(pixels(low,await shot("BasinCast"),520,940)<4,"No floating shadow above a pan")
		floor_mesh.position.y=0.
	sun.shadow_enabled=true
	Stamp.fit(actor,sun,2)
	check(sun.directional_shadow_max_distance>=65. and sun.shadow_normal_bias>1.,"High covers Fit with close bias")
	check(shadow._paint.get_shader_parameter("cast_strength")==0.,"No duplicate directional shadow")
	if graphics:
		var high:=await shot("High")
		# A constant matte swatch outside the footprint must not show
		# the diagonal stripes caused by an undersized receiver bias.
		var low:=1.
		var bright:=0.
		for i in range(430,570):
			var value:=high.get_pixel(i,64).r
			low=minf(low,value)
			bright=maxf(bright,value)
		check(bright-low<.023,"No diagonal shadow acne on bare ground")
		shadow.hide()
		var cast_only:=await shot("HighSun")
		check(pixels(cast_only,high,80,500)>4,"Separate contact remains under the structure")
		check(pixels(cast_only,high,520,940)<4,"No double long shadow")
		sun.shadow_enabled=false
		check(pixels(await shot("HighOff"),high,520,940)>160,"High directional shadow reaches the ground")
	sun.shadow_enabled=false
	Stamp.fit(actor,sun,2)
	check(shadow._paint.get_shader_parameter("cast_strength")>0.,"High without dynamic shadows uses the projected silhouette")
	Stamp.fit(actor,sun,0)
	check(not shadow.visible,"Switching down releases the projection from play")
	canvas.queue_free()
	await process_frame
	print("Crew shadows: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
