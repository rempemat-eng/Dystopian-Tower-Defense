extends "res://src/regional/line/return_yard.gd"

func make_game()->Game:return preload("res://src/regional/siphon/register.gd").make(difficulty)
func entries()->Dictionary:
	return {
		"Brake road":"Heavy traffic passes the same western bank twice.",
		"Inspection flume":"Runners from the east have a short ride to the cistern.",
		"Header wash":"Closed for repairs." if challenge else "Opens automatically every 13 seconds. Slows cabs and breaks tows on the return bend.",
		"Chain tractor":"Two carts carry four extra water. Line gang cuts them loose.",
		"Toll collector":"Stops before the merge. Keep it under fire to stop the ram."}
func local_status(game:Game)->String:return game.rules.tool_status(game)
func instructions(game:Game)->String:
	if game.wave==1:return "Keep the riders out of the cistern. The western bank covers both bends."
	return game.dispatch().get("brief","Guard both approaches to the cistern.")


func _reset():
	super()
	if rigs.scenery:rigs.scenery.set("eye_hook",rigs.travelling_eye)
