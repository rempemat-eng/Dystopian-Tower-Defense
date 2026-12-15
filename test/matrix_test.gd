extends SceneTree
## Execute a whole difficulty, never a hand-edited checkpoint. The same
## buying, priority and input policies run on every mode of a stop.
const D=preload("res://test/defense.gd")
const Game=preload("res://src/game.gd")
const ACTIVE=[["Tow","Air","Glass","Yard","Sun","Plate"],["Lift","Pier","Latch","High","Bus","Prism"],["Fuse", "Cargo", "Ballast", "Points", "Press", "Ray"],["Lock","Jetty","Cable","Sluice","Beacon","Relay"]]
const PASSIVE=[["Legacy","Foundry","Twin","Broker"],["Needle","Brake","Blast","Chain"],["Mirror", "Turnout", "Siding", "Flint"],["Lee","Ferry","Quay","Skiff"]]
var checks:=0
var failed:=0

func _initialize():
	quit(1)
	var args:=OS.get_cmdline_user_args()
	for stop in ACTIVE.size():
		if args.size()>0 and int(args[0])!=stop:continue
		for mode in 3:
			if args.size()>1 and int(args[1])!=mode:continue
			run(stop,mode)
	print("Balance matrix: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)

func check(ok:bool,what:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(what)

func run(stop:int,mode:int):
	var active_wins:=0
	var banks:=[]
	var leaking := [0,0]
	var passive_wins:=0
	var common:=Game.TYPES.keys()
	var plans:Dictionary=[D.PLANS,D.QUARRY,D.SALT,D.COAST][stop]
	for title in ACTIVE[stop]+PASSIVE[stop]:
		var active:bool=title in ACTIVE[stop]
		var d:=D.new(plans[title],active)
		d.g=Game.new(stop,mode)
		d.run()
		var g:=d.g
		var l:=g.ledger
		var name:String=g.map.title+" "+Game.MODES[mode]+" "+title
		print("RUN ",JSON.stringify([stop,mode,title,active,g.phase,d.logs,l,d.spills,g.pickups,d.reels,d.swept,d.auto_lifts,g.loadout,d.transferred,g.run_summary().stars,g.towers.map(func(t):return t.type),d.orders]))
		check(Game.START_SCRAP+l.sales+l.bounty+l.tags+l.salvage+l.waves-l.spent-l.repairs==g.scrap,name+" ledger")
		check(g.phase in ["won","lost"] and d.logs.all(func(row):return row[7]<150),name+" terminates")
		if not active:
			check(d.spills==0 and not d.reels and g.pickups.saved==d.swept+d.auto_lifts,name+" no inputs during waves")
			if g.phase=="won":passive_wins+=1
			if mode!=0:check(g.phase=="lost" and g.wave<=8,name+" passive defence overrun")
		elif g.phase=="won":
			if mode==1:
				check(d.elapsed>=720 and d.elapsed<=900,name+" duration")
				if stop in [2,3]:check(g.water>=5 and g.water<=14+g.repairs,name+" water after repairs")
				banks.append(g.scrap)
				# Count lines breached, not the water spent to activate the
				# Spillway or bought back. One swamped order counts only once
				# per wave. Compare two equal three-wave windows.
				for row in d.logs:
					if row[0]>=5 and not row[5].is_empty():
						leaking[int(row[0]>=8)]+=1
			active_wins+=1
			if mode==1:
				for type in common.duplicate():
					if not g.towers.any(func(t):return t.type==type):common.erase(type)
			if mode==2:check(d.spills>0 and l.salvage>300,name+" salvage and water both in play")
		elif mode==1:
			check(false,name+" expected a Standard clear")
	if mode==1:
		banks.sort()
		print("Breached Standard orders in W5–7 and W8–10: ",leaking)
		check(leaking[1]>leaking[0],"The last three trains test more Standard lines than the middle three")
		check(banks.size()==6 and banks[2]+banks[3]<200,"Typical closing balance stays below 100")
		check(common.is_empty(),"No universal tower in the six clears. Remaining "+str(common))
	if mode==0:
		check(passive_wins>=1 and active_wins>=4,"Relief forgives missed actions")
		if stop==1:check(passive_wins<=2,"The fan and manual claims must still matter on Relief at the Cut")
	if mode==2:
		var floor_wins:=4 if stop==2 else 2 if stop==1 else 1
		check(active_wins>=floor_wins and active_wins<ACTIVE[stop].size(),"Drought rewards preparation")
