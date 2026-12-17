extends SceneTree
## Complete a season on temporary receipts. A simulated outcome isolates the
## station's validation from the vehicle balance and map objectives.
const Book=preload("res://src/regional/line/book.gd")
const Profile=preload("res://src/profile.gd")
const PREVIOUS:=["deadwater","limekiln","canal","mill","salt","coast","dock","thaw"]
const EXT:=["",".old",".new",".pending"]
class Log extends Book:
	func _path()->String:return "user://stamps-%d.cfg"%OS.get_process_id()
	func _legacy_path()->String:return "user://previous-%d.cfg"%OS.get_process_id()

class Duty:
	var map:={}
	var reserve_id:String
	var mode:int
	var rating:int
	var water:int
	var wave:=10
	var waves:=[]
	var phase:="won"
	var overtime:=false
	var challenge:=false
	var line_contract:=-1
	func _init(index:int,difficulty:int,stars:int,stock:int,extra:=false):
		map.id=Book.IDS[index]
		reserve_id=Book.STOCK[index]
		mode=difficulty
		rating=stars
		water=stock
		waves.resize(10)
		challenge=extra
	func run_summary()->Dictionary:return {"stars":rating}

static func ticket(index:int,contract:int,stock:int)->Duty:
	var duty:=Duty.new(index,Book.Shifts.mode(index,contract),0,stock,contract==1)
	duty.line_contract=contract
	duty.overtime=contract==2
	duty.wave=Book.Shifts.count(index,contract)
	duty.waves.resize(duty.wave)
	return duty

var count:=0
var failed:=0
var target:=Log.new(false)._path()
var legacy:=Log.new(false)._legacy_path()
var folder:=DirAccess.open("user://")

func expect(ok:bool,note:String):
	count+=1
	if not ok:
		failed+=1
		push_error(note)

func clean():
	for path in [target,legacy]:
		for suffix in EXT:
			if FileAccess.file_exists(path+suffix):
				expect(folder.remove((path+suffix).get_file())==OK,"Clean private copy")

func prior(index:int,file:String):
	var data:=ConfigFile.new()
	data.set_value("line","edition",1)
	for i in index:
		data.set_value(PREVIOUS[i],"Standard",Vector2i(2,8+i))
	expect(data.save(file)==OK,"Construct original regional stamp book")

func migration():
	for n in 9:
		prior(n,legacy)
		var sheet:=Log.new()
		expect(sheet.results.size()==n and sheet.total()==n*2,"All original ratings at %d"%n)
		for i in 8:
			var slot:=Book.IDS.find(PREVIOUS[i])
			var expected:=Vector2i(2,8+i) if i<n else Vector2i.ZERO
			expect(sheet.best(slot,1)==expected,"Mapped by name "+PREVIOUS[i])
			if i<n:expect(sheet.available(slot) and sheet.taught(PREVIOUS[i]),"Earlier duties remain open")
		if n==3:
			expect(sheet.first_open()==2 and sheet.available(4) and sheet.available(5),"Salt is next and the canal clear still opens the mill")
			expect(not sheet.available(3) and not sheet.available(6),"No extra completions")
			expect(sheet.loadout(5)==Book.DEFAULTS[5],"The bypass can still supply its local crews")
		expect(not FileAccess.file_exists(target),"Reading the survey does not rewrite it")
	prior(3,legacy)
	var original:=FileAccess.get_sha256(legacy)
	var sheet:=Log.new()
	var old:=Profile.new("")
	var row:=func(stars:int,stock:int):return {"wins":2,"stars":stars,"best_water":stock}
	var data:={"version":10,"met":["v:bike","t:repeater","retired"],"challenge_wins":{"deadwater":21},
		"lessons":{"deadwater":true,"salt":true},"records":[
		[null,row.call(1,20),row.call(2,8)],[null,row.call(3,15)],[],[row.call(2,10)]]}
	old._load_progress(data,["deadwater","limekiln","salt","coast"])
	expect(sheet.import_profile(old),"Join the campaign and original line")
	expect(sheet.best(0,1)==Vector2i(2,8) and sheet.best(0,2)==Vector2i(2,8),"Better surveyed run retained alongside Drought")
	expect(sheet.best(1,1)==Vector2i(3,15),"Higher campaign rating replaces a lower survey")
	expect(sheet.best(3,0)==Vector2i(2,10) and sheet.best(4,1)==Vector2i(2,10),"Non-contiguous coast and canal clears retained")
	expect(sheet.earned()==4+1+7+8+5+6+2,"Overlapping score and old challenge wins credited once")
	expect(sheet.taught("salt") and sheet.met.size()==2 and sheet.met.has("t:repeater"),"Carry known fields and lessons")
	expect(FileAccess.get_sha256(legacy)==original,"The retired book stays untouched")
	var reopened:=Log.new()
	expect(not reopened.import_profile(old) and reopened._snapshot()==sheet._snapshot(),"Repeated boot cannot re-credit")
	expect(reopened.buy("sorter",0) and reopened.active.get("sorter")==0,"Use a migrated mill issue")
	expect(reopened.reset_line(),"Clear the main line")
	expect(not sheet.buy("comb",0),"A stale book cannot undo reset")
	for suffix in ["",".old"]:
		var check:=Log.new(false)
		expect(check._load(target+suffix) and check.imported and check.results.is_empty(),"Both reset files are empty")
	var bad:=FileAccess.open(target,FileAccess.WRITE)
	bad.store_string("partial")
	bad.close()
	reopened=Log.new()
	expect(reopened.warning!="" and reopened.earned()==0 and not reopened.import_profile(old),"A failed primary after reset never restores earlier clears")
	expect(FileAccess.get_sha256(legacy)==original,"Reset leaves source book in place")
	clean()
	for ext in [".old",".new"]:
		prior(3,legacy+ext)
		var recovered:=Log.new()
		expect(recovered.cleared(4) and recovered.warning!="","Recover a displaced old book "+ext)
		clean()

