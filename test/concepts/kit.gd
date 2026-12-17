extends SceneTree
## Native, orthographic concept bench. This only loads the requested prototype.
## No registrations, unlocks or campaign saves are touched.
const Cards=preload("res://src/regional/line/field_cards.gd")
const Stock=preload("res://src/regional/line/portrait_stock.gd")
const Hands=preload("res://src/shift_hands.gd")
const Depot=preload("res://src/depots.gd")
const Plan=preload("res://src/map.gd")
const Lot=preload("res://test/concepts/backlot.gd")
const Light=preload("res://test/concepts/field_light.gd")
const ZOOM:=1.65
const NAMES:=["ISSUE","REFIT Q3","REFIT E3"]
const Tiers=preload("res://test/concepts/tier_sheet.gd")

class Caption extends Node2D:
	const Heavy=preload("res://art/fonts/barlow-900.ttf")
	const Regular=preload("res://art/fonts/barlow-500.ttf")
	const INK=Color("151e21")
	const PAPER=Color("e7e0cf")
	const TAPE=Color("d7ab69")
	var data:Dictionary
	var pics:Array=[]
	var labels:Array=[]
	var action:=false
	var tag:=""
	func bar(x:int,y:int,w:int,h:int,c:Color):
		draw_rect(Rect2(x,y,w,h),c)
	func line(x:int,y:int,text:String,size:int,wide:int,color:Color,bold:=false):
		var font:Font=Heavy if bold else Regular
		while font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>wide:size-=1
		draw_string(font,Vector2(x,y),text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)
	func _draw():
		if action:
			bar(0,0,1920,67,INK)
			bar(0,66,1920,2,TAPE)
			line(32,46,"DUSTLINE    /    CONCEPT",26,330,TAPE,true)
			line(394,47,data.TITLE.to_upper()+"   /   "+tag,33,1330,PAPER,true)
			bar(0,1018,1920,62,INK)
			line(32,1060,data.RULE,30,1840,PAPER)
			return
		bar(0,0,2304,1220,INK)
		line(32,58,"DUSTLINE    /    CONCEPT",29,350,TAPE,true)
		line(426,62,data.TITLE.to_upper(),49,960,PAPER,true)
		line(1650,56,"35°     /     STANDING FIGURE     1.75 m",28,620,PAPER)
		line(32,110,data.RULE,34,2236,PAPER)
		var width:int=pics[0][0].get_width()
		for i in pics.size():
			var x:=24+i*(width+16)
			bar(x,135,width,3,TAPE)
			line(x,180,labels[i],32,width,PAPER,true)
			draw_texture(pics[i][0],Vector2(x,198))
			line(x,921,"PLAY    /    165%",24,width,TAPE,true)
			draw_texture(pics[i][1],Vector2(x,941))

var stock:=Stock.new()
const Mixer=preload("res://src/audio.gd")
var audio:Mixer
var id:String
var stop:String
var data:Dictionary
var model:Script
var view:=SubViewport.new()
var cam:=Camera3D.new()
var world:Lot
var rig:Node3D
var actor
var post:Node3D
var traffic:Array=[]
var crew:bool
var output:String
var fps:=12
var boat:=false
var width:float
var nframes:=0

func _init():
	run.call_deferred()

func lighting():
	view.own_world_3d=true
	view.msaa_3d=Viewport.MSAA_4X
	view.render_target_update_mode=SubViewport.UPDATE_ONCE
	root.add_child(view)
	cam.far=40.
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.keep_aspect=Camera3D.KEEP_WIDTH
	var env:=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("756e64")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("ced6df")
	env.ambient_light_energy=.48
	cam.environment=env
	view.add_child(cam)
	var sun:=DirectionalLight3D.new()
	view.add_child(sun)
	sun.position=Vector3(-13.,12.,8.)
	sun.look_at(Vector3.ZERO)
	sun.light_color=Color(1.,.89,.76).linear_to_srgb()
	sun.light_energy=1.01
	Light.light(Light.DRAW[id],cam,sun)
	sun.shadow_enabled=true
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance=38.
	sun.shadow_bias=.19
	sun.shadow_normal_bias=1.4

