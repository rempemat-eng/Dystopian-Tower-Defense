extends SceneTree
## Isolate decisions within range of one tower. Game supplies real enemy and
## refit state. Deliberate geometry below avoids coupling tests to wave order.
const Game = preload("res://src/game.gd")
var g: Game
var tower: Dictionary
var checks := 0
var failed := 0


func _initialize() -> void:
	quit(1)
	_priority()
	_snapshots()
	_ratchet()
	_comb()
	_stovepipe()
	_cover()
	_tow_hook()
	_sight()
	_pitch()
	_flak()
	_rack()
	_watch()
	_standpipe()
	_displacement()
	_plates()
	_integration()
	print("Combat: %d checks, %d failed" % [checks, failed])
	quit(1 if failed else 0)


func check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		push_error(what)


func setup(type: String, level := 1, branch := 0) -> void:
	g = Game.new()
	g.towers.clear()
	g._place(Vector2.ZERO, type)
	tower = g.towers[0]
	g.scrap = 10000
	for i in level - 1:
		g.upgrade(tower.id, branch)


func unit(key: String, x: float, hp := 1000) -> Dictionary:
	var enemy := g._make_enemy(Game.CONVOY[key], hp)
	enemy.x = x
	enemy.z = 0.0
	enemy.distance = 100.0 - enemy.id
	return enemy


func shoot() -> void:
	tower.cooldown = 0.0
	g._shoot(tower)


func _priority() -> void:
	setup("repeater")
	var lead := unit("r", 0.5, 90)
	var large := unit("h", 1.2, 140)
	var small := unit("b", 2.8, 40)
	var last := unit("s", tower.range, 78)
	var outside := unit("X", tower.range + 0.01, 800)
	var buried := unit("c", 2.0, 1)
	buried.burrowed = true
	var expected := {"first": lead, "last": last, "strongest": large, "weakest": small}
	for order in expected:
		check(g.set_priority(tower.id, order) and g._target(tower).id == expected[order].id,
			"Priority %s excludes buried and distant vehicles" % order)
	check(not g.set_priority(tower.id, "random") and tower.priority == "weakest" and not g.set_priority(-1, "last"),
		"Reject invalid choices and unavailable towers without mutation")
	large.hp = 19
	check(g._target(tower).id == large.id, "Weakest uses current HP")
	g.set_priority(tower.id, "strongest")
	check(g._target(tower).id == lead.id, "Strongest uses current HP")
	last.hp = lead.hp
	check(g._target(tower).id == lead.id, "HP ties favor the front")
	g.upgrade(tower.id, 1)
	check(tower.priority == "strongest", "Refit preserves target order")
	g._place(Vector2(0, 3), "sight")
	check(g.towers.back().priority == "smart", "Priority is local to one tower")
	g.phase = "won"
	check(not g.set_priority(tower.id, "first"), "No orders after victory")
	for type in Game.TYPES:
		check(Game._targetable(type, unit("k", 2.0)) == (type in ["flak","watch","repeater"]), "Air target rules for " + type)
		check(not Game._targetable(type, buried), "Buried drill without a listening set against " + type)
		outside.x = Game.VISIBLE_FROM - 0.01
		check(not Game._targetable(type, outside), "Viewport gate for " + type)


func _snapshots():
	var names:={}
	check(Game.TYPES.size()==10,"Ten catalogue entries")
	for type in Game.TYPES:
		for branch in 2:
			var cap:Dictionary=Game.BRANCHES[type][branch]
			check(not names.has(cap.cap_name) and not cap.cap_description.is_empty(),"Distinct capstone "+cap.cap_name)
			names[cap.cap_name]=true
			for level in [1,2,3]:
				setup(type,level,branch)
				var spec:=Game.stats(type,level,branch)
				check(tower.damage==spec.damage and tower.range==spec.range and tower.rate==spec.rate,"Live values match card "+type)
				check(spec.min_damage<=spec.damage and spec.max_damage>=spec.damage,"Damage bounds "+type)
				if type=="comb":
					check(tower.detector and not g.set_priority(tower.id,"last"),"A deployed strip has no target order")
					continue
				var victim:=unit("k" if type=="flak" else "r",tower.range)
				shoot()
				check(g.events and g.events.front().level==level and tower.cooldown>0.,"Live cue "+type)
				if type=="mortar":settle()
				var hits:=2 if type=="rack" and tower.branch!=1 else 1
				check(1000-victim.hp==hits*spec.damage,"Advertised opening hit %s L%d B%d"%[type,level,branch])

