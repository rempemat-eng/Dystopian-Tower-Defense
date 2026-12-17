extends SceneTree
## Compare the same load, water supply and repair budget with and without
## each fitting. Exercise the actual timer and transaction boundaries.
const Game = preload("res://src/game.gd")
var checks := 0
var failed := 0


func _initialize() -> void:
	quit(1)
	_backflush()
	_quick_winch()
	_other_salvage()
	_reserve_tank()
	print("Fittings: %d checks, %d failed" % [checks, failed])
	quit(1 if failed else 0)


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		push_error(label)


func _backflush() -> void:
	for kit in [0, 1, 3]:
		for section in [91, 105]:
			var g := Game.new(0, 1, kit)
			var point := g.map.road[section]
			var duration := Game.SPILL_SECONDS * (2.0 if kit == 3 else 0.5 if kit == 1 else 1.0)
			var radius := Game.SPILL_RADIUS * (1.5 if kit == 1 else 1.0)
			var cost:int=Game.Spells.COSTS[0]*(2 if kit==3 else 1)
			g.start_wave()
			g._spawn_in=100.
			g.water=1
			g.scrap=cost-1
			check(g.spill_cost()==cost and not g.use_spill(point) and g.charged and g.scrap==cost-1,"A failed call never spends scrap")
			g.scrap+=1
			check(g.use_spill(point) and g.water==1 and g.scrap==0 and g.events.back().value==cost,"Charge the advertised scrap once, even at one water")
			check(g.spill.radius == radius and g.spill.duration == duration, "The fitting changes only its own spill dimensions")
			g.step(duration - Game.TICK)
			check(not g.spill.is_empty(), "Water covers the road until the last tick")
			g.step(Game.TICK)
			check(g.spill.is_empty() and not g.charged, "Drying out cannot recharge the valve")
	var relief := Game.new(0, 0, 3)
	var at := Vector2.ZERO
	relief.water = 1
	relief.start_wave()
	var price:int=Game.Spells.COSTS[0]*2
	relief.scrap=price
	check(not relief.use_spill(relief.map.LAKE) and relief.scrap==price and relief.charged,"A miss preserves scrap and readiness")
	check(relief.spill_cost()==price and relief.use_spill(at) and relief.water==1 and relief.spill.duration==2.*Game.SPILL_SECONDS,
		"Relief uses the same price, doubled by Backflush")
	relief._finish_wave()
	relief.start_wave()
	var before:=relief.scrap
	check(relief.spell_cooldown("spill")==0. and relief.spill_cost()==price,"New wave resets time, not price")
	relief.scrap=before+price
	check(relief.use_spill(at) and relief.scrap==before and relief.water==1,"Next wave pays the same advertised price")


func _load(g: Game) -> Dictionary:
	g._kill(g._make_enemy(g.convoy.h, 1))
	var w := g.wrecks.back() as Dictionary
	w.x = 1.0
	w.z = 0.0
	w.value = Game.WRECK_CAP
	return w


func _quick_winch() -> void:
	for kit in [0, 4]:
		var g := Game.new(0, 1, kit)
		g._place(Vector2.ZERO, "winch")
		g.toggle_reel(2)
		g.start_wave()
		g._spawn_in = 100.0
		var line := g.tower_at(2)
		var wreck := _load(g)
		var funds := g.scrap
		var wait := 1.0 if kit == 4 else 2.25
		var paid := 18 if kit == 4 else 42
		g.step(wait - Game.TICK)
		check(g.reel_seconds() == wait and not line.salvage and wreck.value == 42, "A winding line never devalues the loose wreck")
		g.step(Game.TICK)
		check(g.scrap == funds + paid and g.ledger.salvage == paid and line.salvage == paid,
			"Bank and award the same price at the exact pull time")
		check(g.events.back().value == paid and g.events.back().reel == line.id and not g.collect(wreck.id),
			"Show the amount actually reeled and prevent a second payment")
		wreck = _load(g)
		g.step(wait - Game.TICK)
		check(g.collect(wreck.id) and not g.events.back().has("reel"), "A last-tick manual pickup beats the line")
		g.step(Game.TICK)
		check(g.ledger.salvage == paid + 42 and line.salvage == paid and g.pickups.saved == 2,
			"Clicking a rich load still pays its full value and no extra reel award")


func _other_salvage() -> void:
	var g := Game.new(0, 0, 4)
	g.start_wave()
	g._spawn_in = 100.0
	_load(g)
	g.step(Game.SWEEP_SECONDS)
	check(g.events.back().get("sweep", false) and g.ledger.salvage == 42, "The sweep crew keeps its ordinary payout")
	g = Game.new(2, 1, 4)
	g.start_wave()
	var load := _load(g)
	load.value = Game.WRECK_BASE
	check(g.rules.bank(g, load.id) and g.ledger.salvage == 42, "The Exchange crane still pays the full load")


func _reserve_tank() -> void:
	for kit in [0, 5]:
		var g := Game.new(0, 2, kit)
		var costs := [40] if kit == 5 else [80, 125, 180]
		g.water = 10
		g.wave = Game.REPAIR_WAVE - 1
		check(g.repair_limit() == costs.size() and not g.repair(), "The tank cannot bypass crew arrival")
		g.wave += 1
		g._spend(g.scrap - costs[0] + 1)
		check(not g.repair() and not g.repairs and not g.ledger.repairs, "One scrap short leaves all repairs available")
		g._earn("bounty", 1)
		var total := 0
		for price in costs:
			if total: g._earn("bounty", price)
			check(g.repair_cost() == price and g.repair() and not g.scrap, "Spend the exact listed repair price")
			total += price
		check(g.water == 10 + costs.size() and g.ledger.repairs == total and g.repair_cost() == 0, "Each paid repair restores one water")
		g._earn("bounty", 500)
		g.start_wave()
		check(not g.repair() and g.scrap == 500 and g.repairs == costs.size(), "A new wave and more money cannot replenish a spent tank")
