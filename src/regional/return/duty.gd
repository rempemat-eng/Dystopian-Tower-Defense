extends RefCounted
## A distinct four-call Back shift. The public route and each original
## dispatch book are left alone. The sixth key remains local equipment.
const EXTRA:={"block":"block","sorter":"picker"}
const CANAL:=[
	["Cut the tow",.93,.76,2.3,"pt pp rpt ppp"],
	["Bunched pairs",1.58,.68,2.6,"phpp tpp prpp thp"],
	["Counterweight",2.68,.69,2.4,"thpp hpp rpphr pptr"],
	["Last crossing",3.31,.80,2.3,"tpp hpXp ptpp htr"]]
const MILL:=[
	["Discard rolls",.93,1.04,2.3,"lb LlR drl LD"],
	["Second skin",1.16,.87,2.6,"LDH ldbr lhv LBD lrdr"],
	["Break for lunch",1.48,.84,2.4,"LlDR lhv LDBh hlvR ldd"],
	["Night bale",1.78,.78,2.6,"lbDR LHV LFrb lddV lrHD"]]
const LESSONS:={
	"canal":["Hire the Stop block on the west road. A Pinch cab sprints when the queue starts moving.",
		"Block one cab near the bollards. Double stop can catch the next one in line.",
		"The scale pays once per moving cab. Keep the crossing loaded to bring in more.",
		"The dredger will steal a loose cart. Strip it off the bank before the warning runs out."],
	"mill":["Put a Rag picker ahead of the blinds. A loaded carrier covers the cab behind it.",
		"Sheltered cabs shrug off direct fire. Strip the carrier or drop a shell behind it.",
		"Grab the roll before the blinds. Stop the balloon before it patches the Bowser.",
		"Leave a picker on the freight court. Felt layers on the press count as one more load."]}
const CARDS:={
	"canal":{
		"Pinch cab":"Takes 2. Close-coupled twin wheels pack the queue. Sprints out of the backed-up lock.",
		"Stop block":"Checks fast cabs once. Its sprung foot misses heavy units. Put it after a long queue.",
		"Double stop":"Hold the next fast cab as well. Scale house pays for the first fast cab and strips a water bladder."},
	"mill":{
		"Felt carrier":"Takes 3. Once under load, throws felt over the next nearby cab for 3 seconds. Mortar bypasses it.",
		"Rag picker":"Unwinds a carrier before it can spread cover. Also strips a dray or peels one press layer.",
		"Baling press":"Sell the cloth and tie off one water container. Double feed clears a second wrap instead."}}

class Tools:
	static func stats(level:int,branch:int,cost:int)->Dictionary:
		var handling:=level>1 and branch==0
		return {"damage":0,"base_damage":0,"radius":0.,"range":[4.65,5.29,5.81][level-1],
			"rate":.88 if handling else .60,"shots":0,"upgrade_cost":[58,87,0][level-1],
			"refund":floori(.65*(cost+[0,58,145][level-1]))}

	static func can_strip(t:Dictionary,e:Dictionary)->bool:
		return not (t.has("practice") and t.practice.has("inside")) or (not e.jammed and e.velocity>.01)

	static func cloth(g,t:Dictionary,e:Dictionary):
		if not t.has("practice"):return
		if t.practice.has("brake"):g._slow(e,.36,1.,t)
		if t.practice.has("cloth"):
			g._earn("salvage",t.practice.cloth)
			g._credit_salvage(t,t.practice.cloth)
			g._signal("salvage",e,t.practice.cloth)

	static func payment(g,t,e):
		# No recurring payout. Each accepted recipient has been struck from
		# the outstanding load book before the transaction.
		var amount:=4 if t.type=="block" else 7
		g._earn("salvage",amount)
		t.salvage+=amount
		g._signal("salvage",e,amount)
		if t.level==3:e.damage=maxi(1,e.damage-1)

const PINCH:={"type":"pinch","name":"Pinch cab","hp":63,"speed":4.56,"length":1.42,"reward":6,"damage":2}
const CARRIER:={"type":"carrier","name":"Felt carrier","hp":112,"speed":3.38,"length":2.45,"reward":6,"damage":3,"rolls":true}

static func commission(g):
	var lock:bool=g.map.id=="canal"
	var local:Variant=Buffers.new() if lock else Sorting.new()
	g.rules=local
	g.map.rules=local
	local.setup(g)
	g.loadout.erase("rack" if lock else "comb")
	if lock:
		g.convoy.p=PINCH.duplicate()
	else:
		g.convoy.l=CARRIER.duplicate()
	g.scrap=366 if lock else 445
	g.map.star_water=12
	g.map.goal=7
	g.map.objective="Check 7 cabs" if lock else "Unwind 7 loads"
	g.waves.clear()
	for row in CANAL if lock else MILL:
		var form:String=row[4]
		var grades:=""
		for c in form:grades+=str(int(c!=c.to_lower())) if c!="X" else "0"
		var ticket:={"name":row[0],"scale":row[1]*[.72,1.,1.18][g.mode],"spacing":row[2],"gap":row[3],"formation":form if lock else form.to_lower()}
		if not lock:ticket.grades=grades
		g.waves.append(ticket)

