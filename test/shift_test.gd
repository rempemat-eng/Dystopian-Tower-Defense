extends SceneTree
## Issue, exchange, dispatch and resume use different records. A change at
## the register may never rewrite the previous dispatch.
const G=preload("res://src/game.gd")
const P=preload("res://src/profile.gd")
const Stock=G.Stock
var checks:=0
var failed:=0

func check(value:bool,what:String):
	checks+=1
	if value:return
	failed+=1
	push_error(what)

func _initialize():
	call_deferred("run")

func run():
	var path:="user://shift-%d.json"%OS.get_process_id()
	var p=P.new(path)
	for stop in 4:
		var g=G.new(stop)
		var issued:=p.shift(stop)
		check(g.tower_types()==issued and issued.size()==[5,5,6,6][stop],"Stock dispatch %d"%stop)
		check(p.pool(stop).size()==[6,7,9,10][stop],"Issue by stop")
		issued[1]=issued[0]
		check(not p.assign(stop,issued) and not g.set_loadout(issued,true),"A duplicate is never a fifth slot")
		check(Stock.valid(stop,p.shift(stop)) and not Stock.valid(stop,[]) and not Stock.valid(stop,{}),"No alias or truncated list")
		issued[1]="standpipe"
		if stop<3:check(not p.assign(stop,issued) and not g.set_loadout(issued),"Uncommissioned operator")
		check(g.start_wave() and not g.set_loadout(p.shift(stop)),"No swap after launch")
	var gate:=p.shift(0)
	gate[0]="flak"
	check(p.assign(0,gate) and G.new(0).set_loadout(gate),"Cloudburst competes for a first-visit slot")
	check(Stock.source(6)=="Pass" and Stock.source(5)=="Cut" and "pitch" not in p.pool(0),"Air cover does not grant the kiln crew")
	var travel:=p.shift(0)
	travel[0]="pitch"
	for stop in 2:
		var finish=G.new(stop)
		finish.phase="won"
		check(p.finish(finish) and p.assign(0,travel)==(stop==1),"Travel needs both clearances")
	var dispatch=G.new()
	check(dispatch.set_loadout(travel,true) and not dispatch.build(dispatch.map.sites[2],"repeater"),"Gate guard is not in reserve")
	check(dispatch.build(dispatch.map.sites[2],"pitch") and not dispatch.set_loadout(Stock.defaults(0)),"First purchase seals the roster")
	dispatch.towers[1].angle=-.9438216798491961
	check(p.save_run(dispatch) and p.assign(0,Stock.defaults(0)) and p.save(),"Save dispatch and later issue")
	var disk=P.new(path)
	var resumed=disk.restore()
	check(resumed!=null and resumed.loadout==travel and resumed.tower_at(2).type=="pitch" and disk.shift(0)==Stock.defaults(0),"Continue keeps its dispatch")
	for bad in ["standpipe","arc","bogus","comb",null,1]:
		var invalid=disk.checkpoint.duplicate(true)
		invalid.loadout[0]=bad
		check(disk._resume(invalid,P.VERSION)==null,"Reject out-of-register crew")
	check(P._encode(dispatch).towers[1].angle==P._encode(resumed).towers[1].angle,"Idle bearing round-trips when no target appeared")
	var forgery=disk.checkpoint.duplicate(true)
	forgery.towers[1].type="repeater"
	check(P._decode(forgery)==null,"Do not copy the starter")
	forgery=disk.checkpoint.duplicate(true)
	forgery.towers[0].type="pitch"
	check(P._decode(forgery)==null,"Gate hardware cannot be exchanged for a different free installation")
	var app=preload("res://main.tscn").instantiate()
	app.profile_path=path
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.action("route")
	app.action("stop1")
	app.action("staff")
	check(app.modal=="staff","Route opens register")
	for scale in [90,100,115]:
		app.prefs.scale=scale
		app.overlay.queue_redraw()
		await process_frame
		await process_frame
		var regions:Array=[]
		var clear:=true
		for key in app.overlay.controls:
			var rect:Rect2=app.overlay.controls[key]
			if not Rect2(0,0,1280,720).encloses(rect) or app.overlay.hit(rect.get_center())!=key:clear=false
			for other in regions:
				if rect.intersects(other):clear=false
			regions.append(rect)
		check(clear and regions.size()==16,"Five slots, seven crews, two shifts and two actions at %d%%"%scale)
	app.action("slot0")
	app.action("issue1")
	check(app.profile.shift(1)[0]=="comb","New team replaces one slot")
	app.action("issue2")
	check(app.profile.shift(1)[2]=="comb" and app.profile.shift(1)[0]=="mortar","Swap rather than duplicate a team")
	app.action("reset_shift")
	app.action("resume")
	check(app.modal=="route" and app.profile.shift(1)==Stock.defaults(1),"Restore local shift and leave")
	app.queue_free()
	await process_frame
	DirAccess.remove_absolute(path)
	print("Shift register: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
