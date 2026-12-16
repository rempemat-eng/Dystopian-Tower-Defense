extends SceneTree
## Repeatable Standard replays. No privileged grants or changes to the clock.
const Defense=preload("res://test/defense.gd")
const Game=preload("res://src/game.gd")
const Matrix=preload("res://test/matrix_test.gd")
var checks:=0
var failed:=0

func _initialize():
	quit(1)
	var on_target:=0
	var before_repairs:=0
	var sold_gate:=0
	var mixes:={}
	for name in Matrix.PASSIVE[0]+["Bowl"]+Matrix.ACTIVE[0]:
		var active:bool=name not in Matrix.PASSIVE[0]
		var d:=Defense.new(name,active)
		d.run()
		var g:=d.g
		var l:=g.ledger
		var gross:int=Game.START_SCRAP+l.bounty+l.salvage+l.waves+l.tags
		print(name," ",d.logs," ",g.phase," ",l," spills ",d.spills)
		check(d.signed_out and not d.transferred,name+" runs with the advertised crew access")
		check(gross+l.sales-l.spent-l.repairs==g.scrap,name+" reconciles to the last nut")
		check(d.logs.all(func(row):return row[7]<150),name+" no stalled convoy")
		if name=="Bowl":
			check(g.phase=="lost" and l.salvage>500,"Clustering at the pump leaves the reservoir undefended despite active salvage")
		elif active:
			var roster:Array=g.towers.map(func(t):return t.type)
			roster.sort()
			var mix:=" ".join(roster)
			check(not mixes.has(mix),name+" distinct crews, even before refits")
			mixes[mix]=true
			check(roster.count("repeater")<=2,name+" no more than two Ratchets, including the gate")
			if "repeater" not in roster:
				check("flak" in roster and l.sales==Game.stats("repeater",1).refund,name+" sells the gate and buys local air cover")
				sold_gate+=1
			var regions:={}
			for t in g.towers:
				regions[0 if t.x< -5 else (1 if t.x<5 else 2)]=true
			if name=="Plate":
				check(not regions.has(0) and regions.has(1) and regions.has(2)
					and not g.towers.any(func(t):return t.type=="repeater")
					and g.towers.any(func(t):return t.type=="flak"),"Plate concentrates on the crossing and east bank with local Cloudburst")
			else:
				check(regions.size()==3,name+" covers the pump, the crossing and the reservoir")
			check(g.phase=="won" and d.elapsed>=720 and d.elapsed<=900,name+" clears in 12 to 15 minutes")
			if g.water>=5 and g.water<=12:on_target+=1
			check(d.spills>=1,name+" uses Spillway")
			check(g.scrap<100,name+" closes below 100 scrap")
			var defended:=g.water-g.repairs
			if defended>=5 and defended<=12:before_repairs+=1
			check(defended>=5 and defended<=14,name+" survives without relying on purchases to cover a leak")
			if name=="Tow":
				check(g.towers.filter(func(t):return t.type=="winch").size()==2,"Recovery has a separate line on each crossing approach")
				# Keep both ridge approaches relevant. Do not count Spillway
				# spending or end-of-shift water purchases as convoy damage.
				if d.logs.size()==10:
					var penultimate:int=d.logs[8][5].get("kite",0)
					var last:int=d.logs[9][5].get("kite",0)
					check(penultimate>0 and last>=penultimate,"The recovery line faces its strongest Glider pressure in the finale")
				check(d.reels*5>=g.pickups.saved,"Recovery crews reel at least one in five saved loads while holding traffic")
			if name=="Yard":
				check(g.run_summary().best.type=="winch","Recovery can outscore both junction crews on the direct-hit line")
				check(not g.towers.any(func(t):return t.type=="mortar")
					and d.logs.slice(7).any(func(row):return row[5].has("buggy") or row[5].has("crawler")),
					"Ground pressure tests the direct-hit line without Stovepipe")
			print("  Pickups ",g.pickups,"  Auto ",d.reels,"  Medal ",g.run_summary().best)
			check(l.salvage>=gross*.27 and l.salvage<=gross*.41,name+" wreck recovery matters")
			check(l.tags<=gross*.09,name+" marks remain a side income")
			if name in ["Air","Glass","Sun"]:
				check(not l.tags and g.towers.all(func(t):return t.type!="winch"),name+" viable without a Tow hook")
		else:
			check(not d.spills and not l.salvage and g.towers.all(func(t):return t.priority==("first" if t.type=="comb" else "smart")),name+" no player actions")
			check(g.phase=="lost" and g.wave<=8,name+" passive build defeated by wave eight")
	# A single-drum line now has to choose between a pull and salvage.
	# Keep the old twelve automatic pickup target with both services
	# enabled. These are honest button presses, no Workshop grant.
	var recovery:=Defense.new("Tow",true)
	recovery.use_crew=true
	recovery.run()
	check(recovery.g.phase=="won" and recovery.reels+recovery.swept>=12,"Road crew and Tow hook clear a dozen routine loads together")
	check(recovery.reels>0 and recovery.swept>0 and recovery.g.pickups.saved>recovery.reels+recovery.swept,"Contested decisions still reach the player")
	check(sold_gate>=2,"Two local lines clear with no Ratchet")
	check(before_repairs>=5,"At least five defences hold 5–12 water before the repair bill")
	check(on_target>=4,"Four or more different active orders finish with 5–12 water")
	print("Balance: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(label)
