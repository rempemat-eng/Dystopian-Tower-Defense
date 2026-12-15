extends SceneTree
## Crew van guards. These tests jump to build intervals deliberately.
## The separate van replay buys the entire shift out of actual receipts.
const Game=preload("res://src/game.gd")
const Stock=Game.Stock
const VAN:=Game.CREW_VAN
var checks:=0
var failures:=0

func check(ok:bool,what:String):
	checks+=1
	if not ok:
		failures+=1
		push_error(what)

func _initialize():
	quit(1)
	_window()
	_posts()
	_pool()
	_repairs()
	print("Crew van: %d checks, %d failed"%[checks,failures])
	quit(int(failures>0))

func _window():
	var pool:=Stock.available(0,true)
	var g:=Game.new(0,1,VAN)
	var initial:=g.loadout.duplicate()
	for wave in range(1,6):
		g.wave=wave
		check(not g.relief_ready() and not g.dispatch_relief(1,"pitch",pool),"Closed before wave six")
	g.wave=6
	check(g.relief_ready() and g.can_release(1),"Van available at first break")
	for phase in ["wave","won","lost"]:
		g.phase=phase
		check(not g.relief_ready() and not g.dispatch_relief(1,"pitch",pool),"No dispatch in "+phase)
	g.phase="build"
	g.water=0
	check(not g.relief_ready(),"Empty reserve closes the order")
	g.water=20
	check(not g.can_release(-1) and not g.can_release(g.loadout.size()),"Keys must exist")
	check(not g.dispatch_relief(-1,"pitch",pool),"No negative subscript")
	check(not g.dispatch_relief(1,"pitch",Stock.available(0)),"Transfer requires clearance")
	check(not g.dispatch_relief(1,"spark",pool+["spark"]),"Retired keys rejected independently of clearances")
	check(not g.dispatch_relief(1,"mortar",pool),"No duplicate")
	check(not g.dispatch_relief(1,"comb",pool),"No empty change")
	check(not g.relieved and g.loadout==initial,"Invalid previews never spend the allowance")
	for kit in VAN:
		var other:=Game.new(0,1,kit)
		other.wave=8
		check(not other.dispatch_relief(1,"pitch",pool),"Van required")

func _posts():
	var g:=Game.new(3,1,VAN)
	var pool:=Stock.available(3)
	g.wave=Game.RELIEF_WAVE
	check(not g.can_release(0) and not g.dispatch_relief(0,"pitch",pool),"The starter occupies a Ratchet key")
	check(g.sell(1) and g.can_release(0),"Sale releases the key")
	var watch:=g.loadout.duplicate()
	for i in watch.size():g._place(Vector2(i*3.,0.),watch[i])
	check(not g.relief_ready(),"No unused key")
	g._place(Vector2(-3,0),watch[-1])
	check(g.sell(g.towers.back().id) and not g.can_release(watch.size()-1),"Selling only one duplicate keeps the key blocked")
	check(g.sell(g.towers.back().id) and g.relief_ready(),"Last open key can leave")
	check(g.dispatch_relief(watch.size()-1,"sight",pool) and g.loadout[-1]=="sight","Last key accepts replacement")

func _pool():
	var pool:=Stock.available(3)
	for key:String in pool:
		var g:=Game.new(3,1,VAN)
		var keys:Array=pool.duplicate()
		keys.erase(key)
		keys.resize(Stock.SLOTS[3])
		check(g.set_loadout(keys),"Start without "+key)
		g.wave=7
		var bill:=g.ledger.duplicate()
		var sites:=g.towers.duplicate(true)
		var removed:String=keys[2]
		check(g.dispatch_relief(2,key,pool),"Issue "+key)
		check(key in g.tower_types() and removed not in g.tower_types(),"Correct purchase permissions")
		check(g.ledger==bill and g.scrap==Game.START_SCRAP and g.towers==sites,"No credit or free placement")
		check(not g.relief_ready() and not g.dispatch_relief(2,removed,pool),"One-way receipt")
		g.wave=8
		check(not g.dispatch_relief(2,removed,pool),"Next wave cannot reset the allowance")

func _repairs():
	for mode in 3:
		for variant in 3:
			var g:=Game.new(1,mode,VAN,{},variant==1,variant==2)
			g.wave=101 if g.overtime else 7
			g.water-=2
			g.scrap=3000
			check(g.repair_limit()==0 and g.repair_cost()==0 and not g.repair(),"No repairs or inspection seals")
			check(g.dispatch_relief(1,"sight",Stock.available(1)),"Swap allowed under each contract")
			check(not g.repair() and g.ledger.repairs==0 and g.scrap==3000,"No repairs after dispatch")
