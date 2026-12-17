extends SceneTree
## Full shifts with an empty training book. Buy against earned receipts.
## Command line filters: canal, mill, dock or thaw then mode 0..2 and
## optional roster 0 or 1. Dry Dock also supports roster 2.
## Use "swaps" alone to compare both replacement orders on the other
## three roads. Add "passive" to the normal filters to stand down in waves.
const Duty=preload("res://src/regional/line/east_duty.gd")
const Route=preload("res://test/frontier/relief/order.gd").DESKS
const Book=preload("res://src/regional/line/book.gd")
const Local=preload("res://src/regional/line/local_freight.gd")
const Dry=preload("res://src/dry_freight.gd")
const Portable=preload("res://src/regional/line/portable.gd")
const Canal=preload("res://test/frontier/canal/orders.gd")
const Mill=preload("res://test/frontier/mill/order.gd")
const Dock=preload("res://test/frontier/dock/order.gd")
const Thaw=preload("res://test/frontier/thaw/order.gd")
const LABELS:={
	"canal":["Towpath","Empty return"],
	"mill":["Roll turn","Knock off"],
	"dock":["Floats","Long quay","No Ratchet"],
	"thaw":["Salt on the bend","Cold return"]}
const SECOND:={
	"canal":["repeater","gang","rack","sight","winch","pitch"],
	"mill":["repeater","bell","comb","mortar","pitch","sight"],
	"dock":["repeater","scale","mortar","sight","pitch","rack"],
	"thaw":["repeater","winch","mortar","sight","condenser","pitch"]}
# Hire a crew at a painted site or buy the next fitting on that site.
# Root 0 is always the watch supplied with the road.
const MILL_NIGHT:=[[2,"watch"],[3,"repeater"],[8,"repeater"],[2,1],[0,0],[2,1],[8,1],[0,0],
		[1,"sorter"],[5,"sight"],[8,1],[3,0],[3,0],[5,0],[5,0],[7,"repeater"],[7,0],[7,0],
		[4,"bell"],[4,1],[4,1],[1,1],[1,1],[9,"sorter"],[9,0],[9,0]]
const LOCAL:={
	"canal":[[1,"gang"],[6,"repeater"],[3,"decant"],[0,0],[1,0],[0,0],[1,0],[6,1],[6,1],
		[2,"mortar"],[2,0],[2,0],[9,"sight"],[9,0],[9,0],[5,"block"],[5,1],[5,1],
		[11,"repeater"],[11,1],[11,1],[3,1],[3,1],[4,"sight"],[4,0],[4,0],
		[10,"repeater"],[10,0],[10,0],[8,"mortar"],[8,0],[8,0]],
	"mill":[[4,"watch"],[6,"sight"],[7,"repeater"],[0,0],[7,0],[0,0],[6,0],[7,0],[6,0],
		[2,"repeater"],[2,1],[2,1],[1,"sorter"],[1,0],[1,0],[4,1],[4,1],[3,"bell"],
		[3,0],[3,0],[9,"mortar"],[9,0],[9,0]],
	"dock":[[1,"scale"],[6,"repeater"],[0,0],[2,"capstan"],[1,0],[6,0],[0,0],[6,0],[1,0],
		[3,"mortar"],[3,0],[3,0],[7,"sight"],[7,0],[7,0],[5,"repeater"],[5,0],[5,0],
		[2,0],[2,0],[8,"sight"],[8,0],[8,0]],
	"thaw":[[4,"condenser"],[0,0],[0,0],[2,"grit"],[8,"sight"],[4,0],[4,0],[8,1],[8,1],
		[5,"repeater"],[5,1],[5,1],[9,"repeater"],[9,0],[9,0],[7,"mortar"],[7,0],[7,0],
		[3,"repeater"],[3,1],[3,1],[2,1],[2,1]]}
const NO_RATCHET:=["sight","scale","capstan","mortar","pitch","rack"]
var invalid:=0

# The two returns need cover before the late workshop. Give the extra
# Ratchet its first branch and cover the back lane with a rifle before
# finishing the mooring drum. The search varies this same order.
static func dock_plan()->Array:
	var plan:Array=LOCAL.dock
	return plan.slice(0,18)+[[4,"repeater"],[2,0],[4,0],[8,"sight"],[2,0],[8,0],[8,0],[4,0]]

static func hire(g,next_watch:String,refits=null)->bool:
	var targets:={}
	var plan:Array=LOCAL[g.map.id]
	if g.map.id=="dock" and g.line_contract>=0 and refits:
		if g.challenge:
			# One faster single-target rifle with the second lift
			# instead of waiting for a fully upgraded pit.
			plan=plan.slice(0,9)+[[7,"sight"],[7,1],[7,1],[3,"mortar"],[3,0],[3,0]]
		else:
			plan=dock_plan()
	for row:Array in plan:
		var p:Vector2=g.map.sites[row[0]]
		var t:={}
		for post in g.towers:
			if g._point(post).is_equal_approx(p):
				t=post
				break
		if row[1] is String:
			var crew:String=next_watch if row[1]=="repeater" else row[1]
			if not t and g.build(p,crew):return true
			if not t:return false
		else:
			targets[row[0]]=targets.get(row[0],1)+1
			if not t:return false
			if t.level<targets[row[0]]:
				return refits.fit(g,t.id,row[1]) if refits else g.upgrade(t.id,row[1])
	return false

