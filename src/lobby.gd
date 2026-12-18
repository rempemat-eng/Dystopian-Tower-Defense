extends "res://src/main.gd"
## The line owns its own route book. Preserve old Continue, Quick Play
## and the four-stop board exactly as the player left them.
var regional:Node
# Developers can replay all three old tuning books. The shipped four-stop
# practice board always chooses its own pace, just like the Regional Line.
var test_difficulties:=false
const Shifts=preload("res://src/regional/line/shifts.gd")

func _practice_mode(index:int,requested:int,is_challenge:bool)->int:
	return requested if test_difficulties else Shifts.mode(index,int(is_challenge))

func _route_control(key:String)->bool:
	if test_difficulties:return super._route_control(key)
	if modal=="route" and key in ["mode0","mode1","mode2"]:return true
	var used:=super._route_control(key)
	if used and modal=="route":mode=_practice_mode(stop,mode,challenge)
	return used

func action(key:String):
	# An earned campaign film remains replayable. Quick play keeps its
	# own original ending and is never mistaken for a sixteen-stop clear.
	if key=="credits" and not regional and modal=="menu" and not (guide or ending):
		var records=preload("res://src/regional/line/book.gd").new(not profile_path.is_empty())
		if records.cleared(records.IDS.find("taps")):
			ending=preload("res://src/regional/line/taps_ending.gd").new()
			ending.configure(prefs)
			ending.finished.connect(close_ending)
			add_child(ending)
			sound.sync_music("ending",false)
			return
	if regional:return
	# Haven is a finale design shown outside the campaign. It keeps no record.
	if modal=="menu" and not (guide or ending) and key=="haven":
		regional=preload("res://src/regional/haven/preview.gd").new()
		regional.host=self
		regional.finished.connect(_back)
		process_mode=Node.PROCESS_MODE_DISABLED
		title_scene.view.render_target_update_mode=SubViewport.UPDATE_DISABLED
		sound.mute(true)
		hide()
		get_tree().root.add_child(regional)
		return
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