func accounting():
	var prior:=Book.new(false)
	prior.rosters["deadwater"]=["comb","winch","mortar","repeater"]
	expect(prior._valid() and prior.loadout(0)==prior.rosters.deadwater,"Keep the signed 1.4.5 watch")
	prior.rosters.clear()
	prior.met["t:comb"]=true
	expect(prior.unlocked("comb") and prior.defaults(0).size()==4,"Previously issued card stays open")
	var book:=Log.new()
	expect(book.capacity(0)==3 and book.unlocked_jobs()==["repeater","mortar","winch"],"Three initial crews")
	expect(book.loadout(0)==book.unlocked_jobs() and book.loadout(1).is_empty(),"First crew list")
	expect(book.assign(0,["repeater","winch","mortar"]),"Reorder the three starters")
	expect(not book.assign(0,["comb","repeater","winch"]),"A locked substitution fails")
	expect(not book.assign(0,["mortar","mortar","winch"]),"A repeated crew cannot fill a slot")
	expect(not book.assign(0,["comb","mortar"]),"No half-empty orders")
	expect(not book.teach("thaw") and book.teach("deadwater") and not book.teach("deadwater"),"Lesson once on an open site")
	expect(book.learn(["v:bike","v:bike","t:winch"]) and not book.learn(["v:bike"]),"Guide discoveries are a set")
	expect(not book.learn(["v:chief","v:imaginary"]) and not book.met.has("v:chief"),"Reject a mixed invalid discovery atomically")
	expect(book.learn(["v:chief","v:breaker","v:draw"]),"Revised dispatch keys")
	var fake:=Duty.new(0,1,3,10,true)
	expect(not book.stamp(0,fake),"A challenge cannot open a new stop")
	fake.challenge=false
	var invalid:={"mode":4,"water":21,"phase":"lost","overtime":true,"wave":9,"reserve_id":"fuel","rating":4}
	for key in invalid:
		var original=fake.get(key)
		fake.set(key,invalid[key])
		expect(not book.stamp(0,fake),"Invalid result "+key)
		fake.set(key,original)
	expect(not book.stamp(1,Duty.new(1,1,3,20)) and not book.stamp(0,Duty.new(1,1,3,20)),"Locked and wrong map")
	expect(book.stamp(0,Duty.new(0,1,1,9)) and book.balance()==3,"Initial Standard pay")
	expect(book.capacity(0)==5 and book.loadout(0)==["repeater","winch","mortar","comb","pitch"],"Append new crews without shuffling")
	expect(book.stamp(0,Duty.new(0,1,1,10)) and book.balance()==4,"Crossing half stock pays the difference")
	expect(book.stamp(0,Duty.new(0,1,1,18)) and book.balance()==4,"Better stock within one band does not pay twice")
	expect(not book.stamp(0,Duty.new(0,1,1,18)) and not book.stamp(0,Duty.new(0,1,1,17)),"No repeated or worse result")
	expect(book.stamp(0,Duty.new(0,1,2,5)) and book.balance()==5,"Rating outranks the stock bonus")
	expect(book.stamp(0,Duty.new(0,2,2,7)) and book.balance()==11,"Drought has its own receipt")
	expect(book.stamp(0,Duty.new(0,2,2,8)) and book.balance()==12,"Half of fifteen rounds up")
	expect(book.stamp(0,Duty.new(0,2,0,9,true)) and book.balance()==14,"Challenge pays once")
	expect(not book.stamp(0,Duty.new(0,0,0,20,true)) and book.balance()==14,"Changing mode does not repeat a challenge")
	expect(book.stars(0)==2 and book.total()==3,"Best old rating plus one challenge star")
	expect(not book.buy("sight",0) and not book.buy("comb",2) and not book.buy("comb",4),"Open issue and previous fitting required")
	expect(not book.buy("comb",3) and book.buy("comb",0) and not book.buy("comb",0),"Single first rank")
	expect(book.active=={"comb":0} and book.balance()==13,"First rank fits automatically")
	expect(book.buy("comb",1) and not book.fit("comb",3) and book.balance()==12,"No early capstone")
	expect(book.fit("comb",-1) and book.active.is_empty() and book.balance()==12,"Disable without losing ranks")
	expect(book.buy("comb",2) and book.buy("comb",4) and not book.buy("comb",3),"Choose only one perk")
	expect(book.fit("comb",3) and book.active.comb==3 and book.ranks.comb==[0,1,2,3],"Exchange capstone")
	expect(book.fit("comb",0) and book.active.comb==3 and book.fit("comb",4) and book.balance()==8,"Keep all ranks and swap for free")
	var copy:=Log.new()
	expect(copy.warning=="" and copy._snapshot()==book._snapshot(),"Load memberships, receipts, rosters and fitted practices together")
	expect(copy.reset_skills() and copy.active.is_empty() and copy.ranks.is_empty() and copy.balance()==14,"Return all spent stamps")
	expect(copy.results==book.results and copy.met==book.met and copy.lessons==book.lessons and copy.rosters==book.rosters,"Training reset preserves every other page")
	expect(Log.new()._snapshot()==copy._snapshot(),"Refund persisted")
	expect(not copy.buy("unknown",0) and not copy.buy("comb",-1) and not copy.fit("comb",6),"Wrong identifiers never spend")
	clean()

