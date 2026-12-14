extends SceneTree
## Repeatable Standard replays. No privileged grants or changes to the clock.
const Defense=preload("res://test/defense.gd")
const Game=preload("res://src/game.gd")
var checks:=0
var failed:=0

func _initialize():
	quit(1)
	for name in ["Legacy","Foundry","Twin","Broker","Tow","Air","Glass","Yard"]:
		var active:bool=name in ["Tow","Air","Glass","Yard"]
		var d:=Defense.new(name,active)
		d.run()
		var g:=d.g
		var l:=g.ledger
		var gross:int=Game.START_SCRAP+l.bounty+l.salvage+l.waves+l.tags
		print(name," ",d.logs," ",g.phase," ",l," spills ",d.spills)
		check(gross-l.spent==g.scrap,name+" reconciles to the last nut")
		check(d.logs.all(func(row):return row[7]<150),name+" no stalled convoy")
		if active:
			check(g.phase=="won" and d.elapsed>=720 and d.elapsed<=900,name+" clears in 12 to 15 minutes")
			check(d.spills>=1,name+" uses spillway")
			check(l.salvage>=gross*.27 and l.salvage<=gross*.41,name+" manual salvage matters")
			check(l.tags<=gross*.09,name+" marks remain a side income")
			if name in ["Air","Glass"]:
				check(not l.tags and g.towers.all(func(t):return t.type!="winch"),name+" viable without a Tow hook")
		else:
			check(not d.spills and not l.salvage and g.towers.all(func(t):return t.priority=="first"),name+" no player actions")
			check(g.phase=="lost" and g.wave<=8,name+" passive build defeated by wave eight")
	print("Balance: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(label)
