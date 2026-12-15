extends SceneTree
## Inspection bench. Staged stock direct from the live kit. The plate is
## drawn at native output size with the same grade and Standard tilt.
const Works=preload("res://test/frontier/relief/works.gd")
const Map=preload("res://src/map.gd")
const PIXELS:=184.
const SIZE:=Vector2i(1920,1080)
const TL:=[
	["WATER","Ropewalk    /    Rag mill","Stand scale","Fast drum","Hide rack","Skin cart","Twin yoke","Cross feed",
	"Bleeds a water skin","Resets faster and brakes the cart","Sells the skins for scrap","Takes 4 after a jam, 1 if bled","Carries two independent strainers","Closes a tank on a nearby Bowser"],
	["OIL","The thaw line","Gritter","Feed screw","Scrap runners","Ice runner","Split chute","Hot sand",
	"Interrupts a sprint in steam","Runs faster, slows the sled longer","Sells the shed blades for scrap","Accelerates in steam until gritted","Grits a second sled on one turn","Clears steam around the sled"],
	["DIESEL","Dry Dock 12","Mooring post","Snub line","Float salvage","Pontoon van","Twin bitts","Barrel sling",
	"Folds down the van’s guard","Rewinds faster and holds longer","Sells the pontoons for scrap","Lifts its guards from the ferry to the merge","Two bitts catch two vans","Removes one diesel drum"]
]
const BASE:=[Color("8e775f"),Color("97a5a7"),Color("687773")]
const SIGNAL:=[Color("d8a56d"),Color("aacbd0"),Color("e7ae56")]
const TYPE=preload("res://art/fonts/barlow-condensed.ttf")
const HEAD=preload("res://art/fonts/barlow-900.ttf")
const INK:=Color("192326")
const PAPER:=Color("e0d9c5")
const MUTED:=Color("92a7a2")
var layer:=SubViewport.new()
var lens:=Camera3D.new()
var sun:=DirectionalLight3D.new()
var lettering:=Node2D.new()
var job:=0
var works:=Works.new()
var mount:=Node3D.new()
var plaster:=ShaderMaterial.new()

func label(x:int,y:int,value:String,px:int,paint:Color,face:=TYPE):
	lettering.draw_string(face,Vector2(x,y),value,HORIZONTAL_ALIGNMENT_LEFT,-1,px,paint)

func legends():
	var c:Color=SIGNAL[job]
	var terms:Array=TL[job]
	lettering.draw_rect(Rect2(0,0,1920,107),INK)
	lettering.draw_rect(Rect2(0,105,1920,3),c)
	lettering.draw_rect(Rect2(0,1029,1920,51),INK)
	label(31,37,"DUSTLINE     /     MAIN 06      +      UNION   SERVICE   LEDGER",23,MUTED)
	label(29,85,terms[1].to_upper(),49,PAPER,HEAD)
	label(1146,77,"SECOND CALL   /   "+terms[0]+"     —     FITTINGS AND LOADS",28,c)
	label(1764,82,"0"+str(job+1),61,PAPER,HEAD)
	label(1851,80,"/ 03",25,MUTED)
	for n in [1,2]:lettering.draw_rect(Rect2(n*640,107,2,922),INK)
	for i in 6:
		var x:=(i%3)*640
		var y:=108+(i/3)*461
		lettering.draw_rect(Rect2(x,y,640,59),Color("223033"))
		lettering.draw_rect(Rect2(x+26,y+20,6,20),c if i!=3 else Color("c3613f"))
		label(x+47,y+39,terms[i+2].to_upper(),29,PAPER,HEAD)
		label(x+504,y+38,["ISSUE  I","A    /    II","B    /    II","RAIDER","A    /    III","B    /    III"][i],22,c)
		lettering.draw_rect(Rect2(x+1,y+418,639,43),Color("273536"))
		label(x+26,y+448,terms[8+i],23,PAPER)
		for dx in [12,628]:
			for dy in [78,403]:
				var pos:=Vector2(x+dx,y+dy)
				lettering.draw_line(pos,pos+Vector2(13 if dx==12 else -13,0),Color("393c36"),1.)
				lettering.draw_line(pos,pos+Vector2(0,13 if dy==78 else -13),Color("393c36"),1.)
	label(25,1064,"GODOT    +    STANDARD 35°     /     184 PX PER METRE     /     INSPECTION BENCH",22,MUTED)
	label(1500,1064,"HAUL BOARD     •     REGIONAL STOCK",23,PAPER)

