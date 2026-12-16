extends SceneTree

const Game = preload("res://src/game.gd")
var Map := preload("res://src/map.gd").new()
var checks := 0
var failures := 0


func _initialize() -> void:
	quit(1) # A script error must not leave a headless run waiting or reporting success.
	_economy()
	_timing()
	_traffic()
	_pass()
	_edge_targets()
	_boss()
	_overlapping_slows()
	_salvage()
	_defeat()
	_spill()
	_augers()
	print("Game simulation: %d checks, %d failed" % [checks, failures])
	quit(1 if failures else 0)


func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)


func _ledger_matches(g: Game) -> bool:
	var l := g.ledger
	return g.scrap == Game.START_SCRAP + l.bounty + l.tags + l.salvage + l.waves + l.sales - l.spent


func _economy() -> void:
	var g := Game.new()
	_check(g.water == 20 and g.towers.size() == 1, "Starting outpost and free tower")
	_check(not g.build(Map.start_site, "comb") and not g.can_build(Map.LAKE), "Occupied or underwater")
	_check(not g.can_build(Map.road[19]) and not g.can_build(Map.DEPOT), "Road and scenery")
	var near: Vector2 = Map.start_site + Vector2(2, 0)
	_check(Map.buildable(near) and not g.can_build(near), "Reject sites too close to another tower")
	var pos: Vector2 = Map.start_site + Vector2(2.05, 0)
	_check(not g.build(pos, "unknown") and g.scrap == 160, "Rejected orders cost nothing")
	_check(g.build(pos, "mortar") and g.scrap == Game.START_SCRAP-Game.TYPES.mortar.cost, "Build at arbitrary ground coordinates")
	_check(not g.upgrade(2) and not g.build(Map.sites[1], "repeater"), "No overdraft")
	var refund: int = Game.stats("mortar", 1).refund
	_check(g.sell(2) and g.scrap == Game.START_SCRAP-Game.TYPES.mortar.cost + refund and not g.sell(2), "One refund per tower")
	_check(not g.upgrade(1, 2) and g.upgrade(1, 1), "Valid branch required")
	g.start_wave()
	g.step(110)
	_check(g.upgrade(1) and g.tower_at(1).branch == 1, "Top upgrade keeps specialization")
	_check(not g.upgrade(1) and g.tower_at(1).upgrade_cost == 0, "Level cap")
	g.sell(1)
	_check(g.build(pos, "comb") and g.tower_at(2).is_empty() and g.tower_at(3).type == "comb",
		"Rebuilding never reuses old IDs")
	_check(_ledger_matches(g) and g.ledger.sales > 0 and g.ledger.spent > 0, "Purchases, upgrades and sales reconcile")
	g = Game.new()
	g.build(Map.sites[3], "winch")
	g._place(Map.sites[2],"mortar")
	g.wave = 2
	g.start_wave()
	g.step(110)
	_check(g.ledger.tags > 0 and g.ledger.bounty > 0 and _ledger_matches(g), "Tag bonuses are separate from bounties")


func _edge_targets() -> void:
	# The second hauler is inside the blast but still outside the viewport.
	for type in ["mortar", "sight"]:
		var g := Game.new()
		g.sell(1)
		g.wave = 8
		_check(g.build(Vector2(-23.36, .15), type), "Place tower near entry")
		g.scrap = g.tower_at(2).upgrade_cost
		g.upgrade(2)
		g.start_wave()
		for frame in 120:
			g.step(Game.TICK)
			if g.events.any(func(e): return e.kind=="shot"):
				break
		var hits := g.events.filter(func(e): return e.kind=="shot")
		_check(hits.size() == 1 and hits[0].tx >= Game.VISIBLE_FROM, "No offscreen primary hit")
		_check(g.enemies[1].x < Game.VISIBLE_FROM and g.enemies[1].hp == g.enemies[1].max_hp,
			"No offscreen splash or jump")
		var tower := g.towers[0]
		var remaining: float = tower.cooldown * tower.rate
		g.scrap = tower.upgrade_cost
		g.upgrade(tower.id)
		_check(is_equal_approx(tower.cooldown * tower.rate, remaining), "Upgrade keeps relative reload progress")


