extends "res://src/regional/line/return_yard.gd"
func make_game()->Game:return preload("res://src/regional/gallery/register.gd").make(difficulty)
func entries()->Dictionary:
	return {
		"Gallery":"An avalanche roof protects traffic. Cover both mouths.",
		"Turnouts":"A Clearing train buries a shoulder. Riders queue behind it.",
		"Plough":"Hit both plates with a heavy gun. Gun nest fire bounces off.",
		"Heating oil":"Every leak drains the boiler house. Keep some oil through the final wave.",
		"Ice runners":"A Service van or boiler speeds up skis. A Gritter strips them.",
		"Cornice":"Three fences catch shells. Shoot straight through the cab."}
func local_status(game:Game)->String:return game.rules.tool_status(game)