static func canal_queue()->Array:
	return [["gang",1],["repeater",6],["sight",9],[1,0],[2,1],[1,0],[2,1],[3,1],[3,1],[4,0],[4,0],
		["rack",7],[5,0],[5,0],["winch",2],[6,0],[6,0]]+Canal.EXTRA

static func purchase(g,plan:int,canal,next_watch:String,sold:bool):
	var site:String=g.map.id
	if plan==0 or sold:
		while hire(g,next_watch):pass
	else:
		match site:
			"canal":canal.buy(g)
			"mill":Mill.issue(g,1)
			"dock":Dock.issue(g,2)
			"thaw":Thaw.issue(g,1)

func run(site:String,mode:int,plan:int,active:bool,replace_with:=""):
	var at:=Book.IDS.find(site)
	var record:=Book.new(false)
	for i in at:record.results[Book.IDS[i]]={"Standard":Vector2i(1,4)}
	var sold:=plan==2 or not replace_with.is_empty()
	var first_watch:="pitch" if replace_with=="pitch" else "sight"
	var next_watch:="repeater"
	var label:String=LABELS[site][plan]
	var chosen:=record.loadout(at)
	if sold:
		next_watch="pitch" if first_watch=="sight" else "sight"
		if plan==2:chosen=NO_RATCHET
		else:
			# Preserve the five non-starter jobs and their plot orders.
			chosen.erase("repeater")
			chosen.append("pitch")
			label="Long sight first" if first_watch=="sight" else "Pitch pot first"
	elif plan==1:chosen=SECOND[site]
	if (sold or plan==1) and not record.assign(at,chosen):
		push_error("Locked crew in "+site)
		invalid+=1
		return
	var keys:=record.loadout(at)
	var g=Route[site].make(mode)
	Dry.apply(g)
	Local.apply(g)
	if not Portable.apply(g,keys):
		push_error("Could not issue "+str(keys))
		invalid+=1
		return
	Duty.apply(g)
	if "trained" in OS.get_cmdline_user_args():
		if not preload("res://src/regional/line/trade.gd").apply(g,{"repeater":4}):
			invalid+=1
			return
	var canal:=Canal.new(1,active)
	# Let Long sight cover the east exit after the skins open.
	canal.queue=canal_queue()
	var initial:int=g.scrap
	if sold and (not g.sell(g.towers.front().id) or not g.build(g.map.sites[0],first_watch)):
		push_error("Starter sale or first replacement refused")
		invalid+=1
		return
	var line:=PackedStringArray()
	var time:=0
	while g.phase=="build" and line.size()<10:
		if active:g.clear_yard()
		purchase(g,plan,canal,next_watch,sold)
		if not g.start_wave():
			push_error("Dispatch refused")
			invalid+=1
			return
		var ticks:=0
		while g.phase=="wave" and ticks<2000:
			if active:
				if g.wave>=3 and ticks>0 and ticks%120==0:
					purchase(g,plan,canal,next_watch,sold)
					if g.wave<=8 and g.can_repair() and g.scrap>=g.repair_cost()+84:g.repair()
				# Keep a last repair available once the final machine is
				# on the road. Do not wait until the win freezes the depot.
				if g.wave==10 and ticks>=240 and ticks%40==0 and g.can_repair():g.repair()
				match site:
					"canal":canal.act(g)
					"mill":Mill.attend(g)
					"dock":Dock.attend(g)
					"thaw":Thaw.attend(g)
			g.step(.1)
			g.events.clear()
			ticks+=1
		time+=ticks
		if g.phase=="wave" or g.scrap<0 or g.scrap!=initial+g.ledger.sales+g.ledger.waves+g.ledger.tags+g.ledger.salvage+g.ledger.bounty-g.ledger.spent-g.ledger.repairs:
			push_error("Bad receipts or stalled convoy at "+site)
			invalid+=1
			return
		line.append("%d/%d"%[g.water,g.scrap])
	var crews:=PackedStringArray()
	for t in g.towers:
		if t.type not in keys:
			invalid+=1
			push_error("Unauthorised crew "+t.type)
		crews.append(t.type.left(3)+str(t.level))
	while line.size()<10:line.append("—")
	print("| ",site," | ",Book.MODES[mode]," | ",label,("" if active else " passive")," | "," | ".join(line)," | ",g.phase," | ",roundi(time*.1)," |")
	if "detail" in OS.get_cmdline_user_args():print("Issued ",keys," / "," ".join(crews))
	if active and g.phase!="won":invalid+=1
	if active and mode==2 and g.water<3:
		push_error(label+" below the Drought reserve floor")
		invalid+=1

func _initialize():
	quit(1)
	var args:=OS.get_cmdline_user_args()
	if args and args[0]=="swaps":
		for site:String in ["canal","mill","thaw"]:
			for starter in ["sight","pitch"]:run(site,1,0,true,starter)
		quit(int(invalid>0))
		return
	for site:String in LABELS:
		if args and args[0]!=site and args[0]!="all":continue
		for mode in [2,1,0]:
			if args.size()>1 and args[1]!=str(mode) and args[1]!="all":continue
			for plan in LABELS[site].size():
				if args.size()>2 and args[2]!=str(plan) and args[2]!="all":continue
				run(site,mode,plan,"passive" not in args)
	quit(int(invalid>0))
