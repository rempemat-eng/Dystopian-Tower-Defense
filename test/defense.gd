extends RefCounted
## All commands go through the same API as a click. r/m/w/a/f followed by
## a map site buys a tower. u/v followed by its ID takes branch A/B or tier 3.
const Game=preload("res://src/game.gd")
const Map=preload("res://src/map.gd")
const PLANS={
	"Legacy":"w2 m3 r5 u2 v1 u3 a6 u3 u4 v5 f8 u6 u5 u1 u4 u6 u2 r9 v7 u7 m7 u8",
	"Broker":"w2 u2 v1 m3 u3 u3 u1 f7 u4 u4 r6 u5 u5 m8 v6 u6 u2",
	"Twin":"v1 m2 v2 u2 u1 r6 v3 u3 f7 u4 u4 m3 u5 u5 r8",
	"Foundry":"v1 m2 v2 u2 u1 m3 v3 u3 m6 v4 u4",
	"Tow":"w2 m3 v1 r6 u3 u1 u3 a7 u4 u2 v5 m9 v6 u6 u4 u5 u2",
	"Air":"m2 v1 u2 r6 u1 u2 v3 m7 v4 f8 u5 u3 u4 u5 a3 u6",
	"Glass":"a2 m3 v1 u3 u3 r6 v4 u1 f8 u5 u4 u5 v2 u2 m7 v6",
	"Yard":"w2 v1 m3 v3 u1 u3 r6 v4 m8 u5 u4 u5 v2 a7 u6 u2",
}
const TYPES={"r":"repeater","m":"mortar","w":"winch","a":"arc","f":"flare"}
var orders:PackedStringArray
var active:bool
var spills:=0
var elapsed:=0.0
var clock:=0.0
var births:={}

var logs:=[]
var g:=Game.new()

func _init(plan:String,play:bool):
	orders=PLANS.get(plan,plan).split(" ",false)
	active=play

func buy():
	while orders:
		var op:=orders[0][0]
		var idx:=int(orders[0].substr(1))
		if op in ["u","v"]:
			if not g.upgrade(idx,int(op=="v")):break
		elif not g.build(Map.sites[idx],TYPES[op]): break
		orders.remove_at(0)

func prepare():
	if active:
		for w in g.wrecks.duplicate(): g.collect(w.id)
	buy()
	if active:
		for t in g.towers:
			if t.type=="flare" or (t.type=="mortar" and t.branch==1):
				g.set_priority(t.id,"strongest")
	clock=0.0

func act():
	if not active or g.phase!="wave":return
	for w in g.wrecks.duplicate():
		if not births.has(w.id):births[w.id]=elapsed
		var age:float=elapsed-births[w.id]
		if age<0.75:continue
		if w.hooked:continue
		var danger:bool=w.owner>=0
		for e in g.enemies:
			if e.type in Game.HEAVIES and e.distance<w.distance and e.distance>w.distance-5:
				danger=true
		if danger or age>=2.5 or w.value>=Game.WRECK_BASE+2*Game.WRECK_STEP:
			g.collect(w.id)
			break
	if g.charged:
		for e in g.enemies:
			if e.warning>0 or (g.wave==2 and e.tow>=0) or (g.wave>=5 and g.wave<10 and e.jammed and e.x>-10):
				if g.use_spill(Vector2(e.x,e.z)):
					spills+=1
					break

func run():
	for wave in range(1,11):
		prepare()
		var spent:int=g.ledger.spent
		var start:=g.scrap
		g.start_wave()
		var leaked:={}
		while g.phase=="wave" and clock<150:
			act()
			g.step(.25)
			clock+=.25
			elapsed+=.25
			for e in g.events:
				if e.kind=="leak":
					var key:String=e.get("type",str(e.value))
					leaked[key]=leaked.get(key,0)+1
			g.events.clear()
		if active and g.phase=="build":
			for w in g.wrecks.duplicate():g.collect(w.id)
		logs.append([wave,g.water,g.scrap,start,g.towers.size(),leaked,spent,clock])
		if g.phase!="build":break