func setup(branch:int,action:bool):
	if is_instance_valid(world):world.free()
	world=Lot.new()
	view.add_child(world)
	world.yard(stop,boat,Light.DRAW[id])
	rig=Node3D.new()
	world.add_child(rig)
	post=null
	traffic.clear()
	if branch==-2:
		if crew:
			var ref:=stock.crew(rig,data.PEER,1,-1)
			world.paint.mount(ref,data.PEER,true)
		else:
			var cab:=stock.rolling(data.PEER,stop)
			rig.add_child(cab)
			Light.finish(cab,Light.DRAW[id],data.PEER)
			if boat and data.PEER=="tender":
				# The yard portrait folds its floats up on land. Show the
				# actual ferry pose, with the tyres below the water line.
				var sailing:={"id":1,"hp":1,"max_hp":1,"distance":0.,"afloat":true}
				cab.resume_duty(sailing)
				cab.drive(sailing,0.,0.,2,0.,Vector3.ZERO,0.,0.)
				cab.position.y=-.21
	else:
		actor=model.new(branch)
		actor.set_meta("action",action)
		rig.add_child(actor)
		if not crew:Light.finish(actor,Light.DRAW[id],id)
		if action:actor.cue.connect(_cue)
	if not crew and not boat:world.route(Vector3.ZERO,0.)
	if not action:
		if branch!=-2:actor.pose(data.get("STILL",0.),data.get("TARGET",Vector3(data.get("REACH",2.5),.52,0.)))
		return
	if crew:
		for i in (2 if data.has("PAIR") or id=="ferry" else 1):
			var truck:=stock.rolling(data.get("CAB","buggy" if id=="ferry" else "hauler"),stop)
			world.add_child(truck)
			Light.finish(truck,Light.DRAW[id])
			traffic.append(truck)
			if id=="ferry":
				world.route(Vector3(0.,0.,2.65 if i==0 else -2.65),0.)
			else:
				var reach:float=data.REACH if i==0 else data.PAIR
				world.route(Vector3(reach,0.,0.),-PI*.5,.68 if data.has("PAIR") else .91)
				truck.rotation.y=PI*.5
	elif data.get("POST","repeater")!="none":
		var job:String=data.get("POST","repeater")
		post=stock.crew(world,job,1,-1)
		post.position=data.get("TARGET",Vector3(0.,0.,-2.5))
		world.paint.mount(post,job,true)

func _cue(event:String):
	audio.play(event)

func motion(t:float):
	var center:=Vector3(.22,.44,0.)
	var target:=Vector3.ZERO
	if world.water:world.water.set_shader_parameter("clock",t)
	if crew:
		for i in traffic.size():
			var truck:Node3D=traffic[i]
			var dist:float
			if id=="ferry":
				truck.position=Vector3(t*2.6-1.,0.,2.65) if i==0 else Vector3((t-5.)*1.7+1.25,0.,-2.65)
				dist=truck.position.x
			else:
				var off:float=actor.offset(t) if actor.has_method("offset") else 2.25-.75*t
				var reach:float=data.REACH if i==0 else data.PAIR
				truck.position=Vector3(reach,0.,off*reach/data.REACH)
				dist=-truck.position.z
				center.x=data.REACH*.47
			if truck.has_method("drive"):
				truck.drive({"id":i+1,"hp":900,"max_hp":900,"distance":30.+dist,"speed":.75,"velocity":.75},t,1./fps,2,0.,Vector3.ZERO,0.,1.)
		target=traffic[int(id=="ferry" and t>=1.5)].position+Vector3.UP*.52
	else:
		actor.position.x=actor.travel(t) if actor.has_method("travel") else t-3.
		center=Vector3(actor.position.x*.82,.46,-.72 if post else 0.)
		if post:
			var delta:Vector3=actor.position-post.position
			var angle:=atan2(delta.z,delta.x)
			if post.has_node("Head"):post.get_node("Head").rotation.y=-angle-post.rotation.y
			var job:String=data.get("POST","repeater")
			var point:=Depot.origin(job,1,-1,angle) if job in ["mortar","repeater"] else Vector3.UP*.52
			target=actor.to_local(post.position+point)
	actor.pose(t,target)
	cam.position=center+cam.basis.z*18.

func bounds(host:Node3D,axis:Basis)->AABB:
	var box:=AABB()
	for part:MeshInstance3D in host.find_children("*","MeshInstance3D",true,false):
		if not part.mesh or not part.is_visible_in_tree() or part.name=="StackHeat":continue
		var pick:=Transform3D(axis.inverse(),Vector3.ZERO)*part.global_transform*part.get_aabb()
		box=pick if box.size==Vector3.ZERO else box.merge(pick)
	return box

