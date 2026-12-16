extends "res://test/grid_capture.gd"
## Record with --write-movie and --fixed-fps 30. Same first-watch replay as
## the grid captures, with the effects and score running on the mixer clock.
## Pass -- --stop=0 --at=9:1545 to repeat the recorded wave.
func record(live:Dictionary,_path:String):
	print("PLAY WITH SOUND ",live.tick,"  /  ",live.vehicles," vehicles")
	place(app.surveyor,"NW")
	app.rigs.set_view(app.surveyor.zoom,app.surveyor.offset)
	app.muted=false
	app.sound.mute(false)
	for frame in 240:
		app._process(1./30.)
		app.overlay._process(1./30.)
		await RenderingServer.frame_post_draw
		if app.game.phase!="wave" or app.rigs.size!=SIZE:
			error("Play capture left the busy wave or native resolution")
			break
	# Stop the remaining effects before the parent closes the movie.
	app.sound.mute(true)
