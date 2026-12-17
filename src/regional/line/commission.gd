extends RefCounted
## Issue a separate book to each shift. A restart never amends the original
## route, the classic duty, or another profile's difficulty multipliers.
const DryJobs=preload("res://src/dry_freight.gd")
const Local=preload("res://src/regional/line/local_freight.gd")
const Crews=preload("res://src/regional/line/portable.gd")
const West=preload("res://src/regional/line/west_duty.gd")
const East=preload("res://src/regional/line/east_duty.gd")
const Book=preload("res://src/regional/line/book.gd")
const Training=preload("res://src/regional/line/trade.gd")

static func issue(g,records:Book,index:int,short:=false)->bool:
	if not records.available(index) or g.map.id!=Book.IDS[index]:return false
	if not short:
		g.convoy=g.convoy.duplicate(true)
		if index<8:
			DryJobs.apply(g)
			Local.apply(g)
		else:
			# The upper line owns complete local dispatches and rigs.
			g.dry_orders=true
			g.convoy.merge({"z":DryJobs.BREAKER.duplicate(),"o":DryJobs.CHIEF.duplicate()})
		if not Crews.apply(g,records.loadout(index)):return false
		if index<4:West.apply(g)
		elif index<8:East.apply(g)
		else:_start_post(g)
		if records.active and not Training.apply(g,records.active):return false
	g.spell_count=records.spell_count()
	g.spell_levels=records.spell_levels.duplicate()
	return true

static func due(g,records:Book)->Array:
	var found:=[]
	for index in g.spell_count:
		var key:String="s:"+Book.Fields.Aid.Rules.IDS[index]
		if not records.met.has(key):found.append(key)
	for job in records.unlocked_jobs():
		var id:String="t:"+job
		if not records.met.has(id):found.append(id)
	for letter in g.dispatch().formation:
		if letter==" " or not g.convoy.has(letter):continue
		var spec:Dictionary=g.convoy[letter]
		var id:String="v:"+str(spec.get("machine",spec.type))
		if Book.Fields.CARDS.has(id) and not records.met.has(id) and not found.has(id):found.append(id)
	return found

# The upper line's first roster slot takes the opening turn. Some rigs
# need a specific footprint, so check the alternate surveyed sites too.
static func _start_post(g):
	if g.loadout[0]=="repeater":return
	g.scrap+=g.tower_spec("repeater").cost
	g.towers.clear()
	g.sightings.erase("t:repeater")
	for job in g.loadout:
		if g.scrap<g.tower_spec(job).cost:continue
		var start:int=1 if g.map.id=="ferry" and job=="nest" else 0
		for i in g.map.sites.size():
			var at:Vector2=g.map.sites[(i+start)%g.map.sites.size()]
			if not g.legal_site(at,job):continue
			g.scrap-=g.tower_spec(job).cost
			g._next_tower=1
			g._place(g.rules.snap(g.map,at),job)
			return