func settle():
	for frame in 26:g._effects_step()

func _ratchet():
	# Both upgrades may be purchased before the next trigger cycle.
	setup("repeater")
	g.phase="wave"
	var old_cab:=unit("r",1.,1)
	var next_cab:=unit("r",2.)
	old_cab.jammed=true
	next_cab.jammed=true
	shoot()
	check(g.upgrade(tower.id,0) and g.upgrade(tower.id,0),"Refit twice after a jammed target falls")
	shoot()
	check(tower.focus==2 and next_cab.hp==1000-tower.damage,"Double clutch retains the last cab across a live refit")
	setup("repeater",3,0)
	var one:=unit("r",1.)
	var two:=unit("r",2.)
	one.jammed=true
	two.jammed=true
	for i in 4:shoot()
	var fast:float=tower.cooldown
	one.hp=1
	shoot()
	shoot()
	check(tower.focus==6 and tower.cooldown==fast and two.hp==1000-tower.damage,"Double clutch carries cadence to the next jammed cab")
	var fresh:=unit("r",2.5)
	two.hp=1
	shoot()
	shoot()
	check(tower.focus==1 and tower.cooldown>fast and tower.lock==fresh.id,"A new unqueued target resets the rhythm")
	setup("repeater",3,1)
	var lead:=unit("r",1.)
	var spare:=unit("r",2.)
	var air:=unit("k",3.)
	shoot()
	check(spare.hp==1000 and air.hp==lead.hp and lead.hp==1000-tower.damage,"Split shift covers a second target, air first")
	g.enemies.erase(spare)
	g.enemies.erase(lead)
	shoot()
	check(air.hp==1000-2*tower.damage,"Single targets never take both shifts")

func _comb():
	for branch in 2:
		setup("comb",3,branch)
		var mark:Dictionary=tower.strip
		check(mark and tower.teeth==5,"Stock deployment and visible section count")
		var ride:=unit("b",0.)
		ride.distance=mark.distance+.01
		ride.prior=ride.distance
		ride.weave=.95
		tower.deploy=1.
		Game.Crews.strip(g,tower)
		check(tower.teeth==5,"An existing queue cannot spend a strip by proximity")
		ride.prior=ride.distance-.1
		Game.Crews.strip(g,tower)
		check((ride.hp<1000)==(branch==0) and ride.has("lane_lock")==(branch==0),"Only Both verges catches riders on the shoulder")
		var truck:=unit("h",1.)
		truck.distance=ride.distance
		truck.prior=ride.prior
		Game.Crews.strip(g,tower)
		check(truck.drag==.45 and (branch==0 or tower.teeth==0 and truck.no_shunt),"Axle stop spends every tooth on a heavy")
		if branch==1:
			var traffic=preload("res://src/grade_traffic.gd")
			check(traffic.cancel_shunt(g,truck) and not traffic.cancel_shunt(g,truck),"A strip cancels a single shunt")
		g.enemies.clear()
		for i in 60:Game.Crews.strip(g,tower)
		check(tower.teeth==5,"Gap restores strip")
		var auger:=unit("c",1.)
		auger.distance=ride.distance
		auger.prior=ride.prior
		auger.burrowed=true
		Game.Crews.strip(g,tower)
		check(auger.hp==1000 and tower.teeth==5,"Augers pass below the strip")
		auger.distance=mark.distance-.02
		auger.dig_end=mark.distance+.02
		auger.dig_time=Game.TICK
		g._advance_vehicle(auger,auger.dig_end)
		Game.Crews.strip(g,tower)
		check(not auger.burrowed and auger.hp==1000 and tower.teeth==5,"The final underground step clears the teeth")
		mark.distance+=.04
		g._advance_vehicle(auger,auger.distance+.04)
		Game.Crews.strip(g,tower)
		check(auger.hp<1000 and tower.teeth<5,"The next surface step catches a strip")
	g=Game.new(3)
	g._place(g.map.road[g.map.equipment.bank_stations[0]],"comb")
	tower=g.towers.back()
	tower.teeth=2
	g.rules.ticks=360
	Game.Crews.strip(g,tower)
	check(tower.retracted and tower.teeth==2,"High water retracts the strip")
	g.phase="wave"
	g.rules.pump(g,0)
	Game.Crews.strip(g,tower)
	check(not tower.retracted and tower.teeth==2,"Pumping restores the unspent length")

