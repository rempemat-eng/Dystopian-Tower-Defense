extends SceneTree

const Game = preload("res://src/game.gd")
var Map := preload("res://src/map.gd").new()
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
			var crew:=g.loadout.duplicate()
			if type not in crew:crew[-1]=type
			_check(g.set_loadout(crew,true),"Stock or transferred "+type)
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
	var player=preload("res://test/defense.gd").new("Tow",true)
	var g:Game=player.g
	var total := 0.0
	var seen := {}
	var reversals := {}
	var peak := 0
	var pay := Game.START_SCRAP
	var names := []
	var water := 20
	var stalls := 0
	for wave in range(1,11):
		var config:Dictionary=Game.WAVES[wave-1]
		_check(config.name not in names and not config.name.is_empty(),"Distinct wave identity")
		names.append(config.name)
		player.prepare()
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
			var before:=g.water
			player.act()
			water-=before-g.water
			player.elapsed+=.25
			player.clock+=.25
			g.step(.25)
			ticks+=1
			peak=maxi(peak,g.enemies.size())
			var ahead := INF
			var car := {}
			for e in g.enemies:
				var last:float=seen.get(e.id,0.0)
				var max_step:float=.25*(e.speed*Map.glide_ratio(wave) if e.type=="kite" else maxf(5.8,e.speed*Game.SHOULDER_SPEED))
				# Run back can now move a light truck backwards. Each metre
				# must have a new, non-refundable entry in its delay budget.
				if e.distance<last:
					var reversed:float=last-e.distance
					var paid:float=(e.delay-reversals.get(e.id,0.))*e.speed
					if reversed>paid+.001 or reversed>2.151 or e.type in ["kite","boss"]:movement_ok=false
					if not g.towers.any(func(t):return t.type=="winch" and t.level==3 and t.branch==0):movement_ok=false
				reversals[e.id]=e.delay
				if e.delay>Game.DELAY_LIMIT or e.distance>ahead or e.distance>last+max_step+.001:movement_ok=false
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
		if g.phase=="build":
			pay+=Game.CLEAR_BONUS
			for w in g.wrecks.duplicate():
				if g.collect(w.id): pay+=w.value
			g.events.clear()
		_check(g.phase in ["won","build"] and count==resolved and not g.wrecks,"All traffic resolves before time limit")
		_check(movement_ok and count_ok,"Wave order, physical spacing and counts")
		_check(range_ok,"All shot origins and targets legal")
		_check(g.scrap==pay-g.ledger.spent-g.ledger.repairs and water==g.water,"Income, costs, spills and leaks balance")
		total+=ticks*.25
		print("Wave %02d %s %.2fs, %d scrap, %d water"%[wave,config.name,ticks*.25,g.scrap,g.water])
		if g.phase!="build": break
	print("Campaign %.2fs, %d units, peak %d, %d jams, %s"%[total,seen.size(),peak,stalls,g.ledger])
	_check(g.phase=="won" and seen.size()==470 and stalls>10,"Full campaign and meaningful congestion")
	_check(total>=720 and total<=900,"12–15 min of road time")
	_check(g.scrap<400 and g.ledger.tags>0 and g.ledger.salvage>0,"Uses income and buys until near depletion")
