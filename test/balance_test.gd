extends SceneTree
## Archived four-stop Standard orders, with the same purchases and priorities.
## The current campaign checks are in frontier/line/references.gd. These
## replays predate the campaign and now pay scrap for each optional wash.
const Defense=preload("res://test/defense.gd")
const Game=preload("res://src/game.gd")
const Matrix=preload("res://test/matrix_test.gd")
# Wave reached, water, remaining scrap and paid Spillway casts. A zero
# water entry records a real loss. Keep these distinct from campaign goals.
const ARCHIVE:={
	"Legacy":[7,0,71,0],"Foundry":[8,0,153,0],"Twin":[8,0,93,0],"Broker":[5,0,119,0],
	"Bowl":[9,0,137,0],"Tow":[10,16,90,2],"Air":[10,17,58,3],"Plate":[10,20,64,0],
	"Glass":[10,14,112,1],"Yard":[10,17,63,3],"Sun":[10,16,31,3]}
var checks:=0
var failed:=0

func _initialize():
	quit(1)
	var clears:=0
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
		var finish:=[g.wave,g.water,g.scrap,d.spills]
		check(finish==ARCHIVE[name],name+" archived finish changed to "+str(finish))
		check(g.phase==("won" if ARCHIVE[name][1] else "lost"),name+" archived result")
		check(g.spell_casts.get("spill",0)==d.spills and d.spills<=g.wave,name+" paid casts match the log")
		if name=="Bowl":
			check(g.phase=="lost" and l.salvage==486 and d.logs.back()[5].get("kite")==6,
				"Clustering at the pump leaves six Gliders uncovered in wave nine despite active salvage")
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
			if g.phase=="won":
				clears+=1
				check(d.elapsed>=720 and d.elapsed<=900,name+" clears in 12 to 15 minutes")
				check(g.water-g.repairs>0,name+" covers its losses before repair deliveries")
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
			check(not d.spills and not l.salvage and g.towers.all(func(t):return t.priority=="first"),name+" no player actions")
			check(g.phase=="lost" and g.wave<=8,name+" passive build defeated by wave eight")
	# A single-drum line has to choose between a pull and salvage.
	# Automatic pickup changes the timing of salvage in this alternate run.
	var recovery:=Defense.new("Tow",true)
	recovery.use_crew=true
	recovery.run()
	check(recovery.g.phase=="lost" and recovery.g.scrap==55 and recovery.spills==3,"The automatic collection order fails with too little scrap for another wash")
	check(recovery.reels==15 and recovery.swept==6 and recovery.g.pickups.saved==34,"Road crew and Tow hook clear 21 of 34 loads together")
	check(recovery.reels>0 and recovery.swept>0 and recovery.g.pickups.saved>recovery.reels+recovery.swept,"Contested decisions still reach the player")
	check(sold_gate>=2,"Two local lines clear with no Ratchet")
	check(clears==6,"Recorded active clears from the retired Pass orders")
	print("Balance: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(label)
