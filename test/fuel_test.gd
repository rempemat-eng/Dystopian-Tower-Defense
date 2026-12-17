extends SceneTree
## A return order has its own receipt at the same stop. Exercise the real
## route buttons and re-open a profile after every migration attempt.
const Game=preload("res://src/game.gd")
const Profile=preload("res://src/profile.gd")
const WORKS:=3
var path:="user://berth-%d.json"%OS.get_process_id()
var checks:=0
var failed:=0

func _initialize():
	call_deferred("run")

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(label)

func put(data:Dictionary)->Profile:
	var file:=FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	return Profile.new(path)

func issue(mode:=1,kind:="fuel")->Game:
	var g:=Game.new(WORKS,mode)
	g.reserve_id=kind
	return g

func clear_water(p:Profile):
	var g:=issue(0,"water")
	g.wave=g.waves.size()
	g.phase="won"
	g.water=4
	check(p.finish(g) and p.can_reserve(WORKS,"fuel"),"A water clear in any mode opens the berth")

func books():
	var p:=Profile.new(path)
	var g:=issue()
	check(not p.can_reserve(WORKS,"fuel") and not p.save_run(g),"No ticket before a water victory")
	g.phase="won"
	g.wave=10
	check(not p.finish(g) and p.total_stars()==0,"Fuel cannot unlock itself")
	clear_water(p)
	var original:=p.record_for(WORKS)
	var stars:=p.total_stars()
	for stop in WORKS:
		g=Game.new(stop)
		g.reserve_id="fuel"
		check(not p.can_reserve(stop,"fuel") and not p.save_run(g),"No berth at stop %d"%stop)
	for flags in [[true,false],[false,true]]:
		g=Game.new(WORKS,1,0,{},flags[0],flags[1])
		g.reserve_id="fuel"
		check(not p.save_run(g) and Profile._decode(Profile._encode(g),12,Profile.VERSION,true)==null,"Water variants cannot be relabelled")
	for mode in 3:
		g=issue(mode)
		var water:=issue(mode,"water")
		check(g.waves==water.waves and g.convoy==water.convoy and g.water==water.water and g.spill_cost()==water.spill_cost(),"Same tide, prices and formations in mode %d"%mode)
		g.wave=7
		g.water=7+mode
		check(g.repair() and p.save_run(g) and p.reload(),"Book one recovery in mode %d"%mode)
		var run:=p.restore()
		check(run!=null and run.reserve_id=="fuel" and run.water==8+mode and run.repairs==1,"Resume quantity and repair limit")
		run.wave=10
		run.phase="won"
		check(p.finish(run) and p.finish(run) and p.reload(),"One signed return per play")
		check(p.reserve_record(WORKS,"fuel",mode).wins==1 and p.reserve_record(WORKS,"fuel",mode).best_water==8+mode,"Independent mode high score")
	check(p.reserve_record(WORKS,"fuel").wins==3 and p.reserve_record(WORKS,"fuel").best_water==10,"All-mode fuel receipt")
	check(p.record_for(WORKS)==original and p.total_stars()==stars and not p.challenge_wins(WORKS) and not p.overtime_best(WORKS,0),"Campaign, workshop, challenge and Overtime unchanged")
	g=issue()
	g.phase="lost"
	check(p.finish(g) and p.reserve_record(WORKS,"fuel").wins==3,"A loss cannot erase or add a win")
	g=issue()
	p.stop=WORKS
	p.reserve_id="fuel"
	check(p.save_run(g),"Hold the berth checkpoint for migration")
	var saved:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(path))
	var swapped:Dictionary=saved.duplicate(true)
	swapped.stop_ids.reverse()
	swapped.records.reverse()
	swapped.stop=0
	swapped.checkpoint.stop=0
	p=put(swapped)
	check(p.stop==WORKS and p.reserve_id=="fuel" and p.restore().reserve_id=="fuel" and p.reserve_record(WORKS,"fuel").wins==3,"Stop registration order cannot move the berth")
	for bad in ["oil","medicine","water",null,true,{}]:
		var edited:=saved.duplicate(true)
		edited.checkpoint.reserve_id=bad
		p=put(edited)
		check(not p.has_run() and p.record_for(WORKS)==original,"Reject a flipped or invalid reserve without losing results")
	var blocked:=saved.duplicate(true)
	blocked.records[WORKS]=[]
	p=put(blocked)
	check(not p.has_run() and p.reserve_id=="water" and p.reserve_record(WORKS,"fuel").wins==0,"A receipt cannot stand in for the regular clear")
	saved.version=8
	p=put(saved)
	check(not p.has_run(),"A v8 file cannot issue a return")
	saved.checkpoint=Profile._encode(issue(1,"water"))
	saved.checkpoint.erase("reserve_id")
	p=put(saved)
	check(p.restore().reserve_id=="water" and p.reserve_id=="water" and p.reserve_record(WORKS,"fuel").wins==0,"Legacy Works and selector restore water")
	check(p.save() and Profile.new(path).restore().reserve_id=="water","Migration survives a second load")

