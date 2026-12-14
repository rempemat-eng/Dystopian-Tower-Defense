extends SceneTree
## Real HUD renderer and hit regions. A synthetic profile exercises every
## lock threshold without reading or writing the player's save.
const Game=preload("res://src/game.gd")
const Route=preload("res://src/route.gd")

class Preview extends "res://src/profile.gd":
	var count:=0
	func total_stars()->int:
		return count
	func best_for(stop:int)->Dictionary:
		var stars:=clampi(count-3*stop,0,3)
		return {"stars":stars,"wins":int(stars>0),"mode":1,"water":20 if stars>0 else 0}

var app
var ui
var checks:=0
var failed:=0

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
	var valid:=true
	for key in ui.controls:
		var r:Rect2=ui.controls[key]
		if not Rect2(0,0,1280,720).encloses(r) or ui.hit(r.get_center())!=key: valid=false
		for rect in occupied:
			if r.intersects(rect): valid=false
		occupied.append(r)
	check(valid,"%s controls stay distinct and on screen at %d%%"%[modal,app.prefs.scale])

func fits(s:String,font:Font,size:int,width:int):
	var measured:=font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	check(measured<=width,"%s needs %d px of %d"%[s,measured,width])

func run():
	app=preload("res://main.tscn").instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.sound.mute(true)
	ui=app.overlay
	var preview:=Preview.new("")
	app.profile=preview
	var playable:=Preview.playable_count()
	check(playable<=Route.JOINTS.size() and Route.JOINTS.size()==Route.STOPS.size(),"The survey has a joint and name for every stop")
	for i in playable:
		check(Route.STOPS[i]==Preview.stop_name(i).to_upper(),"Survey labels match registered stops")
	fits(Route._best_water({"stars":3,"water":20}),ui.font,15,126)
	for title in Route.STOPS: fits(title,ui.heavy,22,232)
	for note in Route.NOTES:
		for line in note: fits(line,ui.book,18,292)
	for rule in Route.RULES: fits(rule,ui.book,17,315)
	for stop in ["PASS","CUT","SALT"]: fits(stop+"  /  WAVE 10",ui.font,15,110)
	for scale in [90,100,115]:
		app.prefs.scale=scale
		preview.count=3*playable
		for stop in playable:
			var run:=Game.new(stop)
			run.wave=run.waves.size()
			check(preview.save_run(run),"Each stop can appear on Continue")
			await panel("menu")
			for key in ["route","play","continue","settings","help","quit"]:
				check(key in ui.controls,"Menu exposes "+key)
			app.action("route")
			app.action("stop"+str(stop))
			check(app.stop==stop and preview.stop==stop,"Route selection reaches the profile")
			await panel("route")
			for key in ["mode0","mode1","mode2","shop","depart","resume"]:
				check(key in ui.controls,"Water main exposes "+key)
			for i in Route.JOINTS.size():
				var point:Vector2=Route.JOINTS[i]+Vector2(0,ui.survey.dy)
				var expected:="stop"+str(i) if i<playable else ""
				check(ui.hit(point)==expected,"Only the playable pipe joints respond")
				check(ui.hit(point+Vector2(0,43))==expected,"Only the playable place names respond")
		for earned in range(3*playable+1):
			preview.count=earned
			app.fitting=2 if earned>=4 else 1 if earned>=2 else 0
			await panel("shop")
			check("route" in ui.controls,"Workshop has an exit at every unlock level")
			for i in 3:
				check(("fit"+str(i) in ui.controls)==(earned>=[0,2,4][i]),"Locked fittings cannot receive clicks")
	print("Route: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
