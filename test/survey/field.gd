extends "res://test/grid_capture.gd"
## Profile live traffic on the same camera and interval as the eastern stops.
func record(live:Dictionary,path:String):
	DirAccess.make_dir_recursive_absolute(path)
	print("LIVE ",JSON.stringify(live))
	app.prefs.graphics=1
	app.quality.configure(1,false)
	app._apply_graphics()
	place(app.surveyor,"NW" if live.map=="deadwater" else "Play")
	app.rigs.set_view(app.surveyor.zoom,app.surveyor.offset)
	app._process(0.)
	app.overlay._process(0.)
	for i in 3:await process_frame
	if app.quality.tier!=1 or app.rigs.size!=SIZE:
		error("Expected Medium at native size")
		return
	await snapshot(path,"Medium.png")
	var csv:=FileAccess.open(path.path_join("Medium.csv"),FileAccess.WRITE)
	csv.store_line("map,tick,actors,crews,ms")
	var start:=0
	for i in 32:
		await process_frame
		app._process(.05)
		app.overlay._process(.05)
		await RenderingServer.frame_post_draw
		var now:=Time.get_ticks_usec()
		if i>=12:csv.store_line("%s,%d,%d,%d,%.3f"%[live.map,live.tick+(i+1)*3,app.game.enemies.size(),app.game.towers.size(),(now-start)*.001])
		start=now
	csv.close()
	print("MEDIUM ",live.map," ",RenderingServer.get_video_adapter_name())
