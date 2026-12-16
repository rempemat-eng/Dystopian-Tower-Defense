extends SceneTree
## Pass a folder for the raw captures. Add a baseline folder for the comparison.
const Plate=preload("res://src/regional/line/training_plate.gd")
const JOBS={"dray":["Covered dray","Canvas trike"],"carrier":["Felt carrier","Long bonnet"],"press":["Felt press","Roller tractor"],"flush":["Service van","Snow half-track"],"sling":["Sling carrier","Open launch tug"],"shop":["Floating workshop","Mobile slipway"]}
const FACE=preload("res://art/fonts/barlow-900.ttf")
const SIZE=Vector2i(1830,1722)
const LIGHT=Color("e8dfc4")
const INK=Color("172628")
const GOLD=Color("efb26a")
class Desk extends Node2D:
	var rows:=[]
	func _draw():
		draw_rect(Rect2(Vector2.ZERO,SIZE),INK)
		draw_string(FACE,Vector2(30,57),"MAIN 06    /    THE SECOND HALF",0,-1,43,LIGHT)
		draw_string(FACE,Vector2(1190,53),"STANDARD    /    35°       •       1920 × 1080",2,604,27,GOLD)
		for i in 5:
			draw_string(FACE,Vector2([30,310,610,918,1292][i],116),["HAUL BOARD","1.4.2    /    PLAY","NOW    /    PLAY","OUTLINE    /    PLAY","CLOSE"][i],0,-1,23,GOLD)
		var y:=140
		for row in rows:
			draw_rect(Rect2(22,y,1786,250),Color("bbae93") if y%2==0 else Color("c3b99e"))
			draw_string(FACE,Vector2(40,y+115),JOBS[row[0]][0].to_upper(),0,-1,29,INK)
			draw_string(FACE,Vector2(40,y+154),JOBS[row[0]][1],0,-1,22,Color("613a28"))
			for j in 4:
				var center:=Vector2([448,759,1087,1523][j],y+125)
				var photo:Texture2D=row[j+1]
				draw_texture(photo,center-photo.get_size()*.5,INK*Color(.05,.05,.05,1.) if j==2 else Color.WHITE)
			y+=261
func _initialize():call_deferred("run")
func run():
	var args:=OS.get_cmdline_user_args()
	if args.is_empty() or DirAccess.make_dir_recursive_absolute(args[0])!=OK:quit(1);return
	var plate:=Plate.new()
	root.add_child(plate)
	var board:=Desk.new()
	for name in JOBS:
		var row:=[name]
		if args.size()>1:row.append(ImageTexture.create_from_image(Image.load_from_file(args[1].path_join(name+".png"))))
		for play in [true,false]:
			var size:=Vector2i(310,240) if play else Vector2i(524,244)
			plate.pose("v:"+name,size,-1,play)
			await RenderingServer.frame_post_draw
			var photo:=plate.get_texture().get_image()
			var box:=photo.get_used_rect()
			if box.size.y<28 or not Rect2i(Vector2i.ONE,size-2*Vector2i.ONE).encloses(box):
				push_error(name+" clipped "+str(box))
				quit(1);return
			var picture:=ImageTexture.create_from_image(photo)
			if play:
				if photo.save_png(args[0].path_join(name+".png"))!=OK:quit(1);return
				row.append(picture)
			row.append(picture)
		board.rows.append(row)
	if args.size()>1:
		var page:=SubViewport.new()
		page.size=SIZE
		root.add_child(page)
		page.add_child(board)
		page.render_target_update_mode=SubViewport.UPDATE_ONCE
		await process_frame
		await RenderingServer.frame_post_draw
		if page.get_texture().get_image().save_png(args[0].path_join("Profiles.png"))!=OK:quit(1);return
	else:board.free()
	print("Six profiles at 35 degrees")
	quit()
