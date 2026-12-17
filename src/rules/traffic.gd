extends RefCounted
## Default road with one passing shoulder. The traffic controller owns
## the geometry and queue order. Game owns effects, earnings and exits.
const Queue = preload("res://src/grade_traffic.gd")
const TRAILER := Queue.TRAILER


func compile_approaches(_map, _data: Dictionary) -> void:
	pass


func grade(_train: Dictionary, _cursor: int) -> int:
	return 0


func reinforce(train: Dictionary, at: int) -> void:
	train.formation = train.formation.insert(at + 1, train.formation[at])


func entry_gap(game, unit: Dictionary, rear: Dictionary) -> float:
	return Queue.gap(game, unit, rear)


func spawned(_game) -> void:
	pass


func shares_road(_map, _a: Dictionary, _b: Dictionary) -> bool:
	return true


func wreck_distance(_enemy: Dictionary, wreck: Dictionary) -> float:
	return wreck.distance


func barrier(_g, _e: Dictionary, next: float) -> float:
	return next


func align_tow(_enemy: Dictionary, _wreck: Dictionary) -> void:
	pass


func heading(_map, enemy: Dictionary, road: Array, _lengths: Array) -> float:
	return road[enemy.segment].angle_to_point(road[enemy.segment + 1])


func tangent(enemy: Dictionary, road: Array, _bearing: float) -> Vector2:
	return road[enemy.segment].direction_to(road[enemy.segment + 1])


func advance(g) -> void:
	for e in g.enemies:
		e.was_jammed = e.jammed
		e.jammed = false
	var behind := {}
	var push := 0.0
	for i in range(g.enemies.size() - 1, -1, -1):
		var e: Dictionary = g.enemies[i]
		if e.type=="kite" or Queue.outside(e) or e.get("afloat",false): continue
		var pushing := false
		if behind and behind.get("burrowed",false)==e.get("burrowed",false) and e.distance - behind.distance <= Queue.gap(g, behind, e) + 0.21:
			g._jam(e)
			g._jam(behind)
			if push > e.velocity and e.hook == -1 and e.tow == -1 and not e.warning and not e.get("fold_time",0.) and not e.get("working",false) and not g._wet(e) and not Queue.cancel_shunt(g,behind):
				e.velocity = push
				pushing = true
				if not e.pushing: g._bumper_contact(e,behind)
		if not pushing: push = 0.0
		e.pushing = pushing
		if e.type in g.HEAVIES and not e.warning and e.velocity >= 2.0:
			push = maxf(push, e.velocity)
		behind = e
	var ahead := {}
	var bike := {}
	var boat:={}
	var previous := INF
	var overtaken := false
	for e in g.enemies:
		var next: float = e.distance + e.velocity * g.TICK
		if e.has("brake_owner"):
			g._credit_braking(e, boat if e.get("afloat",false) else (bike if Queue.outside(e) else ahead))
		if e.type == "kite":
			next = e.distance + e.velocity * g.map.glide_ratio(g.wave) * g.TICK
		elif e.get("afloat",false):
			next=minf(e.edge,next)
			if boat:next=clampf(boat.distance-g._gap(e,boat),e.distance,next)
			boat=e
		elif Queue.outside(e):
			# Riders can pass trucks, but share a narrow shoulder with other riders.
			if bike: next = clampf(bike.distance - g._gap(e, bike), e.distance, next)
			if e.distance<e.get("lane_lock",-INF) and e.delay<g.DELAY_LIMIT:
				next=Queue.queue_rider(g,e,next,ahead)
			bike = e
			var lane:=0.
			if e.type=="breaker":
				next=minf(next,e.limit)
				if absf(e.weave)<.9:next=Queue.queue_rider(g,e,next,ahead)
				lane=g.rules.rider_lane(g,e)
			for other in g.enemies:
				if other.type not in ["bike", "kite"] and not other.get("burrowed",false) and absf(e.distance - other.distance) < 2.7:
					lane = g.rules.rider_lane(g, e)
					break
			# A tender can be approaching from either end of a flooded
			# shoulder. During DRAIN it can still be waiting to rejoin.
			if lane:
				for passing in g.enemies:
					if passing.get("afloat",false) and absf(e.distance-passing.distance)<2.7 and passing.weave*lane>0:
						lane = -lane
						break
			# Never swap verges through a cab. Hold the current side until
			# longitudinal separation allows a crossing. A departing hull
			# keeps its bank until it has fully rejoined the carriageway.
			if e.type=="bike":
				for cab in g.enemies:
					if cab.type in ["bike","kite"] or cab.get("windborne",false):continue
					if absf(e.distance-cab.distance)>g._gap(e,cab)+.42:continue
					if cab.type=="tender" and absf(cab.weave)>.22:
						lane=-signf(cab.weave)*g.map.shoulder
					elif absf(e.weave)>.68 and lane*e.weave<0:
						lane=signf(e.weave)*maxf(g.map.shoulder,absf(lane))
				if ahead and ahead.distance-e.distance>=g._gap(e,ahead)-.00001 and absf(e.weave-ahead.weave)<.71:next=Queue.queue_rider(g,e,next,ahead)
			e.weave = move_toward(e.weave, lane, 4.2 * g.TICK)
		else:
			# Reserve the physical trailer gap on single roads as on a
			# merge. Deploying a cable in an existing jam must never
			# reverse the following truck over a claimed load.
			if ahead: next = maxf(e.distance, minf(next, ahead.distance - Queue.gap(g, e, ahead)))
			ahead = e
		next = barrier(g, e, next)
		g._advance_vehicle(e, next)
		if next > previous: overtaken = true
		previous = next
	if overtaken: g.enemies.sort_custom(g._ahead)


func reverse_limit(_map,_distance:float)->float:
	return -INF
