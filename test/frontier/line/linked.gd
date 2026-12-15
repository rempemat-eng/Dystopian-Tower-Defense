extends "res://src/main.gd"
## Exercise the production game loop with transient workshop and profile
## objects. The four-stop ending and title stay in the shipping campaign.
signal return_to_line
signal settled(g)

func _init():
	profile_path=""

func show_title():pass
func show_ending(_credits_only:=false):pass

func _close_shift():
	super._close_shift()
	settled.emit(game)

func action(key:String):
	if modal in ["pause","won","lost"] and key in ["route","menu"] and not guide:
		return_to_line.emit()
		return
	super.action(key)