func position(body:Node3D,x:int,y:int):
	mount.add_child(body)
	body.rotation.y=PI+.53
	var area:=Rect2()
	var measured:=false
	for piece:MeshInstance3D in body.find_children("*","MeshInstance3D",true,false):
		var local:=Transform3D(lens.global_basis.inverse(),Vector3.ZERO)*piece.global_transform
		var pts:PackedVector3Array=local*piece.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for p in pts:
			var px:=Vector2(p.x,-p.y)*PIXELS
			area=area.expand(px) if measured else Rect2(px,Vector2.ZERO)
			measured=true
	var xy:=Vector2(x*640+320,y*461+347)-area.get_center()-Vector2(SIZE)*.5
	body.position=Vector3(xy.x/PIXELS,0.,xy.y/(Map.EYE.y*PIXELS))
	if area.size.y>354.:
		push_error(str(body.name," too tall ",area))
		quit(1)

func _initialize():call_deferred("run")
func run():
	var args:=OS.get_cmdline_user_args()
	if not args or DirAccess.make_dir_recursive_absolute(args[0])!=OK:quit(1);return
	root.content_scale_size=SIZE
	root.size=SIZE
	layer.size=SIZE
	layer.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	layer.msaa_3d=Viewport.MSAA_4X
	layer.own_world_3d=true
	root.add_child(layer)
	layer.add_child(mount)
	layer.add_child(lens)
	lens.projection=Camera3D.PROJECTION_ORTHOGONAL
	lens.keep_aspect=Camera3D.KEEP_WIDTH
	lens.size=SIZE.x/PIXELS
	lens.position=Map.EYE*35.
	lens.look_at(Vector3.ZERO)
	var env:=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("ced6df")
	env.ambient_light_energy=.45
	lens.environment=env
	layer.add_child(sun)
	sun.position=Vector3(-16.,10.,6.)
	sun.look_at(Vector3.ZERO)
	sun.light_color=Color(1.,.849,.682).linear_to_srgb()
	sun.light_energy=1.04
	sun.shadow_enabled=true
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance=53.
	sun.shadow_bias=.094
	var ground:=MeshInstance3D.new()
	var mesh:=PlaneMesh.new()
	mesh.size=Vector2(24.,24.)
	ground.mesh=mesh
	ground.material_override=plaster
	plaster.shader=Shader.new()
	plaster.shader.code="""
shader_type spatial;
uniform sampler2D grit : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec3 paint;
void fragment(){
	float grain=texture(grit,UV*4.7).r;
	float relief=texture(grit,UV*11.7).b;
	ALBEDO=paint*(.855+.127*grain+.149*relief);
	ROUGHNESS=1.;
	SPECULAR=.02;
}"""
	plaster.set_shader_parameter("grit",preload("res://art/surface.png"))
	layer.add_child(ground)
	var projection:=Sprite2D.new()
	projection.centered=false
	projection.texture=layer.get_texture()
	projection.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	var grade:=ShaderMaterial.new()
	grade.shader=preload("res://src/ink.gdshader")
	projection.material=grade
	root.add_child(projection)
	lettering.draw.connect(legends)
	root.add_child(lettering)
	for n in 3:
		job=n
		var base:Color=BASE[job].srgb_to_linear()
		plaster.set_shader_parameter("paint",Vector3(base.r,base.g,base.b)*.59)
		var key:String=Works.POSTS[job]
		var enemy:String=Works.ROAD.keys()[job]
		for item in mount.get_children():item.free()
		for i in 6:
			var body:=works.model(enemy) if i==3 else works.model(key,1 if i==0 else 2+i/3,i%3-1)
			if i==3:
				for link in body.get_node("Bed").joints:
					if link.kind=="cover":link.swing(Basis(Vector3.RIGHT,1.148*link.radius))
			position(body,i%3,i/3)
		lettering.queue_redraw()
		await process_frame
		if job==0:await process_frame
		await RenderingServer.frame_post_draw
		var scene:=root.get_texture().get_image()
		if scene.get_size()!=SIZE or scene.save_png(args[0].path_join(key+".png"))!=OK:quit(1);return
		print("Board ",key)
	quit(0)