func season():
	var book:=Log.new(false)
	for i in 8:
		var expect_crew:=[]
		for key in Book.ISSUE:
			if Book.ISSUE[key]<=i:expect_crew.append(key)
		expect(book.unlocked_jobs()==expect_crew,"Issue list "+Book.NAMES[i])
		expect(book.loadout(i)==Book.DEFAULTS[i].filter(func(k):return k in expect_crew).slice(0,book.capacity(i)),"First-time order "+Book.NAMES[i])
		for mode in 3:
			expect(book.stamp(i,Duty.new(i,mode,3,15)),"Final duty "+Book.NAMES[i])
		expect(book.stamp(i,Duty.new(i,1,0,11,true)),"First challenge "+Book.NAMES[i])
	expect(book.earned()==210 and book.total()==32,"Every legacy stamp and eight challenge stars")
	for job in book.unlocked_jobs():
		for node in [0,1,2,4]:
			var before:=book.balance()
			expect(book.buy(job,node) and book.active[job]==node and before-book.balance()==book.cost(node),"Rank %s %d"%[job,node])
		var team:=book.loadout(0)
		if job not in team:team[-1]=job
		expect(book.assign(0,team) and job in book.loadout(0),"Return to the Pass with "+job)
		team.clear()
		expect(book.loadout(0).size()==5,"No alias into assigned roster")
	expect(book.balance()==96 and book.ranks.size()==19,"Each active crew costs six stamps to train")
	expect(book.train_spell("spill",1,true) and book.balance()==95,"Crew and spell training spend the same stamps")
	expect(book.reset_line() and not book.taught("deadwater") and book.earned()==0 and book.unlocked_jobs().size()==3 and book.rosters.is_empty(),"Line reset clears all progress")

