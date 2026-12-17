extends RefCounted
## Test-only commissioning. Neither the production route nor the save book
## knows these stops. Play, captures and the reference drivers all enter here.
const SITES:=["siphon","draw","registry","ferry"]
const STYLES:=["good","a","b","weak","spam","mortar"]
const Dry=preload("res://src/dry_freight.gd")
const Crews=preload("res://src/regional/line/portable.gd")
const Book=preload("res://src/regional/line/book.gd")
const KIT:=["repeater","mortar","winch","sight","comb","flak"]

static func _file(site:String,part:String):
	if site not in SITES:return null
	var path:="res://src/regional/%s/%s.gd"%[site,part]
	return load(path) if ResourceLoader.exists(path) else null

static func issue(site:String,style:="good"):
	var stop=_file(site,"register")
	var orders=_file(site,"orders")
	if not stop or not orders or style not in STYLES:return null
	var g=stop.make(1)
	if not g or g.map.id!=site:return null
	var plan:=order(g,style)
	var opening:String=starter(site,style)
	var kit:=[opening]
	for step in plan:
		if step[1] is String and step[1] not in kit:kit.append(step[1])
	for crew in orders.ROSTER+KIT:
		if kit.size()>=6:break
		if crew not in kit:kit.append(crew)
	# These two survey jobs unlock on arrival at their own stop.
	for job in kit:
		if job in Book.ISSUE:continue
		if job=="ball" and site in ["draw","registry","ferry"]:continue
		if job=="ferry_hand" and site=="ferry":continue
		push_error("Unissued job %s at %s"%[job,site])
		return null
	if kit.size()!=6 or not Crews.apply(g,kit):
		push_error("Invalid six-crew loadout for %s %s %s"%[site,style,kit])
		return null
	g.line_contract=0
	# Every detail has the same purchasing power. Commission the starter
	# in the original footprint, charging the difference before wave one.
	var slot:int=orders.get_script_constant_map().get("BERTH",{}).get(style,0)
	if opening!="repeater" or slot!=0:
		var anchor:Vector2=g.map.sites[slot]
		var balance:int=g.scrap+g.tower_spec("repeater").cost-g.tower_spec(opening).cost
		g.towers.clear()
		g.sightings.erase("t:repeater")
		if balance<0 or not g.legal_site(anchor,opening):return null
		g.scrap=balance
		g._next_tower=1
		g._place(anchor,opening)
	g.issue_field_tiers()
	g.sweep=false
	g.spell_count=3
	g.reserve_id={"draw":"medicine","ferry":"fuel"}.get(site,"water")
	g.map.equipment.free_ground=true
	g.map.equipment.erase("numbered")
	g.map.equipment.erase("piled")
	g.dry_orders=true
	g.convoy=g.convoy.duplicate(true)
	g.convoy.merge({"z":Dry.BREAKER.duplicate(),"o":Dry.CHIEF.duplicate()})
	g.waves=g.waves.duplicate(true)
	g.map.waves=g.waves
	if g.rules.has_method("commission_cycle"):g.rules.commission_cycle(g)
	return g

static func starter(site:String,style:String)->String:
	var book:Dictionary=_file(site,"orders").get_script_constant_map()
	return book.get("OPENERS",{}).get(style,"repeater")

static func order(g,style:String)->Array:
	var data:Dictionary=_file(g.map.id,"orders").get_script_constant_map()
	if data.has(style.to_upper()):return data[style.to_upper()].duplicate(true)
	var out:=[]
	if style=="weak":
		# Start with the issued Ratchet and three paid posts. Cap refits at four.
		var hired:=[0]
		var refits:=0
		for s in data.GOOD:
			if s[1] is String:
				if hired.size()>=4 or s[0] in hired:continue
				hired.append(s[0])
			else:
				if s[0] not in hired or refits>=4:continue
				refits+=1
			out.append(s)
	elif style in ["spam","mortar"]:
		# Prefer the same sites as GOOD. Give both one-type orders every
		# opportunity to spend before extending to other legal sites.
		var sites:=[0]
		for s in data.GOOD:
			if s[0] not in sites:sites.append(s[0])
		for i in g.map.sites.size():
			if i not in sites:sites.append(i)
		for i in sites:
			if i!=0 or style=="mortar":out.append([i,"mortar" if style=="mortar" else "repeater"])
			out.append_array([[i,i%2],[i,i%2]])
	return out

var refits:=preload("res://test/frontier/line/refit_order.gd").new()
var plan:=[]
var cursor:=0
var failure:=""
func buy(g,full:=true):
	while cursor<plan.size():
		var step:Array=plan[cursor]
		if step[0]<0 or step[0]>=g.map.sites.size():
			failure="Unknown site %d"%step[0]
			return
		var here:Vector2=g.map.sites[step[0]]
		if step[1] is String:
			if not g.build(here,step[1]):return
		else:
			var matched:=false
			for t in g.towers:
				if not g._point(t).is_equal_approx(here):continue
				if not refits.fit(g,t.id,step[1],full):return
				matched=true
				break
			if not matched:
				failure="No crew at site %d"%step[0]
				return
		cursor+=1

func prepare(g,weak:bool):
	if not weak:g.clear_yard()
	refits.visit()
	buy(g,not weak)

func act(g,tick:int):
	if refits.ready(tick,g.wave>=3 and tick>0 and tick%120==0):buy(g)
	for w in g.wrecks.duplicate():
		if w.value>=26 or w.get("owner",-1)>=0 or g.contested(w):g.collect(w.id)
