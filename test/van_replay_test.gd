extends SceneTree
## Same starting shift, orders, sites and controls through wave five.
## Run through the live controller. Only one van changes the fifth purchase.
const Game=preload("res://src/game.gd")
const STOP:=3
const ORDER:="m6 v1 u2 u2 u1 w7 v3 u3 r1 v4 u4"
const FOLLOW:=" u5 u5 r8 u6 u6"
var checks:=0
var failures:=0

class CoastOrder extends "res://test/defense.gd":
	var exchange:=false
	var swapped:=false
	var cash_before:=0
	var cash_after:=0

	func prepare():
		if g.wave==6:
			cash_before=g.scrap
			if exchange:
				swapped=g.dispatch_relief(g.loadout.find("standpipe"),"sight",Game.Stock.available(g.stop))
			cash_after=g.scrap
			orders.append_array((("f9" if exchange else "h9")+FOLLOW).split(" ",false))
		super.prepare()

func check(ok:bool,what:String):
	checks+=1
	if not ok:
		failures+=1
		push_error(what)

func run(label:String,kit:int,swap:bool)->Dictionary:
	var d:=CoastOrder.new(ORDER,true)
	var g:=Game.new(STOP,1,kit)
	d.g=g
	# Glass and other drivers infer a loadout from purchases. All three
	# must instead start with the Works roster, including Standpipe.
	d.signed_out=true
	d.exchange=swap
	check(g.loadout==Game.Stock.defaults(STOP),"Issued Works shift")
	d.run()
	check(d.logs.size()==10 and g.phase in ["won","lost"],label+" reaches the Gate tug")
	for row in d.logs:
		check(row[7]<150.,label+" no stalled wave")
	check(d.swapped==swap and g.relieved==swap,"One approved exchange")
	check(d.cash_before==d.cash_after,"The exchange does not spend the build budget")
	check(g.towers.size()>=5 and g.towers[4].type==("sight" if swap else "standpipe")
		and g.towers[4].dealt>0 and g.towers[4].level==3,"Both alternatives built and refitted at the same berth")
	check(g.scrap==Game.START_SCRAP+g.ledger.bounty+g.ledger.waves+g.ledger.salvage+g.ledger.tags+g.ledger.sales-g.ledger.spent-g.ledger.repairs,"Matched account")
	print("VAN ",JSON.stringify({"line":label,"result":g.phase,"repairs":g.repairs,"water":g.water,"cash":g.scrap,"waves":d.logs}))
	return {"early":d.logs.slice(0,5),"result":g.phase,"water":g.water,"repairs":g.repairs}

func _initialize():
	quit(1)
	var changed:=run("Exchange",Game.CREW_VAN,true)
	var held:=run("Hold",Game.CREW_VAN,false)
	var regular:=run("Repairs",0,false)
	check(changed.early.size()==5 and changed.early==held.early and held.early==regular.early,"Five identical waves before the exchange")
	check(changed.result=="won" and changed.repairs==0,"Win with no repair seals")
	check(held.result=="lost" and regular.result=="lost" and regular.repairs>0,"Unchanged crews lose even with depot repairs")
	print("Crew van replay: %d checks, %d failed"%[checks,failures])
	quit(int(failures>0))
