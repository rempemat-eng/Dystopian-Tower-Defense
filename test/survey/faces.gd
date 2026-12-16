extends "res://test/survey/plates.gd"
## Isolate the issued work clothes on their real armatures. Bodies retain
## their job pose. Supporting scenery is suppressed only on this tailor's plate.
const Hands=preload("res://src/shift_hands.gd")
const Wear=preload("res://src/haul_trim.gd")
var lens:=R.Plate.new()

func portrait(name_:String,number:int)->Texture2D:
	var host:=Node3D.new()
	lens.add_child(host)
	var target:Node3D
	if name_ in ["buggy","collector"]:
		Wear.fit(host,name_)
		target=host.find_child("WatchPlatform",true,false)
		target.reparent(host)
		host.get_node("BoardIron").free()
	elif name_=="nest":
		var level:=number+1
		var deck=lens.stock.crew(host,"nest",level,-1 if not number else (0 if number==1 else 1))
		target=deck.heads[number]
		target.reparent(host)
		target.transform=Transform3D.IDENTITY
		deck.free()
	elif name_=="sight":
		var deck=lens.stock.crew(host,"sight",1,-1)
		target=Node3D.new()
		host.add_child(target)
		var head:=deck.get_node("Head") as Node3D
		deck.rotation.y=0.
		head.rotation.y=0.
		deck.get_node("Watch").work({},.0)
		deck.get_node("Watch").platform.reparent(target)
		head.reparent(target)
		deck.free()
	else:
		var hands:=Hands.new()
		host.add_child(hands)
		hands.task=name_
		hands.uniform=number
		hands.prone=name_=="sight"
		hands.person(hands,Vector3.ZERO,hands.prone,name_=="watch")
		hands.pose(0.,.17,0.)
		target=hands.worker
	var direction:=Vector3(.765,.271,.63)
	if name_=="sight":direction=Vector3(.485,.105,.985)
	if name_=="nest":direction=Vector3(.488,.202,.94)
	var axis:=Basis.looking_at(-direction.normalized(),Vector3.UP)
	var region:AABB
	var first:=true
	var meshes:Array=[target] if target is MeshInstance3D else target.find_children("*","MeshInstance3D",true,false)
	for part:MeshInstance3D in meshes:
		if not part.is_visible_in_tree() or part.name.begins_with("Lever"):continue
		var raw:=part.mesh.get_faces()
		var view:=Transform3D(axis.inverse(),Vector3.ZERO)*part.global_transform
		for vertex in raw:
			var point:Vector3=view*vertex
			region=AABB(point,Vector3.ZERO) if first else region.expand(point)
			first=false
	lens.camera.basis=axis
	lens.camera.position=axis*(region.get_center()+Vector3.BACK*14.)
	lens.camera.size=maxf(region.size.x,region.size.y*float(lens.size.x)/lens.size.y)*1.099
	lens.render_target_update_mode=SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	var card:=ImageTexture.create_from_image(lens.get_texture().get_image())
	host.free()
	return card

func run():
	var out:String=paths[0]
	paths=PackedStringArray([out,out,out,out])
	DirAccess.make_dir_recursive_absolute(out)
	root.add_child(stage)
	stage.add_child(page)
	root.add_child(lens)
	lens.size=Vector2i(430,416)
	start(1792,1550,"On shift","CLOTHING STUDY    /    INDIVIDUALLY FRAMED")
	var jobs:=["sight","mortar","pitch","watch","nest","nest","nest","winch","blade","gang","buggy","collector"]
	for i in jobs.size():
		var k:String=jobs[i]
		var x:=20+i%4*440
		var y:=77+i/4*486
		var n:=i-4 if k=="nest" else 0
		print("Framing ",k)
		var photo:=await portrait(k,n)
		var crew:=i<10
		page.box(x,y,430,416,Color("9b9586"))
		page.ink.append([photo,Vector2(x,y),Color.WHITE])
		page.box(x,y+416,430,5,U.tint(k) if crew else Color("c7b79d"))
		var title:String=R.Names["t:"+k][0] if crew else "Buggy rider" if k=="buggy" else "Toll collector lookout"
		if k=="nest":title+=["    /    wrap","    /    cap","    /    hood"][n]
		page.say(x,y+456,title,26)
		page.say(x+338,y+456,"Union" if crew else "Board",19,GOLD,BODY)
	await save("People")
	quit()
