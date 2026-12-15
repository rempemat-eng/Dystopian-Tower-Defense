extends SceneTree
## Saved orders belong to a stop. Relief is a change to just one live run.
const Game=preload("res://src/game.gd")
const Profile=preload("res://src/profile.gd")
var path:="user://crew-proof-%d.json"%OS.get_process_id()
var checks:=0
var failures:=0

func check(ok:bool,why:String):
	checks+=1
	if not ok:
		failures+=1
		push_error(why)

func _initialize():
	quit(1)
	var p:=Profile.new(path)
	orders(p)
	migration(p)
	for stop in Profile.playable_count():
		var g:=Game.new(stop)
		g.phase="won"
		check(p.finish(g),"Campaign clearance")
	check(p.can_fit(Game.CREW_VAN),"Van unlocked by campaign")
	for stop in Profile.playable_count():
		for mode in Game.MODES.size():
			dispatch(p,stop,mode)
	corruption(p)
	interrupted(p)
	selectors(p)
	for suffix in ["",".tmp",".v7.bak"]:
		if FileAccess.file_exists(path+suffix):DirAccess.remove_absolute(path+suffix)
	print("Roster profile: %d checks, %d failed"%[checks,failures])
	quit(int(failures>0))

func orders(p:Profile):
	for stop in Profile.playable_count():
		var day:=Game.Stock.defaults(stop)
		check(p.shift_index(stop)==0 and p.shift(stop)==day,"Fresh Day")
		day.reverse()
		check(p.assign(stop,day),"Day accepts a permutation")
		check(p.choose_shift(stop,1) and p.shift(stop)==day,"First Night duplicates Day")
		var night:=p.shift(stop)
		night.push_back(night.pop_front())
		check(p.shift(stop)==day,"UI drafts cannot mutate the order")
		check(p.assign(stop,night) and p.save(),"Night editable")
		var disk:=Profile.new(path)
		check(disk.shift_index(stop)==1 and disk.shift(stop)==night,"Night saves")
		check(p.choose_shift(stop,0) and p.shift(stop)==day,"Day stays intact")
		check(p.choose_shift(stop,1) and p.shift(stop)==night,"Subsequent Night independent")
		var bad:=night.duplicate()
		bad[1]=bad[0]
		check(not p.assign(stop,bad) and p.shift(stop)==night,"Reject duplicate")
		check(not p.choose_shift(stop,2) and p.shift_index(stop)==1,"Reject invalid shift")
	for stop in [-1,Profile.playable_count()]:
		check(not p.choose_shift(stop,0) and p.shift(stop).is_empty(),"Reject invalid stop")
	var unavailable:=Profile.new("user://bad/path")
	check(not unavailable.choose_shift(0,1) and unavailable.shift_index(0)==0,"Failed write rolls back")
	check(unavailable._night.is_empty(),"No stale copy from a failed switch")

func write_file(data:Dictionary):
	var f:=FileAccess.open(path,FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()

func migration(p:Profile):
	var saved:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(path))
	var old:=saved.duplicate(true)
	old.erase("night_shifts")
	old.erase("active_shifts")
	for v in [7,8]:
		old.version=v
		write_file(old)
		check(p.reload(),"Read prior order book")
		for i in Profile.playable_count():
			check(p.shift_index(i)==0 and p.shift(i)==old.shifts[p._stop_ids[i]],"Prior roster becomes Day")
	var id:=p._stop_ids[0]
	for invalid in [null,{},["comb"],["repeater","comb","mortar","winch","pitch"]]:
		var damaged:=saved.duplicate(true)
		damaged.night_shifts[id]=invalid
		write_file(damaged)
		check(p.reload() and p.shift_index(0)==0 and p.shift(0)==saved.shifts[id],"Bad or locked Night falls back to Day")
		check(p.shift_index(1)==1,"Damage isolated to one stop")
	write_file(saved)
	check(p.reload(),"Restore original valid shifts")

func spare(p:Profile,g:Game)->String:
	for key in p.pool(g.stop):
		if key not in g.loadout:return key
	return ""

func dispatch(p:Profile,stop:int,mode:int):
	var g:=Game.new(stop,mode,Game.CREW_VAN,{},false,mode==2)
	var original:=p.shift(stop)
	check(g.set_loadout(original,true),"Issue Night")
	var key:=spare(p,g)
	var pool:=p.pool(stop)
	var watch:=g.loadout.find("repeater")
	var free:=(watch+1)%g.loadout.size()
	g.water-=1
	g.wave=5
	check(not g.dispatch_relief(free,key,pool),"Too early")
	g.wave=6
	check(g.repair_limit()==0 and not g.repair(),"Van replaces all repair seals")
	check(not g.dispatch_relief(watch,key,pool),"Watch is posted")
	check(not g.dispatch_relief(free,"repeater",pool),"Duplicate")
	check(not g.dispatch_relief(free,key,[]),"Missing clearance")
	check(not g.dispatch_relief(free,"old_kit",pool+["old_kit"]),"Obsolete")
	check(p.save_run(g),"Save before relief")
	var fresh:=Profile.new(path).restore()
	check(fresh!=null and fresh.relief_ready(),"Unused ticket survives Continue")
	check(g.dispatch_relief(free,key,pool) and g.loadout[free]==key,"Swap unused key")
	check(p.save_run(g) and p.shift(stop)==original,"Saved order unchanged")
	var resumed:=Profile.new(path).restore()
	check(resumed!=null and resumed.loadout==g.loadout and resumed.relieved,"Live order survives Continue")
	check(resumed!=null and not resumed.relief_ready() and not resumed.dispatch_relief(free,original[free],pool),"No second ticket")
	if resumed!=null:
		resumed.wave=16
		check(resumed.repair_cost()==0,"No Overtime loophole")