func _overlapping_slows() -> void:
	for order in [true,false]:
		var enemy := {"type":"bike","slows":{},"slow":0.0,"drag":1.0}
		if order: Game._slow(enemy,0.7,1.0)
		Game._slow(enemy,0.35,0.25)
		if not order: Game._slow(enemy,0.7,1.0)
		_check(enemy.drag == 0.35 and enemy.slow == 0.25, "Only the strongest slow applies")
		for tick in 15: Game._decay_slows(enemy)
		_check(enemy.drag == 0.7 and is_equal_approx(enemy.slow,0.75), "Weaker slow continues for its remaining duration")
		for tick in 45: Game._decay_slows(enemy)
		_check(enemy.slow == 0 and enemy.drag == 1 and enemy.slows.is_empty(), "Expiry restores normal speed")


func _road() -> Game:
	var g:=Game.new()
	g.towers.clear()
	g.start_wave()
	g._spawn_in = 120.0
	return g


func _unit(g:Game, key:String, meters:float) -> Dictionary:
	var e:=g._make_enemy(Game.CONVOY[key],999)
	e.distance = meters
	g._position(e)
	return e


func _wreck(g:Game, meters:=12.0) -> Dictionary:
	g._kill(_unit(g,"h",meters))
	return g.wrecks.back()


func _timing():
	var a:=Game.new()
	var b:=Game.new()
	for g in [a,b]:
		_check(g.start_wave() and not g.start_wave(),"Start only from build")
		_check(g.build(Map.sites[2],"repeater"),"Reinforce during play")
	for tick in 900:
		a.step(1.0/30)
		b.step(Game.TICK)
		b.step(Game.TICK)
	_check(a.enemies==b.enemies and a.events==b.events,"Identical simulation at 30 and 60 Hz")
	_check(a.set_priority(1,"last") and not a.set_priority(1,"random") and a.towers[0].priority=="last","Priority validates names")
	a.towers[0].lock = 17
	a.towers[0].focus = 12
	a.set_priority(1,"strongest")
	_check(a.towers[0].lock==-1 and a.towers[0].focus==0,"New priority releases existing lock")
	_check(not a.set_priority(-1,"first"),"Ignore missing tower")


func _traffic():
	for wave in [2,3]:
		var traffic:=_road()
		traffic.wave=wave
		var buggy:=_unit(traffic,"r",13)
		_unit(traffic,"r",11.4)
		traffic.step(2*Game.TICK)
		if wave==2:
			_check(buggy.chute==0. and buggy.velocity==buggy.speed,"No chute in onboarding")
		else:
			_check(buggy.chute>1.4 and buggy.velocity<buggy.speed,"First jam opens a brake sail")
			traffic.step(1.6)
			traffic._jam(buggy)
			_check(buggy.chute==0. and buggy.velocity==buggy.speed,"Sail stows and never triggers twice")
	var g:=_road()
	var lead:=_unit(g,"r",13)
	var rear:=_unit(g,"h",lead.distance-Game._gap(lead,g.convoy.h))
	Game._slow(lead,0.35,6)
	g.step(Game.TICK)
	_check(lead.jammed and rear.jammed and lead.pushing,"Touching heavy pushes a slow lead")
	_check(lead.velocity==rear.speed and lead.distance-rear.distance>=Game._gap(lead,rear)-0.00001,"Shunt conserves gap")
	_check(g.events.any(func(e):return e.kind=="jam") and g.events.any(func(e):return e.kind=="shunt"),"Jam and shove announce themselves")
	var count:=g.events.size()
	g.step(0.25)
	_check(g.events.size()==count,"Steady jam does not sound horn every tick")
	var bike:=_unit(g,"b",9.4)
	g.step(2.8)
	_check(bike.distance>lead.distance and bike.weave>0.7,"Bike physically passes on shoulder")
	g.step(3.0)
	_check(bike.weave==0.0,"Rider returns to the lane")
	g=_road()
	lead=_unit(g,"r",12)
	Game._slow(lead,0.30,1000)
	g.step(19)
	_check(lead.delay==Game.DELAY_LIMIT and lead.velocity==lead.speed,"Cumulative loss cap restores pace")
	g.step(38)
	_check(g.enemies.is_empty() and g.water==18,"Continuous control cannot stall forever")


