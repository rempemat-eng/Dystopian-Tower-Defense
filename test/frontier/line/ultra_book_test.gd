extends SceneTree
## Migration uses a private signed edition-eight fixture. No player path.
const Book=preload("res://src/regional/line/book.gd")
const Receipts=preload("res://test/frontier/line/progress_test.gd")
class Ledger extends Book:
	func _path()->String:return "user://ultra-current-%d.cfg"%OS.get_process_id()
	func _original_path()->String:return "user://ultra-prior-%d.cfg"%OS.get_process_id()

var checks:=0
var failed:=0

func check(valid:bool,label:String):
	checks+=1
	if not valid:
		failed+=1
		push_error(label)

func ceiling():
	var book:=Ledger.new(false)
	for index in Book.IDS.size():
		check(book.stamp(index,Receipts.ticket(index,0,20)),"Three Campaign stars")
		check(book.stamp(index,Receipts.ticket(index,1,18)),"Fourth star")
		for held in [5,10,15,20,105]:
			check(book.bank_infinite(index,held),"Raise Infinite record")
			check(book.infinite_points(index)==mini(3,held/5),"Only first three milestones pay")
	check(book.earned()==176 and book.total()==64,"Sixteen complete books")
	for job in Book.ISSUE:
		for rank in 4:check(book.buy(job,rank),"Fit every training rank")
		var paid:=book.balance()
		check(not book.buy(job,4) and not book.buy(job,5),"No extra capstone")
		check(book.fit(job,4) and book.balance()==paid and book.ranks[job]==[0,1,2,4],"Cost-neutral capstone swap")
	for spell in Book.SpellBook.IDS:
		for bit in Book.SPELL_BITS:check(book.train_spell(spell,bit,true),"Every spell fitting")
	check(book.balance()==35 and book._valid(),"All 22 crews and nine spell fittings")
	for index in Book.IDS.size():
		var order:=book.ultra_loadout(index)
		for replay in 2:
			for leg in 3:check(book.ultra_bank(index,leg,order,20-replay),"Trained replay")
			check(book.ultra_best(index)==60 and book.balance()==35,"Best seal kept without extra stamps")
	var path:=book._path()
	check(Book.Store.stage(path,book._snapshot()) and book._read(path+".pending")==book._snapshot(),"Complete book round trip")
	check(book.reset_skills() and book.balance()==176 and book.ultra_seals.size()==16,"Full refund preserves seals")
	check(DirAccess.remove_absolute(path+".pending")==OK,"Remove cap fixture")

func _initialize():
	var r:=Ledger.new(false)
	var old:=r._original_path()
	var current:=r._path()
	for name in [old,current]:
		for suffix in ["",".old",".pending",".new"]:
			if FileAccess.file_exists(name+suffix) or DirAccess.dir_exists_absolute(name+suffix):
				quit(2)
				return
	ceiling()
	for i in 15:
		check(r.stamp(i,Receipts.ticket(i,0,14)),"Campaign receipt")
		check(not r.ultra_open() and not r.ultra_assign(i,r.loadout(i)),"Locked until finale")
	check(r.stamp(15,Receipts.ticket(15,0,19)),"Finale")
	check(r.bank_infinite(2,19) and r.stamp(1,Receipts.ticket(1,1,14)),"Preserve fourth star, Infinite")
	check(r.buy("nest",0) and r.train_spell("spill",1,true),"Preserve fittings")
	check(Book.Store.stage(old,r._snapshot()),"Stage fixture")
	var cfg:=ConfigFile.new()
	check(cfg.load(old+".pending")==OK,"Read fixture")
	cfg.erase_section_key("line","seal")
	for key in Book.Store.ULTRA_PAGES:cfg.erase_section_key("line",key)
	cfg.set_value("line","edition",8)
	cfg.set_value("line","seal",cfg.encode_to_text().sha256_text())
	check(cfg.save(old)==OK,"Seal prior release")
	var digest:=FileAccess.get_sha256(old)
	var check_balance:=r.balance()
	var stars:=r.total()
	var kit:=["nest","bore","watch","comb","ball","pitch"]
	var live:=Ledger.new()
	check(live._snapshot()==r._snapshot() and live.ultra_open(),"Read edition eight")
	for i in 16:
		var last:=live.loadout(i)
		check(live.ultra_loadout(i).size()==6,"Top up short kits")
		check(live.ultra_assign(i,kit) and live.loadout(i)==last,"Separate rosters")
		check(not live.ultra_assign(i,kit.slice(0,5)),"No missing slots")
		check(not live.ultra_assign(i,kit.slice(0,5)+["bell"]),"No benched crews")
		check(not live.ultra_assign(i,kit.slice(0,5)+["comb"]),"No duplicate")
		var fake:=Receipts.ticket(i,0,19)
		fake.line_contract=3
		check(not live.stamp(i,fake),"No cross award")
		for j in 3:
			check(live.ultra_bank(i,j,kit,8+j),"Settle leg")
			check(not live.ultra_bank(i,j,kit,8+j),"No double settlement")
			live=Ledger.new()
			if j<2:
				check(live.ultra_leg(i)==j+1 and live.ultra_loadout(i)==kit,"Resume exact contract")
				check(not live.ultra_assign(i,last),"Roster locked during contract")
		check(live.ultra_best(i)==27 and live.ultra_leg(i)==0,"Combined reserve")
		check(live.ultra_bank(i,0,live.ultra_loadout(i),3) and live.ultra_forfeit(i),"Failed replay")
		check(live.ultra_best(i)==27 and live.ultra_leg(i)==0,"Loss keeps seal")
	check(live.ultra_seals.size()==16 and live.balance()==check_balance and live.total()==stars,"No stars or stamps paid")
	var active:=live.ultra_loadout(0)
	check(live.ultra_bank(0,0,active,10),"Resume copy test")
	for error in ["bad reserve","late leg","duplicate","bad best","not open"]:
		var state:=live._snapshot()
		match error:
			"bad reserve":state.ultra_runs.deadwater.reserve=21
			"late leg":state.ultra_runs.deadwater.leg=3
			"duplicate":state.ultra_runs.deadwater.kit[0]=active[1]
			"bad best":state.ultra_seals.taps=61
			"not open":state.results.erase("taps")
		check(Book.Store.stage(current,state) and live._read(current+".pending").is_empty(),"Reject "+error)
	check(live.reset_line(),"Reset")
	live=Ledger.new()
	check(live.ultra_runs.is_empty() and live.ultra_seals.is_empty() and not live.ultra_open(),"No old seal after reset")
	check(FileAccess.get_sha256(old)==digest,"Prior release untouched")
	for name in [old,current]:
		for suffix in ["",".old",".pending",".new"]:
			if FileAccess.file_exists(name+suffix):DirAccess.remove_absolute(name+suffix)
	print("Ultra ledger | %d checks | %d failed"%[checks,failed])
	quit(int(failed>0))
