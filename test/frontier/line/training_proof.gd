extends SceneTree
## Use representative earned records in memory. Every fitted skill
## is bought through the desk, with the same prerequisite checks.
const Form=preload("res://src/regional/line/training_desk.gd")
const Book=preload("res://src/regional/line/book.gd")

func _initialize():
	call_deferred("_run")

func _run():
	# Report a failed order explicitly before any screenshot is taken.
	var args:=OS.get_cmdline_user_args()
	if not args or DirAccess.make_dir_recursive_absolute(args[0])!=OK:quit(1);return
	root.size=Vector2i(1920,1080)
	var screen:=Form.new()
	root.add_child(screen)
	var records:=Book.new(false)
	for i in 8:
		records.results[Book.IDS[i]]={"Campaign":Vector2i(3,19)}
		if i not in [1,2,4,5,7]:continue
		screen.job={1:"repeater",2:"nest",5:"blade",4:"gang",7:"grit"}[i]
		screen.open(records)
		var order:Array={1:[0,1,2,3],2:[0,1,2],5:[0,1,2,4],4:[0,1,2,3],7:[0,1,2]}[i]
		for node in order:
			screen._choose("node/"+str(node))
			screen._choose("sign")
		if screen._fitted()!=order.back():quit(1);return
		screen._choose("node/"+str({1:4,2:3,5:3,4:4,7:4}[i]))
		for j in 3:await process_frame
		await RenderingServer.frame_post_draw
		if screen.overflow or not screen.photo or screen.photo.bounds.size.length()<.001:quit(1);return
		var page:=root.get_texture().get_image()
		if page.get_size()!=Vector2i(1920,1080) or page.save_png(args[0].path_join({1:"Ratchet",2:"GunNest",5:"BladeCrew",4:"LineGang",7:"Gritter"}[i]+".png"))!=OK:quit(1);return
		print("Tree ",screen.job," ",page.get_size())
	quit(0)
