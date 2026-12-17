extends "res://src/regional/line/return_yard.gd"

func make_game()->Game:return preload("res://src/regional/beds/register.gd").make(difficulty)

func entries()->Dictionary:
	return {
		"Filter beds":"Both banks feed one bridge. Protect the clean tank beyond it.",
		"Wall footings":"Set crews on the concrete walls. The reed beds cannot take their weight.",
		"Backwash":"You cannot collect on a flooded apron. Traffic still moves on both roads.",
		"Recovery flatbed":"Stop the repair within 2.5 seconds to free the wreck.",
		"Rail jack":"Take the marked wreck before the Rail jack lifts it for armour."}

func local_status(game:Game)->String:return game.rules.tool_status(game)
