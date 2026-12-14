extends "res://src/rules/road.gd"
## A closed scale stops the tailgate. Use actual travel after queuing,
## never the vehicle's requested speed, to decide whether to emit dust.
const Fan = preload("res://src/rules/fan.gd")


func setup(game) -> void:
	game.fan = game.map.equipment.fan.duplicate()


func build_reason(map, point: Vector2) -> String:
	var fan: Dictionary = map.equipment.fan
	return "Keep the fan clear" if point.distance_to(Vector2(fan.x, fan.z)) < 2.05 else ""


func before_advance(game, enemy: Dictionary, next: float) -> void:
	if enemy.type == "tipper":
		enemy.velocity = (next - enemy.distance) / game.TICK


func after_move(game) -> void:
	Fan.step(game)


func shoulder_clear(game, bike: Dictionary) -> bool:
	return not Fan.covers(game.fan, Vector2(bike.x, bike.z), game.fan.angle)


func obscured(game, tower: Dictionary, enemy: Dictionary) -> bool:
	return not game.dust.is_empty() and Fan.obscured(game, tower, enemy)


func finish_wave(game) -> void:
	game.dust.clear()


func challenge_met(game) -> bool:
	return game.wave == game.waves.size() and game.final_leaks == 0
