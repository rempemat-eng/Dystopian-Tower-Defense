extends RefCounted
## All commands go through the same API as a click. r/m/w/a/f/x/p/b/n/h followed by
## a map site buys a tower. u/v followed by its ID takes branch A/B or tier 3.
const Game=preload("res://src/game.gd")
const PLANS=preload("res://test/pass_orders.gd").ORDERS
const SALT=preload("res://test/salt_orders.gd").ORDERS
const QUARRY=preload("res://test/cut_orders.gd").ORDERS
const TYPES={"j":"nest","y":"blade","r":"repeater","m":"mortar","w":"winch","a":"comb","f":"sight","x":"flak","p":"pitch","b":"rack","n":"watch","h":"standpipe"}
const COAST=preload("res://test/coast_orders.gd").ORDERS
const FAN_AIMS=[-2.36,-1.15,-2.38,-2.71,-1.51,-2.44,-2.65,-1.25,-2.55,-2.36]
var orders:PackedStringArray
var active:bool
var field_orders:=9
var final_anchors:=false
var late_hold:=.68
var cancel_local:=true
var aim:=true
var bearings:=FAN_AIMS.duplicate()
var spills:=0
var last_wash:=0
var elapsed:=0.0
var clock:=0.0
var births:={}

var logs:=[]
var reels:=0
var swept:=0
var auto_lifts:=0
var use_crew:=false
var use_spills:=true
var use_repairs:=true
const OT_NAMES:=["Glass","Prism","Press","Beacon"]
# Keep the same signed-out crews. The extra purchase list is handed over
# only after wave 10, so it cannot change the opening loadout or timing.
const OT_EXTENSIONS:=[
	# Pass. Add an inspection pit and two positions on the east cut.
	"v7 u7 m6 v8 u8 f17 u9 u9 r10 v10 u10 f1 v11 u11 r7 u12 u12",
	# Cut. Catch the outer flight, then set the far grade up for a jam.
	"u7 f14 u8 u8 p9 u9 u9 m13 u10 u10 f6 u11 u11 x10 u12 u12",
	# Salt. Assign the outlying pads to the exit line, switch and return.
	"r6 v7 u7 f8 u8 u8 m9 u9 u9 f10 v10 u10 x7 u11 u11",
	# Coast. Hold the flyover approaches and cover the unpumped bank.
	"h7 u7 u7 r5 v8 u8 f4 u9 u9 m8 u10 u10 x10 v11 u11 f11 v12 u12"
]

func prepare_profile(plan:String):
	if g.wave==11 and OT_NAMES[g.stop]==plan:
		orders.append_array(OT_EXTENSIONS[g.stop].split(" ",false))
	if g.wave>10:aim=false # hold the last bearing throughout the timed book
	prepare()

var g:=Game.new()

func _init(plan:String,play:bool):
	orders=PLANS.get(plan,plan).split(" ",false)
	active=play
	if plan in [PLANS.Glass,"Glass",PLANS.Plate,"Plate",QUARRY.Latch,QUARRY.Prism,COAST.Beacon]:field_orders=7

var refits:=preload("res://test/frontier/line/refit_order.gd").new()
var signed_out:=false
var transferred:=false

func sign_out():
	if signed_out:return
	var chosen:=[]
	for order in orders:
		var key:String=TYPES.get(order[0],"")
		if key!="" and key not in chosen:chosen.append(key)
	for key in g.Stock.defaults(g.stop):
		if chosen.size()<g.Stock.SLOTS[g.stop] and key not in chosen:chosen.append(key)
	transferred=not g.Stock.valid(g.stop,chosen)
	signed_out=g.set_loadout(chosen,transferred)
	if not signed_out:push_error("Crew slots exceeded: "+str(chosen))

func buy():
	sign_out()
	while orders:
		var op:=orders[0][0]
		var idx:=int(orders[0].substr(1))
		if op=="s":
			if not g.sell(idx):break
		elif op in ["u","v"]:
			if not refits.fit(g,idx,int(op=="v"),active):break
		elif not g.build(g.map.sites[idx],TYPES[op]): break
		orders.remove_at(0)

func prepare():
	if use_crew and not g.sweep:g.toggle_sweep()
	if active and g.fan and aim:
		# Cycle the signed bearings on longer watches. Keep the original
		# last bearing for the rake, regardless of the number of trains.
		var at:=(g.wave-1)%bearings.size()
		if g.wave>bearings.size() and g.wave==g.waves.size():at=bearings.size()-1
		g.aim_fan(bearings[at])
	if active:
		for w in g.wrecks.duplicate(): g.collect(w.id)
	refits.visit()
	buy()
	# The archived four-stop tapes predate automatic targeting. Replay
	# their original orders. Regional Line dispatches use the live policy.
	if not g.postings:
		for t in g.towers:
			if t.priority=="smart":g.set_priority(t.id,"first")
	if active:
		for t in g.towers:
			if t.type=="winch" and not t.reel: g.toggle_reel(t.id)
			if t.type=="sight" or (t.type=="mortar" and t.branch==1) or (final_anchors and g.wave==10 and t.type=="repeater" and t.id<=5):
				g.set_priority(t.id,"strongest")
	clock=0.0

func act():
	if not active or g.phase!="wave":return
	if g.rules.has_method("pump") and g.rules.pumped<0:
		for boat in g.enemies:
			if boat.get("afloat",false):
				g.rules.pump(g,boat.bank)
				break
	var tick:=roundi(clock*10.)
	if g.line_contract>=0 and g.has_method("field_stats"):
		if refits.ready(tick,g.wave>=field_orders and tick>0 and tick%150==0):buy()
	elif g.wave>=field_orders and clock>0 and int(clock*4)%60==0:buy()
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
	if use_repairs and g.postings and g.wave in [5,6,7,8] and clock==30. and g.scrap>=g.repair_cost()+95 and g.can_repair():
		g.repair()
	if use_repairs and g.wave==10 and clock>55. and int(clock*4)%4==0 and g.can_repair():
		g.repair()
	# The archive orders allowed one wash per train. Now it costs scrap,
	# hold a build budget for the next dispatch until the last machine.
	if use_spills and last_wash!=g.wave and g.spill_ready():
		if g.wave<10 and orders and g.scrap<g.spill_cost()+Game.START_SCRAP:return
		for e in g.enemies:
			if (g.wave==10 and e.type=="boss" and e.distance>g.map.distances.back()*late_hold and not e.warning) or (e.warning>0 and e.warning<=1.3 and (cancel_local or not e.has("machine") or e.has("drought_line"))) or (g.wave==2 and e.tow>=0) or (g.wave>=5 and g.wave<10 and e.jammed and e.x>-10):
				if g.use_spill(Vector2(e.x,e.z)):
					last_wash=g.wave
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
				# The freight guard clears loose deck loads without player input.
				if e.has("deck") and e.kind=="salvage":auto_lifts+=1
				if e.kind=="leak":
					var key:String=e.get("type",str(e.value))
					leaked[key]=leaked.get(key,0)+1
			g.events.clear()
		if active and g.phase=="build":
			for w in g.wrecks.duplicate():g.collect(w.id)
		logs.append([wave,g.water,g.scrap,start,g.towers.size(),leaked,spent,clock])
		if g.phase!="build":break
