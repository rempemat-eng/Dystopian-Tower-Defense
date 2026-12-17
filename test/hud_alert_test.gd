extends SceneTree
## Three scales, four bays, and a single order of urgency for every clock.
const Game=preload("res://src/game.gd")
const Alarm=preload("res://src/hud_alert.gd")
var checks:=0
var failures:=0
var app
var ui

func _initialize():
	call_deferred("run")

func check(ok:bool,detail:String):
	checks+=1
	if not ok:
		push_error(detail)
		failures+=1

func clock_checks():
	var a:=Alarm.new()
	for stop in 4:
		for mode in 3:
			var g:=Game.new(stop,mode)
			g.wave=10
			g.start_wave()
			var picker:=g._make_enemy(g.convoy.s,10)
			picker.hook=20
			picker.hook_time=1.06
			a.read(g)
			check(a.cue=="hook" and a.left==ceili((g.hook_seconds-1.06)*10.),"Hook timer uses actual difficulty")
			if stop==2:
				var bed:=g._make_enemy(g.convoy.d,10)
				bed.working=true
				bed.repair=2.1
				a.read(g)
				check(a.cue=="weld" and a.left==4,"Earlier loss wins when two wrecks are contested")
			var boss:=g._make_enemy(g.convoy.X,100)
			boss.warning=1.23
			boss.claim=91
			g.wrecks.append({"id":91,"owner":-1,"hooked":false,"distance":boss.distance+2.4,"grade":boss.grade})
			a.read(g)
			check(a.cue==("spill" if mode==2 else ["ram","rake","jack","tug"][stop]) and a.left==13,"Boss warning supersedes the work clock")
			check(("36" in a.text(g))==(mode==2),"Only the first Drought warning adds plates")
			boss.erase("drought_line")
			a.read(g)
			check(a.cue==["ram","rake","jack","tug"][stop],"Local warning returns after Drought opening")
			if stop==2:
				g.wrecks.clear()
				a.read(g)
				check(a.cue=="weld","A lost Rail jack claim frees the warning strip")
			g.enemies.clear()
			a.read(g)
			check(a.cue==("tide" if stop==3 else ""),"Routine traffic has no redundant countdown")
	var coast:=Game.new(3)
	var sea=coast.rules
	a.read(coast)
	check(a.bank==0 and a.left==6 and "AFTER START" in a.text(coast),"Prepare for the first flood without implying a running clock")
	coast.start_wave()
	for t in [0,1,59,60,359,360,361,1079,1080,1799,1800,2520]:
		sea.ticks=t
		a.read(coast)
		check(a.left>0 and not sea.flooded(a.bank),"Never announce an already-flooded bank")
		check(sea.wait(a.bank)>0 and a.left==ceili(sea.wait(a.bank)/60.),"Tide follows the simulation, including the wrap")
	sea.ticks=0
	sea.pump(coast,0)
	for tick in [0,359,360,361,700,959]:
		sea.ticks=tick
		sea.left=960-tick
		a.read(coast)
		check(a.bank==0 and a.left==ceili(sea.left/60.),"A dry bank stays safe until the pump actually stops")
	sea.surge=601
	a.read(coast)
	check(a.cue=="surge" and a.left==11,"Surge replaces the regular tide forecast")

func frame():
	app._process(0.)
	await process_frame

func yard_key():
	var press:=InputEventKey.new()
	press.keycode=KEY_V
	press.pressed=true
	app._input(press)

func yard_wave(g:Game):
	g.wave=1
	g.start_wave()
	for at in [12.,15.]:
		var bowser:=g._make_enemy(g.convoy.h,20)
		bowser.distance=at
		g._position(bowser)
		g._kill(bowser)
	g._finish_wave()
	await frame()

func run():
	clock_checks()
	app=preload("res://main.tscn").instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.sound.mute(true)
	ui=app.overlay
	for stop in 4:
		app.profile.set_lesson_complete(stop)
		app.new_run(false,[stop,2,0])
		var g:Game=app.game
		var boss_id:=g.convoy.keys().find("X")
		await frame()
		check(not ui.guide_behavior(boss_id) and not ui.controls.has("enemy"+str(boss_id)),"Quick help and wave one hide unseen local bosses")
		g.wave=10
		await frame()
		var key:String="v:"+g.convoy.X.get("machine","boss")
		check("36" in ui.vehicle_hint(boss_id) and not app.profile.knows(key),"Dispatch gives a counter without unlocking the guide")
		app.profile.discover(key)
		check("36" in ui.guide_behavior(boss_id) and "first" in ui.guide_behavior(boss_id),"Drought overrides local copy in quick help")
		for scale in app.SCALES:
			app.prefs.scale=scale
			for mode in 3:
				g.mode=mode
				await frame()
				var y:float=ui.controls.sweep.position.y
				check(ui.controls.repair.position.y==y and is_equal_approx(ui.controls.sweep.position.x,7.*ui.ui_zoom()),"All modes keep one equipment row")
				if stop:
					var action:="aim" if stop==1 else "tool"
					check(ui.controls[action].position.y==y and is_equal_approx(ui.controls[action].position.x,142.*ui.ui_zoom()),"Local equipment has a fixed slot")
					check("between waves" in ui.equipment_hint() if stop==1 else "wave" in ui.equipment_hint(),"Tool explains when to use it")
				check(ui.controls.repair.end.x<=532,"Order strip leaves the dispatch clock clear")
				check(ui.font.get_string_size(ui.objective_line(),HORIZONTAL_ALIGNMENT_LEFT,-1,17).x<680,"Optional goal fits on pause")
		if stop==0:
			var initial:bool=g.sweep
			for mouse in [false,true]:
				var saved:int=g.pickups.saved
				await yard_wave(g)
				check(ui.controls.has("yard") and not ui.controls.has("sweep"),"One order in the road crew slot")
				for tap in 2:
					if mouse:app.click(ui.controls.yard.get_center())
					else:yard_key()
				check(g.pickups.saved==saved+2 and not g.wrecks and g.sweep==initial,"Repeat before a repaint must not toggle next shift")
				await frame()
				check(ui.controls.has("sweep") and not ui.controls.has("yard"),"Automatic crew toggle returns after collecting")
			yard_key()
			check(g.sweep!=initial,"Existing V shortcut when road is clear")
		if stop==1:
			app.click(ui.controls.aim.get_center())
			check(app.aiming,"Fan has a clickable HUD control")
			app.cancel()
			g.start_wave()
			g.toggle_sweep()
			var load_on_road:={"owner":-1,"hooked":false,"value":18,"x":12.,"z":4.,"distance":43.}
			g.dust.append({"x":0.,"z":0.,"time":3.})
			var hint:String=ui.wreck_hint(load_on_road)
			check("Chalk" in hint and "fan" in hint and "18 scrap" in hint,"A held load names both the delay and the manual claim")
			g.dust.clear()
			check("arriving" in ui.wreck_hint(load_on_road),"Crew countdown resumes once the yard clears")
		app.new_run(false,[stop,1,0,true])
		await frame()
		if stop==0:
			await yard_wave(app.game)
			yard_key()
			check(not ui.controls.has("yard") and not app.game.pickups.saved and app.game.wrecks.size()==2,"Manual quota cannot be advanced with V")
			app.game.pickups.saved=21
			check("21 OF 24" in ui.objective_line() and not ui.controls.has("sweep"),"Manual quota stays visible without an invalid crew toggle")
		if stop in [1,3]:check("Challenge" in ui.equipment_hint(),"Disabled gear explains its restriction")
	print("HUD warnings: %d checks, %d failed"%[checks,failures])
	quit(1 if failures else 0)
