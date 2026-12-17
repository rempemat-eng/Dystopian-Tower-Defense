extends "res://src/regional/line/return_yard.gd"

func make_game()->Game:return preload("res://src/regional/taps/register.gd").make(difficulty)

func entries()->Dictionary:
	return {
		"One tank":"Both taps draw from town's last water tank. Hold the bathhouse and market roads.",
		"Manifold truck":"During coupling a Tow hook can stop both hoses. A completed link adds 1 to the next raid only.",
		"Head of line":"Destroy the tank, then the pump, then the intake. Each break can bring an escort down the market road."}

func instructions(game:Game)->String:return game.dispatch().brief if game.dispatch().has("brief") else "Both taps draw from the same tank."
func local_status(game:Game)->String:return game.rules.tool_status(game)
