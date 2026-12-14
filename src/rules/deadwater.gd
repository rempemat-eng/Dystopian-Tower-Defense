extends "res://src/rules/road.gd"


func challenge_met(game) -> bool:
	return game.pickups.saved >= game.map.goal
