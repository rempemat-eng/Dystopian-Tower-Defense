extends RefCounted
## Only presentation uses slots. Hooks, tows, bank timers, warnings, heat and
## other live decisions are drawn from the simulation even with no slots left.
const CAPACITY := [16, 32, 56]
# Importance is an eviction order, not a delay. Even at 2x a spill must show
# where it happened, while a skid mark from an old jam can disappear.
const PRIORITY := {
	"jam":0, "shunt":0, "scour":0, "plate":1, "act":1, "shot":2, "impact":3,
	"kill":3, "strip":3, "rush":4, "returned":4, "crush":4, "theft":4,
	"drop":4, "salvage":5, "build":5, "sell":5, "upgrade":5,
	"leak":6, "wash":6, "spill":7, "charge":7, "blockade":7, "crane":7, "detonate":7, "breach":7
}
var active: Array[Dictionary] = []
var limit: int = CAPACITY[2]
# The first active.size() entries are live. Resetting the public view on a
# lesson or a new game returns the whole bank without a separate reset call.
var _slots: Array[Dictionary] = []

func _init() -> void:
	for i in CAPACITY[2]:
		_slots.append({})

func _retire(i: int) -> void:
	var last := active.size()-1
	var expired := _slots[i]
	if i != last:
		_slots[i] = _slots[last]
		_slots[last] = expired
		active[i] = _slots[i]
	active.pop_back()

func _least_important() -> int:
	var victim := 0
	for i in range(1,active.size()):
		var old := active[victim]
		var fx := active[i]
		if fx.rank < old.rank or (fx.rank == old.rank and fx.age > old.age):
			victim = i
	return victim

# The convoy clock owns motion and equipment. A payment must stay legible
# for the same time at 1× and 2×, including when speed changes mid-flight.
const RECEIPTS := ["build","sell","upgrade","salvage","leak","theft","crush","drop"]
func advance(dt: float, tier: int, presentation_dt: float = -1.) -> void:
	limit = CAPACITY[tier]
	for i in range(active.size()-1,-1,-1):
		var fx := active[i]
		fx.age += presentation_dt if presentation_dt>=0. and fx.kind in RECEIPTS else dt
		if fx.age >= fx.duration:
			_retire(i)
	while active.size() > limit:
		_retire(_least_important())

func push(event: Dictionary) -> void:
	# Audio and game-only signals have no transient on the canvas.
	var rank: int = PRIORITY.get(event.kind,-1)
	if rank < 0: return
	if event.kind == "shot" and event.get("jump",false): rank = 1
	if active.size() >= limit:
		var victim := _least_important()
		if active[victim].rank > rank: return
		_retire(victim)
	var slot := _slots[active.size()]
	# Equal-length records can carry different optional fields. Clear the
	# recycled slot before binding it, preserving the dictionary allocation.
	slot.clear()
	slot.merge(event,true)
	place_on_cab(slot)
	slot.rank = rank
	active.append(slot)

static func place_on_cab(item:Dictionary):
	if item.has("source_point"):
		item.x=item.source_point.x
		item.z=item.source_point.y
	if item.has("cab_point"):
		item.tx=item.cab_point.x
		item.tz=item.cab_point.y
