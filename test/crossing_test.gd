extends SceneTree
## The Pass has one queue and two visits to the same patch of road.
const Game := preload("res://src/game.gd")
const Traffic := preload("res://src/rules/pass_traffic.gd")
var failed := 0
var checks := 0

func _initialize():
	quit(1)
	_survey()
	_clearances()
	for arm in 2:
		_salvage(arm)
		_right_of_way(arm)
		_rescue(arm)
		_spill(arm)
	_round_trip()
	print("Level crossing: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))

func check(ok: bool, label: String):
	checks += 1
	if not ok:
		failed += 1
		push_error(label)

func _road() -> Game:
	var g:=Game.new()
	g.towers.clear()
	g.start_wave()
	g._spawn_in = 115.
	return g

func _unit(g:Game,key:String,m:float) -> Dictionary:
	var e:=g._make_enemy(g.convoy[key],999)
	e.distance=m
	g._position(e)
	return e

func _survey():
	var map:=Game.Map.new()
	check(map.distances.back()>85.30*1.5 and map.distances.back()<85.30*2,"Longer journey")
	# Keep the historic Glider threshold survey for restored shifts. New
	# crews also need safe clearance for the completed deck. Account for
	# each lost grid cell so changing either survey trips this regression.
	var protected:={"Crew fence":49,"Works apron":8,"Workshop eave":4,
		"Too close to the rocks":10}
	var fresh:=0
	var saved:=0
	for x in range(-103,104):
		for z in range(-46,47):
			var p:=Vector2(x,z)*.25
			var why:=map.reason(p)
			if why.is_empty():
				fresh+=1
				saved+=1
			elif protected.has(why) and map.reason(p,true).is_empty():
				protected[why]-=1
				saved+=1
	check(saved*.0625==292.8125,"Existing crew survey: %d quarter-metre cells"%saved)
	check(fresh*.0625==288.375,"New purchase survey: %d quarter-metre cells"%fresh)
	for why in protected:
		check(protected[why]==0,"%s clearance changed by %d cells"%[why,-protected[why]])
	check(map.sites.size()==18 and map.sites.all(func(p):return map.buildable(p)),"All surveyed placements legal")
	check(map.road[map.Pass.CROSSING.x]==map.road[map.Pass.CROSSING.y] and map.road[map.Pass.CROSSING.x]==Vector2.ZERO,"Both visits cross the same plate")
	check(map.spill_site(Vector2.ZERO),"The crossing accepts a spill from either approach")

func _salvage(arm:int):
	var g:=_road()
	var cuts:PackedFloat64Array=g.map.traffic.cuts
	var first:=cuts[arm]
	var second:=cuts[1-arm]
	g._kill(_unit(g,"h",first+.4))
	var w:Dictionary=g.wrecks.front()
	var runner:=_unit(g,"r",second-.3)
	check(g._drive(runner)<runner.speed,"A wreck slows traffic from the other approach")
	g.step(.3)
	check(w.value==Game.WRECK_BASE+Game.WRECK_STEP,"One strip from the crossing")
	# Revisit with the same id after a loop, with the budget spent.
	runner.distance=first-.1
	runner.delay=Game.DELAY_LIMIT
	runner.segment=0
	g._position(runner)
	check(g._drive(runner)==runner.speed,"A loop never refreshes the delay allowance")
	g.step(.25)
	check(w.value==Game.WRECK_BASE+Game.WRECK_STEP,"Same chassis cannot strip again")
	check(g.collect(w.id) and not g.collect(w.id) and g.pickups.saved==1 and g.ledger.salvage==w.value,
		"One wreck has one receipt")
	g=_road()
	g._kill(_unit(g,"h",first-.19))
	w=g.wrecks.front()
	_unit(g,"c",second-1.5)
	check(g.contested(w),"An approaching Auger on either leg keeps the crew off the road")
	g.step(.9)
	check(not g.wrecks and not g.collect(w.id) and g.pickups.crushed==1,"A heavy on the other pass crushes once")
	g=_road()
	g._kill(_unit(g,"h",first+Traffic.PATCH+.03))
	_unit(g,"h",second-.2)
	g.step(.2)
	check(g.wrecks.size()==1 and not g.pickups.crushed,"Only the shared patch can be crushed across lanes")

func _right_of_way(arm:int):
	var g:=_road()
	var cuts:PackedFloat64Array=g.map.traffic.cuts
	var occupied:=cuts[arm]
	var other:=cuts[1-arm]
	var front:=_unit(g,"r",occupied)
	var car:=_unit(g,"r",other-Traffic.STOP)
	Game._slow(car,.35,5.)
	var heavy:=_unit(g,"h",car.distance-Game._gap(car,g.convoy.h))
	var rider:=_unit(g,"b",car.distance-.1)
	g.enemies.sort_custom(g._ahead)
	g.step(.5)
	check(car.pushing and car.jammed and car.distance<=other-Traffic.STOP,"Heavy cannot shunt the queue through another train")
	check(car.distance-heavy.distance>=Game._gap(car,heavy)-.00001,"Shunt preserves room at stop bar")
	check(rider.distance<=other-Traffic.STOP and rider.weave>0.6,"Shoulder traffic waits as well")
	check(front.distance>occupied,"Through traffic has right of way")
	g.step(6.)
	check(car.distance>other+Traffic.STOP and heavy.distance>other and rider.distance>other,"Waiting queue clears")
	check(car.delay>0 and car.delay<=Game.DELAY_LIMIT,"Waiting counts towards one chassis budget")
	g=_road()
	var a:=_unit(g,"r",cuts[1]-Traffic.STOP)
	var b:=_unit(g,"r",cuts[0]-Traffic.STOP)
	g.step(.3)
	check((a.distance>cuts[1]-Traffic.STOP)!=(b.distance>cuts[0]-Traffic.STOP),"Simultaneous arrivals cannot both enter")
	g.step(5.)
	check(a.distance>cuts[1] and b.distance>cuts[0],"A tie does not deadlock")

func _rescue(arm:int):
	var g:=_road()
	var cuts:PackedFloat64Array=g.map.traffic.cuts
	var first:=cuts[arm]
	var second:=cuts[1-arm]
	g._kill(_unit(g,"h",first+.3))
	var w:Dictionary=g.wrecks.front()
	w.value+=Game.WRECK_STEP
	var picker:=_unit(g,"s",second-1.4)
	var truck:=_unit(g,"r",first-Traffic.STOP)
	g.enemies.sort_custom(g._ahead)
	g.step(1.)
	check(picker.hook==w.id and w.owner==picker.id and not w.hooked,"Picker across the plate must still wind the hook")
	g.step(1.1)
	check(picker.tow==w.id and w.hooked and absf(w.distance-second)<1.,"Load pivots onto the correct arm")
	g.step(2.35)
	check(picker.distance>second+Traffic.STOP and truck.distance<=first-Traffic.STOP,"Trailer holds the stop bar")
	g._kill(picker)
	check(g.collect(w.id) and g.ledger.salvage==Game.WRECK_BASE+Game.WRECK_STEP,"Killed claimant drops the original load")
	g.step(.35)
	check(truck.distance>first-Traffic.STOP,"Rescue immediately unblocks the crossing")
	g=_road()
	g._kill(_unit(g,"h",first-.2))
	picker=_unit(g,"s",second+.01)
	g.step(.25)
	check(picker.hook==-1,"Picker ahead of the crossing cannot steal backwards")

func _spill(arm:int):
	var g:=_road()
	var cuts:PackedFloat64Array=g.map.traffic.cuts
	g._kill(_unit(g,"h",cuts[arm]+.22))
	var w:Dictionary=g.wrecks.front()
	var boss:=_unit(g,"X",cuts[1-arm]-4.2)
	g.step(Game.TICK)
	check(boss.warning>0,"Collector sees a wreck on the opposite approach")
	var picker:=_unit(g,"s",cuts[arm]-1.4)
	g.enemies.sort_custom(g._ahead)
	g.step(.15)
	check(picker.hook==w.id,"Picker winds while the other queue sees the Toll collector")
	check(g.use_spill(Vector2.ZERO) and g.spill.duration==Game.SPILL_SECONDS,
		"A spill at the junction covers both approaches with normal duration")
	check(not boss.warning and picker.hook==-1 and w.owner==-1,
		"One spill cancels claims on both arms")
	check(g.collect(w.id) and g.pickups.saved==1,"Claimed wreck is still redeemable")

func _round_trip():
	var g:=_road()
	var cuts:PackedFloat64Array=g.map.traffic.cuts
	g._kill(_unit(g,"h",cuts[0]))
	var w:Dictionary=g.wrecks.front()
	var car:=_unit(g,"r",cuts[0]-.8)
	g.step(.8)
	var first_delay:float=car.delay
	check(first_delay>0 and w.passed.has(car.id),"First visit brakes on the plate")
	for i in 360:
		if car.distance>=cuts[1]+2.4 or car not in g.enemies:break
		g.step(.25)
	check(car.distance>cuts[1] and car.delay>first_delay and w.value==Game.WRECK_BASE+Game.WRECK_STEP,
		"A full reservoir loop brakes twice and strips once")
	check(g.collect(w.id) and not g.collect(w.id),"Loop does not duplicate ownership")

func _clearances():
	var map:=Game.Map.new()
	const Service=preload("res://src/pass_service.gd")
	const Joint=Game.Map.Pass.CROSSING
	var south:=map.road[Joint.x-1].direction_to(map.road[Joint.x+1])
	var west:=map.road[Joint.y-1].direction_to(map.road[Joint.y+1])
	check(south.dot(Vector2.DOWN)>.999 and west.dot(Vector2.LEFT)>.999,"Straight through the box on both visits")
	check(map.reason(Vector2(2.04,2.06))=="Keep the crossing in sight","Leave the observation triangle clear")
	check(map.DEPOT.distance_to(map.SCENERY[11][1])>3.75,"Release scale outside the tank farm")
	for fixture in map.SCENERY:
		var dry:=100.
		var air:=100.
		for lane in [map.road,map.ridge,map.sky]:
			for point:Vector2 in lane:
				var gap:float=((point-fixture[1]).rotated(fixture[3]).abs()-fixture[2]).max(Vector2.ZERO).length()
				if is_same(lane,map.road): dry=minf(dry,gap)
				else: air=minf(air,gap)
		check(dry>1.39,"Passing shoulder past "+fixture[0])
		check(air>.89,"Both Glider approaches clear "+fixture[0])
	var radius:=100.
	for i in range(1,map.road.size()-1):
		var a:=map.road[i]-map.road[i-1]
		var b:=map.road[i+1]-map.road[i]
		radius=minf(radius,a.length()*b.length()*(a+b).length()/maxf(.000001,2.*absf(a.cross(b))))
	check(radius>1.69,"Neither shoulder folds back on the wall and yard turns")
	for p in Service.BANK:
		check(not map.buildable(map.LAKE+p*Service.SHORE_SCALE),"Footings respect the actual waterline")
	for path in Service.TRAILS+Service.MAIN+[Service.WASH]:
		for p in path:
			check(not map.buildable(p),"Keep access, water and utility lines clear")
	for i in [60,622]:
		check(Service.near(map.road[i],Service.WASH,.32),"Culvert sits on the crossing of road and wash")
