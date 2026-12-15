extends "res://test/grid_capture.gd"
## Same live lockstep, lens positions and memory-only profile as the logic set.
## Store just the south lanes and one full view. Never replace a grid review.
func record(live:Dictionary,path:String):
	if live.map!="coast" or live.tick!=3768 or live.wave!=8 or live.plan!="Lock" or not options.has("--out"):
		return error("Use --stop=3 --plan=Lock --at=8:3768 --out=/absolute/root")
	var expected:=state_stamp(app.game)
	print("Works ",expected," ",live.roads)
	if DirAccess.make_dir_recursive_absolute(path)!=OK:return error("Output directory unavailable")
	app.set_tilt(0,true)
	for view in ["SW","SE","Fit"]:
		app.navigation.show()
		var lens:=place(app.surveyor,view)
		inspect(view,lens,0)
		if failed:return
		app.navigation.hide()
		app.overlay.hide()
		if not dry:
			await process_frame
			await snapshot(path,view+"-Clear.png")
		if expected!=state_stamp(app.game):return error("Replay drift")
