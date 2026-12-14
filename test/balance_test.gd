extends SceneTree
## Replay the four-tower opening that previously cleared every enemy unattended.
## Compare exactly the same purchases with a single player decision on wave 10.
const Game = preload("res://src/game.gd")
const Map = preload("res://src/map.gd")
var checks := 0
var failed := 0

func _initialize():
	quit(1)
	var air: String = Game.WAVES[8].formation
	check(air.count("kkkkkkk")==3 and air.count("k")==21,"Three flights of seven in Dust ceiling")
	check(Game.WRECK_BASE==6 and Game.WRECK_STEP==4 and Game.WRECK_CAP==22,"Four light passes more than triple the base")
	var passive := replay(false)
	var active := replay(true)
	check(passive.phase=="lost" and active.phase=="won","A timely spill can rescue the four-tower strategy")
	check(active.water==16,"Three air leaks and one spill")
	print("Balance: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)

func check(condition:bool, message:String):
	checks+=1
	if not condition:
		failed+=1
		push_error(message)

func replay(intervene:bool) -> Game:
	var g := Game.new()
	var orders := [[1,1],[2,"mortar"],[2,1],[2,1],[1,1],[3,"mortar"],[3,1],[3,1],[6,"mortar"],[4,1],[4,1]]
	var cues:=0
	var spills:=0
	var air_leaks:=0
	var boss:Dictionary
	for wave in range(1,11):
		while orders:
			var order:Array=orders.front()
			if order[1] is String:
				if not g.build(Map.sites[order[0]],order[1]): break
			elif not g.upgrade(order[0],order[1]): break
			orders.pop_front()
		check(g.start_wave() and g.wave==wave,"Start next convoy")
		for i in 560:
			if g.phase!="wave": break
			if wave==10:
				for e in g.enemies:
					if e.type!="boss": continue
					boss=e
					if intervene and g.charged and e.warning>0:
						if g.use_spill(Vector2(e.x,e.z)): spills+=1
			g.step(.25)
			for e in g.events:
				if e.kind=="warning":
					cues+=1
					check(e.x>=Game.VISIBLE_FROM,"All ram warnings begin on screen")
				if e.kind=="leak" and wave==9: air_leaks+=1
			g.events.clear()
		check(g.phase!="wave","Every convoy resolves")
		if g.phase!="build": break
	check(air_leaks==3,"A lone damage-specialized Sky dish now leaks three units")
	check(orders.is_empty() and g.towers.size()==4 and g.ledger.spent==1370,"Fixed budget and final loadout")
	check(cues>0 and spills==int(intervene),"One intervention distinguishes the two runs")
	check(not boss.is_empty() and (boss.hp<=0)==intervene,"Ram outcome depends on the water decision in this fixture")
	print("Four towers, spill=%s, %s, water=%d, cash=%d, boss hp=%d"%[intervene,g.phase,g.water,g.scrap,boss.hp])
	return g