func photograph(config:int,dimensions:Vector2i,play:bool):
	setup(config,false)
	view.size=dimensions
	var axis:=Basis(Vector3.UP,.37)*Basis.looking_at(-Plan.EYE,Vector3.UP)
	if play:
		world.scale.z=Plan.depth(ZOOM)
		rig.scale=Vector3.ONE*Plan.tower_scale(ZOOM) if crew else Vector3(1.,Plan.vehicle_height(ZOOM),1.05)
	else:
		var p:=Hands.new()
		rig.add_child(p)
		p.task="mortar"
		p.person(p,Vector3.ZERO,false,false)
		p.rotation.y=-.56
		p.scale*=.60/bounds(p,Basis.IDENTITY).size.y
		var feet:=bounds(p,Basis.IDENTITY).position.y
		p.position=Vector3(bounds(rig,Basis.IDENTITY).position.x-.28,-feet,.27)
		if boat:
			# Stand on the quay, not on the channel.
			p.position.z=2.21
			p.position.y+=.22
	var area:=bounds(rig,axis)
	cam.basis=axis
	cam.size=dimensions.x/(Plan.pixels(ZOOM).x*1.5) if play else maxf(area.size.x,area.size.y*dimensions.x/dimensions.y)*1.12
	cam.position=axis*area.get_center()+axis.z*18.
	view.render_target_update_mode=SubViewport.UPDATE_ONCE
	await process_frame
	await RenderingServer.frame_post_draw
	return ImageTexture.create_from_image(view.get_texture().get_image())

func sheet():
	var page:=SubViewport.new()
	page.size=Vector2i(2304,1220)
	page.disable_3d=true
	root.add_child(page)
	var header:=Caption.new()
	header.data=data
	for b in range(-2,2 if crew else 0):
		var w:=552 if crew else 1120
		var close=await photograph(b,Vector2i(w,678),false)
		var play=await photograph(b,Vector2i(w,255),true)
		header.pics.append([close,play])
		var peer_label:String=Cards.CARDS.get(("t:" if crew else "v:")+data.PEER,[data.PEER])[0]
		header.labels.append("REFERENCE    /    "+peer_label.to_upper() if b==-2 else (NAMES[b+1] if crew else data.TITLE.to_upper()))
	page.add_child(header)
	page.render_target_update_mode=SubViewport.UPDATE_ONCE
	await process_frame
	await RenderingServer.frame_post_draw
	if page.get_texture().get_image().save_png(output+"/"+id+".png")!=OK:push_error("Could not write concept sheet")
	page.free()

func run():
	var args:=OS.get_cmdline_user_args()
	id=args[0]
	output=args[1]
	var mode:=args[2]
	fps=int(args[3])
	model=load("res://test/concepts/"+id+".gd")
	if model==null:quit(1);return
	data=model.get_script_constant_map()
	stop=data.get("STOP","deadwater")
	crew=data.KIND=="crew"
	boat=id=="lineboat"
	width=data.get("WIDTH",9. if id=="ferry" else 7.5)
	lighting()
	if mode!="clip":
		await sheet()
		if crew and not await Tiers.new().render(self):
			push_error("Invalid upgrade proof for "+id)
			quit(1)
			return
	if mode!="stills":
		audio=Mixer.new()
		root.add_child(audio)
		audio.set_levels(36,92)
		audio.sync_music("wave",false,stop)
		var video:=Sprite2D.new()
		view.size=Vector2i(1920,1080)
		view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
		video.centered=false
		video.texture=view.get_texture()
		root.add_child(video)
		var caption:=Caption.new()
		caption.action=true
		caption.data=data
		root.add_child(caption)
		for b in range(-1,2 if crew and mode!="smoke" else 0):
			setup(b,true)
			caption.tag=NAMES[b+1] if crew else "HAUL BOARD"
			caption.queue_redraw()
			cam.size=width
			cam.basis=Basis(Vector3.UP,.23)*Basis.looking_at(-Plan.EYE,Vector3.UP)
			for frame in (6 if mode=="smoke" else fps*6):
				motion(frame/float(fps))
				nframes+=1
				await process_frame
	print("Captured ",id," ",nframes," frames")
	quit()
