extends SceneTree
## Repeatable Standard replays. No privileged grants or changes to the clock.
const Defense=preload("res://test/defense.gd")
const Game=preload("res://src/game.gd")
var checks:=0
var failed:=0

func _initialize():
	quit(1)
	var on_target:=0
	for name in ["Legacy","Foundry","Twin","Broker","Bowl","Tow","Air","Glass","Yard"]:
		var active:bool=name in ["Tow","Air","Glass","Yard","Bowl"]
		var d:=Defense.new(name,active)
		d.run()
		var g:=d.g
		var l:=g.ledger
		var gross:int=Game.START_SCRAP+l.bounty+l.salvage+l.waves+l.tags
		print(name," ",d.logs," ",g.phase," ",l," spills ",d.spills)
		check(gross-l.spent-l.repairs==g.scrap,name+" reconciles to the last nut")
		check(d.logs.all(func(row):return row[7]<150),name+" no stalled convoy")
		if name=="Bowl":
			check(g.phase=="lost" and l.salvage>500,"Same air-focused orders clustered at the pump leave the reservoir undefended")
		elif active:
			var regions:={}
			for t in g.towers:regions[0 if t.x< -5 else (1 if t.x<5 else 2)]=true
			check(regions.size()==3,"Covers the pump, the crossing and the reservoir")
			check(g.phase=="won" and d.elapsed>=720 and d.elapsed<=900,name+" clears in 12 to 15 minutes")
			if g.water>=5 and g.water<=12:on_target+=1
			check(d.spills>=1,name+" uses spillway")
			check(g.water-g.repairs>=5 and g.water-g.repairs<=12,name+" defends 5–12 water before bought repairs")
			if name=="Tow": check(g.run_summary().best.type=="winch","Recovery can outscore the crossing Stovepipe")
			if name=="Tow": check(d.reels>=12,"Reels clear at least a dozen routine loads")
			if name=="Yard":
				check(d.logs.size() >= 9 and d.logs[8][5].has("buggy") and d.logs[8][5].has("kite"),"Both ground and air get past the direct-hit line")
			print("  Pickups ",g.pickups,"  Auto ",d.reels,"  Medal ",g.run_summary().best)
			check(l.salvage>=gross*.27 and l.salvage<=gross*.41,name+" wreck recovery matters")
			check(l.tags<=gross*.09,name+" marks remain a side income")
			if name in ["Air","Glass"]:
				check(not l.tags and g.towers.all(func(t):return t.type!="winch"),name+" viable without a Tow hook")
		else:
			check(not d.spills and not l.salvage and g.towers.all(func(t):return t.priority=="first"),name+" no player actions")
			check(g.phase=="lost" and g.wave<=8,name+" passive build defeated by wave eight")
	check(on_target>=3,"Three or more different active orders finish with 5–12 water")
	print("Balance: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(label)
