extends SceneTree
## Launch from a real sealed eight-stop fixture, with files isolated by PID.
## The earlier edition can still play and write its own independent copy.
const Book=preload("res://src/regional/line/book.gd")
const Profile=preload("res://src/profile.gd")
const Tickets=preload("res://test/frontier/line/progress_test.gd")
class Ledger extends Book:
	func _path()->String:return "user://return-book-%d.cfg"%OS.get_process_id()
	func _original_path()->String:return "user://return-origin-%d.cfg"%OS.get_process_id()

var source:=Ledger.new(false)._original_path()
var target:=Ledger.new(false)._path()
var settings:="user://return-prefs-%d.json"%OS.get_process_id()
var checks:=0
var failed:=0

func expect(ok:bool,message:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(message)

func clean():
	for path in [source,target,settings]:
		for suffix in ["",".new",".old",".pending",".tmp"]:
			if FileAccess.file_exists(path+suffix):
				expect(DirAccess.remove_absolute(path+suffix)==OK,"Remove test fixture")

func original()->Ledger:
	var data:=Ledger.new(false)
	data.imported=true
	data.overtime_imported=true
	for id in Book.FIRST_EIGHT:
		data.results[id]={"Standard":Vector2i(3,18),Book.CAMPAIGN:Vector2i(2,13)}
	data.challenges={"deadwater":true,"thaw":true}
	data.infinite={"mill":7,"thaw":16}
	data.ranks={"grit":[0,1,2,4],"nest":[0,1]}
	data.active={"grit":4}
	data.spell_levels={"spill":3}
	data.met={"t:grit":true,"s:spill":true}
	data.lessons={"deadwater":true,"mill":true}
	data.rosters={"deadwater":["repeater","grit","mortar","winch","nest"]}
	data.archive={"block":{"met":true,"ranks":[0],"active":0}}
	return data

func seal(path:String,book:Ledger,edition:int):
	expect(Book.Store.stage(path,book._snapshot()),"Stage receipt")
	var cfg:=ConfigFile.new()
	expect(cfg.load(path+".pending")==OK,"Read fixture pages")
	cfg.erase_section_key("line","seal")
	cfg.set_value("line","edition",edition)
	cfg.set_value("line","seal",cfg.encode_to_text().sha256_text())
	expect(cfg.save(path)==OK,"Seal edition %d"%edition)
	expect(DirAccess.remove_absolute(path+".pending")==OK,"Remove staging page")

func roundtrip():
	var old:=original()
	seal(source,old,6)
	var prior:=FileAccess.get_sha256(source)
	var book:=Ledger.new()
	expect(not book.warning and not FileAccess.file_exists(target),"Opening alone leaves the migration uncommitted")
	expect(book._snapshot()==old._snapshot(),"Restore records, roster, refunds, choices, cards and receipts")
	expect(book.earned()==74 and book.balance()==64,"Preserve legacy completion award and exact training costs")
	expect(book.available(8) and book.first_open()==8 and not book.available(9),"Thaw opens the siphon only")
	expect(not book.unlocked("ball") and not book.unlocked("ferry_hand"),"Unissued crews unavailable")
	for stop in range(8,Book.IDS.size()):
		var name:String=Book.NAMES[stop]
		expect(book.first_open()==stop and book.available(stop),name+" unlocked in order")
		expect(book.loadout(stop)==Book.DEFAULTS[stop] and book.capacity(stop)==6,name+" default order")
		expect(not book.stamp(stop,Tickets.Duty.new(stop,1,3,18)),"No ten-wave legacy credit")
		expect(not book.stamp(stop,Tickets.ticket(stop,1,13)) and not book.bank_infinite(stop,5),"No bonus modes before a clear")
		expect(book.unlocked("ball")==bool(stop>=9) and book.unlocked("ferry_hand")==bool(stop>=11),name+" crew schedule")
		if stop in [9,11]:
			var job:="ball" if stop==9 else "ferry_hand"
			for node in [0,1,2,3]:expect(book.buy(job,node),"Train "+job)
			expect(book.fit(job,4),"Transfer chosen perk")
			expect(book.assign(0,[job,"grit","winch","nest","comb"]),"Return to first stop with "+job)
		expect(book.teach(Book.IDS[stop]),name+" lesson")
		var prior_earned:=book.earned()
		var win:=Tickets.ticket(stop,0,14)
		var stock:String=win.reserve_id
		win.reserve_id="oil" if stock!="oil" else "water"
		expect(not book.stamp(stop,win),name+" wrong reserve")
		win.reserve_id=stock
		expect(book.stamp(stop,win) and book.stars(stop)==2 and not book.stamp(stop,win),name+" clears once")
		expect(book.stamp(stop,Tickets.ticket(stop,1,9)),name+" challenge")
		for held in [4,5,10,15,17]:
			expect(book.bank_infinite(stop,held) and book.infinite_points(stop)==mini(3,held/5),name+" immediate milestones")
		expect(book.earned()==prior_earned+9 and book.best_infinite(stop)==17,name+" only new credits")
		var again:=Ledger.new()
		expect(again._snapshot()==book._snapshot() and again.balance()==book.balance(),name+" exact restart")
		book=again
	expect(book.learn(["t:ball","t:ferry_hand","v:shutter","v:ward","v:lineboat","v:ballast","v:ferry_cart"]),"Discoveries written to guide")
	expect(Ledger.new()._snapshot()==book._snapshot(),"New guide survives restart")
	expect(book.reset_skills() and book.balance()==book.earned(),"Full refund includes new crews and spells")
	expect(book.reset_line(),"Explicit return to start")
	var reset:=Ledger.new()
	expect(reset._snapshot()==book._snapshot() and reset.first_open()==0 and reset.balance()==0,"Reset survives restart")
	expect(not reset.import_profile(Profile.new("")) and not reset.available(8),"No reimport on restart")
	expect(DirAccess.remove_absolute(target)==OK and Ledger.new()._snapshot()==book._snapshot(),"Reset fallback cannot resurrect old saves")
	expect(FileAccess.get_sha256(source)==prior,"Old client keeps its untouched save")
	clean()

func guard():
	var old:=original()
	seal(source,old,6)
	var copy:=Ledger.new()
	old.infinite.mill=8
	seal(source,old,6)
	expect(not copy.teach("limekiln") and not FileAccess.file_exists(target),"A concurrent change must be reopened")
	var latest:=Ledger.new()
	expect(latest.best_infinite(5)==8 and latest.teach("limekiln"),"Read the newer eight-stop record on restart")
	var saved:=Ledger.new()
	seal(target,old,Book.Store.EDITION+1)
	var fingerprint:=FileAccess.get_sha256(target)
	expect(not saved.reset_line(),"Concurrent newer edition stays intact")
	var future:=Ledger.new()
	expect(future._protected and "newer" in future.warning,"No downgrade through a valid older backup")
	expect(not future.reset_line() and not future.teach("deadwater") and FileAccess.get_sha256(target)==fingerprint,"Newer receipt cannot be overwritten")
	clean()
	seal(source+".old",old,6)
	var recovered:=Ledger.new()
	expect(recovered._snapshot()==old._snapshot() and recovered.warning!="","Import the last intact eight-stop backup")
	expect(recovered.reset_line() and not Ledger.new().available(1),"Reset on first import is durable")
	clean()

func resume():
	var p:=Profile.new(settings)
	for stop in range(8,Book.IDS.size()+1):
		p.prefs.line_stop=stop
		p.prefs.zoom=165
		expect(p.save(),"Save last stop")
		var reopened:=Profile.new(settings)
		expect(reopened.prefs.line_stop==stop and reopened.prefs.zoom==165,"Continue returns to %d"%stop)
	p.prefs.line_stop=Book.IDS.size()+1
	expect(p.save() and Profile.new(settings).prefs.line_stop==0,"Ignore out-of-bounds destinations")
	clean()

func _initialize():
	quit(2)
	for path in [source,target,settings]:
		for suffix in ["",".old",".new",".pending",".tmp"]:
			if FileAccess.file_exists(path+suffix) or DirAccess.dir_exists_absolute(path+suffix):return
	roundtrip()
	guard()
	resume()
	print("Return ledger | %d checks | %d failed"%[checks,failed])
	quit(int(failed!=0))
