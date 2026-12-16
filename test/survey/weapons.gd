extends "res://test/survey/plates.gd"
## Off-post inventory. Reuse the actual swivel, tools, carrier and blade
## assemblies. Zoom the detail views only. The right insets are at Play.
const Hands=preload("res://src/shift_hands.gd")
const Board=preload("res://src/board_props.gd")
const Batch=preload("res://src/quarry_mesh.gd")
const Plan=preload("res://src/map.gd")
const Jobs=["repeater","nest","sight","mortar","flak","rack","pitch","standpipe","blade","board"]
var lens:=R.Plate.new()

func bounds(parent:Node3D,axis:Basis)->AABB:
	var first:=true
	var box:=AABB()
	for part:MeshInstance3D in parent.find_children("*","MeshInstance3D",true,false):
		if not part.mesh or not part.is_visible_in_tree():continue
		var tr:=Transform3D(axis.inverse(),Vector3.ZERO)*part.global_transform
		var pts:PackedVector3Array=part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for q in pts:
			var p:=tr*q
			box=AABB(p,Vector3.ZERO) if first else box.expand(p)
			first=false
	return box

func select_sight(part:MeshInstance3D):
	# The flying shade and bedding are in the same swivel batch. Filter
	# faces by this mesh's authored space only in the inventory view.
	var arr=part.mesh.surface_get_arrays(0)
	var pos:PackedVector3Array=arr[Mesh.ARRAY_VERTEX]
	var idx:PackedInt32Array=arr[Mesh.ARRAY_INDEX]
	var n:float=part.get_meta("assembly").size
	var stock:PackedVector2Array=arr[Mesh.ARRAY_TEX_UV2]
	var tail=PackedInt32Array()
	for i in range(0,idx.size(),3):
		var p:Vector3=(pos[idx[i]]+pos[idx[i+1]]+pos[idx[i+2]])/(3.*n)
		# A corner triangle of the canvas rest can share the feet’s bounds.
		var loop:=p.x>-.345 and p.x<.262 and p.z>.016 and p.z<.094 and p.y>-.268
		if p.y<-.13 and roundi(stock[idx[i]].x)==6 and not loop:continue
		if absf(p.z)<.23 and (loop or p.y>-.178 or (p.x<.481 and p.x>.23 and absf(p.z)>.103)) and p.y>-.268 and p.length()<.98 and p.y<.32 and p.x>-.48:tail.append_array(idx.slice(i,i+3))
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for id in tail:
		st.set_uv2(stock[id])
		st.set_normal(arr[Mesh.ARRAY_NORMAL][id])
		st.set_color(arr[Mesh.ARRAY_COLOR][id])
		st.add_vertex(pos[id])
	part.mesh=st.commit()

func pick(key:String,v:int)->Node3D:
	var carrier:=Node3D.new()
	lens.add_child(carrier)
	if key=="board":
		var kit:=Batch.new()
		Board.model(kit,Vector3.ZERO,v==1)
		carrier.add_child(kit.finish("Board"))
		return carrier
	var rig=lens.stock.crew(carrier,key,1 if v<0 else 3,v)
	rig.rotation.y=0.
	if key=="blade":
		rig.jib.reparent(carrier)
	elif key=="nest":
		rig.tools[0].reparent(carrier)
		rig.tools[0].transform=Transform3D.IDENTITY
	else:
		var head=rig.get_node("Head")
		head.rotation.y=0.
		head.reparent(carrier)
		if key=="sight":select_sight(head)
		if key in ["flak","repeater"]:
			var station=rig.get_node("Watch")
			station.work({},0.)
			station.platform.reparent(carrier)
	rig.free()
	return carrier

