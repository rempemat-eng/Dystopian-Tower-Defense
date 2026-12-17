extends RefCounted
const Flight=preload("res://src/flight.gd")
## Movement at a shared junction. All approaches reach the merge at the
## same distance. The caller supplies vehicles sorted front to back.

# On the acute spur, 3.9 m upstream is the first safe stop line. The
# two cabs are over three metres apart here, including on the inside turn.
const THROAT := 3.9
const SCALE_ENTRY := 1.68
const SCALE_LENGTH := 2.05
const SCALE_EXIT := SCALE_ENTRY + SCALE_LENGTH + .65
const TRAILER := 1.72
const SHARED := 3 # Independent lanes 0..2, then the merge.


static func outside(e:Dictionary)->bool:
	# A tender also has a passing field, holding a vehicle id.
	return e.type=="bike" or (e.type=="breaker" and e.passing)

static func gap(g, rear: Dictionary, lead: Dictionary) -> float:
	return g._gap(rear, lead) + (TRAILER if lead.tow >= 0 else 0.0)


static func _next_in_line(g, line: float) -> Dictionary:
	# Oldest arrival gets the next slot. Resolve same-frame ties by id,
	# independently of sort order or which road the vehicle took.
	var first := {}
	for e in g.enemies:
		if Flight.airborne(e) or e.distance > line: continue
		if e.distance + e.velocity * g.TICK <= line: continue
		var wait: int = e.get("merge_wait", 0)
		if not first or wait > first.get("merge_wait", 0) or (
				wait == first.get("merge_wait", 0) and e.id < first.id):
			first = e
	return first


static func _pressure(g, lane: Array) -> void:
	var rear := {}
	var push := 0.0
	for i in range(lane.size() - 1, -1, -1):
		var e: Dictionary = lane[i]
		var pushing := false
		if rear and rear.get("burrowed",false)==e.get("burrowed",false) and e.distance - rear.distance <= gap(g, rear, e) + 0.21:
			g._jam(e)
			g._jam(rear)
			if push > e.velocity and e.hook == -1 and not e.warning and not g._wet(e) and not cancel_shunt(g,rear):
				e.velocity = push
				pushing = true
				if not e.pushing: g._bumper_contact(e,rear)
		if not pushing: push = 0.0
		e.pushing = pushing
		if e.type in g.HEAVIES and not e.warning and e.velocity >= 2.0:
			push = maxf(push, e.velocity)
		rear = e


static func _weave(g, bike: Dictionary, merge: float) -> void:
	var offset := 0.0
	for e in g.enemies:
		if e.type=="bike" or Flight.airborne(e) or absf(e.distance - bike.distance) >= 2.7: continue
		if e.grade == bike.grade or maxf(e.distance, bike.distance) >= merge:
			offset = g.map.shoulder
			break
	bike.weave = move_toward(bike.weave, offset, 4.2 * g.TICK)


static func _lane(e: Dictionary, merge: float, admitted: int) -> int:
	return SHARED if e.distance >= merge or e.grade == admitted else e.grade


static func advance(g, weigh := false) -> void:
	var merge: float = g.map.merge
	var line := merge - THROAT
	var holder := {}
	var admitted := -1

	# Only the grade with the right of way transmits pressure into the
	# common lane. Neither queue can push the other across open air.
	var lanes := [[], [], [], []]
	for e in g.enemies:
		e.was_jammed = e.jammed
		e.jammed = false
		if Flight.airborne(e): continue
		# Front-to-back order finds the occupant before its queue. Never
		# leave a stale reservation when a Picker drops a load or dies.
		var tail:float=e.get("tail",e.distance-(TRAILER if e.tow>=0 else 0.))
		if not holder and e.distance > line and tail < merge:
			holder = e
			if e.distance < merge or e.has("tail"): admitted = e.grade
		if not outside(e):
			lanes[_lane(e, merge, admitted)].append(e)
	for lane in lanes: _pressure(g, lane)
	# A shunt can bring a vehicle to an empty junction this tick.
	if not holder:
		holder = _next_in_line(g, line)
		if holder: admitted = holder.grade

	# One lane and one independent passing shoulder per approach. Both
	# shoulder queues feed the same shoulder on the far side of the line.
	var fronts := [{}, {}, {}, {}, {}, {}, {}, {}]
	# A narrow deck takes riders in line. The rider still uses the shoulder
	# up to the gate, then eases in during the approach to the deck. Track
	# the last chassis of either kind past the line until its trailer clears.
	var deck_lead := {}
	for e in g.enemies:
		var next: float = e.distance + e.velocity * g.TICK
		if e.get("windborne",false):
			g._advance_vehicle(e,next)
			continue
		if e.type == "kite":
			g._advance_vehicle(e, e.distance + e.velocity * g.map.glide_ratio(g.wave) * g.TICK)
			continue
		var i := _lane(e, merge, admitted)
		if outside(e):
			if e.type=="breaker":
				next=minf(next,e.limit)
				if e.weave<.9:next=queue_rider(g,e,next,fronts[i])
				e.weave=move_toward(e.weave,g.map.shoulder,4.2*g.TICK)
			elif weigh and e.distance > line and e.distance <= merge + SCALE_EXIT:
				e.weave = move_toward(e.weave, 0., 4.2 * g.TICK)
			else:
				_weave(g, e, merge)
			if e.distance<e.get("lane_lock",-INF) and e.delay<g.DELAY_LIMIT:
				next=queue_rider(g,e,next,fronts[i])
			i += SHARED + 1
		var lead: Dictionary = fronts[i]
		var limit: float = lead.distance - gap(g, e, lead) if lead else INF
		if weigh and e.distance <= merge + SCALE_EXIT and deck_lead and (e.distance > line or (holder and e.id == holder.id)):
			limit = minf(limit, deck_lead.distance - gap(g, e, deck_lead))
			if next > limit:
				g._jam(e)
		if holder and e.distance < merge and e.id != holder.id:
			limit = minf(limit, line)
			if next > line and limit == line:
				e.merge_wait = e.get("merge_wait", 0) + 1
				g._jam(e)
		else:
			e.erase("merge_wait")
		if e.has("brake_owner"):
			# Use the actual room left by the gate or trailer. Waiting at
			# the line never awards a tower credit for additional delay.
			var stop := {} if is_inf(limit) else {"distance": limit + g._gap(e, e), "length": e.length, "type": e.type}
			g._credit_braking(e, stop)
		fronts[i] = e
		# If a cable deploys inside an existing gap, wait for the new
		# spacing to open naturally. Never reverse across a wreck twice.
		g._advance_vehicle(e, maxf(e.distance, minf(next, limit)))
		if weigh and e.distance > line:
			deck_lead = e


# One denied shunt includes the time spent resetting the vehicle. Consume
# the order on contact, never just because a heavy is travelling at speed.
static func cancel_shunt(g,rear:Dictionary)->bool:
	if not rear.erase("no_shunt") or rear.delay>=g.DELAY_LIMIT:return false
	g._slow(rear,.35,.55)
	return true

static func queue_rider(g,e:Dictionary,next:float,lead:Dictionary)->float:
	if lead:
		var limit:float=lead.distance-gap(g,e,lead)
		if next>limit:
			g._jam(e)
			return maxf(e.distance,limit)
	return next
