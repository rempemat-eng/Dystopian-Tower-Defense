extends SceneTree
## Native screenshots of the trial route. The two later chapters use
## example records in memory to exercise states without touching a profile.
const Book=preload("res://test/frontier/line/book.gd")
const Plate=preload("res://test/frontier/line/desk.gd")

func _initialize():
	call_deferred("run")

func run():
	var args:=OS.get_cmdline_user_args()
	if args.size()!=1 or DirAccess.make_dir_recursive_absolute(args[0])!=OK:
		quit(1)
		return
	root.size=Vector2i(1920,1080)
	var p=Plate.new()
	p.stamps=Book.new(false)
	root.add_child(p)
	for at in [0,6,7]:
		for i in at:
			p.stamps.results[Book.IDS[i]]={"Standard":Vector2i(1+(i+2)%3,7+i)}
		p.stop=at
		p.show_map()
		await process_frame
		await RenderingServer.frame_post_draw
		var pic:=root.get_texture().get_image()
		var path:String=args[0].path_join({0:"First.png",6:"Harbour.png",7:"North.png"}[at])
		if pic.get_size()!=root.size or pic.save_png(path)!=OK:
			quit(1)
			return
	quit()
