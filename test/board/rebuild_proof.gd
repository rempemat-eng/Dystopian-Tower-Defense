extends "res://test/board/board_proof.gd"
## Repeat the original casting call without replacing a single live kit.
## Use the original native PNG rectangles as the control for each pose.
const OLD:="res://review/board/Board%02d.png"
const CONDITION:=["FIELD REBUILD","PRIORITY"]
const PAPER_SIZE:=Vector2i(2580,1806)
var control:ImageTexture
var job_row:=0
var captures:=0

func coachbuilder(key:String):
	if key in ["boss","rake","jack","tug"]:return load("res://test/board/salvage_plant.gd")
	if key in ["trike","sedan","van","bus","train"]:return load("res://test/board/salvage_arrivals.gd")
	return load("res://test/board/salvaged.gd")

func compose():
	if not control or frames.size()!=2:return
	var n:=3*selected+job_row
	var entry:Array=descriptors[job_row]
	var key:String=Garage.ORDER[n]
	var copy:Array=Lines.LINES[key]
	var kept:=0 if key=="sedan" else 2
	rule(0,0,PAPER_SIZE.x,PAPER_SIZE.y,BASE)
	rule(0,0,PAPER_SIZE.x,8,BRASS)
	words(52,60,"MAIN 06      /      HAUL BOARD       •       BODY REGISTER     %02d   /   18"%(n+1),31,OCHRE)
	words(51,126,entry[0].to_upper(),56,STOCK,HEAVY)
	words(807,69,copy[0],31,STOCK,BOOK)
	words(807,115,copy[1],29,QUIET,BOOK)
	rule(52,153,2476,2,Color("445254"))
	words(52,209,"01     /     BEFORE",34,QUIET,HEAVY)
	words(2097,209,"ORIGINAL BOARD     %02d  •  %02d"%[selected+1,job_row+1],30,QUIET)
	words(52,995,"02     /     AFTER",34,OCHRE,HEAVY)
	words(1797,995,"MEDIUM     /     %d°     •     UNALTERED PIXELS" %roundi(rad_to_deg(Road.PITCH)),30,QUIET)
	for v in 3:
		var x:=52+833*v
		var i:=job_row*3+v
		var old:=Rect2i(x,165+859*job_row+98,810,739)
		page.draw_texture_rect_region(control,Rect2i(x,228,810,739),old)
		rule(x,1010,810,739,PANEL)
		page.draw_texture(frames[1][i],Vector2(x,1010))
		words(x+23,1625,["A","B","C"][v]+"     /     "+CONDITION[int(v==kept)],26,OCHRE)
		words(x+23,1686,entry[2][v].to_upper(),39,STOCK,HEAVY)
		words(x+459,1648,"PLAY",24,QUIET)
		words(x+459,1680,"165%",26,STOCK)
		page.draw_texture(frames[0][i],Vector2(x+554,1573))
	words(52,1791,"Inspection    /    300% at 3840 × 2160           Play    /    165% at 1920 × 1080",28,STOCK)
	words(1814,1791,"Same apron, lighting and camera in both rows.",28,QUIET)

func run():
	graphical=DisplayServer.get_name()!="headless"
	var args:=OS.get_cmdline_user_args()
	destination=args[0] if args.size() else "review/rebuild"
	var sheets:Array=range(1,7)
	if args.size()>1:
		sheets.clear()
		for v in args.slice(1):sheets.append(int(v))
	if graphical and DirAccess.make_dir_recursive_absolute(destination)!=OK:return fail("No destination")
	setup()
	plate.size=PAPER_SIZE
	await process_frame
	for id in sheets:
		selected=id-1
		if not register_calls():return fail("Missing vehicles")
		for view in 2:
			if not await expose(view):return fail("Crop failed on sheet %d"%id)
		if not graphical:continue
		var before:=Image.load_from_file(OLD%id)
		if not before or before.get_size()!=OUTPUT:return fail("Invalid reference")
		control=ImageTexture.create_from_image(before)
		for row in 3:
			job_row=row
			plate.render_target_update_mode=SubViewport.UPDATE_ONCE
			page.queue_redraw()
			await RenderingServer.frame_post_draw
			var result:=plate.get_texture().get_image()
			if result.get_size()!=PAPER_SIZE:return fail("Clipped page")
			result.convert(Image.FORMAT_RGB8)
			before.convert(Image.FORMAT_RGB8)
			for i in 3:
				var reference:=before.get_region(Rect2i(52+833*i,263+859*row,810,739))
				if result.get_region(Rect2i(52+833*i,228,810,739)).get_data()!=reference.get_data():
					return fail("Control pixels do not match")
				captures+=1
			var file:=destination.path_join("%02d-%s.png"%[selected*3+row+1,Garage.ORDER[selected*3+row]])
			if result.save_png(file)!=OK:return fail("Sheet write failed")
			print("PUBLISHED ",file)
			await process_frame
	print("Rebuilt jobs: %d checks, 0 failed"%(checks+captures))
	quit()
