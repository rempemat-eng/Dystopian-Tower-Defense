extends "res://test/grid_capture.gd"
## Start on a verified campaign tick, then let that running wave play.
func record(_live:Dictionary,path:String):
	if DirAccess.make_dir_recursive_absolute(path)!=OK:
		error("Missing output folder")
		return
	app.set_tilt(0,true)
	place(app.surveyor,"NW")
	app.navigation.visible=false
	app.overlay.visible=false
	app._process(0.)
	for j in 2:await process_frame
	for i in 35:
		if i:app._process(1./12.)
		if not await snapshot(path,"Road-%02d.png"%i):return
		print("ROAD ",i," ",app.game.enemies.size())