func controls():
	var app=preload("res://main.tscn").instantiate()
	app.profile_path=""
	app.test_difficulties=true
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.sound.mute(true)
	app.action("route")
	app.action("stop3")
	app.action("fuel")
	check(app.reserve_id=="water","Direct input cannot bypass the lock")
	clear_water(app.profile)
	for scale in app.SCALES:
		app.prefs.scale=scale
		app.action("fuel")
		app.overlay.queue_redraw()
		await process_frame
		var controls:Dictionary=app.overlay.controls
		var r:Rect2=controls.get("fuel",Rect2())
		check(r.has_area() and Rect2(0,0,1280,720).encloses(r) and app.overlay.hit(r.get_center())=="fuel","Berth plate in reach at %d%%"%scale)
		for id in controls:
			if id!="fuel":check(not controls[id].intersects(r),"Separate from "+id)
		app.action("fuel")
		check(app.reserve_id=="water","The reverse plate goes back to water")
	for key in ["challenge","overtime"]:
		app.action("fuel")
		app.action(key)
		check(app.reserve_id=="water" and app.get(key),"The original variant keeps water")
	app.action("fuel")
	app.action("mode2")
	app.action("depart")
	check(app.game.reserve_id=="fuel" and app.game.mode==2 and not app.game.overtime and not app.lesson,"Fifteen fuel with no competing drill")
	app.overlay.snap_counters()
	check(app.overlay._unit()=="diesel" and app.overlay.continue_label().begins_with("DIESEL"),"The counter and Continue select the new unit before the first draw")
	check("diesel" in app.overlay.entry_goal(app.game) and "zero" in app.overlay.entry_goal(app.game),"State the cargo and failure condition")
	var prior:int=app.game.wave
	app.game.wave=7
	check("diesel" in app.overlay.repair_hint(),"Local repair unit")
	app.game.wave=prior
	for spec:Dictionary in app.game.convoy.values():
		var caption:String=app.overlay.gate_terms(spec,app.game.water,app.game.reserve_id)
		check("diesel" in caption and not "water" in caption,"Each listed vehicle takes the active cargo")
	app.action("pause")
	app.action("route")
	app.action("leave_now")
	app.action("stop0")
	check(app.reserve_id=="water" and app.profile.restore().reserve_id=="fuel","Another route cannot rewrite Continue")
	app.action("continue")
	check(app.game.reserve_id=="fuel","Continue restores the held duty")
	app.action("pause")
	app.action("restart")
	check(app.modal=="confirm" and app.checkpoint_preview().reserve_id=="fuel","Replacement preview keeps the right unit")
	app.action("replace")
	check(app.game.reserve_id=="fuel" and app.game.mode==2,"Restart keeps duty and mode")
	app.game.phase="won"
	app.game.wave=10
	app._close_shift()
	check(app.modal=="won" and not app.ending and not app.profile.seen_ending and app.record.wins==1,"No second harbour ending")
	app.action("route")
	check(app.stop==WORKS and app.reserve_id=="fuel","Back to this berth's record")
	app.sound._music.stop()
	app.queue_free()
	await process_frame

func run():
	books()
	DirAccess.remove_absolute(path)
	await controls()
	print("Fuel berth: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
