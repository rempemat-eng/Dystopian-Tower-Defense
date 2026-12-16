extends "res://test/grid_capture.gd"
func record(live:Dictionary,path:String):
	DirAccess.make_dir_recursive_absolute(path)
	print("LIVE ",JSON.stringify(live))
	place(app.surveyor,"NW" if live.map=="deadwater" else "Play")
	app.rigs.set_view(app.surveyor.zoom,app.surveyor.offset)
	var photo:="--photo" in OS.get_cmdline_user_args()
	for tier in ([2] if photo else [2,1]):
		app.prefs.graphics=tier
		app.quality.configure(tier,false)
		app._apply_graphics()
		app._process(0.)
		app.overlay._process(0.)
		for i in 4:await RenderingServer.frame_post_draw
		if app.quality.tier!=tier or app.rigs.size!=SIZE:
			error("Incorrect native preset")
			return
		if not photo:preload("res://src/render_stats.gd").census(app.rigs,app.game,tier)
		if tier==2:await snapshot(path,"Play.png")
