extends "res://test/frontier/line/modes_runs.gd"
## Campaign counterfactuals. The first-arrival roster, the shutter/brake/pump
## policy, salvage timing and the 60 Hz dispatch clock are the reference's.
## Only orders change. Run with -- <site> <a|b|spam|mortar>. Use -- all dry to check
## all the first-arrival kits and opening orders without running a wave.
const West=Previous.West
const East=Previous.East
const LABELS:=[
	["Tow yard","Split watch"],["Upper siding","Nest under the fan"],
	["Two rifles","Pressure strip"],["Mortar quay","Push and recover"],
	["Towpath rifles","Crossfire"],["Weigh both courts","Sight on the return"],
	["Shells at the lift","Brake and burn"],["Warm return","Twin pits"]]
# All three jobs available at the very first stop get a monopoly run. A
# stoppage here rules out a sweep *by this order* across the entire route.
const MONOPOLIES:={"spam":"repeater","mortar":"mortar","winch":"winch"}
const NAMES:={"spam":"Ratchets only","mortar":"Stovepipes only","winch":"Tow hooks only"}
const SITES:=[
	[2,4,3,5,15,16,6],[2,1,3,14,5,11,9],[3,1,4,2,5,6,8],[1,6,2,7,8,9,4],
	[1,6,2,9,3,11,4,5],[3,8,7,2,4,9,5],[1,6,3,7,2,5,8],[4,8,5,9,7,3,2]]
const TOWPATH:=[
	[1,"gang"],[6,"repeater"],[9,"sight"],[0,0],[1,1],[0,0],[1,1],[6,1],[6,1],
	[9,0],[9,0],[7,"rack"],[7,0],[7,0],[2,"winch"],[2,0],[2,0],
	[11,"repeater"],[11,1],[11,1],[5,"sight"],[5,0],[5,0],[4,"sight"],[4,0],[4,0]]
# A saw on the approach to the first lock strips chain tractors
# before the riflemen can waste a burst against their full armour.
const CROSSFIRE:=[
	[1,"gang"],[6,"nest"],[5,"blade"],[5,0],[0,0],[6,0],[0,0],[6,0],[3,"flak"],
	[3,0],[3,0],[5,0],[1,0],[1,0],[2,"mortar"],[2,0],[2,0],
	[11,"nest"],[11,0],[11,0],[4,"blade"],[4,1],[4,1]]

# Direct proximity at the two courts reveals drays for the scale.
# The alternative builds a lamp where Long sight sees the return.
const COURTS:=[
	[2,"bell"],[4,"repeater"],[8,"repeater"],[2,1],[4,0],[2,1],[4,0],[8,0],
	[3,"decant"],[8,0],[0,1],[0,1],[7,"comb"],[7,0],[7,0],[5,"mortar"],
	[5,0],[5,0],[6,"repeater"],[6,0],[6,0],[3,0],[3,0]]
# Slow the fast northern approach inside the rifle's firing arc rather
# than throwing the strip beyond the guns at the last depot merge.
const MILL_RETURN:=[
	[4,"watch"],[6,"sight"],[8,"repeater"],[0,0],[8,0],[0,0],[6,0],[8,0],[6,0],
	[7,"comb"],[1,"repeater"],[1,0],[1,0],[7,0],[7,0],[4,1],[4,1],[9,"mortar"],
	[9,0],[9,0],[3,"bell"],[3,0],[3,0]]
# A Mooring post beside the lift peels the Pontoon van shields away.
# The other route uses artillery instead of guarding the lift directly.
const BRAKE:=[
	[1,"scale"],[6,"repeater"],[0,0],[2,"capstan"],[1,1],[6,0],[0,0],[6,0],[1,1],
	[3,"sight"],[3,1],[3,1],[5,"pitch"],[5,0],[5,0],[7,"sight"],[7,0],[7,0],
	[8,"repeater"],[8,0],[8,0],[2,0],[2,0],[10,"sight"],[10,0],[10,0],[4,"repeater"],[4,1],[4,1]]