func _stovepipe():
	setup("mortar",3,0)
	var runner:=unit("b",1.)
	check(not g._target(tower),"Minimum range is enforced")
	runner.x=3.
	shoot()
	check(runner.hp==1000 and g.pending.size()==1,"A lob takes time to arrive")
	runner.x=7.
	settle()
	check(runner.hp==1000 and not g.pending,"Incoming damage belongs to the old position")
	runner.x=3.
	g.set_priority(tower.id,"first") # Isolate the named impact from automatic target selection.
	runner.jammed=true
	var truck:=unit("h",4.5)
	truck.jammed=true
	shoot()
	settle()
	check(runner.hp==1000-tower.max_damage and truck.hp==1000-roundi(tower.damage*1.15),"Jam bonus distinguishes direct and heavy splash")
	check(g.pending.size()==1 and g.pending[0].x==truck.x,"Aftershock follows the remaining tail")
	settle()
	check(not g.pending and runner.hp<1000-tower.max_damage,"No recursive aftershock")
	setup("mortar",3,1)
	var auger:=unit("c",2.)
	auger.burrowed=true
	shoot()
	check(g.pending and auger.get("inspected",false),"Listening can locate the drill")
	settle()
	check(auger.hp==1000-roundi(tower.damage*1.25) and auger.burrowed and not Game._targetable("repeater",auger),"Sounding line hits below ground without revealing the cab")
	var hp:int=auger.hp
	shoot()
	auger.burrowed=false
	settle()
	check(auger.hp==hp-tower.damage,"No underground bonus on a surfaced cab")
	g=Game.new(3)
	var crossing:=unit("c",7.25)
	crossing.z=.4
	crossing.segment=118
	crossing.burrowed=true
	check(g._deck_shields(crossing),"The lower crossing is shielded by the deck")
	g._impact({"kind":"lob","sound":true,"x":crossing.x,"z":crossing.z,"height":0.,
		"tower":tower,"target":crossing.id,"damage":tower.damage,"level":3,"branch":1,"radius":2.4,"jam":false})
	check(crossing.hp==1000,"Even a Listening round cannot fall through the deck")

func _cover():
	setup("mortar",2,1)
	var pump:Vector2=g.map.SCENERY[3][1]
	tower.x=pump.x-2.
	tower.z=pump.y
	g.set_priority(tower.id,"first") # Isolate the named impact from automatic target selection.
	var direct:=unit("r",pump.x+2.)
	var inside:=unit("r",direct.x+tower.radius*.5-.01)
	var edge:=unit("r",direct.x+tower.radius*.5+.01)
	for e in g.enemies:e.z=pump.y
	shoot()
	check(tower.cooldown>1./tower.rate and g.events.front().radius==tower.radius*.5,"Cover delays correction and halves visible blast")
	settle()
	check(inside.hp<1000 and edge.hp==1000,"Blast and impact marker agree")
	edge.height=2.3
	edge.x=direct.x
	shoot()
	settle()
	check(edge.hp==1000,"No splash through an upper deck")

