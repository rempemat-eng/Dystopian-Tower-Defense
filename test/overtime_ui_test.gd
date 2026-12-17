extends SceneTree
## Paint the same manifests used in play. Keep all dispatch, pause and
## receipt surfaces at the three supported Ledger scales.
const Game=preload("res://src/game.gd")
var checks:=0
var failed:=0
var app
var ui

func _initialize():
	call_deferred("run")

func check(ok:bool,why:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(why)

func panel(modal:String):
	app.modal=modal
	ui.queue_redraw()
	await process_frame
	var occupied:=[]
	for id in ui.controls:
		var hit:Rect2=ui.controls[id]
		var valid:bool=Rect2(0,0,1280,720).encloses(hit) and ui.hit(hit.get_center())==id
		for other in occupied:
			if hit.intersects(other):valid=false
		occupied.append(hit)
		check(valid,"%s / %s at %d%%"%[modal,id,app.prefs.scale])

func fits(text:String,face:Font,size:int,width:int):
	var measured:=face.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	check(measured<=width,"%s needs %d px of %d"%[text,measured,width])

func typesetting():
	# The narrowest column is at 115%. Test the actual Barlow faces.
	fits("Hold ten waves, then an inspection",ui.book,17,266)
	fits("every fifth wave. Pause to stand",ui.book,17,266)
	fits("CHALLENGE   /   OVERTIME",ui.heavy,17,202)
	fits("BEST COMPLETED WAVE    /    EACH MODE",ui.font,16,321)
	fits("Pause between waves to stand down. Continue restores this wave.",ui.book,18,698)
	fits("Stand down ends this shift. Campaign keeps your build for Continue.",ui.book,18,698)
	fits("WAVES COMPLETE",ui.heavy,20,174)
	fits("STANDARD BEST",ui.heavy,20,176)
	for rule in ui.survey.CHALLENGES.values():
		fits(rule,ui.font,ui.fit_size(rule,ui.font,15,115),115)
	for label in ["INSPECTION  W9995","INSPECTION NOW","INSPECTION  +4"]:
		fits(label,ui.font,ui.fit_size(label,ui.font,15,107),107)

func manifest(stop:int,mode:int):
	var game:=Game.new(stop,mode,0,{},false,true)
	app.game=game
	for i in [1,9,10,11,12,13,14,15,16,101,999999]:
		game.wave=i
		await panel("")
		var row:=game.dispatch()
		var first:String=row.formation.strip_edges().left(1)
		check(ui.call_sign(game.convoy[first]) in ui.forecast(),"Forecast starts with the issued vehicle")
		fits(ui.forecast(),ui.font,18,1090)
		fits(ui.objective_line(),ui.font,17,697)
		check(ui._dispatch_size==row.formation.replace(" ","").length(),"Forecast and fleet totals agree")
		check(("NOW" in ui.inspection_label())==game.inspection(),"Inspection countdown matches the actual machine")
		check("%d COMPLETE"%(i-1) in ui.objective_line(),"Only completed waves count")
		check("OVERTIME" in ui.field_notes()[0][0],"Help explains the long order")
		for code in game.convoy:
			var id:="enemy"+str(game.convoy.keys().find(code))
			check(ui.controls.has(id)==(code in row.formation),"Each class has its own manifest key")
		if i in [1,11,101]:
			await panel("pause")
			check(("stand_down" in ui.controls)==(i>1),"Only offer to stop after a clear")
			game.phase="wave"
			await panel("pause")
			check("stand_down" not in ui.controls,"No early surrender during traffic")
			game.phase="build"
	game.wave=101
	check(app.profile.save_run(game),"Hold the next build")
	await panel("menu")
	check("OT 101" in ui.continue_label(),"Continue announces the saved variant")
	await panel("route")
	app.preview_game=app.profile.restore()
	await panel("confirm")
	check("replace" in ui.controls and "resume" in ui.controls,"Both confirmation choices are visible")
	await panel("pause")
	app.action("stand_down")
	await panel("won")
	check(ui._summary.get("stars",-1)==0 and "route" in ui.controls,"Stand-down has its own scorecard")
	game.phase="lost"
	game.water=0
	await panel("lost")

func run():
	app=preload("res://main.tscn").instantiate()
	app.profile_path=""
	app.test_difficulties=true
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.sound.mute(true)
	ui=app.overlay
	typesetting()
	await panel("route")
	check("overtime" not in ui.controls,"Locked variant cannot be clicked")
	for stop in Game.Map.MAPS.size():
		var cleared:=Game.new(stop)
		cleared.phase="won"
		check(app.profile.finish(cleared),"Open long shifts on each cleared stop")
	for scale in app.SCALES:
		app.prefs.scale=scale
		for stop in Game.Map.MAPS.size():
			app.stop=stop
			app.overtime=true
			app.mode=app.SCALES.find(scale)%3
			await panel("route")
			for key in ["overtime","challenge","depart","mode0","mode1","mode2","staff","shop"]:
				check(key in ui.controls,"Order controls include "+key)
			await manifest(stop,app.mode)
	app.sound._music.stop()
	app.queue_free()
	await process_frame
	print("Overtime Ledger: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
