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
			# A booking starts with the same allowance as the historical starter.
# Return its cost before the first purchase. The player places their own
# first crew and pays its normal price, with no free sales or free moves.
static func open_ground(g):
	if not g.map.equipment.get("choose_opening",false):return
	if g.wave!=1 or g.phase!="build" or g.ledger.spent or g.ledger.sales:return
	if g.towers.size()!=1 or g.towers[0].type!="repeater" or g.towers[0].id!=1:return
	g.scrap+=g.tower_spec("repeater").cost
	g.towers.clear()
	g.sightings.erase("t:repeater")
	g._next_tower=1