func spells():
	var book:=Log.new()
	expect(book.spell_count()==1 and not book.train_spell("spill",1,true),"No borrowing stamps for spells")
	expect(book.stamp(0,Duty.new(0,1,3,20)) and book.buy("repeater",0),"Initial crew receipt")
	# A signed edition-two book refunds retired skills and preserves all earnings.
	var old:=ConfigFile.new()
	expect(old.load(target)==OK,"Load private stamp book")
	old.erase_section_key("line","overtime_imported")
	old.erase_section_key("line","infinite")
	old.erase_section_key("line","spell_levels")
	old.erase_section_key("line","archive")
	old.erase_section_key("line","seal")
	for field in Book.Store.ULTRA_PAGES:old.erase_section_key("line",field)
	old.set_value("line","edition",2)
	old.set_value("line","seal",old.encode_to_text().sha256_text())
	expect(old.save(target)==OK,"Write prior release format")
	var original:=FileAccess.get_sha256(target)
	var restored:=Log.new()
	expect("Returned 1 crew stamp" in restored.warning and restored.balance()==book.earned() and restored.results==book.results,"Migrate pre-spell progress")
	expect(original==FileAccess.get_sha256(target),"Read-only until the next purchase")
	expect(not restored.train_spell("charge",2,true) and not restored.train_spell("spill",3,true),"No early spell or invalid order")
	expect(restored.stamp(1,Duty.new(1,0,3,18)) and restored.spell_count()==2,"Issue at Salt")
	expect(restored.stamp(2,Duty.new(2,1,2,14)) and restored.spell_count()==2,"No early Roadblock")
	expect(restored.stamp(3,Duty.new(3,2,1,5)) and restored.spell_count()==3,"Issue at Ropewalk")
	var prior:=restored.balance()
	for id in Book.SpellBook.IDS:
		for bit in [4,1,2]:
			expect(restored.train_spell(id,bit,true) and not restored.train_spell(id,bit,true),"Buy once, in any order")
	expect(restored.learn(["s:spill","s:charge","s:blockade"]),"Register discoveries")
	var next:=Log.new()
	expect(next._snapshot()==restored._snapshot() and next.balance()==prior-9,"All upgrades and discoveries round-trip")
	var g:=preload("res://src/game.gd").new()
	expect(preload("res://src/regional/line/commission.gd").issue(g,next,0) and g.spell_count==3,"All spells travel to the Pass")
	expect(g.spell_levels==next.spell_levels and g.spell_cost("spill")==roundi(g.Spells.COSTS[0]*.88),"Fittings issued on departure")
	var ticket:=preload("res://src/wave_start.gd").new()
	ticket.take(g,0.)
	g.phase="lost"
	g.spell_count=1
	g.spell_levels.clear()
	expect(ticket.restore(g) and g.spell_count==3 and g.spell_levels==next.spell_levels,"Wave retry restores spell issue")
	expect(next.train_spell("spill",2,false) and not next.train_spell("spill",2,false),"Refund one upgrade once")
	expect(Log.new().spell_levels.spill==5 and g.spell_levels.spill==7 and next.balance()==prior-8,"Independently refunded stamp")
	expect(next.reset_skills() and Log.new().spell_levels.is_empty() and next.balance()==next.earned(),"Combined training refund")
	expect(next.train_spell("spill",2,true) and next.reset_line() and Log.new().spell_levels.is_empty(),"Route erase includes spell training")
	clean()

