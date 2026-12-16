extends "res://src/main.gd"
## The line owns its own route book. Preserve old Continue, Quick Play
## and the four-stop board exactly as the player left them.
var regional:Node

func action(key:String):
	if regional:return
	if modal=="menu" and not (guide or ending) and key in ["regional","begin_line","resume_line"]:
		regional=load("res://src/regional/line/station.gd").new(not profile_path.is_empty())
		regional.host=self
		regional.direct=key!="regional"
		regional.finished.connect(_back)
		process_mode=Node.PROCESS_MODE_DISABLED
		title_scene.view.render_target_update_mode=SubViewport.UPDATE_DISABLED
		sound.mute(true)
		hide()
		get_tree().root.add_child(regional)
		return
	super.action(key)

func _back(classic:bool):
	regional.queue_free()
	regional=null
	process_mode=Node.PROCESS_MODE_INHERIT
	show()
	title_scene.view.render_target_update_mode=SubViewport.UPDATE_WHEN_VISIBLE
	surveyor.tilt(prefs.tilt,true)
	quality.configure(prefs.graphics,prefs.auto_graphics)
	_apply_settings()
	overlay.queue_redraw()
	if classic:super.action("route")
