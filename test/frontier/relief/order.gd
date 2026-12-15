extends RefCounted
## Receipt-driven example orders. A bought fitting can be kept or sold
## as usual. Fitters can spend earnings before the next whistle.
const Duty=preload("res://test/frontier/relief/duty.gd")
const DESKS:={
	"canal":preload("res://test/frontier/canal/definition.gd"),
	"mill":preload("res://test/frontier/mill/register.gd"),
	"dock":preload("res://test/frontier/dock/definition.gd"),
	"thaw":preload("res://test/frontier/thaw/register.gd")}
const PLAN:={
	"canal":[["decant",3],["gang",1],["repeater",6],[1,0],[2,0],[1,0],[2,0],[4,1],[4,1],["sight",9],[5,0],[5,0],[3,0],[3,0]],
	"mill":[["decant",1],["sight",6],["bell",2],[2,0],["repeater",8],[1,0],[2,0],[1,0],[5,1],[5,1],[3,0],[3,0],["mortar",3],[6,0],[6,0]],
	"dock":[["capstan",1],["repeater",6],["scale",2],[1,0],[1,0],[2,0],[2,0],[3,1],[3,1],["sight",3],[5,0],[5,0],[4,0],[4,0]],
	"thaw":[["grit",2],["condenser",4],[1,0],[1,0],[2,0],[2,0],["sight",6],[4,0],[4,0],["repeater",8],[5,0],[5,0],["repeater",9]]}
var g
var left:=[]
var work:=false
var stopped:=0
func _init(site:String,mode:int,branch:int):
	work=branch==0 and site in ["dock","mill"]
	g=DESKS[site].make(mode)
	Duty.commission(g)
	left=PLAN[site].duplicate(true)
	for row in left:
		if row[0] is int and row[0]==2:row[1]=branch

func buy():
	g.clear_yard()
	while left:
		var row:Array=left.front()
		if row[0] is String:
			if not g.build(g.map.sites[row[1]],row[0]):break
		elif not g.upgrade(row[0],row[1]):break
		left.pop_front()
	if g.inspection():
		for t in g.towers:
			if t.type in ["sight","scale","repeater"]:g.set_priority(t.id,"strongest")

func attend():
	# On the short northern road, spend early receipts while the next
	# group is still rounding the first pond. One shop visit per wave.
	if g.map.id=="thaw" and g.wave>=3 and g.wave!=stopped and left:
		var row:Array=left.front()
		var price:int=g.tower_spec(row[0]).cost if row[0] is String else g.tower_at(row[0]).upgrade_cost
		if g.scrap>=maxi(105,price):
			buy()
			stopped=g.wave
	# At the dock and mill, dispatch a fitter in the last call. Salvage
	# crews buy those fittings before the whistle.
	if work and g.inspection() and g.wave!=stopped and g.scrap>=115:
		buy()
		stopped=g.wave
	match g.map.id:
		"canal":
			if g.rules.prize(g):g.rules.wind(g)
			for e in g.enemies:
				if e.type=="boss" and e.warning>0. and g.charged:g.use_spill(g._point(e))
		"mill":
			var demand:=[0,0]
			for e in g.enemies:
				if e.type=="press" and e.x<6.:demand[1]+=12
				elif e.type in ["dray","bladder"] and e.x<6.:demand[e.grade]+=1
				if g.charged and (e.get("service_left",0.)>0. or (e.type=="press" and e.armor>0)):g.use_spill(g._point(e))
			if demand[1-g.rules.open]>demand[g.rules.open]:g.rules.transfer()
		"dock":
			if g.inspection():
				var e:Dictionary=g.rules.passenger(g)
				if e and e.warning>0.:g.rules.call_lift(g)
				if g.charged:
					for v in g.enemies:
						if v.type=="shop" and v.x>2.65:g.use_spill(g._point(v))
			else:preload("res://test/frontier/dock/order.gd").attend(g)
		"thaw":
			preload("res://test/frontier/thaw/order.gd").attend(g)
			if g.charged:
				for e in g.enemies:
					if e.get("working",false) and (not g.inspection() or e.type=="boiler") and g.use_spill(g._point(e)):break
	for w in g.wrecks.duplicate():g.collect(w.id)
