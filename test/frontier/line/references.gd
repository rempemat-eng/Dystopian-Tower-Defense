extends SceneTree
## godot --headless -s test/frontier/line/references.gd -- deadwater,limekiln 0,1,2 good,weak
## No arguments runs all 48 shifts. No training, retries, perks or depot purchases.
const West=preload("res://test/frontier/line/west_matrix.gd")
const East=preload("res://test/frontier/line/east_runs.gd")
const Issue=preload("res://src/regional/line/commission.gd")
const Book=Issue.Book
const TEAMS:=["pass","coast","inland","quay"]
var errors:=0

func check(ok:bool,msg:String):
	if not ok:
		push_error(msg)
		errors+=1

static func commission(index:int,mode:int):
	var site:String=Book.IDS[index]
	var record:=Book.new(false)
	for i in index:record.results[Book.IDS[i]]={"Standard":Vector2i(1,4)}
	var g=West.Game.new(index,mode) if index<4 else East.Route[site].make(mode)
	if not Issue.issue(g,record,index):return null
	return g

func shift(site:String,mode:int,good:bool):
	var index:int=Book.IDS.find(site)
	var g=commission(index,mode)
	var owner=load("res://test/frontier/line/%s_pilot.gd"%TEAMS[index/2]).new()
	var rows:=[]
	var opening:int=g.scrap
	var initial:int=g.water
	var spills:=[]
	var style:="good" if good else "weak"
	var tag:="%s %d %s"%[site,mode,style]
	check(initial==[20,20,15][mode],tag+" reserve")
	while g.phase=="build" and rows.size()<10:
		var wave:int=g.wave
		var tick:=0
		var leaks:={}
		owner.prepare(g,good)
		if not g.start_wave():
			check(false,tag+" launch")
			break
		while g.phase=="wave" and tick<2000:
			var ready:bool=g.charged
			owner.act(g,good,tick)
			if ready and not g.charged:spills.append(wave)
			g.step(.1)
			for ev in g.events:
				if ev.kind=="leak":leaks[ev.type]=leaks.get(ev.type,0)+1
			g.events.clear()
			tick+=1
		check(g.phase!="wave",tag+" stuck on "+str(wave))
		var refits:=0
		for post in g.towers:refits+=post.level-1
		rows.append([g.water,g.scrap,g.towers.size(),refits,leaks,tick])
		print("W ",tag," ",wave," ",g.water,"/",g.scrap," ",g.towers.size(),"+",refits," ",leaks)
	var l=g.ledger
	check(g.phase in ["won","lost"] and g.scrap>=0 and g.scrap==opening+l.sales+l.waves+l.bounty+l.salvage+l.tags-l.spent-l.repairs,tag+" ledger")
	check(g.repairs==0,tag+" no repairs")
	if good:
		check(spills.size()==1 and l.salvage>0,tag+" one spill and salvage")
	else:
		check(not spills and g.towers.size()==4 and rows.back()[3]<=4,tag+" four posts and few refits")
	print("REF ",JSON.stringify({"site":site,"mode":mode,"player":style,"rows":rows,"phase":g.phase,"spills":spills,"salvage":l.salvage,"spent":l.spent,"stock":initial}))

func _initialize():
	var args:=OS.get_cmdline_user_args()
	var ids:=(",".join(Book.IDS) if args.size()<1 else args[0]).split(",")
	for site in ids:
		for mode in ("0,1,2" if args.size()<2 else args[1]).split(","):
			for style in ("good,weak" if args.size()<3 else args[2]).split(","):
				if site not in Book.IDS or mode not in ["0","1","2"] or style not in ["good","weak"]:
					quit(2)
					return
				shift(site,int(mode),style=="good")
	print("Reference shifts: ",errors," failed")
	quit(int(errors>0))
