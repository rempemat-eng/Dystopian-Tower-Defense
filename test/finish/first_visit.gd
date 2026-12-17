extends SceneTree
## Open each campaign stop with only the earlier stops cleared.
const Desk=preload("res://src/regional/line/desk.gd")
const Book=preload("res://src/regional/line/book.gd")
func _initialize():
	call_deferred("capture")

func capture():
	var dir:=OS.get_cmdline_user_args()[0]
	var book:=Book.new(false)
	var map:=Desk.new()
	map.stamps=book
	root.add_child(map)
	root.size=Vector2i(1920,1080)
	for index in Book.IDS.size():
		map.selected_stop(index)
		map.show_map()
		await process_frame
		await process_frame
		await RenderingServer.frame_post_draw
		var image:=root.get_texture().get_image()
		if image.get_size()!=Vector2i(1920,1080) or image.save_png(dir.path_join(Book.IDS[index]+".png"))!=OK:
			quit(1)
			return
		book.results[Book.IDS[index]]={Book.CAMPAIGN:Vector2i(2,14)}
	print("Captured 16 native first visits.")
	quit()
