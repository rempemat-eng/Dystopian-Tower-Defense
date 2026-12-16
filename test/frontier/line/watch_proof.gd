extends "res://test/frontier/line/roster_proof.gd"
## Same floor, exposure and commercial lens. Undo only the new watch and
## its fittings for the left-hand sample. No scaling the Play frames.
class Register extends Print:
	func _draw():
		draw_rect(Rect2(Vector2.ZERO,size),INK)
		line(55,64,1024,"MAIN 06     /     CREW CHANGE",HEAD,39,TITLE)
		line(55,114,1800,"Issue post     /     Play at 1920 × 1080     •     Standard tilt     •     Close fits the whole post",TEXT,26,ORANGE)
		for i in entries.size():
			var y:=158+(i%10)*315
			var x:=42+(i/10)*1630
			var e:Dictionary=entries[i]
			draw_rect(Rect2(x,y,1610,302),ALT if i%2 else CARD)
			line(x+19,y+155,333,e.title.to_upper(),HEAD,43,INK)
			for k in 4:
				var p:=x+514+312*k
				var image:Texture2D=e.photos[k]
				draw_texture(image,Vector2(p,y+130)-image.get_size()*.5)
				line(p-151,y+281,300,["PLAY    /    BEFORE","PLAY    /    NOW","CLOSE    /    BEFORE","CLOSE    /    NOW"][k],HEAD,22,INK,true)
func run():
	folder=OS.get_cmdline_user_args()[0]
	root.add_child(plate)
	var page:=SubViewport.new()
	page.size=Vector2i(3320,3330)
	page.render_target_update_mode=SubViewport.UPDATE_DISABLED
	root.add_child(page)
	var sheet:=Register.new()
	sheet.size=page.size
	for job in Dispatch.ISSUE:
		if job in ["nest","blade"]:continue
		var row:={"title":Names["t:"+job][0],"photos":[]}
		for field in [true,false]:
			for fitted in [false,true]:
				plate.pose("t:"+job,Vector2i(302,246),-1,field,fitted)
				await RenderingServer.frame_post_draw
				var photo:=plate.get_texture().get_image()
				if not Rect2i(1,1,300,244).encloses(photo.get_used_rect()) or not photo.get_used_rect().has_area():
					push_error(job+" clipped")
					quit(1)
					return
				row.photos.append(ImageTexture.create_from_image(photo))
		sheet.entries.append(row)
	page.add_child(sheet)
	page.render_target_update_mode=SubViewport.UPDATE_ONCE
	await process_frame
	await RenderingServer.frame_post_draw
	var result:=page.get_texture().get_image().save_png(folder.path_join("Watch.png"))
	print("Staffed ",sheet.entries.size()," posts · 4 views")
	quit(int(result!=OK or not sheet.valid or sheet.entries.size()!=19))
