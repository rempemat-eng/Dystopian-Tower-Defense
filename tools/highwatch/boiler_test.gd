extends SceneTree
## Compare the first hidden vehicle at commissioning with a fresh one
## fitted in traffic. Include climate paint, active parts and driver pose.
const Form=preload("res://src/regional/thaw/register.gd")
const Site=preload("res://src/regional/thaw/scenery.gd")
const Haul=preload("res://src/haul_trim.gd")
var failures:=0
var checks:=0

func expect(ok:bool,what:String):
	checks+=1
	if not ok:
		push_error(what)
		failures+=1

func compare(a:Node3D,b:Node3D):
	expect(a.get_child_count()==b.get_child_count() and a.visible==b.visible,"Appearance "+str(a.name))
	expect(a.transform.is_equal_approx(b.transform),"Moving geometry "+str(a.name))
	if a is MeshInstance3D:
		expect(a.mesh==b.mesh and a.cast_shadow==b.cast_shadow,"Variant and shadows "+str(a.name))
		var m:Material=a.material_override
		var n:Material=b.material_override
		if m is ShaderMaterial and n is ShaderMaterial:
			expect(m.shader==n.shader,"Paint shader "+str(a.name))
			for parameter in m.shader.get_shader_uniform_list():
				var key:String=parameter.name
				expect(m.get_shader_parameter(key)==n.get_shader_parameter(key),"Paint "+str(a.name)+" "+key)
		else:
			expect(m==n,"Standard material "+str(a.name))
	for i in mini(a.get_child_count(),b.get_child_count()):compare(a.get_child(i),b.get_child(i))

func _initialize():
	_run.call_deferred()

func _run():
	var site:=Site.new(Form.make().map)
	expect(site.cases.is_empty() and not site.first_boiler.visible,"No visible vehicle before arrival")
	var first:=site.first_boiler
	site.set_quality(0)
	site.set_quality(2)
	var warm:=site._model(93,"boiler",0,0)
	expect(warm==first and not site.first_boiler and warm.visible,"First boiler reused exactly once")
	var reference:=Site.Stock.vehicle(true,93)
	site.stain.surface(reference)
	var e:={"id":93,"type":"boiler","hp":850,"max_hp":850,"distance":1.2,"speed":1.9}
	for turn in 3:
		e.distance+=.15
		if turn==1:e.hp-=10
		for model in [warm,reference]:Haul.ride(model,e,3.+.1*turn,"thaw")
		expect(warm.get_meta("finish_district")=="thaw","Correct climate")
		compare(warm,reference)
	var spare:=site._model(94,"boiler",0,0)
	expect(spare!=warm and spare.visible,"Simultaneous boiler has its own motion")
	if OS.get_cmdline_user_args().size()==1:
		await _compare_pixels(site,warm,reference,OS.get_cmdline_user_args()[0])
	reference.free()
	site.free()
	print(checks," boiler appearance checks, ",failures," failures")
	quit(int(failures>0))

# Optional identical-camera display check. The two models share a camera,
# backdrop, lighting, driver posture, time and suspension state.
func _compare_pixels(site:Site,warm:Node3D,cold:Node3D,save_dir:String):
	var shot:=SubViewport.new()
	shot.size=Vector2i(744,412)
	shot.own_world_3d=true
	shot.msaa_3d=Viewport.MSAA_4X
	shot.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(shot)
	var cam:=Camera3D.new()
	cam.keep_aspect=Camera3D.KEEP_WIDTH
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=5.7
	cam.environment=Environment.new()
	cam.environment.background_mode=Environment.BG_COLOR
	cam.environment.background_color=Color("393e43")
	cam.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	shot.add_child(cam)
	cam.position=Vector3(.48,.7,.87)*6.+Vector3.UP*.87
	cam.look_at(Vector3.UP*.87)
	var sun:=DirectionalLight3D.new()
	sun.shadow_enabled=true
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	shot.add_child(sun)
	site.light(sun,cam)
	sun.look_at(Vector3.ZERO)
	site.remove_child(warm)
	shot.add_child(cold)
	shot.add_child(warm)
	var images:=[]
	for model in [cold,warm]:
		cold.visible=model==cold
		warm.visible=model==warm
		for i in 4:await RenderingServer.frame_post_draw
		var frame:=shot.get_texture().get_image()
		expect(frame.save_png(save_dir+("/Cold.png" if model==cold else "/Warm.png"))==OK,"Write frame")
		images.append(frame)
	expect(images[0].get_data()==images[1].get_data(),"Identical colour, geometry, shadows and damage")
	shot.remove_child(cold)
	shot.free()
