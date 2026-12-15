extends "res://test/grid_capture.gd"
## Real first-shift receipts and an undefended Pass, with a blank profile.
var directory:String
var dry_run:=false
var count:=0
var failures:=0

func expect(condition:bool,detail:String):
	count+=1
	if not condition:
		failures+=1
		error(detail)

func advance_frames(t:float):
	while t>.00001:
		var delta:=minf(.05,t)
		app._process(delta)
		app.overlay._process(delta)
		t-=delta

func frame(file:String):
	var phase:String=app.game.phase
	if file.begins_with("Start"):
		expect(phase=="wave" and app.wave_intro>0.,file+" missing launch stamp")
	elif file.begins_with("Clear"):
		expect(phase=="build" and app.wave_clear>0.,file+" missing payment")
	else:
		expect(phase=="lost" and app.game.water==0 and app.overlay.showing_breach()==(file!="Gate4"),file+" unexpected breach timing")
	print(file,"  W",app.game.wave," ",app.game.phase,"  ",app.game.water," water, ",app.game.scrap," scrap")
	if dry_run:return
	app.overlay.queue_redraw()
	await process_frame
	await snapshot(directory,file+".png")

func new_shift():
	app.profile.set_lesson_complete(0)
	app.new_run(false,[0,1,0])
	app._overview()
	advance_frames(.32)

func run():
	dry_run=DisplayServer.get_name()=="headless"
	var args:=OS.get_cmdline_user_args()
	if not dry_run:
		if args.is_empty() or not args[0].is_absolute_path():quit(1);return
		directory=args[0]
		DirAccess.make_dir_recursive_absolute(directory)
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
	new_shift()
	var d=D.new("Tow",true)
	d.g=app.game
	d.prepare()
	app.action("launch")
	advance_frames(.055)
	await frame("Start1")
	advance_frames(.098)
	await frame("Start2")
	advance_frames(.40)
	await frame("Start3")
	for i in 1400:
		advance_frames(.1)
		if app.game.phase!="wave":break
	expect(app.game.wave==2 and app.paid>=G.CLEAR_BONUS and app.wave_clear>=1.8,"Clear receipt missing")
	advance_frames(.04)
	await frame("Clear1")
	advance_frames(.13)
	await frame("Clear2")
	advance_frames(.48)
	await frame("Clear3")
	app.action("launch")
	expect(app.wave_clear==0. and app.wave_intro>0.,"Rapid dispatch held back")
	new_shift()
	expect(not (app.wave_clear or app.paid),"Old receipt after restart")
	app.surveyor.goto(app.game.map.DEPOT,2.22)
	advance_frames(1.5)
	for t in app.game.towers.duplicate():app.game.sell(t.id)
	for i in 1900:
		if app.game.phase=="build":app.action("launch")
		if not app.game.water:break
		advance_frames(.10)
	expect(app.modal=="lost" and app.overlay.showing_breach() and not app.profile.has_run(),"Terminal shift not settled")
	await frame("Gate1")
	advance_frames(.25)
	await frame("Gate2")
	advance_frames(.30)
	await frame("Gate3")
	advance_frames(.55)
	await frame("Gate4")
	expect(not app.overlay.showing_breach() and not app.overlay._fatal.is_empty(),"Last delivery was not itemised")
	new_shift()
	expect(app.overlay._fatal.is_empty(),"Fatal load leaked across restarts")
	var g:G=app.game
	for tag in ["h","r"]:
		var cab:=g._make_enemy(g.convoy[tag],1)
		g._kill(cab)
		expect(g.events.back().leave_wreck==(tag=="h"),"Wreck sound on wrong vehicle")
	print("Dispatch receipts: ",count," checks, ",maxi(int(failed),failures)," failed")
	quit(int(failed))
