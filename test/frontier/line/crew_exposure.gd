extends "res://test/frontier/line/crew_reel.gd"
## Render the same post on High in a quiet frame, with no muzzle flashes or
## hot labels in the measurement. Run with a 1920x1080 window and a directory
## argument for optional native crops. Pass crew keys to override the sample.

func _run():
	var args:=OS.get_cmdline_user_args()
	var folder:=args[0] if args else ""
	if folder:DirAccess.make_dir_recursive_absolute(folder)
	var keys:=args.slice(1) if args.size()>1 else PackedStringArray(["nest","sight","blade","gang"])
	root.content_scale_size=Vector2i(1280,720)
	app=Shift.new()
	app.overlay.bind_line(Book.new(false),0)
	root.add_child(app)
	app.set_process(false)
	app.set_process_input(false)
	app.profile.set_lesson_complete(0)
	app.overlay.hide()
	app.overlay.set_process(false)
	app.navigation.hide()
	app.cursor=Vector2(-900,-900)
	app.quality.configure(2,false)
	app.prefs.shadows=true
	app._apply_graphics()
	app.sound.mute(true)
	app.modal=""
	app.speed=1
	await process_frame
	await RenderingServer.frame_post_draw
	var failed:=0
	for key in keys:
		for side in 2:
			var g=prepare(key,side)
			if not g:return _abort(3)
			var post:Dictionary=g.towers[0]
			var at:=Vector2(post.x,post.z)
			app.game=g
			app.effects.clear()
			app.clock=5.
			app.kick_age=1.
			app.effects_layer.set_stock(g.map.id,app.ink)
			app.surveyor.tilt(0,true)
			for mag:float in [1.65,5.]:
				Plan.magnification=mag
				Plan.translation=Vector2(640.,360.)-Plan.ORIGIN-at*Plan.pixels(mag)
				app.surveyor.zoom=mag
				app.surveyor.offset=Plan.translation
				app.surveyor.stop()
				app.rigs.set_view(mag,Plan.translation)
				app.rigs.sync(g,app.clock-1.)
				app.rigs.sync(g,app.clock)
				app.rigs.render_target_update_mode=SubViewport.UPDATE_ALWAYS
				app._process(1./fps)
				app.navigation.hide()
				await process_frame
				await RenderingServer.frame_post_draw
				if root.size!=Vector2i(1920,1080) or app.rigs.size!=root.size or not app.rigs.sun.shadow_enabled:return _abort(7)
				var r:=int(Plan.pixels(mag).x*1.5)
				var box:=Rect2i(960-r,540-int(1.42*r),r*2,r*2)
				var image:=root.get_texture().get_image().get_region(box)
				var id:="%s-%s-%s" % [key, "L3" if side==0 else "R3","Play" if mag<2. else "Close"]
				if folder:
					var margin:=int(.41*r)
					if root.get_texture().get_image().get_region(box.grow(margin)).save_png(folder.path_join(id+".png"))!=OK:return _abort(8)
				# The small chalk glyph and witness marks are deliberately white.
				# Mask only their actual projected mesh bounds, never a bright pixel.
				var label:=Rect2i()
				var cam:Camera3D=app.rigs.get_camera_3d()
				for node:MeshInstance3D in get_nodes_in_group(&"field_plate_sill"):
					if not node.is_visible_in_tree():continue
					var bounds:=node.get_aabb()
					for i in 8:
						var point:=Vector2i(cam.unproject_position(node.to_global(bounds.get_endpoint(i))))-box.position
						if not label.has_area():label=Rect2i(point,Vector2i.ONE)
						label=label.expand(point)
				failed+=_measure(image,id,label.grow(2))
	quit(int(failed>0))

func _measure(image:Image,id:String,label:Rect2i)->int:
	var clipped:=0
	var white:=0
	var levels:=PackedInt32Array()
	levels.resize(256)
	var n:=0
	for y in image.get_height():
		for x in image.get_width():
			if label.has_point(Vector2i(x,y)):continue
			n+=1
			var c:=image.get_pixel(x,y)
			if maxi(c.r8,maxi(c.g8,c.b8))==255:clipped+=1
			var luma:=roundi(.2126*c.r8+.7152*c.g8+.0722*c.b8)
			if luma>=245:white+=1
			levels[luma]+=1
	var p99:=255
	var bright:=0
	for level in range(255,-1,-1):
		bright+=levels[level]
		if bright*100>=n:
			p99=level
			break
	print("HIGH ",id," p99 ",p99," Y>=245 %.3f%% any channel at 255 %.3f%%" % [100.*white/n,100.*clipped/n])
	return int(p99<100 or white*300>n or clipped*100>n)
