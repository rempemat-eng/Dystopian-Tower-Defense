extends SceneTree
## godot --headless -s test/frontier/line/references.gd -- deadwater,limekiln 0,1,2 good,weak
## No arguments runs all 72 shifts. Optional fourth argument selects A or B. No training, retries, perks or depot purchases.
const West=preload("res://test/frontier/line/west_matrix.gd")
const East=preload("res://test/frontier/line/east_runs.gd")
const Issue=preload("res://src/regional/line/commission.gd")
const Book=Issue.Book
const TEAMS:=["pass","coast","inland","quay"]
var errors:=0
# Test both drill timings on identical shifts without changing saved games.
var twice:=preload("res://src/auger.gd").TWICE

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

# Same crew order. Budget for specific vulnerable waves on each
# shift. Check a live cab and its lane before spending anything.
const Route=preload("res://src/auger.gd")
const HELP:={
	"deadwater":[6,"bike",.37,"spill"],
	"limekiln":[10,"",.21,"spill"],
	"salt":[9,"bike",.26,"spill"],
	"coast":[6,"bike",.58,"spill"],
	"canal":[4,"hauler",.33,"charge"],
	"mill":[10,"",.29,"spill"],
	"dock":[4,"hauler",.54,"spill"],
	"thaw":[4,"scrapper",.56,"spill"]
}
const HARD:={
	"deadwater":[10,"boss",0.,"spill"],
	"limekiln":[10,"boss",0.,"spill"],
	"salt":[9,"bike",.6,"charge"],
	"coast":[9,"tender",.41,"spill"],
	"canal":[10,"boss",0.,"spill"],
	"mill":[4,"bladder",.11,"charge"],
	"dock":[4,"hauler",.54,"spill"],
	"thaw":[7,"chief",.15,"spill"]
}

static func rescue(g,orders:Array,tick:int):
	if tick%2 or g.scrap<60 or (orders and orders.back()[0]==g.wave):return
	var plan:Array=(HARD if g.mode==2 else HELP)[g.map.id]
	if g.mode==0:
		plan=[7,"bike",.15,"blockade"] if g.map.id=="thaw" else [10,"",.15,"spill"]
	elif g.map.id=="coast":
		# The flooded bank and the final tug arrive on separate waves.
		if g.wave==9 and g.mode==1:plan=[9,"tender",.52,"spill"]
		if g.wave==10:plan=[10,"boss",0.,"spill"]
	elif g.map.id=="salt" and g.mode==2 and g.wave==10:
		plan=[10,"boss",.11,"spill"]
	if g.wave!=plan[0]:return
	var spell:String=plan[3]
	if not g.spell_ready(spell):return
	for e in g.enemies:
		if g.airborne(e) or e.burrowed or absf(e.x)>24.:continue
		if plan[1] and e.type!=plan[1]:continue
		# Zero means wait for the boss telegraph and interrupt the
		# windup with a direct flood, just like the in-game B command.
		if plan[2]==0 and (not e.warning or e.warning>1.2):continue
		if e.distance<plan[2]*g.map.distances.back():continue
		var lead:float=2. if spell=="spill" else (2.75 if spell=="blockade" else float(e.velocity)*g.spell_seconds(spell))
		var aim:=Route.at(g.map,e,e.distance+lead if plan[2] else e.distance)
		if g.cast_spell(spell,aim):
			orders.append([g.wave,spell,tick,g.spell_cost(spell)])
			return

func shift(site:String,mode:int,style:String):
	var good:=style!="weak"
	var index:int=Book.IDS.find(site)
	var g=commission(index,mode)
	g.auger_twice=twice
	var owner=load("res://test/frontier/line/%s_pilot.gd"%TEAMS[index/2]).new()
	owner.release=false
	var rows:=[]
	var opening:int=g.scrap
	var initial:int=g.water
	var spills:=[]
	var casts:=[]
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
			if style=="plus":rescue(g,casts,tick)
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
		check(l.salvage>0 and (not casts.is_empty() if style=="plus" else not g.spell_casts),tag+" planned spending and salvage")
	else:
		check(not spills and g.towers.size()==4 and rows.back()[3]<=4,tag+" four posts and few refits")
	print("REF ",JSON.stringify({"drill":"B" if twice else "A","site":site,"mode":mode,"player":style,"rows":rows,"phase":g.phase,"spills":spills,"casts":casts,"salvage":l.salvage,"spent":l.spent,"stock":initial}))

func _initialize():
	var args:=OS.get_cmdline_user_args()
	if args.size()>3:
		assert(args[3] in ["A","B"])
		twice=args[3]=="B"
	var ids:=(",".join(Book.FIRST_EIGHT) if args.size()<1 else args[0]).split(",")
	for site in ids:
		for mode in ("0,1,2" if args.size()<2 else args[1]).split(","):
			for style in ("good,weak,plus" if args.size()<3 else args[2]).split(","):
				if site not in Book.FIRST_EIGHT or mode not in ["0","1","2"] or style not in ["good","weak","plus"]:
					quit(2)
					return
				shift(site,int(mode),style)
	print("Reference shifts: ",errors," failed")
	quit(int(errors>0))