func corruption(p:Profile):
	var g:=Game.new(1,1,Game.CREW_VAN)
	g.wave=6
	g._place(Vector2.ZERO,"winch")
	g.towers.back().dealt=53
	check(g.sell(2) and g.sold_best.type=="winch","Sold crew earned credit")
	check(g.dispatch_relief(g.loadout.find("winch"),"comb",p.pool(1)),"Release sold crew")
	check(p.save_run(g),"Save after release")
	var restored:=Profile.new(path).restore()
	check(restored!=null and restored.sold_best.type=="winch","Keep award after release")
	var row:=p.checkpoint
	for key in ["wave","relieved","loadout","sold_best","repairs"]:
		var forged:=row.duplicate(true)
		match key:
			"wave":forged.wave=5
			"relieved":forged.relieved=false
			"loadout":forged.loadout[0]=forged.loadout[1]
			"sold_best":forged.sold_best.type="spark"
			"repairs":
				forged.repairs=1
				forged.ledger.repairs=Game.REPAIR_PRICES[0]
				forged.scrap-=forged.ledger.repairs
		check(p._resume(forged,Profile.VERSION)==null,"Reject forged "+key)
	var bad:=row.duplicate(true)
	bad.relieved=1
	check(p._resume(bad,Profile.VERSION)==null,"Reject numeric flag")
	bad.erase("relieved")
	check(p._resume(bad,Profile.VERSION)==null,"Missing van flag")
	var ordinary:=Profile._encode(Game.new())
	check(not ordinary.has("relieved"),"No extra fields in standard saves")
	ordinary.relieved=false
	check(p._resume(ordinary,Profile.VERSION)==null,"Reject flag without van")

func interrupted(p:Profile):
	var g:=Game.new(1,1,Game.CREW_VAN,{},false,true)
	g.wave=6
	check(p.save_run(g),"Persist the unspent relief ticket")
	var old:=p.checkpoint.duplicate(true)
	var old_receipt:=p.overtime_best(1,1)
	var original:=FileAccess.get_file_as_bytes(path)
	check(g.dispatch_relief(1,"comb",p.pool(1)),"Spend the ticket on the live board")
	g.wave+=1
	# A directory in the staging slot simulates an interrupted or blocked
	# replacement without relying on filesystem permissions in the test runner.
	check(DirAccess.make_dir_absolute(path+".tmp")==OK,"Block staging file")
	check(not p.save_run(g),"Refuse blocked write")
	check(p.checkpoint==old and p.overtime_best(1,1)==old_receipt,"Continue and Overtime stay committed together")
	check(FileAccess.get_file_as_bytes(path)==original,"Interrupted write preserves the original")
	check(DirAccess.remove_absolute(path+".tmp")==OK,"Unblock staging")
	p.prefs.music=42
	check(p.save(),"A later Settings write succeeds")
	var disk:=Profile.new(path)
	check(disk.checkpoint==old and disk.overtime_best(1,1)==old_receipt and disk.prefs.music==42,"Settings cannot commit a failed dispatch")
	check(p.save_run(g),"Explicit retry saves the exchange")
	var out:=FileAccess.open(path+".tmp",FileAccess.WRITE)
	out.store_string('{"version":')
	out.close()
	disk=Profile.new(path)
	var loaded:=disk.restore()
	check(loaded!=null and loaded.relieved and loaded.loadout==g.loadout,"Ignore incomplete staging file")
	check(disk.choose_shift(1,0) and not FileAccess.file_exists(path+".tmp"),"Switch shift over stale staging")
	loaded=Profile.new(path).restore()
	check(loaded!=null and loaded.relieved and loaded.loadout==g.loadout,"Day selection never reissues a van")

func selectors(p:Profile):
	var base:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(path))
	base.fitting=Game.CREW_VAN
	base.stop=0
	var blocked:=base.duplicate(true)
	blocked.records[0]=[]
	write_file(blocked)
	check(p.reload() and p.can_fit(Game.CREW_VAN) and p.fitting==Game.CREW_VAN and p.pool(0).size()==6,"Uncleared Pass has a local reserve")
	check(p.has_run() and p.restore().fitting==Game.CREW_VAN,"A different stop can still resume its van")
	base.version=7
	base.checkpoint={}
	write_file(base)
	check(p.reload() and p.can_fit(Game.CREW_VAN) and p.fitting==0,"Old selector cannot claim a fitting released later")
