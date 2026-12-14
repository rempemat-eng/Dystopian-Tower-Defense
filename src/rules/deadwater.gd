extends "res://src/rules/road.gd"


func challenge_met(game) -> bool:
	return game.pickups.saved >= game.map.goal


func build_reason(map, point:Vector2)->String:
	if map.BASIN == Vector2.ZERO:return ""
	return preload("res://src/pass_service.gd").reserve(point,map.LAKE)
