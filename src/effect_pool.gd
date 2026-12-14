extends RefCounted
## Only presentation uses slots. Hooks, tows, bank timers, warnings, heat and
## other live decisions are drawn from the simulation even with no slots left.
const CAPACITY := [16, 32, 56]
# Importance is an eviction order, not a delay. Even at 2x a spill must show
# where it happened, while a skid mark from an old jam can disappear.
const PRIORITY := {
	"jam":0, "shunt":0, "scour":0, "plate":1, "shot":2, "pulse":2,
	"kill":3, "strip":3, "rush":4, "returned":4, "crush":4, "theft":4,
	"drop":4, "salvage":5, "build":5, "sell":5, "upgrade":5,
	"leak":6, "spill":7, "crane":7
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

func advance(dt: float, tier: int) -> void:
	limit = CAPACITY[tier]
	for i in range(active.size()-1,-1,-1):
		var fx := active[i]
		fx.age += dt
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
	# The most frequent event schemas are fixed. Reuse their existing fields
	# in place, but discard optional keys when a different event takes over.
	if slot.size() != event.size()+1 or event.kind != slot.get("kind") or event.kind not in ["shot","kill","jam","shunt","plate"]:
		slot.clear()
	slot.merge(event,true)
	slot.rank = rank
	active.append(slot)
