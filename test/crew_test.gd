extends SceneTree
const Game=preload("res://src/game.gd")
const Profile=preload("res://src/profile.gd")
var checks:=0
var failed:=0

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		push_error(label)
		failed+=1

func _initialize():
	quit(1)
	for index in Game.Map.MAPS.size():
		var g:=Game.new(index)
		var r:=Game.new(index,0)
		check(r.sweep and not g.sweep and is_equal_approx(r.waves[0].scale,g.waves[0].scale*g.map.equipment.relief/100.),"Relief sends lighter traffic and dispatches the crew")
		check(g.toggle_sweep() and Profile._decode(Profile._encode(g)).sweep,"Save crew orders")
		g.start_wave()
		var h:=g._make_enemy(g.convoy.h,10)
		h.distance=12.
		g._position(h)
		g._kill(h)
		var w:Dictionary=g.wrecks[0]
		for i in 179:g._sweep()
		check(g.wrecks.size()==1,"Wait three clear seconds")
		var e:=g._make_enemy(g.convoy.s,5)
		e.distance=7.
		g._sweep()
		check(not w.has("safe_time") and g.contested(w),"Picker interrupts a nearly complete pickup")
		e.distance=13.
		check(not g.contested(w),"Threats already ahead have no claim")
		e.type="crawler"
		e.distance=11.
		check(g.contested(w),"Danger includes heavy traffic")
		if index==1:
			e.grade=1
			check(not g.contested(w),"No threat across the grade")
			e.grade=0
		e.distance=5.
		for i in 120:g._sweep()
		g.toggle_sweep()
		check(not w.has("safe_time"),"Stand down resets work")
		g.toggle_sweep()
		w.value=30
		for i in 180:g._sweep()
		check(g.wrecks.is_empty() and g.events.back().get("sweep",false) and g.ledger.salvage==30 and not g.collect(w.id),"Bank once at actual crossing value")
	var run:=Game.new()
	run._place(Vector2.ZERO,"flare")
	run.scrap=999
	run.upgrade(2,1)
	var t:Dictionary=run.tower_at(2)
	var truck:=run._make_enemy(run.convoy.r,1000)
	truck.x=1.
	truck.z=0.
	var air:=run._make_enemy(run.convoy.k,1000)
	air.x=t.range+Game.HIGH_BEAM+.01
	air.z=0.
	check(run._target(t)==truck,"No extra reach past high beam")
	air.x-=.01
	check(run._target(t)==air,"Glider priority and extra reach")
	run._glass(t,air)
	run._glass(t,air)
	check(air.hp==1000-2*t.base_damage*3,"First light stays bright in flight")
	run.upgrade(2)
	var pair:=run._make_enemy(run.convoy.k,300)
	pair.x=air.x-.4
	pair.z=0.
	var third:=run._make_enemy(run.convoy.k,300)
	third.x=air.x+.9
	third.z=0.
	run._glass(t,air)
	check(pair.hp==300-t.damage and third.hp==300 and truck.hp==1000,"Flashbulb catches just one nearby wing")
	pair.x=air.x-3.1
	run._glass(t,air)
	check(pair.hp==300-t.damage and third.hp==300,"Second wing needs both three-metre proximity and lamp coverage")
	print("Crew and glass: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)
