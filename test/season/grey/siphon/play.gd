extends "res://test/season/yard.gd"

func make_game()->Game:return Gate.issue("siphon",field_order)


func _reset():
	super()
	if rigs.scenery:rigs.scenery.set("eye_hook",rigs.travelling_eye)
