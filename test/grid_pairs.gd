extends SceneTree
## Side by side, in Matt's A1–I16 grid. Take the left half from the
## archived inspection shot, the right from the same view and tick.
const CELL:=120
const SIZE:=Vector2i(16,9)*CELL
const GUTTER:=4

func cell(key:String)->Vector2i:
	return Vector2i(key.substr(1).to_int()-1,"ABCDEFGHI".find(key.left(1)))

func _initialize():
	var args:=OS.get_cmdline_user_args()
	if args.size()<3:
		push_error("Pass a map ID, review directory and views such as NW:D10-G13")
		quit(1)
		return
	var base:="res://review/logic/"+args[0]+"/"
	var dest:="res://review/grid/"+args[1]+"/"
	var pages:={}
	for request in args.slice(2):
		var parts:=request.split(":")
		var frame:=parts[0]+"-Clear.png"
		var limits:=parts[1].split("-")
		var first:=cell(limits[0])
		var box:=Rect2i(first*CELL,(cell(limits[1])+Vector2i.ONE-first)*CELL)
		if not box.has_area() or not Rect2i(Vector2i.ZERO,SIZE).encloses(box):
			push_error("Outside grid "+request)
			quit(1)
			return
		if not pages.has(frame):
			pages[frame]=[Image.load_from_file(base+frame),Image.load_from_file(dest+frame)]
		var pair:=Image.create(2*box.size.x+GUTTER,box.size.y,false,Image.FORMAT_RGBA8)
		pair.fill(Color("182123"))
		for side in 2:
			var source:Image=pages[frame][side]
			if not source or source.get_size()!=SIZE:
				push_error("Missing 1920 × 1080 image "+frame)
				quit(1)
				return
			if source.get_format()!=pair.get_format():source.convert(pair.get_format())
			pair.blit_rect(source,box,Vector2i(side*(box.size.x+GUTTER),0))
		var name:=request.replace(":","-")+".png"
		if pair.save_png(dest+name)!=OK:
			quit(1)
			return
		var pixels:=Image.load_from_file(dest+name)
		for side in 2:
			var local:=Rect2i(Vector2i(side*(box.size.x+GUTTER),0),box.size)
			if pixels.get_region(local).get_data()!=pages[frame][side].get_region(box).get_data():
				push_error("Pixel mismatch "+name)
				quit(1)
				return
		print(name," · both halves identical to their sources")
	quit(0)