func campaign():
	var book:=Log.new()
	expect(not book.bank_infinite(0,5) and not book.stamp(0,ticket(0,1,20)),"A clear opens both alternatives")
	expect(not book.stamp(1,ticket(1,0,20)),"Cannot skip a stop")
	for stock in [1,11,12,17,18,20]:
		var rating:=1 if stock<12 else 2 if stock<18 else 3
		var dispatch:=ticket(0,0,stock)
		expect(book.stamp(0,dispatch) and book.stars(0)==rating,"Rate the reserve at %d"%stock)
		expect(book.best_campaign(0)==Vector2i(rating,stock) and book.earned()==2*rating,"Pay new stars once")
		dispatch.mode=1
		expect(not book.stamp(0,dispatch) and book.earned()==2*rating,"Switching difficulty cannot duplicate a star")
	for i in Book.IDS.size():
		if i:expect(book.stamp(i,ticket(i,0,19)),"Campaign win "+Book.NAMES[i])
		var challenge:=ticket(i,1,13)
		var before:=book.earned()
		challenge.wave-=1
		expect(not book.stamp(i,challenge),"No early challenge stamp")
		challenge.wave+=1
		challenge.challenge=false
		expect(not book.stamp(i,challenge),"Contradictory contract")
		challenge.challenge=true
		expect(book.stamp(i,challenge) and not book.stamp(i,challenge),"A single challenge "+Book.NAMES[i])
		expect(book.stars(i)==3 and book.total()==4*(i+1) and book.earned()==before+Book.CHALLENGE_BONUS,"Fourth star is separate")
		before=book.earned()
		for held in [4,5,9,10,14,15,16,21]:
			var award:=int(held>=5)+int(held>=10)+int(held>=15)
			expect(book.bank_infinite(i,held) and not book.bank_infinite(i,held-1),"Only a new high score writes")
			expect(book.infinite_points(i)==award and book.earned()==before+award,"First three milestones at "+Book.NAMES[i])
			if i==0:
				var synced:=Log.new()
				expect(synced.best_infinite(i)==held and synced.balance()==book.balance(),"Immediate Infinite receipt")
		var loss:=ticket(i,2,0)
		loss.phase="lost"
		expect(not book.stamp(i,loss) and not book.stamp(i,ticket(i,2,10)),"Neither cashing out nor losing is a clear")
		expect(book.earned()==before+3 and book.best_infinite(i)==21 and book.stars(i)==3,"Keep the high score after a loss")
	expect(not book.bank_infinite(-1,10) and not book.bank_infinite(Book.IDS.size(),15) and not book.bank_infinite(0,Book.MAX_HELD+1),"Reject impossible high scores")
	expect(book.total()==4*Book.IDS.size() and book.earned()==11*Book.IDS.size() and Log.new()._snapshot()==book._snapshot(),"Three stars, one challenge and three Infinite milestones per stop")
	expect(book.reset_line() and Log.new().infinite.is_empty(),"Line reset clears Infinite")
	clean()

func old_points():
	var prior:=Log.new(false)
	for i in 8:
		for mode in 3:prior.stamp(i,Duty.new(i,mode,3,15))
		prior.stamp(i,Duty.new(i,1,0,11,true))
	prior.imported=true
	var retired:={}
	var active:={}
	for job in prior.unlocked_jobs()+["bell"]:
		retired[job]=[0,1,2,3,4,5]
		active[job]=5
	for id in Book.SpellBook.IDS:
		for bit in Book.SPELL_BITS:prior.train_spell(id,bit,true)
	expect(prior.balance()==201 and prior._save(),"Legacy receipts fund the full signed loadout")
	var old:=ConfigFile.new()
	expect(old.load(target)==OK,"Open signed fixture")
	for field in ["seal","infinite","overtime_imported","archive"]:old.erase_section_key("line",field)
	for field in Book.Store.ULTRA_PAGES:old.erase_section_key("line",field)
	old.set_value("line","edition",3)
	old.set_value("line","ranks",retired)
	old.set_value("line","active",active)
	old.set_value("line","seal",old.encode_to_text().sha256_text())
	expect(old.save(target)==OK,"Write pre-contract profile")
	var book:=Log.new()
	prior.archive={"bell":{"ranks":[0,1,2,3,4,5],"active":5,"legacy":true}}
	expect("Returned 200 crew stamps" in book.warning and book._snapshot()==prior._snapshot() and book.balance()==201,"Refund old training and restore spells")
	expect(book.stamp(0,ticket(0,0,20)) and book.balance()==201,"Better reserve does not reissue three old stars")
	var profile:=Profile.new("")
	var id:=Book.IDS[0]
	var wins:={"wins":1,"stars":2,"best_water":12}
	var old_runs:=[{"score":6,"receipt":Profile._receipt(id,0,6)},{"score":13,"receipt":Profile._receipt(id,1,13)},{"score":18,"receipt":"torn"}]
	profile._load_progress({"version":10,"records":[[null,wins,null]],"overtime_records":{id:old_runs}},[id])
	expect(book.import_profile(profile) and book.best_infinite(0)==13 and book.balance()==203,"Credit only the highest verified Overtime record")
	var again:=Log.new()
	expect(not again.import_profile(profile) and not again.bank_infinite(0,10) and again.balance()==203,"No duplicate Overtime stamps")
	expect(again.bank_infinite(0,15) and again.balance()==204,"Pay only the missing milestone")
	expect(again.reset_line() and not Log.new().import_profile(profile) and Log.new().earned()==0,"Reset blocks reimport")
	clean()

