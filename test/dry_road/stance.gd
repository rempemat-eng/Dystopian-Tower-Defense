extends "res://test/dry_road/road.gd"
## Compare two generations of Breaker without refitting the camera to the
## silhouette. Supply a stock folder followed by "breaker previous".

func take(id:String):
	var truck:=model(id)
	if not truck:return err("Missing stock for "+id)
	var bounds:=truck.get_aabb()
	var factor:float=LENGTHS.breaker/bounds.size.x
	var footprint:=bounds.size*factor
	if footprint.z>.81 or footprint.y>.48:return err("Shunter outside the original gate envelope")
	var road=app.game.map.road
	var cam:Camera3D=app.rigs.stage_camera
	var width:=cam.size
	var eye:=cam.position
	var points:PackedVector3Array=truck.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	app.rigs.world.add_child(truck)
	var view:=MAP.eye()
	if not is_equal_approx(view.y,sin(deg_to_rad(35.))):return err("Wrong survey angle")
	for label in ["Play","Corner","Side"]:
		# Move to the south bank for a side view. The camera keeps
		# the same pitch and heading throughout.
		var side:bool=label=="Side"
		var index:=(15*MAP.STEP+9) if side else (27*MAP.STEP+9)
		var at:Vector2=road[index]
		var dir:Vector2=road[index-1].direction_to(road[index+1])
		truck.rotation.y=atan2(dir.y,-dir.x)
		truck.scale=Vector3.ONE*factor
		var seat:=Vector3(bounds.get_center().x,bounds.position.y,bounds.get_center().z)
		truck.position=Vector3(at.x,.041,at.y)-truck.basis*seat
		var crop:=Rect2i(Vector2i(760,408),Vector2i(400,264))
		if label=="Play":
			cam.size=width
			cam.position=eye
			var anchor:=cam.unproject_position(MAP.stage(Vector3(at.x,0.,at.y)))
			if anchor.distance_to(MAP.screen(at)*1.5)>.25:return err("Play drift")
			crop.position=Vector2i((anchor-Vector2(200,144)).round())
		else:
			cam.size=3.16 if side else 4.55
			cam.position=MAP.stage(Vector3(at.x,.246,at.y))+view*35.
			crop.size=Vector2i(1056,688) if side else Vector2i(1056,736)
			crop.position=(SIZE-crop.size)/2
		var ext:=Rect2()
		var origin:=cam.unproject_position(truck.global_position)
		for v:Vector3 in truck.global_transform*points:
			var pix:=cam.unproject_position(v)
			ext=ext.expand(pix) if ext.has_area() else Rect2(origin,Vector2(.01,.01)).expand(pix)
		if not Rect2(crop).grow(-5.).encloses(ext):return err("Clipped "+label+" "+str(ext)+" "+str(crop))
		print(id,"  ",label," L/H/W ",footprint,"   pixels ",ext.size)
		await RenderingServer.frame_post_draw
		var screen:=root.get_texture().get_image()
		if screen.get_size()!=SIZE or app.rigs.size!=SIZE:return err("Not native")
		var output:="After" if id=="breaker" else "Before"
		if screen.get_region(crop).save_png(folder.path_join(output+label+".png"))!=OK:
			return err("Cannot save "+id)
		await process_frame
	cam.size=width
	cam.position=eye
	truck.free()
