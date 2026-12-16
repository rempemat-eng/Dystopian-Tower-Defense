extends RefCounted
## A campaign shutter, with no command changes after the chosen tick.
## Each native 1080p RGB frame is passed to the encoder in display order.
const Surveyor=preload("res://src/surveyor.gd")
const Map=preload("res://src/map.gd")
const FRAMES=32
const FPS=15
const PANS:={"mill":Vector2(.61,.33),"canal":Vector2(.32,.51),"dock":Vector2(.46,.38),"thaw":Vector2(.69,.47)}

static func write(y,folder:String,east:bool)->bool:
	var g=y.g if east else y.game
	var lens=y.lens if east else y.surveyor
	if east:
		y.goto((PANS[g.map.id]*Vector2(1280,720)-Map.ORIGIN)/Map.pixels(1.),Surveyor.PLAY_ZOOM)
		y.rigs.set_view(lens.zoom,lens.offset)
		y.rigs.render_target_update_mode=SubViewport.UPDATE_ALWAYS
		y.hud_visible=false
		y.board.queue_redraw()
		y.air.queue_redraw()
	else:
		y.overlay.visible=false
		y.navigation.visible=false
		y._process(0.)
	var tree=y if east else y.get_tree()
	var file:=FileAccess.open(folder.path_join("wave.rgb"),FileAccess.WRITE)
	if not file:return false
	await tree.process_frame
	for i in FRAMES:
		if i:
			if east:y.tick(1./FPS)
			else:y._process(1./FPS)
		await RenderingServer.frame_post_draw
		if not is_equal_approx(lens.zoom,Surveyor.PLAY_ZOOM) or g.phase!="wave":return false
		var frame:Image=tree.root.get_texture().get_image()
		if frame.get_size()!=Vector2i(1920,1080):return false
		frame.convert(Image.FORMAT_RGB8)
		file.store_buffer(frame.get_data())
		if i%5==0:print(g.map.id,"    W",g.wave,"    ",i,"    ",g.enemies.size()," vehicles")
	file.close()
	return true
