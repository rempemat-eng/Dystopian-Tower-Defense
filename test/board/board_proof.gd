extends SceneTree
## Run on a display to publish. The headless pass validates the exact same
## indexed surfaces, truck dimensions and projected crop bounds.
## godot --audio-driver Dummy -s test/board/board_proof.gd -- review/board [1 2 ...]
const Garage=preload("res://test/board/garage.gd")
const Lines=preload("res://test/board/captions.gd")
const Rigs=preload("res://src/rigs.gd")
const Road=Rigs.Map
const Paint=preload("res://src/traffic_paint.gd")
const Wear=preload("res://src/asphalt.gd")
const Props=preload("res://src/props.gd")
const INK=preload("res://src/ink.gdshader")
const WINDOWS:=[Vector2i(1920,1080),Vector2i(3840,2160)]
const ZOOMS:=[1.65,3.]
const CROPS:=[Vector2i(244,170),Vector2i(810,558)]
const HEADERS:=["First arrivals","Recovery shift","Site traffic","New calls","Long haul","Heavy plant"]
const OUTPUT:=Vector2i(2580,2832)
const FACE=preload("res://art/fonts/barlow-condensed.ttf")
const HEAVY=preload("res://art/fonts/barlow-900.ttf")
const BOOK=preload("res://art/fonts/barlow-500.ttf")
const STOCK:=Color("d8d6c4")
const QUIET:=Color("acbdb6")
const OCHRE:=Color("e4ad5f")
const BRASS:=Color("bf7940")
const BASE:=Color("10191c")
const PANEL:=Color("1b282a")

class Apron extends "res://src/rigs.gd":
	# Use the production camera, contact geometry, exposure, colour grade
	# and MSAA. The one controlled variable is the ground under the rig.
	func _ready():
		_setup(self,WINDOWS[0],Road.ORIGIN)
		sun.shadow_enabled=false
		msaa_3d=Viewport.MSAA_4X
		_quality=1
		finish.set_detail(1)
		finish.set_map("deadwater")
		_moved=true
		var yard:=Props.new()
		var stone:=Color("79726a").srgb_to_linear()
		var joint:=Color("504b44").srgb_to_linear()
		for i in range(-12,12):
			for j in range(-12,12):
				var corner:=Vector3(i*1.71,0.,j*1.71)
				Wear.panel(yard,corner,corner+Vector3(1.71,0,0),corner+Vector3(1.71,0,1.71),corner+Vector3(0,0,1.71),stone)
		for z in [-12.,-7.4,-2.83,2.11,8.15,13.1]:
			yard.line(Vector3(-19,.008,z),Vector3(19,.008,z+.41),.024,joint)
		for x in [-15.,-8.54,-2.79,2.59,8.59,14.3]:
			yard.line(Vector3(x,.007,-18),Vector3(x-.31,.007,18),.022,joint)
		Wear.new().tracks(yard,[Vector2(-19,6.5),Vector2(-9,5.81),Vector2(3,6.7),Vector2(18,10.6)],.011,stone,joint,1045)
		var floor_node:=yard.mesh()
		world.add_child(floor_node)
		finish.surface(floor_node)
		# Unused off-board scenery and portrait ports belong to the live view.
		for item in [pass_world,dust.veils,dust,terrain,contacts,portraits]:item.free()

var apron:=Apron.new()
var grade:=SubViewport.new()
var plate:=SubViewport.new()
var page:=Node2D.new()
var models:=[]
var frames:=[]
var descriptors:=[]
var selected:=0
var destination:="review/board"
var checks:=0
var graphical:=false

func _initialize():
	call_deferred("run")

func fail(reason:String):
	push_error(reason)
	quit(1)

func setup():
	grade.size=WINDOWS[0]
	grade.render_target_update_mode=SubViewport.UPDATE_DISABLED
	root.add_child(grade)
	apron.render_target_update_mode=SubViewport.UPDATE_DISABLED
	grade.add_child(apron)
	var live:=Sprite2D.new()
	live.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	live.centered=false
	live.texture=apron.get_texture()
	var finish:=ShaderMaterial.new()
	finish.shader=INK
	finish.set_shader_parameter("detail",1)
	live.material=finish
	grade.add_child(live)
	plate.size=OUTPUT
	plate.render_target_update_mode=SubViewport.UPDATE_DISABLED
	root.add_child(plate)
	page.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	page.draw.connect(compose)
	plate.add_child(page)