func photo(host:Node3D,axis:Basis,dim:Vector2i,person:=false,field:=false)->Texture2D:
	lens.size=dim
	var rect:=bounds(host,axis)
	if person:
		var model:=Hands.new()
		host.add_child(model)
		model.task="winch"
		model.person(model,Vector3.ZERO,false,false)
		model.rotation.y=-.665
		model.scale*=.60/bounds(model,axis).size.y
		var human:=bounds(model,axis)
		model.position=axis*Vector3(rect.position.x-.091-human.end.x,rect.get_center().y-human.get_center().y,.0)
		rect=bounds(host,axis)
		# Centre for scale comparison. Both subjects share one lens.
	lens.camera.basis=axis
	lens.camera.position=axis*(rect.get_center()+Vector3.BACK*14.)
	lens.camera.size=maxf(rect.size.x,rect.size.y*dim.x/dim.y)*1.074
	if field:lens.camera.size=dim.x/(Plan.pixels(Plan.PLAY_ZOOM).x*1.5)
	lens.render_target_update_mode=SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	var im:=lens.get_texture().get_image()
	if im.get_used_rect().size.x<3:push_error("Blank tile")
	if person:host.get_child(-1).free()
	return ImageTexture.create_from_image(im)

func run():
	var out:String=paths[0]
	paths=PackedStringArray([out,out,out,out])
	DirAccess.make_dir_recursive_absolute(out)
	root.add_child(stage)
	stage.add_child(page)
	root.add_child(lens)
	start(3456,3300,"Off the post","SIDE WITH 1.75 m UNION CHECKER     /     THREE-QUARTER DETAIL     /     PLAY   165%")
	for i in 3:
		page.say(253+928*i,102,["ISSUE    /    I","Q    /    III","E    /    III"][i],27,GOLD)
	page.say(3045,102,"PLAY     I    /    Q    /    E",24,GOLD)
	for j in Jobs.size():
		var key:String=Jobs[j]
		var y:=120+j*317
		var board:=key=="board"
		print("PLATE ",key)
		page.box(16,y,3424,311,Color("334142"))
		page.box(16,y,7,311,Color("c59d66") if board else U.tint(key))
		page.say(39,y+62,"%02d"%(j+1),35,GOLD)
		page.say(39,y+120,"Haul Board" if board else R.Names["t:"+key][0],28)
		page.say(39,y+160,["Traverse","Three feeds","Ridge watch","Pit","Air watch","Bottle rails","Kiln","Water main","Mill","Carried props"][j],22,GOLD,BODY)
		for opt in [-1,0,1]:
			if board and opt==0:
				page.say(1229,y+132,"Haul Board   /   No refits",33)
				page.say(1229,y+181,"Carried props change the silhouette only.",25,GOLD,BODY)
				continue
			var x:int=241+928*(opt+1)
			var mount:=pick(key,opt)
			page.box(x,y,923,311,Color("aea493"))
			page.box(x+478,y,445,311,Color("9b9386"))
			var oblique:=Basis.looking_at(-Vector3(.605,.472,.791).normalized(),Vector3.UP)
			page.ink.append([await photo(mount,Basis.IDENTITY,Vector2i(478,276),true),Vector2(x,y),Color.WHITE])
			page.ink.append([await photo(mount,oblique,Vector2i(445,276)),Vector2(x+478,y),Color.WHITE])
			mount.rotation.y=-.45
			if not board and key not in ["blade","nest"]:mount.scale*=Plan.tower_scale(Plan.PLAY_ZOOM)
			mount.scale.z*=Plan.depth(Plan.PLAY_ZOOM)
			var narrow:=await photo(mount,Basis.looking_at(-Plan.EYE,Vector3.UP),Vector2i(137,200),false,true)
			page.ink.append([narrow,Vector2(3026+138*(opt+1),y+48),Color.WHITE])
			page.box(x,y+276,923,35,Color("283435"))
			var caption:String=["ISSUE","Q   /   FULL REFIT","E   /   FULL REFIT"][opt+1]
			if board:caption="BUGGY    /    RIDER" if opt<0 else "TOLL COLLECTOR    /    ROOF HAND"
			if key=="nest":caption=["ISSUE   /   MAGAZINE","Q   /   DRUM","E   /   BELT"][opt+1]
			page.say(x+15,y+301,caption,21,PAPER)
			mount.free()
	await save("Weapons")
	quit()
