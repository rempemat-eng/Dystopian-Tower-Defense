extends SceneTree
## Write to an isolated book, including the two halves of an interrupted
## rename. Never ask for a writable user profile or map unlock.
const Book=preload("res://test/frontier/line/book.gd")

class Ledger extends Book:
	func _path()->String:
		return "user://line-test-%d.cfg"%OS.get_process_id()

var count:=0
var failed:=0

func check(ok:bool,what:String):
	count+=1
	if not ok:
		failed+=1
		push_error(what)

func _initialize():
	var b:=Ledger.new(false)
	var path:=b._path()
	for ext in ["",".new",".old"]:
		if FileAccess.file_exists(path+ext):
			quit(2)
			return
	var folder:=DirAccess.open("user://")
	var name:=path.get_file()
	for i in 8:
		b.results[Book.IDS[i]]={"Relief":Vector2i(2,20),"Standard":Vector2i(1,3),"Drought":Vector2i(3,15)}
		check(b._save(),"Rotate book %d"%i)
		var restored:=Ledger.new()
		check(restored.warning=="" and restored.results==b.results,"Reload all modes at stop %d"%i)
		check(restored.total()==(i+1)*3,"One rating per stop")
	check(folder.rename(name,name+".new")==OK,"Simulate interruption between the two renames")
	var record:=Ledger.new()
	check(record.results==b.results and record.warning!="","Valid interrupted stamp wins over older backup")
	check(record._save(),"Finish interruption recovery")
	for bad in ["unknown","impossible","gap","edition","mode"]:
		var copy:=ConfigFile.new()
		check(copy.load(path)==OK,"Load test file")
		match bad:
			"unknown":copy.set_value("unknown","Relief",Vector2i(1,9))
			"impossible":copy.set_value("canal","Drought",Vector2i(3,20))
			"gap":copy.erase_section("salt")
			"edition":copy.set_value("line","edition","earlier")
			"mode":copy.set_value("dock","Retired",Vector2i(1,2))
		check(copy.save(path)==OK,"Inject "+bad)
		var fallback:=Ledger.new()
		check(fallback.warning!="" and fallback.total()==21 and fallback.available(7),"Recover previous seven after "+bad)
		fallback.results=b.results.duplicate(true)
		check(fallback._save(),"Repair book after "+bad)
		check(Ledger.new().total()==24,"Latest eight restored")
	var empty:=ConfigFile.new()
	empty.set_value("line","edition",0)
	for ext in ["",".old"]:check(empty.save(path+ext)==OK,"Retired format")
	var fresh:=Ledger.new()
	check(fresh.warning!="" and fresh.available(0) and not fresh.available(1),"Clear fallback when both are unreadable")
	for ext in ["",".new",".old"]:
		if FileAccess.file_exists(path+ext):check(folder.remove(name+ext)==OK,"Clean test copy")
	print("Route receipts: %d checks, %d failed"%[count,failed])
	quit(1 if failed else 0)
