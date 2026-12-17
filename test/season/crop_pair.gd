extends SceneTree
## Join the same pixel rectangle from two native review frames. The gutter
## is the only generated area. No resampling, sharpening or extra colour.
func _initialize():
	var args=OS.get_cmdline_user_args()
	if args.size()!=7:
		print("Usage: godot --headless -s test/season/crop_pair.gd -- BEFORE AFTER OUT X Y W H")
		quit(2)
		return
	var rect:=Rect2i(int(args[3]),int(args[4]),int(args[5]),int(args[6]))
	if not Rect2i(0,0,1920,1080).encloses(rect) or not rect.has_area():
		quit(2)
		return
	var pair:=Image.create_empty(2*rect.size.x+8,rect.size.y,false,Image.FORMAT_RGB8)
	pair.fill(Color("162321"))
	for side in 2:
		var img:=Image.load_from_file(args[side])
		if not img or img.get_size()!=Vector2i(1920,1080):
			push_error("Native 1920×1080 input required")
			quit(2)
			return
		img.convert(Image.FORMAT_RGB8)
		pair.blit_rect(img,rect,Vector2i((rect.size.x+8)*side,0))
	quit(int(pair.save_png(args[2])!=OK))