func _tow_hook():
	setup("winch",3,1)
	tower.reel=true
	var picker:=unit("s",1.)
	g._kill(unit("h",1.6))
	var load_mark:Dictionary=g.wrecks.front()
	g._start_hook(picker,load_mark)
	shoot()
	check(g.wrecks.is_empty() and tower.rescues==1 and g.ledger.salvage==Game.WRECK_BASE,"Right of way banks the claim exactly once")
	picker=unit("s",1.)
	g._kill(unit("h",1.5))
	load_mark=g.wrecks.front()
	g._start_hook(picker,load_mark)
	picker.tow=picker.hook
	picker.hook=-1
	load_mark.hooked=true
	g._hook(tower,picker)
	check(picker.tow>=0 and g.pickups.saved==1,"A moving tow still needs rescue")
	setup("winch",2,0)
	tower.reel=true
	var heavy:=unit("h",2.)
	shoot()
	g._kill(unit("h",1.8))
	g._reel()
	check(heavy.drag<1. and g.wrecks.front().reeling==-1,"One drum cannot reel while holding a heavy")
	heavy.burrowed=true
	Game.Crews.line(g,tower)
	g._reel()
	check(heavy.drag==1. and g.wrecks.front().reeling==tower.id,"A dive releases the line")
	setup("winch",3,0)
	g.set_priority(tower.id,"first") # Isolate the named impact from automatic target selection.
	var leader:=unit("b",1.)
	var rear:=unit("r",1.5)
	rear.distance=leader.distance-Game._gap(leader,rear)
	var before:float=leader.distance
	shoot()
	check(leader.distance==before and leader.drag==0.,"Blocked Run back becomes a hold")

func _sight():
	setup("sight",3,0)
	var heavy:=unit("h",1.)
	for tick in 3:shoot()
	check(heavy.drag==0. and tower.focus==2,"Still hand pins at full focus")
	var boss:=unit("X",2.)
	boss.armor=4
	g.enemies.erase(heavy)
	for tick in 3:shoot()
	check(not boss.armor and boss.hp==1000 and not boss.slow,"Two ordinary hits and a focused boss hit strip four plates")
	setup("sight",3,1)
	var a:=unit("r",1.)
	var off:=unit("r",3.)
	off.z=.6
	var behind:=unit("r",3.5)
	for i in 3:shoot()
	check(a.hp<behind.hp and behind.hp==1000-tower.damage and off.hp==1000,"Through ticket follows the line")
	a.burrowed=true
	shoot()
	check(tower.focus==0 and tower.lock!=a.id,"A broken sight line ends focus")

func _pitch():
	setup("pitch",3,0)
	var a:=unit("r",1.)
	var b:=unit("r",2.)
	b.z=-1.2
	a.jammed=true
	b.jammed=true
	var k:=unit("k",1.4)
	var aft:=unit("r",-1.5)
	g._kill(unit("h",1.5))
	var w:Dictionary=g.wrecks.front()
	shoot()
	check(a.has("burn") and not b.has("burn") and not k.has("burn") and aft.hp==1000,"Heat stays in its cone on the road")
	g._effects_step()
	check(b.has("burn") and a.radiated,"A jam spreads a burn once")
	var price:=Game.scorched_price(Game.WRECK_BASE)
	check(w.value==price and not g.collect(-1),"Scorch removes one quarter, rounding down lost scrap")
	shoot()
	check(w.value==price and g._burning.size()==2,"Repeat exposure refreshes one burn and never multiplies losses")
	var road:=unit("r",2.)
	road.distance=w.distance-.1
	g._cross(road,w.distance+.1)
	check(w.value==Game.scorched_price(Game.WRECK_BASE+Game.WRECK_STEP),"Earned crossings use the original value")
	g.spill={"x":a.x,"z":a.z,"radius":2.}
	g._effects_step()
	check(not a.has("burn") and not b.has("burn") and w.value<24,"Water douses without a refund")
	g.spill.clear()
	g._ignite(tower,a,true)
	g._effects_step()
	check(b.has("burn"),"A fresh Backdraught can spread again after dousing")
	setup("pitch",3,0)
	var first:=unit("r",1.)
	var second:=unit("r",1.5)
	g._ignite(tower,first,true)
	for i in 110:g._effects_step()
	first.jammed=true
	second.jammed=true
	g._ignite(tower,first,false)
	g._effects_step()
	check(not second.has("burn"),"An expired Backdraught cannot lend an unused jump to a later ordinary burn")
	setup("pitch")
	var drill:=unit("c",1.25)
	drill.distance=14.
	drill.hp=501
	shoot()
	check(drill.burrowed and not drill.has("burn") and not g._burning,"The heat that triggers a dive cannot start an underground burn")
	Game.Drill.advance(drill,Game.Drill.SECONDS)
	shoot()
	var at_surface:int=drill.hp
	for i in 110:g._effects_step()
	check(drill.hp<at_surface and not drill.has("burn") and not g._burning,"A fresh burn after resurfacing ticks and expires")
	setup("pitch",3,1)
	var victim:=unit("h",1.25,5)
	shoot()
	check(victim.hp<0 and g.wrecks.front().value==Game.WRECK_BASE,"Clean break leaves a clean wreck")
	var past:=unit("r",2.)
	shoot()
	check(past.hp==1000,"The jet stops at the first loose load")

