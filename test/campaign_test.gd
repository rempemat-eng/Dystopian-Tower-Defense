extends SceneTree
const Game=preload("res://src/game.gd")
var checks:=0
var failures:=0
func check(ok:bool,what:String):
	checks+=1
	if not ok:
		failures+=1
		push_error(what)
func _initialize():call_deferred("run")

func run():
	var stock:=Game.new()
	var relief:=Game.new(0,0)
	var drought:=Game.new(0,2)
	check(relief.preview_train()=="bbb" and stock.preview_train().is_empty(),"Relief previews next dispatch")
	relief._cursor=4
	check(relief.preview_train()=="rbb","Preview moves between trains")
	check(drought.water==15 and stock.water==20 and relief.water==20,"Starting water")
	for i in stock.waves.size():
		var f:String=stock.waves[i].formation
		var severe:String=drought.waves[i].formation
		check(severe.count("h")==f.count("h")+int("h" in f) and severe==(f.insert(f.find("h")+1,"h") if "h" in f else f),"Drought escorts follow the first tanker")
	check(Game.new().waves==stock.waves,"Drought never modifies shared data")
	for kit in [0,1]:
		for section in [91,105]:
			var g:=Game.new(0,0,kit)
			var at:Vector2=g.map.road[section]+Vector2(.12,-.06)
			g.start_wave()
			var funds:=g.scrap
			check(g.use_spill(at) and g.water==20 and g.scrap==funds-g.spill_cost(),"Relief spends scrap too")
			check(Vector2(g.spill.x,g.spill.z)==at,"No forced snap to a former grate")
			check(not g.use_spill(at),"Charge still spent")
			check(is_equal_approx(g.spill.time,Game.SPILL_SECONDS*(.5 if kit else 1.)) and is_equal_approx(g.spill.radius,Game.SPILL_RADIUS*(1.5 if kit else 1.)),"Time and radius trade")
			g._finish_wave()
			g.start_wave()
			funds=g.scrap
			check(g.use_spill(at) and g.water==20 and g.scrap==funds-g.spill_cost(),"Ready next wave at the same cost")
	for mode in range(3):
		for kit in [0,2]:
			for nearby in [true,false]:
				var g:=Game.new(0,mode,kit)
				g._place(Vector2(-11,3),"winch")
				var t:Dictionary=g.towers.back()
				t.level=3
				t.branch=0
				var h:=g._make_enemy(Game.CONVOY.h,1)
				h.x=t.x if nearby else 4.
				h.z=t.z
				g._hook(t,h)
				var w:=g.wrecks.front() as Dictionary
				check(w.value==Game.WRECK_BASE and g.ledger.tags==(2 if kit==0 else 1),"Hook delays trade the second High line mark, never the load")
				var e:=g._make_enemy(Game.CONVOY.s,999)
				g._start_hook(e,w)
				var wait:float=(3. if mode==0 else 2.)+(1.5 if kit==2 and nearby else 0.)
				check(e.hook_seconds==wait,"Coverage and mode determine attachment duration")
				e.hook_time=wait-2.*Game.TICK
				g._drive(e)
				check(e.tow<0,"Still time to rescue")
				g._drive(e)
				check(e.tow==w.id,"Real hook resolves at the advertised time")
	var app=preload("res://main.tscn").instantiate()
	app.profile_path=""
	app.test_difficulties=true
	root.add_child(app)
	app.set_process(false)
	app.sound.mute(true)
	app.action("route")
	app.action("mode2")
	app.action("shop")
	app.action("fit1")
	check(app.fitting==0 and app.modal=="shop","No fitting before unlock")
	app.action("route")
	app.action("depart")
	check(app.game.mode==2 and app.game.water==15 and app.has_save,"Depart with selected difficulty")
	app.action("pause")
	app.action("menu")
	app.action("leave_now")
	app.action("route")
	app.action("mode0")
	app.action("depart")
	check(app.modal=="confirm","Guard saved run")
	app.action("resume")
	app.action("resume")
	app.action("continue")
	check(app.game.mode==2 and app.game.water==15,"Route selection does not overwrite the saved difficulty")
	app.action("pause")
	app.action("restart")
	app.action("replace")
	check(app.game.mode==2 and app.game.wave==1,"Retry keeps mode")
	# Simulate the tick after each final convoy has been cleared. Follow the
	# suggested route all the way to the last playable joint.
	app.tutor.close()
	var playable:=Game.Map.MAPS.size()
	for stop in playable:
		app.profile.set_lesson_complete(stop)
	for stop in playable:
		check(app.game.stop==stop and app.game.mode==2 and app.profile.restore().stop==stop,
			"Suggested departure and Continue use the same road and difficulty")
		app.game.wave=app.game.waves.size()
		app.game.start_wave()
		app.game._cursor=app.game.waves.back().formation.length()
		app._process(Game.TICK)
		check(app.modal=="won" and not app.has_save and app.profile.record_for(stop,2).wins==1,
			"Each clear updates only its own stop and retires Continue")
		app.action("route")
		check(app.modal=="route" and app.stop==mini(stop+1,playable-1) and app.mode==2,
			"A win advances to the next playable stop without selecting a locked joint")
		if stop<playable-1:
			app.action("depart")
			await process_frame
	app.queue_free()
	await process_frame
	await process_frame
	print("Campaign: %d checks, %d failed"%[checks,failures])
	quit(int(failures>0))
