extends SceneTree
## Render a synthetic roster so an extra fitting, vehicle and tool can be
## tested independently of the road and tower implementations.
const Game=preload("res://src/game.gd")

class SampleRules extends "res://src/rules/deadwater.gd":
	var status:="READY"

	func tool_status(_game)->String:
		return status

	func tower_stats(_type:String,level:int,branch:int)->Dictionary:
		var stats:=Game.stats("repeater",level,branch)
		stats.summary="%d passes   /   %d pulse"%[4-level,level*90]
		return stats

static func equip(g:Game):
	var rules:=SampleRules.new()
	g.rules=rules
	g.map.rules=rules
	rules.tower_specs.counter={"name":"Axle counter","cost":135,"description":"Counts passing vehicles.","range":4.2,"tip":"Count","hint":"Counts in both directions"}
	rules.paths.counter=[
		{"name":"Parallel","description":"Both directions count","cap_name":"Both rails","cap_description":"Watch the adjacent rail as well."},
		{"name":"Outward","description":"Count departing cars","cap_name":"Trip switch","cap_description":"Reset when the line is clear."}]
	g.map.equipment.tool={"key":"C","label":"CRANE","guide":"Lift one load.","hint":"Choose a load to lift."}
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
	var controls:={}
	for scale in [90,100,115]:
		app.prefs.scale=scale
		await rects()
		controls[scale]=ui.controls.duplicate()
		check(not ui.controls.has("tool"),"No local tool without equipment")
	equip(g)
	check(ui.vehicle_slot(g.convoy.e)==15 and ui.vehicle_slot({"type":"tipper"})==12,"Eighth vehicle art belongs to the current roster")
	check(ui.vehicle_name(g.convoy.e)=="Test van" and ui.behavior(7)==g.convoy.e.hint,"Local name and behavior travel with the vehicle")
	check(ui.tower_slot(5)==14 and ui.tower_slot(5,0)*2==10 and ui.tower_slot(5,1)*2+1==11,"New base icon and both branch columns avoid the vehicle slots")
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
		for name in ["sweep","tool","enemy7","counter","launch","spill"]:
			check(ui.controls.has(name),"Dock exposes "+name)
		check(ui.controls.launch==controls[scale].launch and ui.controls.spill==controls[scale].spill,"Spill and launch stay in place on a larger roster")
		check(ui.tool_status()=="READY","Tool caption reads local state")
		var layout:Vector3i=ui.card_layout(6)
		for key in g.tower_types():
			var text:String=g.tower_spec(key).name.to_upper()
			var width:float=ui.heavy.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,layout.z).x
			check(ui.controls.has(key) and width+layout.y+9<=layout.x,"Full name fits on "+key)
		for key in ["enemy7","counter","tool"]:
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
		g._place(g.map.sites[branch+1],"counter")
		var t:Dictionary=g.towers.back()
		app.selected=t.id
		for level in [1,2,3]:
			await rects()
			check(not ui.controls.has("priority") and ui.controls.has("sell"),"The local tower has no manual priority")
			check(ui.controls.has("alternate")== (level==1) and ui.controls.has("upgrade")== (level<3),"Both local upgrade branches end at their capstones")
			check(ui.performance(t)==g.tower_stats(t.type,level,branch).summary,"Local per-level stats override shot notation")
			if level<3:
				app.cursor=ui.controls["alternate" if branch and level==1 else "upgrade"].get_center()
				await rects()
				check(g.upgrade(t.id,branch),"A local refit is affordable")
		t.dealt=(branch+1)*100
	app.selected=1
	await rects()
	check(ui.controls.has("priority"),"The base roster retains priorities")
	app.modal="won"
	g.phase="won"
	await rects()
	check(ui._summary.best.type=="counter","A local tower can lead the result screen")
	print("Dock: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