func bad_pages():
	var book:=Log.new()
	expect(book.stamp(0,Duty.new(0,1,1,7)),"Write one receipt")
	var typed:Array[String]=["comb","pitch","mortar","flak","winch"]
	expect(book.assign(0,typed) and Log.new().loadout(0)==typed,"Typed crew manifest round-trips")
	var cleared:=book._snapshot()
	for delta:Dictionary in [
		{"active":{"comb":0}},{"active":{"comb":-1}},{"ranks":{"comb":[1]}},{"ranks":{"comb":[0,0]}},
		{"ranks":{"comb":[0,3,1]}},{"ranks":{"comb":[6]}},{"ranks":{"comb":[true]}},
		{"ranks":{"rack":[0]}},{"ranks":{"ghost":[3]}},{"ranks":{"mortar":"0"}},
		{"challenges":{"salt":true}},{"challenges":{"deadwater":1}},{"met":{"v:absent":true}},
		{"lessons":{"no-stop":true}},{"lessons":{"canal":true}},{"rosters":{"deadwater":["comb"]}},
		{"rosters":{"deadwater":["comb","comb","comb","comb","comb"]}},{"rosters":{"deadwater":[1,2,3,4,5]}},
		{"rosters":{"deadwater":["bell","comb","winch","pitch","mortar"]}},
		{"results":{"deadwater":{"Drought":Vector2i(3,16)}}},{"results":{"coast":{"Hard":Vector2i(3,15)}}},
		{"results":{"deadwater":{"Campaign":Vector2i(3,17)}}},{"results":{"deadwater":{"Campaign":Vector2i(0,0)}}},
		{"infinite":{"deadwater":true}},{"infinite":{"salt":5}},{"infinite":{"deadwater":0}},{"infinite":{"deadwater":Book.MAX_HELD+1}},
		{"spell_levels":{"charge":1}},{"spell_levels":{"ghost":1}},{"spell_levels":{"spill":0}},
		{"spell_levels":{"spill":8}},{"spell_levels":{"spill":true}},{"spell_levels":{"spill":-1}}]:
		var changed:=cleared.duplicate(true)
		changed.merge(delta,true)
		# Give the malformed records a matching check digit. The decoder
		# must still reject them on grounds of issue, type or cost.
		expect(Book.Store.stage(target,changed),"Stage private bad page")
		expect(book._read(target+".pending").is_empty(),"Reject "+str(delta))
		expect(Log.new()._snapshot()==cleared,"Invalid scratch page cannot displace the good book")
	var blocker:=target+".pending"
	expect(DirAccess.remove_absolute(blocker)==OK and DirAccess.make_dir_absolute(blocker)==OK,"Simulate an unwritable staging file")
	expect(not book.buy("comb",0) and book._snapshot()==cleared,"No phantom purchase")
	expect(not book.train_spell("spill",1,true) and book._snapshot()==cleared,"Unwritable spell order rolls back")
	expect(not book.bank_infinite(0,5) and book._snapshot()==cleared,"Unwritable high score can be retried")
	expect(not book.reset_line() and book._snapshot()==cleared,"No phantom erase")
	expect(DirAccess.remove_absolute(blocker)==OK,"Unblock private staging path")
	expect(book.buy("comb",0) and book.balance()==2 and book.buy("comb",1) and book.buy("comb",2) and book.balance()==0,"Can spend exact funds after failed writes")
	expect(not book.buy("pitch",0) and book.balance()==0,"No borrowing from an unearned score")
	var broken:=FileAccess.open(target,FileAccess.WRITE)
	broken.store_string("[line]\nedition=2\n")
	broken.close()
	var prior_state:=Log.new()
	expect(prior_state.warning!="" and prior_state.active.get("comb")==1,"Partial write falls back one transaction")
	clean()

func _initialize():
	for path in [target,legacy]:
		for suffix in EXT:
			if FileAccess.file_exists(path+suffix) or DirAccess.dir_exists_absolute(path+suffix):
				quit(2)
				return
	migration()
	accounting()
	season()
	spells()
	campaign()
	old_points()
	bad_pages()
	print("Line progress: %d checks, %d failed"%[count,failed])
	quit(1 if failed else 0)
