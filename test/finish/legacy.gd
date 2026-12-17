extends SceneTree
## Exercise the same file parser, inherited-file path and one-time Campaign
## import used by the title screen. Never use an installed profile path.
const Profile=preload("res://src/profile.gd")
const Book=preload("res://src/regional/line/book.gd")
var checks:=0
var failed:=0

func check(ok:bool,message:String):
	checks+=1
	if not ok:
		push_error(message)
		failed+=1

func exercise(edition:int):
	var original:="user://prior-%d-%d.json"%[OS.get_process_id(),edition]
	var target:="user://next-%d-%d.json"%[OS.get_process_id(),edition]
	var win:={"wins":1,"stars":2,"best_water":14}
	var fixture:={"version":edition,"prefs":{"effects":38,"music":61,"muted":true}}
	if edition==1:fixture.record=win
	else:fixture.records=[[null,win]]
	if edition>=3:fixture.stop_ids=["deadwater","limekiln","salt","coast"]
	var file:=FileAccess.open(original,FileAccess.WRITE)
	file.store_string(JSON.stringify(fixture))
	file.close()
	var hash_before:=FileAccess.get_sha256(original)
	var incoming:=Profile.new(target,original)
	var book:=Book.new(false)
	check(incoming.record_for(0,1).stars==2,"Original stars %d"%edition)
	check(incoming.prefs.muted and incoming.prefs.music==61 and incoming.prefs.effects==38,"Settings %d"%edition)
	check(not incoming.prefs.shake and incoming.prefs.bindings.is_empty(),"New defaults %d"%edition)
	check(book.import_profile(incoming),"Import %d"%edition)
	check(book.best(0,1)==Vector2i(2,14) and book.available(1) and not book.available(2),"Retain first clear %d"%edition)
	var balance:=book.earned()
	var restored:=Profile.new(target)
	check(restored.prefs==incoming.prefs and restored.record_for(0,1).stars==2,"Reload %d"%edition)
	check(not book.import_profile(restored) and book.earned()==balance and balance>0,"No extra stamps %d"%edition)
	check(FileAccess.get_sha256(original)==hash_before,"Older file untouched %d"%edition)
	for path in [original,target]:
		if FileAccess.file_exists(path):DirAccess.remove_absolute(path)

func _initialize():
	for edition in range(1,Profile.VERSION+1):exercise(edition)
	print("Classic versions 1–",Profile.VERSION," · ",checks," checks · ",failed," failed")
	quit(int(failed>0))