func _flak():
	setup("flak",3,0)
	var first:=unit("k",2.)
	var car:=unit("r",2.)
	var second:=unit("k",2.2)
	var third:=unit("k",2.6)
	shoot()
	check(first.hp==second.hp and third.hp==first.hp and car.hp==1000,"Upper pair can catch three Gliders")
	var late:=unit("k",2.3)
	g._effects_step()
	check(late.hp==first.hp and not g.pending,"Second ceiling spends its burst once on another wing")
	setup("flak",3,1)
	var rider:=unit("b",1.)
	check(not g._target(tower),"Low pass leaves in-lane riders alone")
	rider.weave=.98
	check(g._target(tower)==rider,"Low pass covers the shoulder")
	var wing:=unit("k",3.)
	check(g._target(tower)==wing,"Gliders always get priority")

func _rack():
	setup("rack",3,0)
	var one:=unit("h",1.)
	var two:=unit("h",2.)
	shoot()
	check(one.hp==1000-2*tower.damage and two.hp==1000-tower.damage,"Freight order splits the rack across heavies")
	setup("rack",3,1)
	var boss:=unit("X",2.,3000)
	shoot()
	check(tower.reserve and boss.hp==3000-tower.damage,"Call box holds one charge")
	boss.warning=1.
	boss.claim=7
	g._shoot(tower)
	check(not tower.reserve and not boss.warning and not boss.has("claim") and g._interrupt_spent,"Last notice interrupts a warning during reload")
	boss.warning=2.
	boss.erase("call_spent")
	shoot()
	check(boss.warning>0.,"A second warning cannot be interrupted by the same crew")
	g._finish_wave()
	check(not g._interrupt_spent,"A new train restores the call")

func _watch():
	setup("watch",3,0)
	var wing:=unit("k",1.)
	var auger:=unit("c",2.)
	auger.burrowed=true
	var truck:=unit("h",2.4)
	shoot()
	check(wing.spot>0. and truck.spot>0. and not auger.has("spot") and tower.dealt==0,"Cross light tracks ground and air independently")
	setup("watch",3,1)
	var picker:=unit("s",1.)
	g._kill(unit("h",1.5))
	g._start_hook(picker,g.wrecks.front())
	shoot()
	g._place(Vector2.ZERO,"repeater")
	var ally:Dictionary=g.towers.back()
	g._hit(ally,picker,10)
	check(picker.hp==987 and ally.dealt==10 and tower.dealt==3,"Sighted damage credit never duplicates")
	check(picker.hook==-1 and tower.rescues==1 and not g.ledger.tags,"Roll call breaks the claim without extra scrap")

func _standpipe():
	setup("standpipe",3,0)
	var rider:=unit("b",1.)
	# The return pulse requires a real lane point. Reversal may now
	# pass former tunnel mouths instead of stopping at that boundary.
	rider.distance=15.
	g._position(rider)
	tower.x=rider.x-1.
	tower.z=rider.z+1.
	check(not g.use_surge(tower.id),"No reserve draw before dispatch")
	g.start_wave()
	g.water=1
	check(not g.use_surge(tower.id),"Never spend the last water")
	g.water=2
	check(g.use_surge(tower.id) and g.water==1 and g.charged and g.pending.size()==1,"Surge and Spillway are independent")
	check(not g.use_surge(tower.id) and rider.has("lane_lock"),"A surge cannot be spammed")
	var old:int=rider.hp
	for frame in 48:g._effects_step()
	check(rider.hp<old and not g.pending,"Return main catches traffic in the marked stretch")
	setup("standpipe",3,1)
	g.start_wave()
	g._kill(unit("h",1.5))
	var w:Dictionary=g.wrecks.front()
	g.dust.append({"x":2.,"z":0.})
	check(g.use_surge(tower.id) and w.protected and w.cooled and not g.dust,"Washdown can save one loose load and clear dust")
	for n in 2:
		var heavy:=unit("h",1.)
		heavy.distance=w.distance-.4
		g._cross(heavy,w.distance+.4)
		check(g.wrecks.size()==1-n,"One wash protects one crossing")

