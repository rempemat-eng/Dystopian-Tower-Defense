extends SceneTree
# An external still-life shoot. Import no resources into the game.
const SCENE=preload("res://main.tscn")
const REGION=Rect2i(1060,532,640,304)
const RECT={
	"bike":Rect2i(139,113,45,36),"buggy":Rect2i(253,146,70,46),
	"hauler":Rect2i(370,138,94,59),"mortar1":Rect2i(152,184,94,69),
	"repeater1":Rect2i(96,4,68,63),"repeater2":Rect2i(235,29,85,100),
	"repeater3":Rect2i(429,24,98,109)
}
var app
var path:String
var cam:Camera3D
var shader:=Shader.new()
var poses:Dictionary
var staging:Node3D
var ppm=1920./56.
var max_err:=0.
func _initialize():
	path=get_script().resource_path.get_base_dir()
	poses=JSON.parse_string(FileAccess.get_file_as_string(path+"/old/positions.json"))
	call_deferred("run")
func plane(img:Image,origin:Vector3,dim:Rect2i,ground:bool,gain:float):
	var o=MeshInstance3D.new()
	var pivot=Node3D.new()
	staging.add_child(pivot)
	pivot.position=origin
	pivot.add_child(o)
	var q:=QuadMesh.new()
	q.size=Vector2(dim.size)/ppm
	o.mesh=q
	var anchor:=cam.unproject_position(origin)
	var absolute:=Vector2(REGION.position+dim.position)+Vector2(dim.size)*.5
	var delta:=absolute-anchor
	o.basis=cam.global_basis
	o.position=cam.global_basis*Vector3(delta.x/ppm,-delta.y/ppm,-3.0 if ground else 0.)
	max_err=maxf(max_err,cam.unproject_position(o.global_position).distance_to(absolute))
	var m=ShaderMaterial.new()
	m.shader=shader
	m.render_priority=-1 if ground else 0
	m.set_shader_parameter("paper",ImageTexture.create_from_image(img))
	m.set_shader_parameter("gain",gain)
	o.material_override=m
	o.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func print_frame(filename):
	for i in 3:await process_frame
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	assert(img.get_size()==Vector2i(1920,1080))
	assert(img.get_region(REGION).save_png(path+"/new/"+filename+".png")==OK)
func run():
	shader.code="""shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;
uniform sampler2D paper:source_color, filter_nearest;
uniform float gain;
void fragment(){
	vec4 px=texture(paper,UV);
	ALBEDO=clamp(px.rgb*gain,vec3(0.),vec3(1.));
	ALPHA=px.a;
}"""
	app=SCENE.instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.prefs.muted=true
	app.prefs.auto_graphics=false
	app.quality.configure(2,false)
	app._apply_settings()
	app.sound.mute(true)
	root.size=Vector2i(1920,1080)
	for i in 3:await process_frame
	app.profile.set_lesson_complete(0,true)
	app.new_run(false,[0,1,0])
	app.overlay.hide()
	app.navigation.hide()
	app.effects_layer.hide()
	app.wind.hide()
	app.ground.hide()
	app.rigs.world.hide()
	app.layer.material=null
	cam=app.rigs.stage_camera
	app.surveyor.reset()
	app.rigs.set_view(1.,Vector2.ZERO)
	assert(is_equal_approx(cam.size,56.))

	for pre in ([] if "--busy" in OS.get_cmdline_user_args() else ["","sky"]):

		staging=Node3D.new()
		app.rigs.add_child(staging)
		var ink:=Image.load_from_file(path+"/new/"+pre+"ink.png")
		var ground:=Image.load_from_file(path+"/new/"+pre+"ground.png")
		ground.shrink_x2()
		var area:=Rect2i(Vector2i.ZERO,REGION.size)
		plane(ground,Vector3(12.25,0,6.95),area,true,1.)
		for key in RECT:
			var ref=poses[pre+"fit"].actors[key]
			var pos:=Vector3(ref.xyz[0],0,ref.xyz[2])
			var point:=cam.unproject_position(pos)
			var ref_pos:=Vector2(ref.ground_pixel[0],ref.ground_pixel[1])
			max_err=maxf(max_err,point.distance_to(ref_pos))
			var box:Rect2i=RECT[key]
			var cell:=ink.get_region(Rect2i(box.position*2,box.size*2))
			cell.fix_alpha_edges()
			cell.shrink_x2()
			plane(cell,pos,box,false,1.175 if key.begins_with("repeater") else 1.087)
		await print_frame(pre+"fit")

		staging.free()
	staging=Node3D.new()
	app.rigs.add_child(staging)
	var scene=Image.load_from_file(path+"/new/busy.png")
	scene.shrink_x2()
	plane(scene,Vector3(12.25,0,6.95),Rect2i(Vector2i.ZERO,REGION.size),true,1.)
	var cues=load(path+"/indicators.gd").new()
	cues.cars=JSON.parse_string(FileAccess.get_file_as_string(path+"/old/traffic.json"))
	app.add_child(cues)
	for variant in 3:
		cues.style=variant
		cues.queue_redraw()
		await print_frame(["traffic","dial","rod"][variant])
	print("PASS at fit. Maximum alignment error ",max_err," px")
	assert(max_err<.002)
	app.sound._music.stop()
	quit()
