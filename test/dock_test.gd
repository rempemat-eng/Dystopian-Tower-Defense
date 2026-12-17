extends SceneTree
## Six actual crew cards, one synthetic vehicle and a tool. Deliberately
## place the cards in a different order from their model slots.
const Game=preload("res://src/game.gd")

class SampleRules extends "res://src/rules/deadwater.gd":
	var status:="READY"

	func tool_status(_game)->String:
		return status

static func equip(g:Game):
	var rules:=SampleRules.new()
	g.rules=rules
	g.map.rules=rules
	g.map.equipment.tool={"key":"C","label":"CRANE","guide":"Lift one load.","hint":"Choose a load to lift."}
	g.convoy=Game.CONVOY.duplicate(true)
	g.convoy.e=g.convoy.r.duplicate()
	g.convoy.e.merge({"type":"sample","name":"Test van","hint":"Turns at the first barrier."},true)
	g.waves[0].formation="erbhskcX"

var app
var ui
var checks:=0
var failed:=0

func check(good:bool,why:String):
	checks+=1
	if not good:
		failed+=1
		push_error(why)

func _initialize():
	call_deferred("run")

func rects():
	ui.queue_redraw()
	await process_frame
	var valid:=true
	var occupied:=[]
	for key in ui.controls:
		var r:Rect2=ui.controls[key]
		if not Rect2(0,0,1280,720).encloses(r) or ui.hit(r.get_center())!=key: valid=false
		for old in occupied:
			if r.intersects(old): valid=false
		occupied.append(r)
	check(valid,"Controls stay distinct and clickable at %d%%"%app.prefs.scale)

func refit_bar():
	# Compare the actual hit boxes of the two versions of the same dock.
	# One design point spans 1.5 physical pixels in the 1920×1080 viewport.
	var watch:Dictionary=app.game.towers.front()
	for scale in [80,100,150]:
		app.prefs.scale=scale
		app.selected=-1
		await rects()
		var crew:Rect2=ui.controls[app.game.tower_types().front()]
		var launch:Rect2=ui.controls.launch
		var spill:Rect2=ui.controls.spill
		var charge:Rect2=ui.controls.charge
		var blockade:Rect2=ui.controls.blockade
		check(charge.size.is_equal_approx(spill.size) and blockade.size.is_equal_approx(spill.size) and spill.end.x<charge.position.x and charge.end.x<blockade.position.x and blockade.end.x<launch.position.x,"Spells occupy equal slots in B, A, Z order beside dispatch")
		app.selected=watch.id
		await rects()
		var bar:Dictionary=ui.controls
		var z:float=ui.ui_zoom()
		var tag:=" at %d%%"%scale
		check(is_equal_approx(bar.priority.position.x,crew.position.x),"Installed crew leads the bar"+tag)
		check(bar.priority.end.x<bar.close.position.x and bar.close.end.x<bar.upgrade.position.x,"Back stays with Target before refits"+tag)
		check(bar.upgrade.end.x<bar.alternate.position.x and bar.upgrade.size.is_equal_approx(bar.alternate.size),"Equal Q and E cards in order"+tag)
		check(bar.alternate.end.x+11.99*z<=bar.sell.position.x and bar.sell.end.x+11.99*z<=spill.position.x,"Sale isolated from both purchases and Spillway"+tag)
		check(bar.close.end.x<bar.sell.position.x-2.*bar.upgrade.size.x,"Sale separated from Back by both choices"+tag)
		check(bar.spill==spill and bar.charge==charge and bar.blockade==blockade and bar.launch==launch,"Refit does not move the dispatch controls"+tag)
		for id in ["priority","close","upgrade","alternate","sell"]:
			var margin:float=(720.-bar[id].end.y)*1.5
			check(absf(margin-(720.-crew.end.y)*1.5)<.01 and absf(margin-12.*z)<.01,id+" matches the crew bar bottom inset"+tag)
			if id!="priority":check(is_equal_approx(bar[id].position.y,crew.position.y),id+" matches the crew bar top"+tag)
	app.selected=-1

