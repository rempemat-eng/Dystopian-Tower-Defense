extends RefCounted
## All commands go through the same API as a click. r/m/w/a/f/x followed by
## a map site buys a tower. u/v followed by its ID takes branch A/B or tier 3.
const Game=preload("res://src/game.gd")
const PLANS={
	"Sun":"a2 v1 u2 u2 u1 f3 u3 u3 f6 u4 u4 f5 v5 u5",
	"Reed":"f2 u2 v1 u2 u1 f6 u3 u3 f8 u4 u4 a4 u5 u5",
	"Plate":"s1 m2 f3 u2 v3 u2 u3 m5 v4 u4 f8 u5 u5 a6",
	"Legacy":"w2 m11 r5 u2 v1 u3 a6 u3 u4 v5 f8 u6 u5 u1 u4 u6 u2 r9 v7 u7 m7 u8",
	"Broker":"w2 u2 v1 m11 u3 u3 u1 f7 u4 u4 r6 u5 u5 m8 v6 u6 u2",
	"Twin":"v1 m2 v2 u2 u1 r6 v3 u3 f7 u4 u4 m3 u5 u5 r8",
	"Foundry":"v1 m2 v2 u2 u1 m3 v3 u3 m6 v4 u4",
	"Tow":"w3 m2 v1 r5 u3 u2 u3 w4 v4 u1 v5 m7 v6 u4 u6 u5 u2 a9 v7",
	"Bowl":"m11 v1 u2 r13 u1 u2 v3 m14 v4 f17 u5 u3 u4 u5 a1 u6",
	"Air":"m2 v1 u2 r5 u1 u2 v3 m7 v4 f8 u5 u3 u4 u5 a3 u6",
	"Glass":"a2 m3 v1 u3 u3 r5 v4 u1 f8 u5 u4 u5 v2 u2 m7 v6",
	"Yard":"w2 v1 m3 v3 u1 u3 r11 v4 r9 v5 u4 u5 v2 m7 v6 u6 u2 r6",
}
const SALT={
	"Fuse":"x1 u1 u2 u2 u1 f2 v3 u3 m3 v4 u4 f5 u5 u5 a4 u6 u6 x6",
	"Cargo":"a2 u1 u2 u2 u1 f1 u3 u3 w3 u4 u4 r5 v5 u5 f4 v6 u6 r6",
	"Ballast":"m2 v1 u2 u2 u1 r3 u3 u3 a5 v4 u4 x4 u5 u5 m6 v6 u6 x8",
	"Points":"m1 u1 v2 u2 u1 x2 v3 u3 w3 u4 u4 f5 v5 u5 f4 v6 u6",
	"Press":"m3 u1 u2 u2 u1 x1 u3 u3 w4 u4 u4 f5 v5 u5 f2 v6 u6",
	"Ray":"s1 m2 f0 u2 v3 u2 u3 x1 u4 u4 f5 v5 u5 w3 u6 u6",
	"Mirror":"a2 u1 u2 u2 u1 f1 u3 u3 w3 u4 u4 r5 v5 u5 f4 v6 u6 r6",
	"Turnout":"m1 u1 v2 u2 u1 x2 v3 u3 w3 u4 u4 f5 v5 u5 f4 v6 u6",
	"Siding":"m2 v1 u2 u2 u1 r3 u3 u3 a5 v4 u4 x4 u5 u5 m6 v6 u6 x8",
	"Flint":"s1 m2 f0 u2 v3 u2 u3 x1 u4 u4 f5 v5 u5 w3 u6 u6",
}
const QUARRY={
	"Bus":"w1 u2 u2 v1 f2 u3 u3 u1 a5 u4 u4 f14 v5 u5 f3 u6 u6 r7 u7 u7",
	"Prism":"s1 m2 f1 u2 v3 u2 u3 m3 v4 u4 m5 u5 f14 u6 u6",
	"Chain":"a1 m2 v1 u2 u3 u2 u3 m3 v4 f5 u5 u1 u4 a6 v6 u6",
	"Brake":"m1 a2 v1 u2 u2 u3 u3 r5 v4 u1 m3 v5 u5 u4",
	"Needle":"v1 m2 v2 u2 u1 m3 v3 u3 r5 v4 u4 f14 u5 u5",
	"Blast":"m2 u2 v1 u2 m3 v3 u3 u1 f5 u4 u4 a1 u5 u5",
	"Ridge":"r1 m2 u2 v1 u3 u3 u2 a5 u4 u4 m3 v5 u5 u1",
	"High":"r1 m2 u2 v1 u3 u3 u2 a5 u4 u4 m3 v5 u5 u1 f4 u6 u6",
	"Latch":"m1 v1 u2 w2 v3 u2 u3 a5 u4 u4 m3 v5 u5 u1 r14 v6 u6",
	"Lift":"a1 m2 v1 u2 u3 u2 u3 m3 v4 f5 u5 u1 u4 a6 v6 u6 r4",
	"Pier":"m1 u2 v1 u2 m2 u3 u3 u1 m3 v4 u4 a5 u5 u5 r4 v6 u6",
}
const TYPES={"r":"repeater","m":"mortar","w":"winch","a":"arc","f":"flare","x":"axle"}
const COAST={
	"Lock":"m1 u1 u2 u2 u1 a3 u3 u3 f6 u4 u4 r7 v5 u5 f9 u6 u6",
	"Jetty":"a1 u1 u2 u2 u1 f3 u3 u3 f5 u4 u4 f7 u5 u5 f10 v6 u6",
	"Cable":"w2 v1 m3 u3 u3 u1 u2 r5 v4 u4 f7 u5 u5 r9 u6 u6 a6 u7 u7",
	"Sluice":"m1 u1 u2 u2 u1 a3 u3 u3 m6 v4 u4 r7 v5 u5 a9 u6 u6",
	"Beacon":"s1 m2 f1 u2 v3 u2 u3 m4 v4 u4 f6 u5 u5 f7 u6 u6",
	"Relay":"f2 u2 v1 u2 u1 f4 u3 u3 a5 u4 u4 r6 v5 u5 f7 u6 u6",
	"Lee":"m1 u1 u2 u2 u1 a3 u3 u3 f6 u4 u4 r7 v5 u5 f9 u6 u6",
	"Ferry":"a1 u1 u2 u2 u1 f3 u3 u3 f5 u4 u4 f7 u5 u5 f10 v6 u6",
	"Quay":"m1 u1 u2 u2 u1 a3 u3 u3 m6 v4 u4 r7 v5 u5 a9 u6 u6",
	"Skiff":"s1 m2 f1 u2 v3 u2 u3 m4 v4 u4 f6 u5 u5 f7 u6 u6",
}
const FAN_AIMS=[-2.36,-1.15,-2.38,-2.71,-1.51,-2.44,-2.65,-1.25,-2.55,-2.36]
var orders:PackedStringArray
var active:bool
var field_orders:=9
var late_hold:=.68
var cancel_local:=true
var aim:=true
var bearings:=FAN_AIMS.duplicate()
var spills:=0
var elapsed:=0.0
var clock:=0.0
var births:={}

