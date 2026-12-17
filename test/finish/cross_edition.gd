extends SceneTree
## Linux integration. Run under test/finish/cross_edition.sh only, with an
## isolated data directory. The very same script runs in two real versions.
const Book=preload("res://src/regional/line/book.gd")
const Receipts=preload("res://test/frontier/line/progress_test.gd")
var checks:=0
var errors:=0

func check(ok:bool, label:String):
	checks+=1
	if not ok:
		push_error(label)
		errors+=1

func _initialize():
	var dir:=OS.get_environment("DUSTLINE_TEST_HOME")
	if dir.is_empty() or not OS.get_user_data_dir().begins_with(dir+"/") or not FileAccess.file_exists(dir+"/private-test"):
		printerr("Refusing to run against a player directory.")
		quit(2)
		return
	var mode:=OS.get_cmdline_user_args()[0]
	var book=Book.new()
	if mode=="issue":
		check(book.total()==0 and book._path().ends_with("-v8.cfg"),"Fresh signed ledger")
		for site in Book.IDS.size():
			check(book.stamp(site,Receipts.ticket(site,0,13+site%8)),"Clear")
			if site%2==0:check(book.stamp(site,Receipts.ticket(site,1,3+site)),"Fourth star")
			check(book.bank_infinite(site,5+site),"Infinite")
			check(book.teach(Book.IDS[site]),"Teach")
		for rank in [0,1,2,3]:check(book.buy("repeater",rank),"Rank")
		check(book.train_spell("spill",2,true),"Fitting")
		check(book.assign(0,["bore","repeater","nest","sight","blade"]),"Replay roster")
		var file:=FileAccess.open(dir+"/actual.dat",FileAccess.WRITE)
		file.store_var([book._snapshot(),book.balance(),book.total()])
		file.close()
	else:
		var saved=FileAccess.open(dir+"/actual.dat",FileAccess.READ).get_var()
		for page in saved[0]:
			check(book._snapshot()[page]==saved[0][page],"Receipt drift on "+page)
		check(book.balance()==saved[1] and book.total()==saved[2],"Stamps or stars changed")
		if mode=="migrate":
			check(book.ultra_open(),"Finale access")
			check(book.ultra_bank(15,0,book.ultra_loadout(15),12),"Real save into v9")
		if mode=="reload":check(book.ultra_leg(15)==1 and book.ultra_reserve(15)==12,"Contract resumed")
		if mode=="rollback":check(book._path().ends_with("-v8.cfg"),"Previous application sees original")
	print(mode," · ",book._path()," · ",book.total()," stars · ",book.balance()," stamps · ",checks," checks · ",errors," failed")
	quit(int(errors!=0))