func _salvage():
	var g:=_road()
	var w:=_wreck(g)
	g.step(10)
	_check(g.wrecks.size()==1 and g.ledger.salvage==0,"No passive timer or timeout payout")
	var ahead:=_unit(g,"s",12.1)
	g.step(.1)
	_check(ahead.hook==-1 and w.owner==-1,"No theft from ahead")
	var rider:=_unit(g,"b",11.9)
	g.step(.1)
	_check(w.value==Game.WRECK_BASE+Game.WRECK_STEP and g.ledger.salvage==0,"Light crossing raises potential payout")
	g._cross(rider,14)
	_check(w.value==Game.WRECK_BASE+Game.WRECK_STEP,"Same rider cannot add twice")
	for j in 6:
		var unit:=_unit(g,"r",11.0)
		g._cross(unit,13)
	_check(w.value==Game.WRECK_CAP,"Value stops at cap")
	_check(g.collect(w.id) and not g.collect(w.id) and g.ledger.salvage==Game.WRECK_CAP,"Cash once")
	g=_road()
	w=_wreck(g)
	var picker:=_unit(g,"s",10.5)
	g.step(2)
	_check(picker.hook==w.id and picker.distance==10.5 and not w.hooked,"Stationary cable for full two seconds")
	_check(g.collect(w.id) and picker.hook==-1,"Collect during hook to counter theft")
	g=_road()
	w=_wreck(g)
	w.value+=Game.WRECK_STEP
	picker=_unit(g,"s",10.5)
	g.step(2.1)
	_check(picker.tow==w.id and w.hooked and not g.collect(w.id),"Attached load cannot be clicked")
	g.step(2)
	_check(w.distance<picker.distance and picker.velocity<picker.speed,"Tow trails and slows Picker")
	g._hit(g_stub(),picker,9999,false)
	_check(w.owner==-1 and g.collect(w.id) and g.ledger.salvage==Game.WRECK_BASE+Game.WRECK_STEP,"Killing Picker restores exactly the attached value")
	g=_road()
	w=_wreck(g)
	picker=_unit(g,"s",10.5)
	g.step(3. + g.map.distances.back() / 2.0)
	_check(not g.wrecks and not g.ledger.salvage and g.events.any(func(e):return e.kind=="theft"),"Only a Picker reaching depot takes the wreck away")
	for key in ["h","c","X"]:
		g=_road()
		w=_wreck(g,19.)
		_unit(g,key,18.98)
		g.step(.1)
		_check(not g.wrecks and not g.ledger.salvage,"Heavy %s destroys value"%key)
	g=_road()
	w=_wreck(g)
	_unit(g,"k",11.8)
	g.step(0.4)
	_check(w.value==Game.WRECK_BASE,"Gliders cannot strip")
	g=_road()
	w=_wreck(g)
	w.value=Game.WRECK_CAP
	g._finish_wave()
	_check(g.ledger.salvage==0 and g.wrecks.size()==1,"No passive payment between waves")
	_check(g.collect(w.id) and g.ledger.salvage==Game.WRECK_CAP,"Clicking during the break still pays")
	g=_road()
	w=_wreck(g)
	g._finish_wave()
	_check(g.start_wave() and g.wrecks.is_empty() and not g.ledger.salvage and not g.collect(w.id),"Next departure clears all loose wrecks once")
	g=_road()
	w=_wreck(g)
	w.hooked=true
	g.wave=Game.WAVES.size()
	g._finish_wave()
	_check(g.phase=="won" and not g.wrecks and not g.ledger.salvage,"Stale tow never blocks finish or pays out")
	g=_road()
	w=_wreck(g)
	w.hooked=true
	w.owner=9999
	_check(not g.collect(w.id),"Stale tow is initially uncollectable")
	g._finish_wave()
	_check(g.phase=="build" and not g.ledger.salvage and w.owner<0 and g.collect(w.id),"Orphaned tow becomes loose without automatic income")
	_check(not g.collect(w.id),"No orphan duplicate credit")
	_check(Game.WRECK_BASE==18 and Game.WRECK_STEP==6 and Game.WRECK_CAP==42,"Salvage price ladder")
	_check(Game.WAVES[1].formation.count("h")>=2 and "hs" in Game.WAVES[1].formation,"Second convoy demonstrates salvage and theft")