func coachbuilder(key:String):
	return Garage.source(key)

func register_calls()->bool:
	for previous:Node3D in models:previous.free()
	models.clear()
	frames.clear()
	descriptors.clear()
	for row in 3:
		var key:String=Garage.ORDER[3*selected+row]
		var source=coachbuilder(key)
		var entry:Array=source.ENTRIES[key]
		if entry[2].size()!=3:return false
		descriptors.append(entry)
		for v in 3:
			var rig:=Rigs.Rig.new()
			apron.world.add_child(rig)
			rig.rotation.y=-.48
			var model:=apron.spawn(entry[1],rig)
			source.fit(key,v,model)
			apron.finish.mount(model,entry[1],false)
			var shadow:=Rigs._shadow_mesh()
			shadow.name="Contact"
			rig.add_child(shadow)
			shadow.position.y=-.023
			shadow.visible=key!="kite"
			models.append(rig)
	return true

func place(i:int,view:int)->bool:
	var rig:Rigs.Rig=models[i]
	var row:=floori(i/3.)
	var key:String=Garage.ORDER[3*selected+row]
	var donor:String=descriptors[row][1]
	apron._size(rig,i+1)
	rig.position=Vector3.ZERO
	var lo:=Vector2.INF
	var hi:=-Vector2.INF
	var a:=Vector3.INF
	var b:=-Vector3.INF
	var surfaces:=0
	var faces:=0
	var local:=rig.global_transform.affine_inverse()
	for part:MeshInstance3D in rig.get_child(0).find_children("*","MeshInstance3D",true,false):
		if not part.is_visible_in_tree():continue
		for j in part.mesh.get_surface_count():
			surfaces+=1
			var data:=part.mesh.surface_get_arrays(j)
			var verts:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
			faces+=floori((verts.size() if data[Mesh.ARRAY_INDEX]==null else data[Mesh.ARRAY_INDEX].size())/3.)
			for point in part.global_transform*verts:
				var foot:=Road.projected_foot(point)
				lo=lo.min(foot)
				hi=hi.max(foot)
				var raw:=local*point
				a=a.min(raw)
				b=b.max(raw)
	if not lo.is_finite() or not hi.is_finite() or not surfaces:return false
	var span:=b-a
	var density:Vector2=Road.SCALE*ZOOMS[view]*(WINDOWS[view].x/1280.)
	var extent:Vector2=(hi-lo)*density
	print("CAB ",key," ",i%3," ",span," ",extent," ",faces," tris ",surfaces," surfaces")
	if a.y<-.05 or extent.x>CROPS[view].x-6 or extent.y>CROPS[view].y-6 or span.x>3.45:return false
	var contact:=rig.get_node("Contact") as MeshInstance3D
	contact.scale.x=.364 if key=="bike" else span.x*.584
	contact.scale.z=.215 if key=="bike" else (.75 if donor in ["boss","rake","jack","tug"] else .48)
	var offset:Vector2=Vector2(i%3-1,row-1)*Vector2(WINDOWS[view])/3./density-(lo+hi)*.5
	rig.position=Vector3(offset.x,.055,offset.y+.055*Road.EYE.z/Road.EYE.y)
	checks+=1
	return true

