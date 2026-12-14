extends "res://src/rules/traffic.gd"
## A single level crossing. Use arc distances for all movement and gaps.
## Only the central wreck patch and the right of way are shared.
const PATCH := 1.06
const STOP := 2.25
var cuts := PackedFloat64Array()
var closed := -1

func compile_approaches(map, data: Dictionary) -> void:
	var pair:Vector2i=data.crossing
	if pair.y < map.road.size() and map.road[pair.x].is_equal_approx(map.road[pair.y]):
		cuts.append(map.distances[pair.x])
		cuts.append(map.distances[pair.y])

func wreck_distance(enemy: Dictionary, wreck: Dictionary) -> float:
	for arm in cuts.size():
		if absf(wreck.distance-cuts[arm]) <= PATCH and absf(enemy.distance-cuts[1-arm]) < 10:
			return cuts[1-arm]
	return wreck.distance

func align_tow(enemy: Dictionary, wreck: Dictionary) -> void:
	# On the first tow tick pivot the load onto the claimant's road. Never
	# reel it round the reservoir or re-award salvage for earlier crossings.
	if cuts and absf(wreck.distance-enemy.distance) > cuts[1]-cuts[0]-4:
		wreck.distance = cuts[int(enemy.distance > (cuts[0]+cuts[1])*.5)]
		wreck.weave = maxf(0.,1.-absf(wreck.distance-enemy.distance)/TRAILER)*.9

func advance(g) -> void:
	var occupied := -1
	var waiting := 0
	for e in g.enemies:
		if e.type == "kite": continue
		for arm in cuts.size():
			var offset:float=e.distance-cuts[arm]
			if offset > -STOP and offset < STOP + (TRAILER if e.tow>=0 else 0.):
				occupied=arm
			elif offset > -STOP-.4 and offset <= -STOP:
				waiting |= 1<<arm
	# Empty the box before changing direction. When both approaches
	# queue, give the waiting arm a turn as soon as the trailer clears.
	if occupied >= 0:
		closed = 1-occupied
	elif waiting != 3:
		closed = -1
	elif closed != -1:
		closed = 1-closed
	super.advance(g)

func barrier(g,e:Dictionary,next:float) -> float:
	if cuts.is_empty() or e.type == "kite": return next
	for arm in cuts.size():
		var line := cuts[arm]-STOP
		if e.distance <= line and next > line:
			if closed == arm:
				g._jam(e)
				return line
			closed = 1-arm
	return next


func reverse_limit(_map,distance:float)->float:
	var limit:=-INF
	for cut in cuts:
		if distance>cut-STOP:limit=maxf(limit,cut+STOP)
	return limit
