extends SceneTree
## Native screenshots of the Regional Line. The later chapters use
## example records in memory to exercise states without touching a profile.
const Book=preload("res://src/regional/line/book.gd")
const Plate=preload("res://src/regional/line/desk.gd")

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
	# Show an unplayed ticket, two campaign tickets and both bonus contracts.
	for sample in [["First",0,0,0],["Harbour",6,6,0],["North",7,7,0],["Challenge",3,7,1],["Infinite",1,7,2]]:
		for i in sample[2]:
			var stock:int=[18,15,9,14,12,18,17][i]
			p.stamps.results[Book.IDS[i]]={Book.CAMPAIGN:Vector2i(Book.campaign_stars(stock),stock)}
		if sample[2]:
			p.stamps.challenges[Book.IDS[0]]=true
			p.stamps.bank_infinite(1,11)
		p.stop=sample[1]
		p.show_map()
		p._open(Plate.CONTRACTS[sample[3]])
		await process_frame
		await RenderingServer.frame_post_draw
		var pic:=root.get_texture().get_image()
		var path:String=args[0].path_join(sample[0]+".png")
		if pic.get_size()!=root.size or pic.save_png(path)!=OK:
			quit(1)
			return
	p.queue_free()
	await process_frame
	quit()
