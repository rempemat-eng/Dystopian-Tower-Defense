extends SceneTree
## Exercise a sealed 1.6.2 route book, including both old branches, an
## inactive purchase, a spell and the five-wave Infinite receipt.
const Book=preload("res://src/regional/line/book.gd")
class PrivateBook extends Book:
	func _path()->String:return "user://crew-migration-%d.cfg"%OS.get_process_id()
var failed:=0

func check(ok:bool,note:String):
	if not ok:
		failed+=1
		push_error(note)

func old_file(path:String,branches:Dictionary):
	var book:=PrivateBook.new(false)
	book.results={"deadwater":{"Campaign":Vector2i(3,18)},"limekiln":{"Campaign":Vector2i(3,19)}}
	book.infinite={"deadwater":5}
	book.challenges={"deadwater":true}
	book.spell_levels={"spill":3}
	book.ranks=branches
	book.active={"repeater":3}
	check(Book.Store.stage(path,book._snapshot()),"Write private fixture")
	var data:=ConfigFile.new()
	check(data.load(path+".pending")==OK,"Read staged fixture")
	data.set_value("line","edition",4)
	data.erase_section_key("line","archive")
	data.erase_section_key("line","archive")
	data.erase_section_key("line","seal")
	data.set_value("line","seal",data.encode_to_text().sha256_text())
	check(data.save(path)==OK,"Seal as edition four")

func _initialize():
	var path:=PrivateBook.new(false)._path()
	old_file(path,{"repeater":[3,0,1,4,2,5],"comb":[0]})
	var book:=PrivateBook.new()
	check("Returned 11 crew stamps" in book.warning and book.balance()==13,"Full refund covers both paths and idle crews")
	check(book.earned()==15 and book.best_infinite(0)==5 and book.spell_levels=={"spill":3},"Retain earned stamps, score and spells")
	check(book.ranks.is_empty() and book.active.is_empty(),"Never reinterpret an old branch as a new capstone")
	for node in [0,1,2,4]:check(book.buy("repeater",node),"Train after revision")
	var restored:=PrivateBook.new()
	check(not restored.warning and restored.balance()==7 and restored.active=={"repeater":4},"No repeated refund on reopen")
	check(restored.fit("repeater",3) and PrivateBook.new().ranks.repeater==[0,1,2,3],"One paid capstone with a free persistent swap")
	check(restored.reset_skills() and PrivateBook.new().balance()==15,"Return all crew and spell spend")
	old_file(path,{"repeater":[3,2]})
	check(book._read(path).is_empty(),"Do not redeem skipped legacy ranks")
	old_file(path,{"repeater":[3,4,5,0,1,2],"comb":[0,1,2]})
	check(book._read(path).is_empty(),"Do not redeem overspent legacy ranks")
	for suffix in ["",".old",".pending",".new"]:
		if FileAccess.file_exists(path+suffix):DirAccess.remove_absolute(path+suffix)
	print("Training migration: ",failed," failed")
	quit(int(failed>0))
