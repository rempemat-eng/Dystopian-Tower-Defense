extends RefCounted
## Wind coverage, chalk emission and line-of-sight tests share world metres.
const HALF := 0.48
const RANGE := 9.5
const DUST_TIME := 3.0
const DUST_RADIUS := 1.65
const DUST_REACH := 3.0


static func aim(game, angle: float) -> bool:
	if game.line_contract>=0 or not game.fan or game.phase != "build" or not is_finite(angle):
		return false
	game.fan.angle = wrapf(angle, -PI, PI)
	return true


static func covers(fan: Dictionary, p: Vector2, angle: float) -> bool:
	if fan.is_empty():
		return false
	var dir := p - Vector2(fan.x, fan.z)
	return dir.length_squared() <= RANGE * RANGE and absf(angle_difference(angle, dir.angle())) <= HALF


static func step(game) -> void:
	var dust: Array = game.dust
	for i in range(dust.size() - 1, -1, -1):
		dust[i].time -= game.TICK
		if game.line_contract>=0 and covers(game.fan,Vector2(dust[i].x,dust[i].z),game.fan.angle):
			game.events.append({"kind":"scour","x":dust[i].x,"z":dust[i].z})
			dust.remove_at(i)
		elif dust[i].time < 0.00001:
			dust.remove_at(i)
	for e in game.enemies:
		if e.type != "tipper" or absf(e.x) > -game.VISIBLE_FROM or e.velocity < 0.01:
			continue
		e.emit_time = e.get("emit_time", 0.0) - game.TICK
		if e.emit_time > 0.00001:
			continue
		e.emit_time = 0.60
		var p := Vector2(e.x, e.z) - Vector2.from_angle(e.angle) * 0.85
		if covers(game.fan, p, game.fan.angle):
			game.events.append({"kind": "scour", "x": p.x, "z": p.y})
		else:
			dust.append({"x": p.x, "z": p.y, "time": DUST_TIME})


static func obscured(game, tower: Dictionary, enemy: Dictionary) -> bool:
	# A fresh rinse keeps long shots on this cab at full cadence. It
	# does not erase a cloud that still affects the cab behind it.
	if enemy.has("mist_until") and game.line_contract>=0 and enemy.mist_until>enemy.age:return false
	# Short direct shots, overhead splash and air acquisition stay clear.
	if tower.type == "mortar" or enemy.type == "kite" or game._in_range(tower, enemy, DUST_REACH):
		return false
	var a := Vector2(tower.x, tower.z)
	var b := Vector2(enemy.x, enemy.z)
	for cloud in game.dust:
		var p := Vector2(cloud.x, cloud.z)
		if Geometry2D.get_closest_point_to_segment(p, a, b).distance_squared_to(p) <= DUST_RADIUS * DUST_RADIUS:
			return true
	return false
