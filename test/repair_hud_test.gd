extends SceneTree
## Exercise the installed transaction controls, spending rows and salvage
## receipts in the real scene. Avoid the player's persistent profile.
const Game=preload("res://src/game.gd")
var app
var ui
var checks:=0
var failures:=0

func _initialize():
	call_deferred("run")

func check(ok:bool,detail:String):
	checks+=1
	if not ok:
		push_error(detail)
		failures+=1

func press_j():
	var event:=InputEventKey.new()
	event.keycode=KEY_J
	event.pressed=true
	root.push_input(event,true)
	event.pressed=false
	root.push_input(event,true)

func refresh():
	app._process(0.)
	await process_frame

func buttons():
	var valid:=true
	var used:=[]
	for key in ui.controls:
		var r:Rect2=ui.controls[key]
		if not Rect2(0,0,1280,720).encloses(r) or ui.hit(r.get_center())!=key:valid=false
		for old in used:
			if r.intersects(old):valid=false
		used.append(r)
	check(valid,"No overlapped or unreachable controls at %d%%"%app.prefs.scale)

func repair_checks(scale:int,mode:int):
	app.new_run(false,[2,mode,0])
	app.prefs.scale=scale
	var g:Game=app.game
	g.wave=Game.REPAIR_WAVE-1
	await refresh()
	check(not ui.controls.has("repair"),"No repair offer on early waves")
	g.wave=Game.REPAIR_WAVE
	await refresh()
	buttons()
	check(ui.controls.has("repair") and ui.repair_status()=="FULL","A full depot stays capped at the current difficulty")
	var at:Vector2=ui.controls.repair.get_center()
	app.cursor=at
	app.click(at)
	check(g.repairs==0 and g.scrap==Game.START_SCRAP,"A full tank does not accept scrap")
	g.water-=4
	g.scrap=79
	g.ledger.spent=Game.START_SCRAP-g.scrap
	await refresh()
	check(ui.repair_status()=="80" and "Need 1 more scrap" in ui.repair_hint(),"The first shortfall uses the real balance")
	app.click(at)
	check(g.water==g.starting_water()-4 and not g.ledger.repairs,"The unaffordable plate cannot buy water")
	g._earn("bounty",400)
	for i in 3:
		var cost:int=Game.REPAIR_PRICES[i]
		if i==1:
			g.wave=10
			app.action("launch")
		await refresh()
		buttons()
		check(ui.hit(at)=="repair" and ui.controls.has("tool"),"Repair remains accessible beside the local tool during traffic")
		check(ui.repair_status()==str(cost) and str(cost) in ui.repair_hint(),"Plate and tooltip quote the same price")
		var funds:=g.scrap
		var water:=g.water
		if i==1:press_j()
		else:app.click(at)
		check(g.scrap==funds-cost and g.water==water+1 and g.repairs==i+1,"Each input is exactly one paid repair")
		check(g.ledger.spent==81 and g.ledger.repairs==[80,205,385][i],"Repairs are distinct from tower purchases")
		var rows:Array=ui.ledger_rows()
		var total:=0
		for row in rows:total+=row[1]
		check(total==g.scrap and rows[-1][1]==-g.ledger.repairs,"Signed accounts reconcile to available funds")
	await refresh()
	check(ui.repair_status()=="USED" and "used" in ui.repair_hint(),"The completed repair strip has no fourth price")
	g._earn("bounty",500)
	press_j()
	check(g.repairs==3 and g.water==g.starting_water()-1,"Funds cannot reopen a used strip")
	g.pickups.merge({"rebuilt":2,"crushed":3,"stolen":4,"discarded":5},true)
	g.rules.rebuilds=2
	app.click(ui.SCRAP_POSITION)
	await refresh()
	buttons()
	check(app.modal=="ledger" and not ui.controls.has("repair"),"Ledger view does not spend scrap")
	for result in ["lost","won"]:
		g.phase=result
		g.water=0 if result=="lost" else 12
		app.modal=result
		await refresh()
		buttons()
		var row:String=ui.loss_line(ui._summary)
		check(ui._summary.lost==14 and "4 STOLEN" in row and "2 REBUILT" in row and "3 CRUSHED" in row and "5 LEFT BEHIND" in row,"No duplicate losses on the "+result+" screen")

func run():
	app=preload("res://main.tscn").instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.sound.mute(true)
	ui=app.overlay
	for stop in Game.Map.MAPS.size():app.profile.set_lesson_complete(stop)
	for pair in [[90,0],[100,1],[115,2]]:await repair_checks(pair[0],pair[1])
	for pair in [["",11],["rake",16],["jack",17],["tug",18]]:
		check(ui.vehicle_slot({"type":"boss","machine":pair[0]})==pair[1],"Boss portrait "+pair[0])
	check(ui.vehicle_slot({"type":"tender"})==19 and ui.vehicle_slot({"type":"flatbed"})==15,"Tender and recovery bed have separate portraits")
	for stop in [1,2]:
		app.new_run(false,[stop,1,0])
		var g:Game=app.game
		g.wave=10
		await refresh()
		var index:=g.convoy.keys().find("X")
		check(g.convoy.X.hint in ui.vehicle_hint(index) and g.convoy.X.name in ui.vehicle_hint(index),"Each stop shows the local boss and counter")
		check("adds 6" in ui.wreck_hint({"value":18}) and "adds 6" in ui.wreck_hint({"value":24}) and "adds 3" in ui.wreck_hint({"value":30}) and "Full value" in ui.wreck_hint({"value":42}),"The next crossing and payout limit are accurate")
	for stop in Game.Map.MAPS.size():
		for scale in [90,100,115]:
			for kit in [0,1,2,3,4,5]:
				var g:=Game.new(stop,kit%3,kit)
				app.game=g
				app.modal=""
				app.prefs.scale=scale
				app.tutor.close()
				app.cancel()
				g.wave=10
				await refresh()
				buttons()
				for row in ui.field_notes():
					for line in row.slice(1):
						check(ui.book.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x<=400,"Help fits "+line)
				g.start_wave()
				g.scrap=Game.Spells.COSTS[0]
				g.water=1
				await refresh()
				buttons()
				check(ui.can_spill()==(g.spill_cost()<=g.scrap),"Spillway enablement follows the live cost")
				check(ui.controls.has("repair"),"Wave ten keeps the repair button")
				check(ui.controls.has("tool")==g.map.equipment.has("tool"),"Only stops with local crew equipment show C")
				if kit==3:check(ui.spill_status()=="NEED 60 SCRAP","Backflush needs a double scrap reserve")
				if stop==3:check("inlet" in ui.behavior(g.convoy.keys().find("k")),"Coast Glider route shown")
	print("Repair HUD: %d checks, %d failed"%[checks,failures])
	quit(1 if failures else 0)
