extends SceneTree
## Play the guided Coast opening via the actual scene, including
## shortcut, pointer-only, interrupted and skipped runs.
const Game=preload("res://src/game.gd")
const Map=Game.Map
const STOP=3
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

func check_opening():
	# The placement card promises coverage above and below the bridge. Use real
	# target selection with a single cab, independent of convoy order.
	var g:=Game.new(STOP)
	var site:Vector2=app.tutor.first_site(g.map)
	var pick:String=app.tutor.COAST_TOWER
	check(pick!="mortar" and g.build(site,pick),"Works opening covers the bridge")
	var tower:Dictionary=g.towers.back()
	var driver:=g._make_enemy(g.convoy.t,g.convoy.t.hp)
	for i in 2:
		var stretch:Vector2i=g.map.equipment.pockets[1] if i==0 else Vector2i(306,324)
		var covered:=false
		for j in range(stretch.x,stretch.y):
			driver.distance=g.map.distances[j]
			g._position(driver)
			if g._target(tower)==driver:
				covered=true
				break
		check(covered,"Suggested tower covers bridge level %d"%(i+1))
	for mode in 3:
		var opening:=Game.new(STOP,mode)
		check(opening.build(site,pick) and opening.start_wave(),"Suggested first tower is affordable in "+Game.MODES[mode])
		opening.step(110.)
		check(opening.wave==2 and opening.phase=="build" and opening.rules.escaped==0,
			"Suggested opening reaches the pump drill without a lost Tender in "+Game.MODES[mode])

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
	check_opening()
	check(app.lesson=="place" and live.map.id=="coast","Low Tide Works starts with a build prompt")
	tap("mortar")
	app.click(Map.screen(app.tutor.first_site(live.map)))
	check(app.lesson=="launch" and live.towers.back().type=="mortar","Marked spot accepts Stovepipe")
	press(KEY_SPACE)
	check(live.phase=="wave" and not app.lesson,"Ready for unassisted traffic")
	app.surveyor.goto(live.map.DEPOT,3.)
	for i in 1100:
		advance(1)
		if live.phase!="wave":break
	await refresh()
	check(live.phase=="build" and live.wave==2 and live.towers.back().dealt>0,"Alternative Stovepipe placement still sees traffic and reaches the next build")
	check(app.lesson=="flood" and app.tutor.practicing(),"Bank drill begins before dispatch")
	check(app.surveyor.zoom==1. and app.on_board(app.tutor.aim),"The east bridge view resets to show the western pump cue")
	if app.lesson!="flood":
		quit(1)
		return
	var before:Dictionary=app.profile.checkpoint.duplicate(true)
	var drill:Game=app.game
	var wet:Dictionary=app.tutor.driver
	var buggy:Dictionary=drill.enemies[2]
	var water:Vector2=app.tutor.aim
	var other:=Map.screen(live.map.road[live.map.equipment.bank_stations[1]])
	check(drill!=live and drill.phase=="wave" and live.enemies.is_empty(),"Separate wave without live traffic")
	check(wet.type=="tender" and wet.distance<buggy.distance and drill.rules.flooded(0),"Tender starts behind a Buggy at high tide")
	press(KEY_C)
	press(KEY_B)
	press(KEY_SPACE)
	check(not app.lifting and not app.spilling and live.phase=="build","No tool or dispatch before the cue")
	advance(5)
	press(KEY_P)
	var paused:float=wet.distance
	advance(12)
	check(wet.distance==paused,"Pause stops the approach")
	press(KEY_P)
	advance(27)
	await refresh()
	check(app.lesson=="pump" and wet.afloat and wet.distance>buggy.distance,"First Tender passes the Buggy on its floats")
	var dry:Dictionary=drill.enemies.back()
	check(dry!=wet and dry.type=="tender" and not dry.afloat,"Next Tender approaches on wheels")
	var held:int=drill.rules.ticks
	var beside:float=wet.distance
	advance(170)
	app.click(water)
	check(drill.rules.ticks==held and drill.rules.pumped<0,"Tide holds indefinitely until deliberate pump use")
	press(KEY_C)
	app.click(other)
	check(app.lifting and drill.rules.pumped<0 and app.tutor.warn>0,"Wrong bank costs nothing")
	press(KEY_ESCAPE)
	check(not app.lifting and app.lesson=="pump","Cancel pump without leaving the lesson")
	await refresh()
	tap("tool")
	app.click(water)
	app.click(water)
	check(app.lesson=="dry" and not app.lifting and app.tutor.driver==dry,"Correct bank resumes the train and highlights the second Tender")
	check(drill.rules.pumped==0 and not drill.rules.flooded(0) and drill.rules.left>0,"Actual pump drains pocket one")
	advance(26)
	check(wet.afloat and wet.distance==beside,"Drained Tender waits off-road for a safe gap")
	check(not dry.afloat and dry.jammed and dry.distance<buggy.distance and dry.distance>=drill.map.distances[drill.map.equipment.pockets[0].x],"Second Tender queues in the drained stretch")
	check(drill.enemies.size()==5 and drill.towers.back().dealt==live.towers.back().dealt,"No practice shots or losses")
	advance(13)
	check(app.game==live and live.phase=="build" and not app.lesson and not app.wave_intro,"Back to the second build without automatic launch")
	check(app.profile.lesson_complete(STOP) and not app.profile.lesson_complete(2),"Completion is local to the Works")
	check(before==app.profile.checkpoint and before==app.profile._encode(live) and live.rules.ticks==0 and live.rules.pumped<0,"No practice tide, charge, tower or economy changes leak into the save")
	app.new_run(true)
	check(not app.lesson and app.game.wave==2,"Completion survives checkpoint restore")
	press(KEY_SPACE)
	check(app.game.phase=="wave" and not app.lesson and app.game.rules.pumped<0,"Normal dispatch starts with a fresh pump")
	app.profile.set_lesson_complete(STOP,false)
	app.new_run(true)
	advance(36)
	press(KEY_C)
	app.click(app.tutor.skip_rect().get_center())
	check(not app.lifting and app.game.phase=="build" and not app.tutor.practicing() and app.profile.lesson_complete(STOP),"Skip while aiming restores the safe build")
	app.profile.set_lesson_complete(STOP,false)
	app.new_run(false,[STOP,0,0])
	app.prefs.scale=115
	var relief:Game=app.game
	relief.wave=2
	relief.water=1
	var budget:=relief.scrap
	app.tutor.begin()
	advance(34)
	await refresh()
	tap("tool")
	app.click(preload("res://src/tide_signs.gd").plate(app.game.map,0,true).get_center()+app.layer.position)
	check(app.lesson=="dry","Number board works in the lesson at enlarged HUD scale")
	advance(38)
	check(app.game==relief and relief.charged and relief.scrap==budget and relief.water==1 and relief.rules.pumped<0,"Practice preserves scrap, the last water and Spillway readiness")
	print("Coast lesson: %d checks, %d failed"%[checks,failures])
	quit(1 if failures else 0)