func expose(view:int)->bool:
	apron.size=WINDOWS[view]
	grade.size=WINDOWS[view]
	apron.set_view(ZOOMS[view],Vector2(640,360)-Road.ORIGIN)
	if apron.finish.detail!=1 or apron.sun.shadow_enabled:return false
	if not is_equal_approx(apron.stage_camera.size,1280./(Road.SCALE.x*ZOOMS[view])):return false
	for i in models.size():
		if not place(i,view):return false
	if not graphical:return true
	apron.render_target_update_mode=SubViewport.UPDATE_ONCE
	grade.render_target_update_mode=SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	var image:=grade.get_texture().get_image()
	if image.get_size()!=WINDOWS[view]:return false
	var crops:=[]
	for i in models.size():
		var center:=Vector2(i%3+.5,floori(i/3.)+.5)*Vector2(WINDOWS[view])/3.
		var crop:=Rect2i(Vector2i(center)-CROPS[view]/2,CROPS[view])
		var sample:=image.get_region(crop)
		sample.convert(Image.FORMAT_RGB8)
		crops.append(ImageTexture.create_from_image(sample))
	frames.append(crops)
	await process_frame
	return true

func words(x:int,y:int,text:String,height:int,ink:Color,font:=FACE):
	page.draw_string(font,Vector2(x,y),text,HORIZONTAL_ALIGNMENT_LEFT,-1,height,ink)

func rule(x:int,y:int,w:int,h:int,paint:Color):
	page.draw_rect(Rect2i(x,y,w,h),paint)

func compose():
	if frames.size()!=2:return
	rule(0,0,OUTPUT.x,OUTPUT.y,BASE)
	rule(0,0,OUTPUT.x,9,BRASS)
	words(53,64,"HAUL BOARD      /      MAIN 06       •       MARSHALLING REGISTER",31,OCHRE)
	words(51,134,HEADERS[selected].to_upper(),64,STOCK,HEAVY)
	words(1910,67,"MEDIUM     /     %d°      •      NATIVE CROPS"%roundi(rad_to_deg(Road.PITCH)),30,QUIET)
	words(1910,127,"SHEET    %02d     /     06"%(selected+1),43,OCHRE,HEAVY)
	for row in 3:
		var n:=3*selected+row
		var entry:Array=descriptors[row]
		var text:Array=Lines.LINES[Garage.ORDER[n]]
		var y:=165+859*row
		rule(52,y,2476,2,Color("445254"))
		words(52,y+59,"%02d"%(n+1),38,OCHRE)
		words(119,y+59,entry[0].to_upper(),39,STOCK,HEAVY)
		words(661,y+39,text[0],29,STOCK,BOOK)
		words(661,y+75,text[1],27,QUIET,BOOK)
		for v in 3:
			var x:=52+833*v
			var i:=row*3+v
			rule(x,y+98,810,739,PANEL)
			page.draw_texture(frames[1][i],Vector2(x,y+98))
			words(x+23,y+713,"VARIANT   "+["A","B","C"][v],26,OCHRE)
			words(x+23,y+774,entry[2][v].to_upper(),39,STOCK,HEAVY)
			words(x+459,y+736,"PLAY",24,QUIET)
			words(x+459,y+768,"165%",26,STOCK)
			page.draw_texture(frames[0][i],Vector2(x+554,y+661))
	words(52,2789,"Inspection     /     300% at 3840 × 2160               Play     /     165% at 1920 × 1080",30,STOCK)
	words(1767,2789,"One apron and one light for all three vehicles.",29,QUIET)

func run():
	graphical=DisplayServer.get_name()!="headless"
	var args:=OS.get_cmdline_user_args()
	if args.size():destination=args[0]
	var sheets:Array=range(1,7)
	if args.size()>1:
		sheets.clear()
		for v in args.slice(1):sheets.append(int(v))
	if graphical and DirAccess.make_dir_recursive_absolute(destination)!=OK:return fail("No destination")
	setup()
	await process_frame
	for id in sheets:
		selected=id-1
		if not register_calls():return fail("Missing vehicles")
		for view in 2:
			if not await expose(view):return fail("Crop failed on sheet %d"%id)
		if graphical:
			plate.render_target_update_mode=SubViewport.UPDATE_ONCE
			page.queue_redraw()
			await RenderingServer.frame_post_draw
			var result:=plate.get_texture().get_image()
			var file:=destination.path_join("Board%02d.png"%id)
			if result.save_png(file)!=OK:return fail("Sheet write failed")
			print("PUBLISHED ",file)
			await process_frame
	print("Dispatch crops: %d checks, 0 failed"%checks)
	quit()