func g_stub() -> Dictionary:
	return {"type":"repeater","level":1,"branch":-1}


func _boss():
	var gate:=_road()
	_wreck(gate,5.0)
	var entering:=_unit(gate,"X",0)
	gate.step(1.0)
	_check(entering.x<Game.VISIBLE_FROM and entering.warning==0 and not entering.rush,"No hidden warning at spawn")
	gate.step(.94)
	_check(entering.x>=Game.VISIBLE_FROM and entering.warning>1.8,"Visible truck starts fresh warning")
	var g:=_road()
	var w:=_wreck(g,15)
	var boss:=_unit(g,"X",10)
	_check(Game.CONVOY.X.hp>Game.CONVOY.h.hp*2,"Boss has more health than two tankers")
	g.step(Game.TICK)
	_check(boss.warning==2 and not boss.rush and g.events.back().kind=="warning","Visible windup on approaching wreck")
	g.step(2.0)
	_check(boss.rush>0 and boss.velocity>boss.speed,"Telegraph resolves into ram")
	g.step(1)
	_check(boss.armor==4 and not g.wrecks,"Wreck feeds four plates")
	for i in 5: g._hit(g_stub(),boss,10,false)
	_check(boss.armor==0 and boss.hp==989,"Each plate soaks one complete hit")
	g.step(2.1)
	_check(boss.rush==0 and boss.rest>0,"Ram ends and must recover")
	g=_road()
	_wreck(g,15)
	boss=_unit(g,"X",10)
	g.step(2.25)
	g.use_spill(Vector2(boss.x,boss.z))
	_check(boss.rush==0 and boss.rest>0,"Spill also cancels an active ram")
	g=_road()
	var lead:=_unit(g,"r",13)
	_unit(g,"r",11.36)
	boss=_unit(g,"X",8)
	g.step(.1)
	_check(lead.jammed and boss.warning>0,"Congestion alone triggers the boss")
	g.use_spill(Vector2(boss.x,boss.z))
	_check(boss.warning==0 and boss.rush==0 and boss.rest>0,"Spill interrupts the warning")


func _spill():
	var g:=Game.new()
	var point:=Map.road[64]
	_check(not g.use_spill(point),"No build-phase spill")
	g=_road()
	var w:=_wreck(g)
	var picker:=_unit(g,"s",10.5)
	g.step(2.5)
	point=Vector2(picker.x,picker.z)
	_check(not g.use_spill(Map.LAKE) and not g.use_spill(Vector2.INF) and g.water==20,"No charge for invalid site")
	g.water=1
	_check(not g.use_spill(point),"Protect last water")
	g.water=20
	_check(g.use_spill(point) and not g.use_spill(point) and g.water==19,"One spill per wave costs one water")
	_check(picker.tow==-1 and w.owner==-1 and g.collect(w.id),"Spill recovers moving load")
	var glider:=_unit(g,"k",picker.distance)
	g.step(.25)
	_check(is_equal_approx(picker.velocity,picker.speed*.3) and glider.velocity==glider.speed,"Water slows only ground")
	g.step(4.75)
	_check(g.spill.is_empty() and not g.charged,"Five second effect expires")
	g._finish_wave()
	_check(g.charged,"New wave recharges spillway")
	g=_road()
	w=_wreck(g)
	picker=_unit(g,"s",10.5)
	g.step(1)
	g.use_spill(Vector2(picker.x,picker.z))
	g.step(1)
	_check(w.owner==-1 and picker.hook==-1 and not w.hooked,"Still attaching when the line is cut")


