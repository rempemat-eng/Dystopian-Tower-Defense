extends SceneTree

const Game = preload("res://src/game.gd")
const Map = preload("res://src/map.gd")
var checks := 0
var failed := 0


func _initialize() -> void:
	quit(1)
	_market()
	_unreinforced()
	_campaign()
	print("Stress: %d checks, %d failed" % [checks, failed])
	quit(1 if failed else 0)


func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		push_error(label)


func _market() -> void:
	# Buying both improvements and selling should never create money.
	for type in Game.TYPES:
		for branch in 2:
			var g := Game.new()
			var total: int = Game.TYPES[type].cost + Game.PRICES[type][0] + Game.PRICES[type][1]
			g.scrap = total
			_check(g.build(Map.sites[1], type) and g.upgrade(2, branch) and g.upgrade(2),
				"Both advertised upgrades affordable for %s branch %d" % [type, branch])
			_check(g.scrap == 0 and g.ledger.spent == total and g.tower_at(2).branch == branch,
				"Exact purchase price and choice preserved for %s branch %d" % [type, branch])
			var returned := floori(total * 0.65)
			_check(g.sell(2) and not g.upgrade(2) and not g.sell(2) and g.ledger.sales == returned
				and g.scrap == returned and returned < total, "Refund once at 65%% for %s" % type)


func _unreinforced() -> void:
	# A player who leaves only the free tower in play should lose, and the
	# simulation must stop changing money or water once that happens.
	var g := Game.new()
	for wave in 3:
		if not g.start_wave():
			break
		g.step(145)
	_check(g.phase == "lost" and g.water == 0, "The starter cannot defend the depot indefinitely")
	var before := g.scrap
	var events := g.events.size()
	g.step(145)
	_check(not g.use_spill(Map.road[20]) and not g.sell(1) and before == g.scrap and g.events.size() == events,
		"Defeat freezes combat and purchases")


func _campaign() -> void:
	# Input policy is recorded here so balance changes can be compared. Buy
	# between waves, and reinforce during the final approach as scrap arrives.
	var g := Game.new()
	var orders := [
		[2,"winch"],[3,"mortar"],[5,"repeater"],[2,0],[1,1],[3,0],[6,"arc"],
		[3,0],[4,0],[5,1],[8,"flare"],[6,0],[5,0],[1,0],[4,0],[6,0],[2,0],
		[9,"repeater"],[7,1],[7,0],[7,"mortar"],[8,0]
	]
	var total := 0.0
	var seen := {}
	var peak := 0
	var pay := Game.START_SCRAP
	var names := []
	var water := 20
	var stalls := 0
	for wave in range(1,11):
		var config:Dictionary=Game.WAVES[wave-1]
		_check(config.name not in names and not config.name.is_empty(),"Distinct wave identity")
		names.append(config.name)
		_buy(g,orders)
		if wave in [4,5,6,7]:
			_check(g.scrap < 135,"A midgame shop cannot fund every option")
		var count := g.remaining
		var resolved := 0
		var movement_ok := true
		var range_ok := true
		var count_ok := true
		var ticks := 0
		_check(g.start_wave() and g.wave==wave,"Start intended wave")
		while ticks<580 and g.phase=="wave":
			if wave==10 and ticks%40==0: _buy(g,orders)
			for w in g.wrecks.duplicate():
				if (w.owner>=0 and not w.hooked) or w.value>=Game.WRECK_BASE+2*Game.WRECK_STEP:
					g.collect(w.id)
			for e in g.enemies:
				if e.warning>0 and g.charged and wave==10:
					if g.use_spill(Vector2(e.x,e.z)): water-=1
			g.step(.25)
			ticks+=1
			peak=maxi(peak,g.enemies.size())
			var ahead := INF
			var car := {}
			for e in g.enemies:
				var last:float=seen.get(e.id,0.0)
				if e.distance>ahead or e.distance<last or e.distance>last+1.46: movement_ok=false
				seen[e.id]=e.distance
				ahead=e.distance
				if e.type not in ["kite","bike"]:
					if car and car.distance-e.distance<Game._gap(car,e)-0.0001: movement_ok=false
					car=e
			for event in g.events:
				match event.kind:
					"jam": stalls+=1
					"kill","salvage":
						pay+=event.value
						if event.kind=="kill": resolved+=1
					"leak":
						resolved+=1
						water-=event.value
					"shot":
						var t:=g.tower_at(event.tower_id)
						var reach:float=3.0 if event.jump else t.range
						if Vector2(event.x,event.z).distance_to(Vector2(event.tx,event.tz))>reach+.00001: range_ok=false
						if event.tx<Game.VISIBLE_FROM or t.type!=event.type or (event.flying and t.type=="mortar"): range_ok=false
			if g.phase=="wave" and g.remaining+resolved!=count: count_ok=false
			g.events.clear()
		if g.phase=="build": pay+=Game.CLEAR_BONUS
		_check(g.phase in ["won","build"] and count==resolved and not g.wrecks,"All traffic resolves before time limit")
		_check(movement_ok and count_ok,"Wave order, physical spacing and counts")
		_check(range_ok,"All shot origins and targets legal")
		_check(g.scrap==pay-g.ledger.spent and water==g.water,"Income, costs, spills and leaks balance")
		total+=ticks*.25
		print("Wave %02d %s %.2fs, %d scrap, %d water"%[wave,config.name,ticks*.25,g.scrap,g.water])
		if g.phase!="build": break
	print("Campaign %.2fs, %d units, peak %d, %d jams, %s"%[total,seen.size(),peak,stalls,g.ledger])
	_check(g.phase=="won" and seen.size()==468 and stalls>10,"Full campaign and meaningful congestion")
	_check(total>=720 and total<=900,"12–15 min of road time")
	_check(g.scrap<160 and g.ledger.tags>0 and g.ledger.salvage>0,"Uses income and buys until near depletion")


func _buy(g:Game, orders:Array):
	while orders:
		var order:Array=orders.front()
		if order[1] is String:
			if not g.build(Map.sites[order[0]],order[1]): break
		elif not g.upgrade(order[0],order[1]): break
		orders.pop_front()
