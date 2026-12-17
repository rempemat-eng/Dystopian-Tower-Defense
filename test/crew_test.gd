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
	_quarry_pickups()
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
		e.burrowed=true
		check(not g.contested(w),"Underground tracks cannot threaten loads above")
		e.burrowed=false
		e.type="hauler"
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
	run._place(Vector2.ZERO,"flak")
	run.scrap=999
	var t:Dictionary=run.tower_at(2)
	var truck:=run._make_enemy(run.convoy.r,1000)
	truck.x=1.
	truck.z=0.
	var air:=run._make_enemy(run.convoy.k,1000)
	air.x=t.range+.01
	air.z=0.
	check(not run._target(t),"Cloudburst ignores trucks and wings out of range")
	run.upgrade(2,1)
	check(run._target(t)==air,"Tracking dish reaches the early wing")
	air.x=t.range+.01
	check(not run._target(t),"No extra reach beyond the new card")
	air.x-=.01
	run._flak(t,air)
	run._flak(t,air)
	check(air.hp==1000-2*t.base_damage,"Air damage matches the live card")
	run.upgrade(2)
	var pair:=run._make_enemy(run.convoy.k,300)
	pair.x=air.x-.4
	pair.z=0.
	var third:=run._make_enemy(run.convoy.k,300)
	third.x=air.x+.9
	third.z=0.
	run._flak(t,air)
	check(pair.hp==300-t.damage and third.hp==300 and truck.hp==1000,"Low pass catches one extra wing without road splash")
	pair.x=air.x-2.26
	third.x=air.x+2.26
	run._flak(t,air)
	check(pair.hp==300-t.damage and third.hp==300,"Only wings inside the burst can be hit")
	truck.type="bike"
	truck.weave=.95
	check(run._target(t)==air,"Wings take priority over shoulder riders")
	run.enemies.erase(air)
	run.enemies.erase(pair)
	run.enemies.erase(third)
	check(run._target(t)==truck,"Empty sky releases the crew to cover the verge")
	print("Crew and air: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)

func _quarry_pickups():
	for mode in 3:
		var g:=Game.new(1,mode)
		if not g.sweep:g.toggle_sweep()
		check(g.aim_fan(0.) and g.start_wave(),"Set the fan before dispatch")
		var p:=Vector2(g.fan.x,g.fan.z)
		var cloud:={"x":p.x-2.,"z":p.y,"time":3.}
		for i in 4:
			var unit:=g._make_enemy(g.convoy.h,1)
			unit.x=p.x+(4. if i==0 else -4.)
			unit.z=p.y
			g._kill(unit)
		var clear:=g.wrecks[0]
		var exposed:=g.wrecks[1]
		var manual:=g.wrecks[2]
		var reeled:=g.wrecks[3]
		for tick in 179:g._sweep()
		g.dust.append(cloud)
		check(not g.contested(clear) and g.contested(exposed),"Only the fan lane protects the road crew in chalk")
		g._sweep()
		check(g._wreck(clear.id).is_empty() and not exposed.has("safe_time"),"A dust alert resets exposed pickups only")
		check(g.collect(manual.id),"A direct claim remains available in chalk")
		g._place(Vector2(reeled.x,reeled.z),"winch")
		check(g.toggle_reel(2),"Local reel available")
		for tick in ceili(g.reel_seconds()/Game.TICK)+1:g._reel()
		check(g._wreck(reeled.id).is_empty() and not g._wreck(exposed.id).is_empty(),"A local line still works in dust")
		g.toggle_reel(2)
		g.dust.clear()
		for tick in 179:g._sweep()
		check(g.wrecks.size()==1,"Wait three new clear seconds")
		g._sweep()
		check(g.wrecks.is_empty() and g.pickups.saved==4,"Clock restarts once the chalk settles")