class Buffers extends "res://src/regional/canal/rules.gd":
	var checked:=0
	func setup(g):
		super.setup(g)
		tower_specs.block={"name":"Stop block","cost":74,"range":4.65,"rate":.6,"damage":0,
			"description":"Brake each fast cab once and stop its sprint. Misses heavy traffic."}
		paths.block=[
			{"name":"Check shoe","description":"Longer brake stroke. Resets sooner.","cap_name":"Double stop","cap_description":"Catch a second fast vehicle close behind."},
			{"name":"Weigh ticket","description":"Earn 4 scrap for each checked cab.","cap_name":"Scale house","cap_description":"Also remove one water of cargo capacity. Minimum one."}]
	func tower_stats(key:String,level:int,branch:int)->Dictionary:
		return Tools.stats(level,branch,74) if key=="block" else super.tower_stats(key,level,branch)
	func step(g):
		super.step(g)
		bolt_from_lock(g)
	static func bolt_from_lock(g):
		for e in g.enemies:
			if e.type!="pinch" or e.get("checked",false):continue
			if not e.has("bolt"):
				if e.jammed:e.waited=true
				elif e.get("waited",false) and e.distance>g.map.traffic.far:
					e.bolt=2.4
			if e.get("bolt",0.)>0.:
				e.bolt=maxf(0.,e.bolt-g.TICK)
				e.speed=6.73 if e.bolt>0. else 4.56
	func can_target(g,t,e):
		if t.type!="block":return super.can_target(g,t,e)
		return e.type in ["pinch","bike","buggy"] and not e.get("checked",false) and e.delay<g.DELAY_LIMIT and (e.distance<g.map.traffic.near-3. or e.distance>g.map.traffic.far+3.)
	func check_stop(g,t,e):
		e.checked=true
		if e.type=="pinch":
			e.speed=4.56
			e.bolt=0.
		g._slow(e,g.Practice.brake(t,.19),g.Practice.duration(t,e,2.33 if t.branch==0 else 1.29),t)
		g._signal("strip",e)
		if t.branch==1:Tools.payment(g,t,e)
		checked+=1
	func fire(g,t:Dictionary,e:Dictionary):
		if t.type!="block":super.fire(g,t,e);return
		check_stop(g,t,e)
		if t.level==3 and t.branch==0:
			for back in g.enemies:
				if back.distance<e.distance and e.distance-back.distance<=3. and g._valid(t,back):
					check_stop(g,t,back)
					break
	func challenge_met(g)->bool:return checked>=g.map.goal

class Sorting extends "res://src/regional/mill/shutters.gd":
	var stripped:=0
	func _init():
		super()
		tower_specs.sorter={"name":"Rag picker","cost":82,"range":4.65,"rate":.60,"damage":0,
			"description":"Strip a dray, a carrier or a press layer. Cannot stop bare traffic."}
		paths.sorter=[
			{"name":"Comb roll","description":"Feed the fabric through faster.","cap_name":"Double feed","cap_description":"Grab a second load in reach."},
			{"name":"Tally beam","description":"Sell each recovered load for 7 scrap.","cap_name":"Baling press","cap_description":"Also close one container on each cab. Minimum one."}]
	func tower_stats(key:String,level:int,branch:int)->Dictionary:
		return Tools.stats(level,branch,82) if key=="sorter" else super.tower_stats(key,level,branch)
	func step(g):
		super.step(g)
		unroll_felt(g)
	static func unroll_felt(g):
		for e in g.enemies:
			if e.get("cover",0.)>0.:
				e.cover=maxf(0.,e.cover-g.TICK)
				if g._wet(e):e.cover=0.
			if not e.get("rolls",false) or (e.x< -13. and not e.jammed) or e.x< -24.:continue
			var rear:={}
			for b in g.enemies:
				if b.grade!=e.grade or b.distance>=e.distance or b.get("windborne",false) or b.type in ["carrier","press","kite"]:continue
				if e.distance-b.distance>5.4 or b.get("cover",0.)>0. or b.has("stripped"):continue
				if not rear or b.distance>rear.distance:rear=b
			if rear:
				e.rolls=false
				rear.cover=3.
	func can_target(g,t,e):
		if t.type=="sorter":
			if e.has("stripped") or not Tools.can_strip(t,e):return false
			return e.get("rolls",false) or e.get("cover",0.)>0. or e.type=="dray" or (e.type=="press" and e.armor>0)
		if e.get("cover",0.)>0. and t.type!="mortar":return false
		if e.has("stripped") and e.type=="dray":return true
		return super.can_target(g,t,e)
	func unwind(g,t,e):
		Tools.cloth(g,t,e)
		e.rolls=false
		e.stripped=true
		e.cover=0.
		e.wrapped=false
		if e.type=="press":e.armor=maxi(0,e.armor-1)
		if t.branch==1:Tools.payment(g,t,e)
		g._signal("strip",e)
		stripped+=1
	func fire(g,t:Dictionary,e:Dictionary):
		if t.type!="sorter":super.fire(g,t,e);return
		unwind(g,t,e)
		if t.branch==0 and t.level==3:
			for b in g.enemies:
				if g._valid(t,b):
					unwind(g,t,b)
					break
	func challenge_met(g)->bool:return stripped>=g.map.goal