func _augers():
	for zone in Map.SOFT_ZONES:
		var g:=_road()
		var e:=_unit(g,"c",g._distances[zone.x]-.08)
		e.age=3.25
		g.step(Game.TICK)
		_check(not e.burrowed,"Age alone cannot trigger a dive")
		g.step(.1)
		_check(e.burrowed and not Game._targetable("sight",e) and not Game._targetable("mortar",e) and Game._targetable("watch",e),"Only the observer follows a submerged drill")
		e.distance=g._distances[zone.y]
		g.step(Game.TICK)
		_check(not e.burrowed,"Surfaces at the painted exit")


func _defeat():
	var g:=_road()
	g.water=1
	_unit(g,"b",g._distances.back()-.01)
	g.step(Game.TICK)
	_check(g.phase=="lost" and g.water==0 and not g.start_wave() and not g.build(Map.start_site,"comb"),"Loss is terminal")

func _pass():
	for i in Map.SPILL_SITES:
		var g:=_road()
		var p:=Map.road[i]
		_check(Map.valve(p+Vector2(2.25,0))==i and Map.valve(p+Vector2(2.26,0))<0,"Valve snap boundary")
		_check(g.use_spill(p+Vector2(0,1.8)) and Vector2(g.spill.x,g.spill.z)==p,"Shoulder valve releases water at road center")
		_check(g.spill.radius==5.5 and g.spill.time==10. and g.water==19,"Valve lasts twice as long at normal cost")
		var unit:=_unit(g,"r",3)
		unit.x=p.x+5.45
		unit.z=p.y
		_check(g._wet(unit),"Boosted reach")
		unit.x=p.x+5.6
		_check(not g._wet(unit),"Boosted limit")
		g.step(10)
		_check(not g.spill,"Reservoir drains")
	for wave in [5,6]:
		var g:=_road()
		g.wave=wave
		var rider:=_unit(g,"b",10)
		rider.weave=.8
		_check(is_equal_approx(g._drive(rider),4.3*(1.4 if wave==6 else 1.)),"Fast shoulder starts wave six")
		rider.weave=0.
		_check(g._drive(rider)==rider.speed,"Speed boost ends with pass")
	for wave in [4,7,8,10]:
		var g:=_road()
		g.wave=wave
		var glider:=_unit(g,"k",0)
		var duration:float=g._distances.back()/Map.glide_ratio(wave)/glider.speed
		g.step(duration*.5)
		_check(absf(glider.distance-g._distances.back()*.5)<.18,"Air priority uses progress toward depot")
		_check(glider.z< -2.8 if wave>=8 else glider.z> -1.,"Approach switches from lake to ridge")
		g.step(duration*.5+.02)
		_check(g.water==19 and not g.enemies and duration<21,"Shortcut exits exactly once")
	var sim:=_road()
	var pump:Vector2=Map.SCENERY[3][1]
	var a:=pump-Vector2(1.9,0)
	var b:=pump+Vector2(1.9,0)
	_check(not Map.line_clear(a,b) and Map.line_clear(a+Vector2.UP,b+Vector2.UP),"Pump shadow and clear tangent")
	var car:=_unit(sim,"r",5)
	car.x=b.x
	car.z=b.y
	sim._place(a,"repeater")
	sim._place(a,"mortar")
	_check(sim._target(sim.towers[0]).is_empty() and sim._target(sim.towers[1])==car,"Only lobbed shot clears pump")
	car.type="kite"
	_check(sim._target(sim.towers[0])==car and not sim._target(sim.towers[1]),"Air ignores scenery")