func _displacement():
	for stop in 4:
		g=Game.new(stop)
		var vehicle:=g._make_enemy(g.convoy.r,100)
		vehicle.distance=8.
		g._position(vehicle)
		vehicle.delay=11.9
		check(Game.Crews.displace(g,vehicle,1.5) and is_equal_approx(vehicle.delay,12.),"Backwards travel spends remaining delay")
		check(not Game.Crews.displace(g,vehicle,1.),"No travel after budget exhausted")
		vehicle.delay=0.
		var at:float
		match stop:
			0:at=g.map.traffic.cuts[0]
			1:at=g.map.merge
			2:at=g.map.distances[g.map.equipment.crossings[0]]
			_:at=g.map.distances[300]
		vehicle.distance=at+.04
		g._position(vehicle)
		check(not Game.Crews.displace(g,vehicle,2.),"A reverse cannot cross a junction, merge, rail or ramp at stop "+str(stop))

func _plates():
	setup("mortar",3,1)
	var boss:=unit("X",3.)
	boss.armor=2
	boss.jammed=true
	for i in 2:
		shoot()
		settle()
		check(boss.hp==1000 and boss.armor==1-i and g.events.back().kind=="plate","A plate absorbs the whole hit")
	shoot()
	settle()
	check(boss.hp==1000-tower.max_damage and not boss.armor,"Unarmoured Toll collector takes the jam bonus")


func _integration():
	setup("winch",1)
	tower.reel=true
	g.start_wave()
	g._kill(unit("h",1.5))
	g._reel()
	var car:=unit("r",1.)
	Game.Crews.line(g,tower)
	shoot()
	check(car.hp==1000 and tower.winding,"A single drum never interrupts its own reel")
	g.collect(g.wrecks.front().id)
	Game.Crews.line(g,tower)
	shoot()
	check(car.hp<1000 and not tower.winding,"A manual collection frees the drum for the next cab")
	setup("pitch",3,1)
	g._kill(unit("h",1.5))
	unit("r",3.)
	shoot()
	check(g.events.back().radius<1.5 and g.events.back().swing==0.,"A stopped jet and the visible cone end together")
	setup("standpipe",3,1)
	var heavy:=unit("h",2.)
	g._kill(unit("h",2.2))
	var load_mark:Dictionary=g.wrecks.front()
	load_mark.height=2.
	Game.Crews.wash(g,tower,heavy)
	check(not load_mark.get("cooled",false),"An ordinary wash cannot reach through the upper deck")
	setup("watch",3,1)
	var picker:=unit("s",1.)
	g._kill(unit("h",1.5))
	g._start_hook(picker,g.wrecks.front())
	shoot()
	g._place(Vector2.ZERO,"watch")
	g._shoot(g.towers.back())
	g._place(Vector2.ZERO,"repeater")
	g._shoot(g.towers.back())
	check(tower.rescues==1 and g.tower_at(3).rescues==0,"A weaker overlapping sighting cannot steal Roll call credit")
	setup("mortar",1)
	car=unit("r",3.)
	shoot()
	g.sell(tower.id)
	settle()
	check(car.hp==1000 and not g.pending,"A sale cancels the queued action")
	setup("rack",3,0)
	var first:=unit("h",2.)
	shoot()
	var other:=unit("h",1.)
	g._shoot(tower)
	check(first.hp==1000-2*tower.damage and other.hp==1000-tower.damage and not tower.rack,"Reserve follows a different arriving heavy")
