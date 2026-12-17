extends SceneTree
## Headless capture is deliberately unsupported. Use a native 1920x1080 display.
const Station=preload("res://src/regional/line/station.gd")
const Book=preload("res://src/regional/line/book.gd")
var output:String
func _initialize():
	output=OS.get_cmdline_user_args()[0]
	call_deferred("record")
func snap(label:String):
	await process_frame
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	if img.get_size()!=Vector2i(1920,1080) or img.save_png(output.path_join(label+".png"))!=OK:
		push_error("Expected native "+label)
		quit(1)
func record():
	root.unfocusable=true
	root.content_scale_size=Vector2i(1280,720)
	var station=Station.new(false)
	root.add_child(station)
	for i in 3:await process_frame
	station.set_process(false)
	var records=station.records
	records.results["deadwater"]={Book.CAMPAIGN:Vector2i(3,20)}
	records.teach("deadwater")
	station._page("training")
	var screen=station.panel
	for rank in 3:
		screen._choose("node/"+str(rank))
		screen._choose("sign")
	if screen._fitted()!=2:
		push_error("Rank 3 not fitted")
		quit(1)
		return
	for i in 3:await process_frame
	await snap("Training")
	screen.close()
	await process_frame
	station.desk.selected_stop(0)
	station.desk.issue()
	for i in 10:
		await process_frame
		if station.active:break
	var app=station.active
	app.set_process(false)
	app.cursor=Vector2(-999,-999)
	var t=app.game.towers.front()
	if t.get("training",0)!=3:
		push_error("Post has no rank")
		quit(1)
		return
	for i in 2:
		var lens=app.surveyor
		lens.goto(app.game._point(t),1.65 if i==0 else 3.)
		for j in 16:lens.advance(.15)
		app.rigs.set_view(lens.zoom,lens.offset)
		app.rigs.sync(app.game,.2)
		app.rigs.sync(app.game,.8)
		app.navigation.refresh()
		app.ground.queue_redraw()
		app.overlay.queue_redraw()
		await process_frame
		await snap("RankPlay" if i==0 else "RankDetail")
	print("Issued real three-stripe Ratchet")
	quit()
