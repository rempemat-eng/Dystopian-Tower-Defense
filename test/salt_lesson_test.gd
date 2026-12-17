extends SceneTree
## Play the guided Exchange opening via the actual scene, including
## shortcut, pointer-only, interrupted and skipped runs.
const Game=preload("res://src/game.gd")
const Map=Game.Map
const STOP=2
var app
var failures:=0
var checks:=0

func _initialize():
	call_deferred("run")

func check(ok:bool,msg:String):
	checks+=1
	if not ok:
		push_error(msg)
		failures+=1

func press(code:Key):
	var e:=InputEventKey.new()
	e.keycode=code
	e.pressed=true
	root.push_input(e,true)
	e.pressed=false
	root.push_input(e,true)

func advance(frames:int):
	for i in frames:app._process(.1)

func refresh():
	app._process(0.)
	await process_frame

func tap(key:String):
	var r:Rect2=app.overlay.controls.get(key,Rect2())
	check(r.has_area(),key+" is on the HUD")
	app.click(r.get_center())

func run():
	app=preload("res://main.tscn").instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.sound.mute(true)
	await refresh()
	app.new_run(false,[STOP,1,0])
	await refresh()
	var live:Game=app.game
	check(live.map.id=="salt" and app.lesson=="place","Local instructions on the first build")
	press(KEY_6)
	check(app.chosen=="sight","Sixth card selects Long sight")
	app.click(Map.screen(live.map.road[100]))
	check(app.lesson=="place","Missed placement leaves the prompt up")
	app.click(Map.screen(app.tutor.first_site(live.map)))
	check(app.lesson=="launch" and live.towers.back().type=="sight","The highlighted pad takes a Long sight")
	await refresh()
	tap("launch")
	check(app.lesson=="" and live.phase=="wave","First wave runs without prompts")
	for i in 1000:
		advance(1)
		if live.phase!="wave":break
	await refresh()
	check(live.phase=="build" and live.wave==2 and app.lesson=="repair","The suggested opening reaches the recovery drill")
	if app.lesson!="repair":
		quit(1)
		return
	check(live.towers.back().dealt>0,"Suggested counter hits real traffic")
	var before:Dictionary=app.profile.checkpoint.duplicate(true)
	var drill:Game=app.game
	var w:=drill.wrecks[0]
	var d:Dictionary=app.tutor.driver
	var target:Vector2=app.tutor.aim
	var miss:=Map.screen(live.map.road[live.map.equipment.crossings[0]])
	check(drill!=live and live.enemies.is_empty() and drill.phase=="wave","Practice traffic lives on a separate board")
	press(KEY_SPACE)
	press(KEY_B)
	press(KEY_C)
	check(not app.spilling and not app.lifting and live.phase=="build","Out-of-order inputs cannot skip the demonstration")
	advance(4)
	press(KEY_P)
	var at:float=d.distance
	advance(8)
	check(d.distance==at,"Pause stops the approach")
	press(KEY_P)
	advance(32)
	await refresh()
	check(d.distance>at and d.working and w.owner==d.id and app.lesson=="release","A real flatbed has reserved the load")
	var time:float=d.repair
	advance(42)
	check(time>0. and time<2.5 and d.repair==time,"The repair timer waits for the player")
	app.click(target)
	press(KEY_C)
	check(not app.lifting and not drill.collect(w.id),"The occupied wreck cannot be lifted or taken")
	tap("spill")
	app.click(miss)
	check(app.spilling and drill.charged and d.working and app.tutor.warn>0,"Missing the worker never spends the practice spill")
	press(KEY_ESCAPE)
	check(not app.spilling and app.lesson=="release","Cancelling the spill still allows a retry")
	press(KEY_B)
	app.click(target)
	check(app.lesson=="lift" and not d.working and w.owner==-1 and drill._wet(d),"A real spill interrupts the crew")
	check(not drill.charged and drill.water==live.water and drill.scrap==live.scrap and w.value==Game.WRECK_BASE,"Spill and wreck values until the lift")
	await refresh()
	app.click(target)
	advance(50)
	check(drill.wrecks.size()==1 and not drill.ledger.salvage,"The exercise waits for deliberate crane use")
	press(KEY_C)
	app.click(miss)
	check(app.lifting and drill.rules.last_lift==0,"Missing the load preserves the crane")
	press(KEY_ESCAPE)
	check(not app.lifting,"Cancel crane aim")
	await refresh()
	tap("tool")
	app.click(target)
	app.click(target)
	check(app.lesson=="banked" and not app.lifting and drill.wrecks.is_empty(),"The tool button and the keyboard share the same pickup")
	check(drill.scrap==live.scrap+Game.WRECK_CAP and drill.rules.last_lift==2 and drill.pickups.saved==1,"One real crane charge pays 42 exactly once")
	advance(25)
	check(app.game==live and app.lesson=="" and live.phase=="build" and not app.wave_intro,"Back to the second build, still waiting for dispatch")
	check(app.profile.lesson_complete(STOP) and not app.profile.lesson_complete(0) and not app.profile.lesson_complete(1),"Completion belongs to the Exchange")
	check(before==app.profile.checkpoint and before==app.profile._encode(live) and live.charged and not live.rules.last_lift,"No practice wear, income or changes to the saved run")
	app.new_run(true)
	check(app.game.wave==2 and not app.lesson,"Completed practice stays completed on resume")
	press(KEY_SPACE)
	check(app.game.phase=="wave" and app.lesson=="","The Pass tow exercise cannot appear on this road")
	app.profile.set_lesson_complete(STOP,false)
	app.new_run(true)
	advance(32)
	check(app.lesson=="release","An incomplete lesson resumes from the safe checkpoint")
	press(KEY_B)
	app.click(app.tutor.aim)
	press(KEY_C)
	app.click(app.tutor.skip_rect().get_center())
	check(app.game.phase=="build" and app.profile.lesson_complete(STOP) and not app.lifting and not app.tutor.practicing(),"Skip during a lift restores the build and clears aim")
	app.profile.set_lesson_complete(STOP,false)
	app.new_run(false,[STOP,0,0])
	app.prefs.scale=115
	await refresh()
	tap("comb")
	app.click(Map.screen(app.game.map.sites[2]))
	check(app.lesson=="launch" and app.game.towers.back().type=="comb","A different tower and pad are also fine")
	app.click(app.tutor.skip_rect().get_center())
	check(app.profile.lesson_complete(STOP) and app.lesson=="","Placement tips are also skippable")
	# Even at one water with the automatic crew, practice remains safe.
	app.profile.set_lesson_complete(STOP,false)
	var relief:Game=app.game
	relief.water=1
	relief.wave=2
	app.tutor.begin()
	advance(32)
	await refresh()
	tap("spill")
	app.click(app.tutor.aim)
	advance(50)
	await refresh()
	tap("tool")
	app.click(app.tutor.aim)
	check(app.lesson=="banked","A beginner can use pointer input alone, even with Crew active")
	advance(25)
	check(app.game==relief and relief.charged and relief.water==1 and not relief.pickups.saved,"Practice does not cost a cast or water")
	print("Exchange lesson: %d checks, %d failed"%[checks,failures])
	quit(1 if failures else 0)
