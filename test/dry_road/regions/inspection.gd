extends "res://test/dry_road/road.gd"
## Compare replacements on the same stretch of the eastern cut in
## Deadwater Pass. The light, road and pitch come from the main scene.
func take(job:String):
	var road=app.game.map.road
	var i:=27*MAP.STEP+9
	var at:Vector2=road[i]
	var dir:Vector2=road[i-1].direction_to(road[i+1])
	var cam:Camera3D=app.rigs.stage_camera
	var pos:=cam.position
	var width:=cam.size
	if not is_equal_approx(MAP.eye().y,sin(deg_to_rad(35.))):return err("Standard view required")
	for kit in ["coast","snow"]:
		var id:String=job+"-"+kit
		var truck:=model(id)
		if not truck:return err("Missing "+id)
		var bounds:=truck.get_aabb()
		truck.scale=Vector3.ONE*(LENGTHS[job]/bounds.size.x)
		truck.rotation.y=atan2(dir.y,-dir.x)
		truck.position=Vector3(at.x,.041,at.y)-truck.basis*Vector3(
			bounds.get_center().x,bounds.position.y,bounds.get_center().z)
		app.rigs.world.add_child(truck)
		var points:PackedVector3Array=truck.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var anchor:=cam.unproject_position(MAP.stage(Vector3(at.x,0.,at.y)))
		if anchor.distance_to(MAP.screen(at)*1.5)>.25:return err("Play drift")
		var h:float={"runner":.38,"picker":.35,"bowser":.565}[job]
		var lens:float={"runner":3.60,"picker":4.51,"bowser":7.16}[job]
		var focus:=MAP.stage(Vector3(at.x+{"runner":.071,"picker":-.038,"bowser":-.025}[job],h,at.y))
		for zoom in ["play","detail"]:
			var pixel:=cam.unproject_position(focus)
			var dims:=Vector2i(286,190)
			if zoom=="detail":
				cam.size=lens
				cam.position=focus+MAP.eye()*35.
				pixel=CENTER
				dims=Vector2i(864,646)
			var crop:=Rect2i(Vector2i((pixel-Vector2(dims)*.5).round()),dims)
			var extent:=Rect2(pixel,Vector2(.01,.01))
			for v:Vector3 in truck.global_transform*points:
				extent=extent.expand(cam.unproject_position(v))
			print(id," ",zoom," px ",extent.size," offset ",extent.get_center()-pixel)
			if not Rect2(crop).grow(-6.).encloses(extent):
				return err("Clipped "+id+" "+zoom)
			await RenderingServer.frame_post_draw
			var frame:=root.get_texture().get_image()
			if frame.get_size()!=SIZE or app.rigs.size!=SIZE:return err("Wrong display size")
			if frame.get_region(crop).save_png(folder.path_join(id+"-"+zoom+".png"))!=OK:
				return err("Cannot write "+id)
			await process_frame
		cam.size=width
		cam.position=pos
		truck.free()
