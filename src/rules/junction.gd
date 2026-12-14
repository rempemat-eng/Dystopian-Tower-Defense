extends "res://src/rules/traffic.gd"
## Two approaches feed a common departure road. Distances are offset so
## vehicles on different grades count the same metres to the shared gate.


func compile_approaches(map, data: Dictionary) -> void:
	map._compile(data.lower, map.lower, map.lower_distances)
	map.merge = map.distances.back()
	var shift: float = map.merge - map.lower_distances.back()
	for i in map.lower_distances.size():
		map.lower_distances[i] += shift
	map.lower_distances[-1] = map.merge
	for i in range(0, map.lower.size() - 1, 2):
		map.spans.append([map.lower[i], map.lower[i + 2]])
	var shared: Array[Vector2] = []
	var lengths: Array[float] = [0.0]
	map._compile(data.out, shared, lengths)
	for i in range(1, shared.size()):
		map.road.append(shared[i])
		map.lower.append(shared[i])
		map.distances.append(map.merge + lengths[i])
		map.lower_distances.append(map.merge + lengths[i])


func grade(train: Dictionary, cursor: int) -> int:
	return int(train.grades[cursor])


func reinforce(train: Dictionary, at: int) -> void:
	super.reinforce(train, at)
	train.grades = train.grades.insert(at + 1, train.grades[at])


func spawned(game) -> void:
	game.enemies.sort_custom(game._ahead)


func shares_road(map, a: Dictionary, b: Dictionary) -> bool:
	return b.distance >= map.merge or a.get("grade", 0) == b.get("grade", 0)


func align_tow(enemy: Dictionary, wreck: Dictionary) -> void:
	wreck.distance = maxf(wreck.distance, enemy.distance - TRAILER)
	wreck.grade = enemy.grade


func heading(map, enemy: Dictionary, road: Array, lengths: Array) -> float:
	if absf(enemy.distance - map.merge) >= 1.25:
		return super.heading(map, enemy, road, lengths)
	# Blend bearings over one wheelbase before the straight scale approach.
	var seam := lengths.bsearch(map.merge)
	var approach: float = road[seam - 1].angle_to_point(road[seam])
	var exit_angle: float = road[seam].angle_to_point(road[seam + 1])
	return lerp_angle(approach, exit_angle, smoothstep(-1.25, 1.25, enemy.distance - map.merge))


func tangent(_enemy: Dictionary, _road: Array, bearing: float) -> Vector2:
	return Vector2.from_angle(bearing)


func advance(game) -> void:
	Queue.advance(game, true)
	game.enemies.sort_custom(game._ahead)


func reverse_limit(map,distance:float)->float:
	return map.merge+TRAILER if distance>map.merge-Queue.THROAT else -INF
