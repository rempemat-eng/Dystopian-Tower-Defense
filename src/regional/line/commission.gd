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
		DryJobs.apply(g)
		Local.apply(g)
		if not Crews.apply(g,records.loadout(index)):return false
		if index<4:West.apply(g)
		else:East.apply(g)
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
