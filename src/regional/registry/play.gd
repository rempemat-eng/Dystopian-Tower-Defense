extends "res://src/regional/line/return_yard.gd"

func make_game()->Game:return preload("res://src/regional/registry/register.gd").make(difficulty)

func entries()->Dictionary:
	return {
		"Wind registry":"Keep raiders out of the bore tank. Each cab that gets in takes water.",
		"Lake cut":"Runners, Buggies and their escorts cross the lake north of the dry wash.",
		"Survey road":"Bowsers, Pickers, Augers and the Kiln rake follow the southern bank.",
		"Bowser jacket":"From wave 15, use different guns on a Bowser or mark it to break its armour.",
		"Sandstone":"Direct fire needs a gap between the rock faces. Mortars can shoot over them.",
		"Drifting sand":"After nine seconds of calm, sand closes the passing shoulder for eight seconds.",
		"Road boss":"A signal frees an escort to pass. Cover the bend after the signal.",
		"Kiln rake":"Clears the shoulder for nine seconds and rushes the southern bend."}

func local_status(game:Game)->String:return game.rules.tool_status(game)

func instructions(game:Game)->String:
	if game.rules.ploughed>0.:return "The rake cleared the shoulder. Watch for Runners passing on the north cut."
	if game.phase=="wave" and game.rules.drift():return "Sand closes the north shoulder. Catch the Runners behind their escort."
	return super.instructions(game)
