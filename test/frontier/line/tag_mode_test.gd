extends SceneTree
const Station=preload("res://src/regional/line/station.gd")
const Profile=preload("res://src/profile.gd")
const Plate=preload("res://src/stage_plate.gd")
func _initialize():
	var local:="user://stage-display-%d.test"%OS.get_process_id()
	var line:=Station.new(false)
	var profile:=Profile.new(local)
	line.host={"prefs":profile.prefs,"profile":profile}
	var game:={"tag_hover":{"id":5}}
	var failed:=0
	for mode in [2,1,0,2,2,-1,3]:
		line._remember_plate(mode)
		var restored:=Profile.new(local)
		game.tag_mode=restored.prefs.tag_mode
		var wanted:int=mode if mode>=0 and mode<=2 else 2
		if game.tag_mode!=wanted:failed+=1
		if Plate.displayed(game,{"id":5,"stage":2})!=(wanted!=2):failed+=1
		if Plate.displayed(game,{"id":8,"stage":2})!=(wanted==0):failed+=1
		if Plate.displayed(game,{"id":5}):failed+=1
	# In the title lifecycle _ready() parents both sheets. No window is mounted here.
	line.desk.sheet.free()
	line.desk.free()
	line.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(local))
	print("Post tag profile | 28 checks | %d failed"%failed)
	quit(int(failed>0))
