extends SceneTree
## Optional full-length comparison. Use the same order and cadence as
## matrix_test, submitting V at each bell instead of pointing at each load.
const D=preload("res://test/defense.gd")

class Watch extends "res://src/game.gd":
	var orders:=[]
	func _finish_wave()->void:
		super()
		if yard_ready():
			var count:=wrecks.size()
			var amount:=clear_yard()
			orders.append([wave-1,count,amount])
			assert(wrecks.is_empty())

func _initialize():
	quit(1)
	var args:=OS.get_cmdline_user_args()
	if args.size()!=3:
		push_error("Pass a stop, mode and active order, e.g. -- 0 1 Tow")
		return
	var stop:=int(args[0])
	var mode:=int(args[1])
	var title:=args[2]
	var plan:Dictionary=[D.PLANS,D.QUARRY,D.SALT,D.COAST][stop]
	var d:=D.new(plan[title],true)
	var g:=Watch.new(stop,mode)
	d.g=g
	d.run()
	var l:=g.ledger
	var paid:int=l.bounty+l.tags+l.waves+l.salvage+l.sales
	if g.START_SCRAP+paid-l.spent-l.repairs!=g.scrap or g.phase not in ["won","lost"]:
		push_error("Incomplete shift or unbalanced ledger")
		return
	print("YARD ",JSON.stringify(g.orders))
	print("RUN ",JSON.stringify([stop,mode,title,true,g.phase,d.logs,l,d.spills,g.pickups,d.reels,d.swept,d.auto_lifts,g.loadout,d.transferred,g.run_summary().stars,g.towers.map(func(t):return t.type),d.orders]))
	quit(0)