# Uses the same signed purchase syntax as the western campaign pilots.
static func west_plan(index:int,variant:String)->String:
	if variant=="mortar":
		var pits:=["2 4 3 5 1 6 15","1 2 3 14 5 11 9","3 0 1 4 5 2 6","1 6 2 7 8 9 4"]
		var order:="s1"
		var id:=1
		for position in pits[index].split(" "):
			id+=1
			order+=" m%s u%d u%d"%[position,id,id]
		return order
	if variant=="winch":
		return "s1 w2 u2 u2 w4 v3 u3 w3 u4 u4 w5 v5 u5 w1 u6 u6 w6 v7 u7 w15 u8 u8"
	if variant=="spam":
		var order:="v1 u1"
		var id:=1
		for position in SITES[index]:
			id+=1
			order+=" r%d %s%d u%d"%[position,"v" if id%2 else "u",id,id]
		return order
	if variant=="a":
		# Low pass also fires into the shoulder when there is no flight.
		if index==1:return "s1 m1 j2 u2 u2 x5 v3 u3 v4 u4 m3 v5 u5 p11 u6 u6 m4 u7 u7"
		return West.SOLD[index]+["",""," f4 u7 u7"," u6"][index]
	if index==1:return "v1 j2 v2 u1 u2 r1 v3 u3 j3 u4 u4 r14 v5 u5 x5 u6 u6 r11 v7 u7 r9 v8 u8"
	# Fit the return post for aircraft before the last flights arrive.
	return West.NO_PIT[index]+["",""," v7 u7",""][index]

static func east_plan(index:int,variant:String)->Array:
	if variant=="mortar":
		var order:=[]
		for position in [0]+SITES[index]:
			order.append_array([[position,"mortar"],[position,0],[position,0]])
		return order
	if variant=="spam":
		var order:=[[0,0],[0,0]]
		for position in SITES[index]:
			order.append_array([[position,"repeater"],[position,position%2],[position,position%2]])
		return order
	var a:=variant=="a"
	match index:
		4:return TOWPATH if a else CROSSFIRE
		5:
			var plan:Array=(COURTS if a else MILL_RETURN).duplicate(true)
			if "bell" not in Book.ISSUE:
				for step in plan:
					if step[1] is String and step[1]=="bell":step[1]="nest"
			return plan
		6:return East.Dock.PLANS[2]+[[8,"sight"],[8,0],[8,0],[4,"repeater"],[4,1],[4,1]] if a else BRAKE
		_:return East.Thaw.PLANS[1] if a else East.Thaw.PLANS[3]+[[2,"grit"],[2,1],[2,1],[5,"sight"],[5,0],[5,0]]

class Yard:
	static func buy(g,orders:Array,refits):
		while orders:
			var step:Array=orders.front()
			var site:Vector2=g.map.sites[step[0]]
			if step[1] is String:
				if not g.build(site,step[1]):return
			else:
				var bought:=false
				for t in g.towers:
					if g._point(t).is_equal_approx(site):
						bought=refits.fit(g,t.id,step[1])
						break
				if not bought:return
			orders.pop_front()

class Inland extends "res://test/frontier/line/inland_pilot.gd":
	var orders:Array
	func buy(g,_good:bool):
		Yard.buy(g,orders,refits)
class Quay extends "res://test/frontier/line/quay_pilot.gd":
	var orders:Array
	func buy(g,_good:bool):
		Yard.buy(g,orders,refits)

# Counterfactuals can decline individual orders without touching the
# first-visit crew list, simulation, purchase clock or control script.
func purchase_order(full:Array)->Array:
	return full

func report(row:Dictionary)->void:
	print("ALT ",JSON.stringify(row))

# Hooks for the paid vacancy control. Normal tests have no absent posts.
func field(_g):pass
func stand_down(_g):pass