func run():
	app=preload("res://main.tscn").instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.sound.mute(true)
	app.profile.tutorial_complete=true
	app.new_run()
	ui=app.overlay
	var g:Game=app.game
	await refit_bar()
	var controls:={}
	for scale in [90,100,115]:
		app.prefs.scale=scale
		await rects()
		controls[scale]=ui.controls.duplicate()
		check(not ui.controls.has("tool"),"No local tool without equipment")
	app.new_run(false,[3,1,0])
	g=app.game
	var deck:=["standpipe","watch","comb","flak","rack","pitch"]
	check(g.set_loadout(deck),"Works accepts six chosen crews")
	check(ui.CATALOGUE==Game.TYPES.keys(),"Every registered crew maps to its fixed portrait cell")
	equip(g)
	await rects()
	check(ui.vehicle_slot(g.convoy.e)==15 and ui.vehicle_slot({"type":"tipper"})==12,"Eighth vehicle art belongs to the current roster")
	check(ui.vehicle_name(g.convoy.e)=="Test van" and ui.behavior(7)==g.convoy.e.hint,"Local name and behavior travel with the vehicle")
	check(ui.tower_slot(5)==20 and ui.tower_slot(9)==24 and ui.tower_slot(5,0)*2==10 and ui.tower_slot(5,1)*2+1==11,"New base icon and both branch columns avoid the vehicle slots")
	var notes:Array=ui.field_notes()
	check("1–6" in notes[-1][0] and g.map.equipment.tool.guide in notes[-1][-1],"Field guide follows the build bindings")
	for scale in [90,100,115]:
		app.prefs.scale=scale
		app.modal=""
		app.selected=-1
		app.cursor=Vector2.ZERO
		g.phase="build"
		g.mode=0 if scale==115 else 1
		g.rules.status="READY"
		await rects()
		for name in ["sweep","tool","enemy7","comb","launch","spill"]:
			check(ui.controls.has(name),"Dock exposes "+name)
		check(ui.controls.launch==controls[scale].launch and ui.controls.spill==controls[scale].spill,"Spill and launch stay in place on a larger roster")
		var previous:=0.
		for crew in deck:
			check(ui.controls[crew].position.x>previous,"Dock follows the selected shift")
			previous=ui.controls[crew].end.x
		check(not ui.controls.has("repeater"),"The starting tower does not get a free dock card")
		check(ui.tool_status()=="READY","Tool caption reads local state")
		var layout:Vector3i=ui.card_layout(6)
		for key in g.tower_types():
			var text:String=g.tower_spec(key).name.to_upper()
			var width:float=ui.heavy.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,layout.z).x
			check(ui.controls.has(key) and width+layout.y+9<=layout.x,"Full name fits on "+key)
		for key in ["enemy7","comb","tool"]:
			app.cursor=ui.controls[key].get_center()
			await rects()
		g.rules.status="SPENT"
		g.phase="wave"
		await rects()
		check(ui.tool_status()=="SPENT","A spent tool remains readable")
		app.modal="help"
		await rects()
	app.modal=""
	g.phase="build"
	g.scrap=1000
	for branch in 2:
		g._place(g.map.sites[branch+1],"comb")
		var t:Dictionary=g.towers.back()
		app.selected=t.id
		for level in [1,2,3]:
			await rects()
			check(not ui.controls.has("priority") and ui.controls.has("sell"),"Road comb has no manual priority")
			check(ui.controls.has("alternate")== (level==1) and ui.controls.has("upgrade")== (level<3),"Both local upgrade branches end at their capstones")
			check(ui.performance(t)==g.tower_stats(t.type,level,branch).summary,"Local per-level stats override shot notation")
			if level<3:
				app.cursor=ui.controls["alternate" if branch and level==1 else "upgrade"].get_center()
				await rects()
				check(g.upgrade(t.id,branch),"A local refit is affordable")
		t.dealt=(branch+1)*100
	g._place(g.map.sites[4],"standpipe")
	var pipe:Dictionary=g.towers.back()
	app.selected=pipe.id
	for scale in [90,100,115]:
		app.prefs.scale=scale
		await rects()
		check(ui.controls.has("surge") and ui.controls.has("priority"),"S and T share the monitor card")
	check(ui.surge_state(pipe)=="IN WAVE","Surge needs a running wave")
	g.phase="wave"
	g.water=1
	check(ui.surge_state(pipe)=="LAST WATER","A dry valve cannot spend the last water")
	g.water=2
	pipe.valve=3.17
	check(ui.surge_state(pipe)=="4 s","The control counts down its actual reset")
	pipe.valve=0.
	check(ui.surge_state(pipe)=="NO TARGET","No available target prevents accidental spending")
	app.selected=1
	await rects()
	check(ui.controls.has("priority"),"The base roster retains priorities")
	app.modal="won"
	g.phase="won"
	await rects()
	check(ui._summary.best.type=="comb","A crew with no manual target can lead the result screen")
	print("Dock: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
