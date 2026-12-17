extends "res://src/regional/line/return_yard.gd"

func make_game()->Game:return preload("res://src/regional/draw/register.gd").make(difficulty)

func entries()->Dictionary:
	return {
		"Two ramps":"Both doors take medicine from the same clinic. Guard both turns.",
		"Arcade":"The ruined market blocks direct fire. A shell can clear the wall.",
		"Wrecking ball":"Swing across a tight queue. A successful shove closes a parked shutter.",
		"Shutter lorry":"Takes 3. Its side screen blocks a shot to another cab for up to 4.5 seconds. Move it or lob over it.",
		"Ward breaker":"Takes 6. Each catch net absorbs one hit. Use a rapid gun before your slow shot."}

func instructions(game:Game)->String:
	if game.rules.curtains:return "Shoot the Shutter lorry or lob over its screen."
	return game.dispatch().get("brief","Both doors draw from the same clinic.")

func local_status(game:Game)->String:return game.rules.tool_status(game)
