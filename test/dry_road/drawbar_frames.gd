extends "res://test/dry_road/road.gd"
## Three sequential turns on the upper bend of the Pass. No gameplay spawn.
const Bar=preload("res://test/dry_road/drawbar.gd")
const Train=Bar.Train
const STATIONS:=[96.36,98.48,100.6]

func take(id:String):
	var stock:=model(id)
	if not stock:return err("Bake train.stock first")
	var train:=Train.new()
	train.build()
	var baked:=stock.mesh.surface_get_arrays(0)
	if baked[Mesh.ARRAY_VERTEX]!=train.p.verts:return err("Stale train bake")
	var path:=Bar.new(app.game.map.road,stock.get_aabb())
	var bodies:Array[MeshInstance3D]=[]
	for k in 3:
		var body:=MeshInstance3D.new()
		var data:=[]
		data.resize(Mesh.ARRAY_MAX)
		for key in [Mesh.ARRAY_VERTEX,Mesh.ARRAY_NORMAL,Mesh.ARRAY_COLOR,Mesh.ARRAY_TEX_UV,Mesh.ARRAY_TEX_UV2]:
			data[key]=baked[key].slice(train.cuts[k],train.cuts[k+1])
		body.mesh=ArrayMesh.new()
		body.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
		body.material_override=stock.material_override
		app.rigs.world.add_child(body)
		bodies.append(body)
	stock.free()
	for zoom:float in [PLAY,3.]:
		app.surveyor.goto(Vector2(14.4,-9.7),zoom)
		for i in 12:app.surveyor.advance(.15)
		app._process(0.)
		app.rigs.set_view(zoom,app.surveyor.offset)
		if not is_equal_approx(MAP.magnification,zoom):return err("Zoom drift")
		var dims:=Vector2i(438,354) if zoom==PLAY else Vector2i(760,570)
		var strip:Image
		for j in STATIONS.size():
			var pose:=path.follow(STATIONS[j])
			var area:=Rect2()
			for k in 3:
				bodies[k].transform=pose[k]
				var box:=bodies[k].get_aabb()
				for n in 8:
					var world:=bodies[k].global_transform*box.get_endpoint(n)
					var px:Vector2=app.rigs.stage_camera.unproject_position(world)
					area=Rect2(px,Vector2.ZERO) if not k and not n else area.expand(px)
			await process_frame
			await RenderingServer.frame_post_draw
			var image:=root.get_texture().get_image()
			var origin:=Vector2i((area.get_center()-Vector2(dims)*.5).round())
			origin=origin.clamp(Vector2i.ZERO,SIZE-dims)
			var crop:=Rect2i(origin,dims)
			print(zoom,"x ",j," ",area," ",crop)
			if image.get_size()!=SIZE or app.rigs.size!=SIZE or not Rect2(crop).encloses(area):
				return err("Frame clipped or scaled")
			if not j:strip=Image.create(dims.x*STATIONS.size()+8,dims.y,false,image.get_format())
			strip.blit_rect(image,crop,Vector2i(j*(dims.x+4),0))
		var tag:="Play" if zoom==PLAY else "Detail"
		if strip.save_png(folder.path_join("Drawbars"+tag+".png"))!=OK:return err("Write failed")
	for body in bodies:body.free()
