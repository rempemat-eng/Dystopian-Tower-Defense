extends RefCounted
## One repair attempt per flatbed. The load stays where it fell, under
## exclusive ownership, so every interruption restores its full value.
const REACH := 1.55
const SECONDS := 2.5


static func reserved(g, wreck: Dictionary) -> bool:
	if wreck.owner < 0:
		return false
	for e in g.enemies:
		if e.id == wreck.owner:
			return e.type == "flatbed"
	return false


static func _claim(g, e: Dictionary) -> void:
	var nearest := {}
	for w in g.wrecks:
		if w.owner >= 0 or w.hooked or not g._shares_road(e, w):
			continue
		var ahead: float = w.distance - e.distance
		if ahead <= 0.0 or ahead > REACH + 0.000001:
			continue
		if not nearest or w.distance < nearest.distance:
			nearest = w
	if not nearest:
		return
	nearest.owner = e.id
	nearest.reeling = -1
	nearest.wound = 0.0
	nearest.erase("safe_time")
	e.working = true
	e.attempted = true
	e.rebuild_id = nearest.id
	e.repair = 0.0
	g._signal("rebuild", e)


static func _clear(e: Dictionary) -> void:
	e.working = false
	e.repair = 0.0
	e.rebuild_id = -1


static func remove(g, e: Dictionary) -> void:
	# The game has already removed a killed or escaped chassis from its
	# array. Resolve by load ID and never release another vehicle's claim.
	if e.type != "flatbed" or not e.get("working", false):
		return
	var wreck: Dictionary = g._wreck(e.rebuild_id)
	if wreck and wreck.owner == e.id:
		wreck.owner = -1
		g._signal("drop", wreck, wreck.value)
	_clear(e)


static func _return_buggy(g, e: Dictionary, wreck: Dictionary) -> void:
	wreck.owner = -1
	g.wrecks.erase(wreck)
	g.pickups.rebuilt += 1
	_clear(e)
	# Swap the chassis, never the entity. Keep the driver's ID, queue slot,
	# spent delay budget, active slows and any local accounting flags.
	var buggy: Dictionary = g.convoy.r
	e.erase("name")
	var old_hp:int=e.hp
	var fraction:=clampf(float(e.hp)/maxi(1,e.max_hp),0.,1.)
	e.merge(buggy, true)
	e.max_hp = maxi(1, roundi(buggy.hp * g.waves[g.wave - 1].scale))
	e.hp = maxi(1, mini(old_hp,roundi(fraction*e.max_hp)))
	g._signal("returned", e)


static func step(g) -> int:
	var completed := 0
	for e in g.enemies:
		if e.type != "flatbed":
			continue
		if not e.get("working", false):
			if not e.attempted and not g._wet(e):
				_claim(g, e)
			continue
		# Wetting wins ties on the final tick. Cancel before consuming a load.
		if g._wet(e):
			remove(g, e)
			continue
		var wreck: Dictionary = g._wreck(e.rebuild_id)
		if not wreck or wreck.owner != e.id:
			_clear(e)
			continue
		e.repair += g.TICK
		if e.repair + 0.000001 >= SECONDS:
			_return_buggy(g, e, wreck)
			completed += 1
	return completed
