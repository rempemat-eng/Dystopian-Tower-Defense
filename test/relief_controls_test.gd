extends SceneTree
## Live register, van, pause and Continue interactions with one in-memory profile.
const Game=preload("res://src/game.gd")
var checks:=0
var failed:=0
var app
func _initialize():call_deferred("run")
func check(condition:bool,reason:String):
	checks+=1
	if not condition:
		failed+=1
		push_error(reason)

func run():
	app=preload("res://main.tscn").instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.sound.mute(true)
	for stop in [1,2,3]:
		var regular:=Game.new(stop)
		regular.phase="won"
		app.profile.finish(regular)
		app.profile.set_lesson_complete(stop)
	check(app.profile.can_fit(6),"Six stars issue the alternative")
	app.action("route")
	app.action("shop")
	app.action("fit6")
	check(app.fitting==6 and not app.fitting_blocked(6),"Local air crew leaves a spare even before transfers")
	app.action("fit0")
	app.action("route")
	app.action("stop1")
	app.action("staff")
	var day:Array=app.profile.shift(1)
	app.action("night")
	app.action("slot1")
	app.action("issue1")
	var night:Array=app.profile.shift(1)
	check(app.profile.shift_index(1)==1 and night[1]=="comb" and day!=night,"Replace one Night key")
	app.action("day")
	check(app.profile.shift(1)==day,"Day unaffected")
	app.action("night")
	app.action("resume")
	app.action("shop")
	app.action("fit6")
	app.action("route")
	app.action("depart")
	var g=app.game
	check(g.fitting==6 and g.loadout==night and app.has_save,"Launch Night with van")
	app.action("repair")
	check("van" in app.notice.to_lower(),"Early J explains the van even before drawing")
	for wave in 5:
		g.start_wave()
		g._finish_wave()
	app.checkpoint()
	app.chosen="comb"
	app.action("pause")
	app.action("van")
	check(app.modal=="relief" and app.crew_slot==1,"Pass over occupied starter")
	app.action("slot0")
	app.action("issue0")
	app.action("swap")
	check(not app.reserve and app.modal=="relief" and not g.relieved,"No occupied slots or duplicates")
	app.action("issue5")
	check(app.reserve=="pitch" and not g.relieved,"Preview visitor only")
	app.action("resume")
	check(app.modal=="pause" and not app.reserve and not g.relieved and g.loadout==night,"Cancel preserves allowance")
	app.action("van")
	app.action("issue5")
	var cash:int=g.scrap
	app.action("swap")
	app.action("swap")
	check(app.modal=="" and g.relieved and g.loadout[1]=="pitch" and not app.chosen,"Exchange clears stale build order")
	check(g.scrap==cash and g.towers.size()==1,"Only the key changes")
	check(app.profile.shift(1)==night and app.profile.restore().relieved,"Checkpoint carries replacement separately")
	app.action("pause")
	app.action("van")
	check(app.modal=="pause","Cannot recall van")
	app.action("route")
	app.action("leave_now")
	app.action("staff")
	app.action("day")
	app.action("resume")
	app.action("continue")
	check(app.game.loadout[1]=="pitch" and app.game.relieved and app.game.wave==6,"Later roster cannot restore swap")
	app.sound._music.stop()
	app.queue_free()
	await create_timer(.12).timeout
	print("Crew dispatch: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
