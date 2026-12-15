extends "res://test/grid_capture.gd"
## Actual campaign. Leave the first call unanswered and photograph the first loss.
## -- /absolute/directory [stop, --campaign or --raids]
func shot(folder:String,label:String):
	app._process(0.)
	app.overlay._process(0.)
	app.overlay.queue_redraw()
	app.navigation.queue_redraw()
	await process_frame
	await snapshot(folder,label+".png")

func run():
	var args:=OS.get_cmdline_user_args()
	if args.size()<1 or not args[0].is_absolute_path():quit(1);return
	var folder:=args[0]
	DirAccess.make_dir_recursive_absolute(folder)
	root.unfocusable=true
	app=SCENE.instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.set_process_input(false)
	app.overlay.set_process(false)
	app.cursor=Vector2(-999,-999)
	app.sound.mute(true)
	await process_frame
	root.size=SIZE
	await process_frame
	app.prefs.graphics=2
	app.prefs.auto_graphics=false
	app.quality.configure(2,false)
	app._apply_graphics()
	var only_raids:="--raids" in args
	if not only_raids:await shot(folder,"Title")
	for stop in 4:
		if not only_raids and args.size()>1 and args[1]!="--campaign" and stop!=int(args[1]):continue
		app.profile.set_lesson_complete(stop)
		app.new_run(false,[stop,1,0])
		var g:G=app.game
		var start:=g.water
		var m:=g.map
		app.set_tilt(0,true)
		for s in 12:app._process(.1)
		if not only_raids:await shot(folder,m.id+"-Play")
		app._overview()
		if not only_raids:await shot(folder,m.id+"-Fit")
		app.surveyor.goto(m.DEPOT,2.62)
		for i in 15:app._process(.15)
		if not only_raids:await shot(folder,m.id+"-Gate")
		if not g.start_wave():error("No departure");break
		var count:=0
		while g.water==start and count<650:
			app._process(.1)
			count+=1
		if start==g.water:error("No arrival");break
		# The detached overlay needs its normal process ticks too. Avoid a
		# photograph with the old water number alongside the new receipt.
		app.overlay._process(0.)
		for s in 3:
			app._process(.06)
			app.overlay._process(.06)
		if app.overlay._display.x!=g.water:error("HUD behind the raid");break
		await shot(folder,m.id+"-Loss")
		print(m.id," first raid at ",count," deciseconds, ",start," → ",g.water)
		if "--campaign" in args:
			var live:=play({"stop":stop,"wave":8 if stop==3 else 9,"tick":[3804,3762,3405,3768][stop],"plan":ORDERS[stop]})
			if failed:break
			var id:String=app.game.map.id
			print(id," ",live.dispatch," ",state_stamp(app.game)," ",live.water,"/",live.scrap)
			app._overview()
			await shot(folder,id+"-Wave")
	app.sound._music.stop()
	await process_frame
	quit(int(failed))