var logs:=[]
var reels:=0
var swept:=0
var use_crew:=false
var use_spills:=true
var use_repairs:=true
var g:=Game.new()

func _init(plan:String,play:bool):
	orders=PLANS.get(plan,plan).split(" ",false)
	active=play
	if plan in [PLANS.Glass,"Glass",PLANS.Plate,"Plate",QUARRY.Latch,QUARRY.Prism,COAST.Beacon]:field_orders=7
	# Cable shear needs the exit of the scale clear for wave seven.
	if plan==QUARRY.Latch:bearings[6]=-2.4
	# The three lenses share the returning benches. Blow across that
	# corridor instead of tracking the two approaches.
	if plan==QUARRY.Bus:
		bearings=[-2.36,-2.35,-2.8,2.9,-3.06,2.95,3.1,2.95,2.95,3.08]
		field_orders=6

func buy():
	while orders:
		var op:=orders[0][0]
		var idx:=int(orders[0].substr(1))
		if op=="s":
			if not g.sell(idx):break
		elif op in ["u","v"]:
			if not g.upgrade(idx,int(op=="v")):break
		elif not g.build(g.map.sites[idx],TYPES[op]): break
		orders.remove_at(0)

func prepare():
	if use_crew and not g.sweep:g.toggle_sweep()
	if active and g.fan and aim: g.aim_fan(bearings[g.wave-1])
	if active:
		for w in g.wrecks.duplicate(): g.collect(w.id)
	buy()
	if active:
		for t in g.towers:
			if t.type=="winch" and not t.reel: g.toggle_reel(t.id)
			if t.type=="flare" or (t.type=="mortar" and t.branch==1):
				g.set_priority(t.id,"strongest")
	clock=0.0

func act():
	if not active or g.phase!="wave":return
	if g.rules.has_method("pump") and g.rules.pumped<0:
		for boat in g.enemies:
			if boat.get("afloat",false):
				g.rules.pump(g,boat.bank)
				break
	if g.wave>=field_orders and clock>0 and int(clock*4)%60==0: buy()
	for w in g.wrecks.duplicate():
		if g.rules.has_method("bank") and g.rules.bank(g,w.id):break
		if not births.has(w.id):births[w.id]=elapsed
		var age:float=elapsed-births[w.id]
		if age<1.0 or int(elapsed*4)%4!=0:continue
		if w.hooked:continue
		var danger:bool=w.owner>=0
		for e in g.enemies:
			if e.type in Game.HEAVIES and g._shares_road(e,w) and e.distance<w.distance and e.distance>w.distance-5:
				danger=true
		if not danger and (g.sweep or w.get("reeling",-1)>=0): continue
		if danger or age>=2.5 or w.value>=Game.WRECK_BASE+2*Game.WRECK_STEP:
			g.collect(w.id)
			break
	if use_repairs and g.wave==10 and clock>55. and int(clock*4)%4==0 and g.can_repair():
		g.repair()
	if use_spills and g.charged:
		for e in g.enemies:
			if (g.wave==10 and e.type=="boss" and e.distance>g.map.distances.back()*late_hold and not e.warning) or (e.warning>0 and e.warning<=1.3 and (cancel_local or not e.has("machine") or e.has("drought_line"))) or (g.wave==2 and e.tow>=0) or (g.wave>=5 and g.wave<10 and e.jammed and e.x>-10):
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
				if e.has("reel"): reels+=1
				if e.has("sweep"):swept+=1
				if e.kind=="leak":
					var key:String=e.get("type",str(e.value))
					leaked[key]=leaked.get(key,0)+1
			g.events.clear()
		if active and g.phase=="build":
			for w in g.wrecks.duplicate():g.collect(w.id)
		logs.append([wave,g.water,g.scrap,start,g.towers.size(),leaked,spent,clock])
		if g.phase!="build":break
