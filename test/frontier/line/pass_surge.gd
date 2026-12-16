extends "res://test/grid_capture.gd"
## Use --stop=0 --at=9:3141 for the same Second crossing wave and game
## clock on both revisions. Record fixed steps regardless of shader decay.
func record(_live:Dictionary,path:String):
	DirAccess.make_dir_recursive_absolute(path)
	app.set_tilt(0,true)
	place(app.surveyor,"NW")
	app.rigs.set_view(app.surveyor.zoom,app.surveyor.offset)
	app.navigation.visible=false
	app.overlay.visible=false
	app._process(0.)
	for j in 2:await process_frame
	for frame in 16:
		if frame in [0,15]:
			print("SAMPLE ",frame," ",app.game.enemies.size())
			if not await snapshot(path,"Play-%02d.png"%frame):return
		app._process(1./30.)
