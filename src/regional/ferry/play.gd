extends "res://src/regional/line/return_yard.gd"

func make_game()->Game:return preload("res://src/regional/ferry/register.gd").make(difficulty)

func entries()->Dictionary:
	return {
		"Chain ferry":"Two slips take diesel from the same berth. Guard both delivery roads.",
		"Quay runner":"Build between the roads. The gunner stays with a busy slip and cannot shoot while crossing.",
		"Line boat":"Boat and cart take 4 diesel together. Keep their slip under fire.",
		"Pontoon van":"Takes 3. Mooring post folds the shields on the inner road.",
		"Ballast king":"A heavy cart lands on each slip. Each part takes 2 diesel."}

func local_status(game:Game)->String:return game.rules.tool_status(game)
