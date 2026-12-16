extends SceneTree
## Use the rendered 1cba820 plates, so changing a donor later cannot
## silently alter the "before" vehicle. Place every pixel at native scale.
const Register=preload("res://test/frontier/line/roster_proof.gd")
const PAGE:=Vector2i(4584,4820)

class Gallery extends Node2D:
	const INK:=Color("172326")
	const LABEL:=Color("e9dfc3")
	const GOLD:=Color("ecac62")
	const FACE:=preload("res://art/fonts/barlow-900.ttf")
	var pages:=[]
	var prior:="1cba820"
	func line(x:int,y:int,value:String,n:int,c:Color):
		draw_string(FACE,Vector2(x,y),value,HORIZONTAL_ALIGNMENT_LEFT,-1,n,c)
	func _draw():
		draw_rect(Rect2(Vector2.ZERO,PAGE),INK)
		line(44,81,"MAIN 06    /    HAUL BOARD    +    30 FIELD CONVERSIONS",58,LABEL)
		line(2780,78,"35°    /    PLAY 165% AT 1920 × 1080     +     CLOSE",42,GOLD)
		var stop:=0
		var index:=0
		for page in 2:
			var x:=34+2270*page
			line(x+22,161,"FIRST SEEN",29,GOLD)
			for col in 2:
				line(x+298+col*954,161,"BEFORE    /    "+prior if not col else "AFTER    /    MAIN 06",34,LABEL if not col else GOLD)
				line(x+752+col*954,161,"PLAY                CLOSE",27,LABEL)
		for group in Register.FLEET:
			for key in group:
				var x:=34+2270*(index/15)
				var y:=188+307*(index%15)
				var number:=0 if index<16 else 1
				var row:=index if index<16 else index-16
				line(x+14,y+112,"%02d  /  %s"%[stop+1,Register.Dispatch.NAMES[stop].to_upper()],22,GOLD)
				var display:String=Register.Names["v:"+key][0].to_upper()
				var size:=33
				while FACE.get_string_size(display,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>268:size-=1
				line(x+14,y+164,display,size,LABEL)
				for col in 2:
					var tx:=x+298+954*col
					var source:Texture2D=pages[col*2+number]
					var full:=index in [16,25]
					var right:=552 if full else 528
					var left:=946-right
					# Keep the original horizontal and vertical resolution.
					draw_texture_rect_region(source,Rect2(tx,y,left,293),Rect2(1226-left/2,190+310*row,left,293))
					draw_texture_rect_region(source,Rect2(tx+left,y,right,293),Rect2(1778-right/2,190+310*row,right,293))
				index+=1
			stop+=1

func _initialize():call_deferred("run")

func run():
	var args:=OS.get_cmdline_user_args()
	if args.size() not in [2,3]:quit(1);return
	var paper:=SubViewport.new()
	paper.size=PAGE
	root.add_child(paper)
	var sheet:=Gallery.new()
	if args.size()==3:sheet.prior=args[2]
	for folder in args.slice(0,2):
		for src in ["West","East"]:
			var pic:=Image.load_from_file(folder.path_join(src+".png"))
			if not pic or pic.get_width()!=2148:quit(1);return
			sheet.pages.append(ImageTexture.create_from_image(pic))
	paper.add_child(sheet)
	paper.render_target_update_mode=SubViewport.UPDATE_ONCE
	await process_frame
	await RenderingServer.frame_post_draw
	quit(int(paper.get_texture().get_image().save_png(args[1].path_join("Fleet-change.png"))!=OK))
