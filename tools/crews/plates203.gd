extends "res://test/frontier/line/shield_gallery.gd"
## Render this on each revision. The two Play crops include the real stage
## tab. For the detail view, isolate the casting and Training marks as fitted.
const EXAMPLES=[
	# Department order, mounted post, stage, side, Training dashes.
	["repeater",3,-1,1],["gang",5,0,2],["blade",6,1,3],["watch",6,0,1]]

func _run():
	var args:=OS.get_cmdline_user_args()
	if args.size()!=1 or DisplayServer.get_name()=="headless":quit(2);return
	if DirAccess.make_dir_recursive_absolute(args[0])!=OK:quit(2);return
	root.add_child(plate)
	plate.size=SHEET
	plate.camera.basis=axis
	plate.camera.cull_mask=1
	var ink:=Stamp.new()
	ink.scale=Vector2.ONE*1.5
	ink.app={"rigs":plate,"overlay":ink}
	plate.add_child(ink)
	for item in EXAMPLES:
		var job:String=item[0]
		var g:=Game.new()
		g.line_contract=0
		var kit:=["repeater","comb","mortar","winch"]
		if job not in kit:kit.append(job)
		if not Portable.apply(g,kit):quit(3);return
		var t:Dictionary=g.field_stats(job,item[1],item[2])
		t.merge({"type":job,"id":0,"training":item[3]},true)
		ink.towers=[t]
		var place:=Node3D.new()
		plate.add_child(place)
		var post:=plate.stock.crew(place,job,t.level,t.branch,true)
		Kit.fit(post,job,t.stage,t.branch)
		var sill:Node3D
		for part in [post]+post.find_children("*","Node3D",true,false):
			if part.has_meta(&"shield_face"):sill=part
			if part.name in ["Contact","Shadow","Underside"]:part.hide()
		if not sill:quit(4);return
		for zoom:float in [1.,1.65,0.]:
			var close:=zoom==0.
			place.scale=Vector3.ONE
			if not close:
				place.scale.z=Plan.depth(zoom)
				if plate.stock.catalogue.catalog.has(job+"0"):place.scale*=Plan.tower_scale(zoom)
			Hands.training(sill,t)
			var face:Node3D=sill.get_meta(&"shield_face")
			if close:
				for part in place.find_children("*","MeshInstance3D",true,false):
					if part!=face and not face.is_ancestor_of(part):part.layers=2
			var centre:=face.to_global(Union.SHIELD_FACE) if close else Vector3.UP*.65
			plate.camera.position=centre+Plan.EYE*14.
			plate.camera.size=SHEET.x/(588. if close else Plan.pixels(zoom).x*1.5)
			ink.visible=not close
			ink.queue_redraw()
			plate.render_target_update_mode=SubViewport.UPDATE_ONCE
			await RenderingServer.frame_post_draw
			var frame:=plate.get_texture().get_image()
			var crop:=Rect2i(800,436,320,208)
			if not close:
				var centre_px:=frame.get_used_rect().get_center()
				crop=Rect2i(centre_px-Vector2i(112,104),Vector2i(224,208))
			if not close and (ink.occupied.size()!=1 or not crop.encloses(frame.get_used_rect())):
				push_error("Cropped post or missing tag on "+job+" "+str(frame.get_used_rect()))
				quit(4);return
			var file:="%s-%d.png"%[job,roundi(zoom*100)]
			if frame.get_region(crop).save_png(args[0].path_join(file))!=OK:quit(5);return
			if close:continue
			# Isolate the screen tab with its one to four accessibility ticks.
			# Compare that crop across revisions independently of the model.
			Union.Legible.marked=true
			ink.queue_redraw()
			plate.render_target_update_mode=SubViewport.UPDATE_ONCE
			await RenderingServer.frame_post_draw
			Union.Legible.marked=false
			if ink.occupied.size()!=1:quit(6);return
			var pair:Rect2=ink.occupied[0].grow(-1.)
			var tag:=Rect2i(((pair.end-Vector2(16.,15.))*1.5).round(),Vector2i(24,23))
			var marked:=plate.get_texture().get_image().get_region(tag)
			if marked.save_png(args[0].path_join("ticks-"+file))!=OK:quit(7);return
		print(job," ",Tag.Refits.tag(t.stage,t.branch)," / ",t.training," Training")
		place.free()
	ink.app.clear()
	plate.free()
	quit()