func compare(index:int,variant:String,dry:bool):
	var site:String=Book.IDS[index]
	var tag:=site+" "+variant
	var owner
	var kits:=["repeater"] # The first post is already on site.
	var difficulty:=Shifts.mode(index,0)
	var g
	if variant=="good":
		g=issue(index,0)
		owner=pilot(g,index)
		kits=g.kit if "kit" in g else []
	elif index<4:
		g=West.Game.new(index,difficulty)
		var plan:=west_plan(index,variant)
		for op in plan.split(" ",false):
			var job:String=West.Driver.TYPES.get(op[0],"")
			if job!="" and job not in kits:kits.append(job)
		owner=pilot(g,index)
		owner.orders=West.Driver.new(plan,true)
		owner.orders.g=g
		owner.orders.signed_out=true
		owner.orders.field_orders=3
		owner.orders.use_repairs=false
		owner.orders.use_spills=false
	else:
		g=East.Route[site].make(difficulty)
		Books.start(g,0)
		if index<6:owner=Inland.new()
		else:owner=Quay.new()
		owner.release=false
		owner.orders=east_plan(index,variant).duplicate(true)
		for step in owner.orders:
			if step[1] is String and step[1] not in kits:kits.append(step[1])
		owner.orders=purchase_order(owner.orders)
	if variant!="good":
		var record:=Book.new(false)
		for i in index:record.results[Book.IDS[i]]={Book.CAMPAIGN:Vector2i(1,4)}
		for job in record.loadout(index):
			if kits.size()<record.capacity(index) and job not in kits:kits.append(job)
		if not record.assign(index,kits) or not Previous.Issue.issue(g,record,index):
			check(false,tag+" invalid first-arrival kit "+str(kits))
			return
		Shifts.apply(g,index,0)
	var opening:int=g.scrap
	if index>=4 and variant=="mortar":check(g.sell(g.towers.front().id),tag+" sell starter")
	var rows:=[]
	var meter:=preload("res://test/frontier/line/pressure.gd").new()
	while g.phase=="build" and rows.size()<g.waves.size():
		var start:int=g.water
		var tick:=0
		var leaks:={}
		meter.start(g)
		owner.prepare(g,true)
		if dry:
			print("READY ",tag," ",kits," ",g.towers.size()," posts")
			return
		if not g.start_wave():
			check(false,tag+" launch")
			return
		while g.phase=="wave" and tick<2000:
			owner.act(g,true,tick)
			meter.purchases(g)
			field(g)
			meter.sample(g)
			for frame in 6:
				g.step(1./60.)
				if g.phase!="wave":break
			for ev in g.events:
				if ev.kind in ["leak","cutoff"]:meter.gate(ev)
				if ev.kind=="leak":leaks[ev.type]=leaks.get(ev.type,0)+1
			g.events.clear()
			stand_down(g)
			tick+=1
		check(g.phase!="wave" and start-g.water<=g.wave_limit(),tag+" time or loss cap")
		var fits:=0
		for t in g.towers:fits+=t.get("stage",t.level)-1
		meter.finish(g)
		check(meter.classic or fits==meter.upgrades,tag+" every paid step logged")
		rows.append([g.water,g.scrap,g.towers.size(),fits,leaks,tick])
		if index>=4:Books.advance(g)
	var posts:=[]
	for t in g.towers:
		check(variant=="good" or (t.type in kits and (variant not in MONOPOLIES or t.type==MONOPOLIES[variant])),tag+" off roster")
		posts.append([t.type,t.level,t.branch,g.map.sites.find(g._point(t))])
	var l=g.ledger
	check(g.phase in ["won","lost"] and g.scrap>=0 and g.scrap==opening+l.sales+l.waves+l.bounty+l.salvage+l.tags-l.spent-l.repairs,tag+" ledger")
	check(g.repairs==0 and g.spell_casts.is_empty(),tag+" no repairs or spells")
	var left=[] if variant=="good" else (owner.orders.orders if index<4 else owner.orders)
	report({"work":meter.meta(),"site":site,"order":variant,"label":NAMES.get(variant,LABELS[index][int(variant=="b")]),
		"loadout":kits,"phase":g.phase,"wave":rows.size(),"stars":g.run_summary().stars,"water":g.water,"scrap":g.scrap,
		"spent":l.spent,"posts":posts,"pressure":meter.rows if variant in ["a","b"] else [],"rows":rows,"unfilled":left})

func _initialize():
	var args:=OS.get_cmdline_user_args()
	var sites:=args[0] if args.size() else "all"
	var request:=args[1] if args.size()>1 else "all"
	for index in Book.FIRST_EIGHT.size():
		if sites!="all" and Book.IDS[index] not in sites.split(","):continue
		for variant in ["a","b","spam","winch","mortar"]:
			if index!=0 and variant=="winch":continue
			if request not in ["all","dry"] and variant not in request.split(","):continue
			compare(index,variant,request=="dry")
			runs+=1
	check(runs>0,"Invalid filter. Expected site and a, b, spam or mortar. Deadwater also accepts winch.")
	quit(int(errors!=0))
