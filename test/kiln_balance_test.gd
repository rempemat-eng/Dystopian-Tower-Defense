extends SceneTree
## Repeatable Standard replays. No privileged grants or changes to the clock.
const Defense=preload("res://test/defense.gd")
const Game=preload("res://src/game.gd")
var checks:=0
var failed:=0

func _initialize():
	quit(1)
	for name in ["Needle","Brake","Blast","Chain","Lift","Pier","Latch","High","Ridge","Stock","Fixed","OffAxis"]:
		var active:bool=name not in ["Needle","Brake","Blast","Chain"]
		var plan:String={"Stock":"Ridge","Fixed":"Latch","OffAxis":"Latch"}.get(name,name)
		var d:=Defense.new(Defense.QUARRY[plan],active)
		d.g=Game.new(1)
		d.aim=name not in ["Stock","Fixed"]
		if name in ["Stock","Fixed","OffAxis"]:
			d.field_orders=9
			d.use_repairs=false
			d.late_hold=1.
			d.cancel_local=false
		if name=="OffAxis":d.bearings[6]=2.7
		d.run()
		var g:=d.g
		var l:=g.ledger
		var gross:int=Game.START_SCRAP+l.bounty+l.salvage+l.waves+l.tags
		print(name," ",d.logs," ",g.phase," ",l," spills ",d.spills)
		check(gross-l.spent-l.repairs==g.scrap,name+" balanced books")
		check(d.logs.all(func(row):return row[7]<150),name+" no stalled convoy")
		if not active:
			check(not d.spills and not l.salvage and g.towers.all(func(t):return t.priority=="first"),name+" no wave actions")
			check(g.phase=="lost" and g.wave in [7,8],name+" defeated by the eighth train")
		elif name=="Fixed":
			check(g.phase=="lost" and g.wave==10 and g.last_leak=="Kiln rake","Stock fan and no wash lose the last train to the rake")
		elif name=="OffAxis":
			check(g.phase=="won" and g.water==5 and d.logs[8][5].has("kite"),"A missed alignment is survivable at the cost of the water star")
		elif name=="Stock":
			check(g.phase=="lost" and g.wave==10 and g.scrap>300,"Blind stock angle and idle bank fail against Last firing")
		else:
			check(g.phase=="won" and d.elapsed>=720 and d.elapsed<=900,name+" clears in 12 to 15 minutes")
			check(d.spills>=1,name+" uses spillway")
			check(g.water>=5 and g.water<=14+g.repairs,name+" finishes in band")
			check(l.salvage>=gross*.27 and l.salvage<=gross*.41,name+" salvage matters")
			check(l.tags<=gross*.09,name+" marks remain a side income")
			print("  Pickups ",g.pickups,"  Auto ",d.reels,"  Medal ",g.run_summary().best)
	print("Kiln balance: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(label)
