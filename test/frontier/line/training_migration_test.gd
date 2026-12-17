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
	for field in Book.Store.ULTRA_PAGES:data.erase_section_key("line",field)
	data.set_value("line","edition",4)
	data.erase_section_key("line","archive")
	data.erase_section_key("line","seal")
	data.set_value("line","seal",data.encode_to_text().sha256_text())
	check(data.save(path)==OK,"Seal as edition four")

func crew_file(path:String):
	# An edition-five book with both fitted and inactive training,
	# a returning order, and two signed rosters at their home stops.
	var book:=PrivateBook.new(false)
	for i in 6:book.results[Book.IDS[i]]={"Campaign":Vector2i(3,18)}
	book.challenges={"canal":true}
	book.infinite={"mill":10}
	book.lessons={"mill":true}
	book.spell_levels={"charge":2}
	book.met={"t:bell":true,"t:block":true,"t:repeater":true,"v:pinch":true}
	book.ranks={"block":[0,1,2,4],"bell":[0,1],"repeater":[0,1,2]}
	book.active={"block":4,"repeater":2}
	book.rosters={
		"deadwater":["block","nest","bell","blade","pitch"],
		"canal":["repeater","gang","block","decant","sight","mortar"],
		"mill":["repeater","bell","sorter","sight","mortar","watch"]}
	check(Book.Store.stage(path,book._snapshot()),"Write private crew fixture")
	var data:=ConfigFile.new()
	check(data.load(path+".pending")==OK,"Read crew fixture")
	for field in Book.Store.ULTRA_PAGES:data.erase_section_key("line",field)
	data.set_value("line","edition",5)
	data.erase_section_key("line","archive")
	data.erase_section_key("line","seal")
	data.set_value("line","seal",data.encode_to_text().sha256_text())
	check(data.save(path)==OK,"Seal the pre-bench order")
	var prior:=FileAccess.get_sha256(path)
	var restored:=PrivateBook.new()
	check(restored.balance()==book.balance()+8 and "Returned 8 crew stamps" in restored.warning,"Release both fitted and idle training exactly")
	check(restored.infinite==book.infinite and restored.results==book.results and restored.spell_levels==book.spell_levels and restored.lessons==book.lessons and restored.challenges==book.challenges,"Preserve shift receipts")
	check(restored.archive.block.ranks==book.ranks.block and restored.archive.block.active==4 and restored.archive.bell.ranks==[0,1] and not restored.archive.bell.has("active"),"Retain exact training state off duty")
	check(restored.ranks=={"repeater":[0,1,2]} and restored.active=={"repeater":2},"Keep unaffected training")
	check(restored.met=={"t:repeater":true,"v:pinch":true} and restored.archive.bell.met and restored.archive.block.met,"Keep old cards out of the field guide")
	for id in book.rosters:
		var index:int=Book.IDS.find(id)
		var team:=restored.loadout(index)
		check(restored._valid_team(index,team) and "bell" not in team and "block" not in team,"Fill only legal crew slots on "+id)
		for slot in team.size():
			var job:String=book.rosters[id][slot]
			check(restored.archive[job].slots[id]==slot if job in Book.ARCHIVE_ISSUE else team[slot]==job,"Preserve order slot "+str(slot))
		check(not restored.assign(index,book.rosters[id]),"No reinstating a bench order")
	for job in Book.ARCHIVE_ISSUE:
		check(not restored.unlocked(job) and not restored.buy(job,0) and not restored.fit(job,-1) and not restored.learn(["t:"+job]),"No new issue for "+job)
	check(restored.loadout(4)==Book.DEFAULTS[4] and restored.loadout(5)==Book.DEFAULTS[5],"Ropewalk and Rag mill replacements")
	check(FileAccess.get_sha256(path)==prior,"Reading a save leaves it intact")
	check(restored.import_profile(preload("res://src/profile.gd").new("")) and "Returned 8 crew stamps" in restored.warning,"Profile import preserves the receipt until the first display")
	var interrupted:=FileAccess.open(path,FileAccess.WRITE)
	interrupted.store_string("truncated")
	interrupted.close()
	restored=PrivateBook.new()
	check("Returned 8 crew stamps" in restored.warning and restored.balance()==book.balance()+8,"A pre-migration backup also reports the refund")
	check(restored.buy("sorter",0),"Save legal order and archived records together")
	var saved:=PrivateBook.new()
	check(not saved.warning and saved.balance()==book.balance()+7 and saved._snapshot()==restored._snapshot(),"Refund does not repeat")
	for corrupt in [{"block":{"active":2}},{"bell":{"slots":{"mill":6}}},{"blade":{"ranks":[0]}}]:
		var state:=saved._snapshot()
		state.archive=corrupt
		check(Book.Store.stage(path,state) and saved._read(path+".pending").is_empty(),"Reject impossible archive "+str(corrupt))
	check(saved.reset_line() and PrivateBook.new().archive.is_empty(),"Explicit line reset also clears archived records")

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
	crew_file(path)
	for suffix in ["",".old",".pending",".new"]:
		if FileAccess.file_exists(path+suffix):DirAccess.remove_absolute(path+suffix)
	print("Training migration: ",failed," failed")
	quit(int(failed>0))
