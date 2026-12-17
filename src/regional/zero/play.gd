extends "res://src/regional/line/return_yard.gd"
func make_game()->Game:return preload("res://src/regional/zero/register.gd").make(difficulty)

func entries()->Dictionary:
	return {
		"Three gates":"The bore, quarry and camp roads meet just before the spring pump.",
		"Yard lamp":"The beam reveals Covered drays on one approach for 5 seconds. Night watch covers another.",
		"Patch balloon":"Stop the balloon or flood the Bowser to interrupt repairs.",
		"Felt press":"The press brings four layers of felt to the spring. Rag picker strips a layer on each pull."}

func local_status(game:Game)->String:return game.rules.tool_status(game)
