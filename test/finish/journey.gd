extends SceneTree
## A single fresh, private route file. No classic profile is created, no
## stops pre-stamped and no awards, enemies, scrap or crews injected.
const Book=preload("res://src/regional/line/book.gd")
const Station=preload("res://src/regional/line/station.gd")
const Runs=preload("res://test/frontier/line/modes_runs.gd")
const Gate=preload("res://test/season/gate.gd")
const Game=preload("res://src/game.gd")
class Scratch extends Book:
	func _path()->String:return "user://journey-%d.cfg"%OS.get_process_id()

var station:=Station.new(false)
var audio=preload("res://src/audio.gd").new()
var board
var contracts_open:=false
var live:=true
var faults:={}
var steps:=0
var endings:=0
var reloads:=0
var rows:=[]
var replay:={}
var final_game
var focus:=""
var smoke:=false

func _initialize():run.call_deferred()

func check(ok:bool,reason:String):
	steps+=1
	if ok or faults.has(reason):return
	faults[reason]=focus
	push_error(focus+" "+reason)

func reload_book():
	var prior:Dictionary=station.records._snapshot()
	var fresh:=Scratch.new()
	check(not fresh.warning,"Bad save "+fresh.warning)
	check(fresh._snapshot()==prior,"Different route after closing and reopening")
	station.records=fresh
	station.desk.stamps=fresh
	reloads+=1

func play(i:int,again:bool)->Dictionary:
	var key:String=Book.IDS[i]
	focus="%02d %s"%[i+1,key]
	var first:=i<8
	var mode:=Book.Shifts.mode(i,0)
	var book:Book=station.records
	check(book.available(i) and book.cleared(i)==again,"Wrong arrival state")
	if not again:
		check(book.first_open()==i,"Continue offered wrong stop")
		check(not book.available(i+1),"Next stop unlocked before clear")
	var kit:Array=book.defaults(i)
	check(kit.size()==book.capacity(i),"Bad loadout length")
	for retired in ["block","bell"]:
		var illegal=kit.duplicate()
		illegal[0]=retired
		check(not book.assign(i,illegal),"Retired crew could be hired "+retired)
	check(book.assign(i,kit),"Loadout refused")
	reload_book()
	book=station.records
	check(book.loadout(i)==kit,"Loadout not restored")
	station.current=i
	station.next=i
	station.district=i>=4
	station.desk.selected_stop(i)
	if not again:
		for contract in [1,2]:
			station.desk._set_contract(contract)
			check(station.desk.contract()==0,"Side mode before first clear")
	var g
	if i<4:g=Game.new(i,mode,0)
	elif first:g=Runs.Previous.East.Route[key].make(mode)
	else:g=Gate._file(key,"register").make(mode)
	if i>=4:Runs.Books.start(g,0)
	station._commission(g,false)
	check(g.line_contract==0 and g.map.id==key and g.mode==mode,"Wrong shift")
	check(g.reserve_id==Book.STOCK[i],"Wrong resource")
	check(g.waves.size()==Book.Shifts.count(i,0),"Wrong wave count")
	check(g.spell_count==book.spell_count() and g.spell_count==1+int(i>=2)+int(i>=4),"Spell unlocks")
	check(book.active.is_empty() and book.ranks.is_empty() and book.spell_levels.is_empty(),"Unexpected permanent upgrades")
	var opening:int=g.scrap
	var pilot
	if first:pilot=Runs.pilot(g,i)
	else:
		pilot=Gate.new()
		pilot.plan=Gate.order(g,"good")
		var crew:=Gate.starter(key,"good")
		var dock:int=Gate._file(key,"orders").get_script_constant_map().get("BERTH",{}).get("good",0)
		check(g.towers.is_empty() and g.build(g.map.sites[dock],crew),"Opening purchase")
		check(g.ledger.spent==g.tower_spec(crew).cost,"Opening price")
	var waves:=0
	var frames:=0
	var played:=[]
	var learned:=[]
	var started:=Time.get_ticks_msec()
	while g.phase=="build" and waves<g.waves.size():
		var due:=Station.Commission.due(g,book)
		if due:
			check(book.learn(due),"Failed to file cards")
			check(Station.Commission.due(g,book).is_empty(),"Card repeated")
			learned.append_array(due)
		pilot.prepare(g,first)
		var water:int=g.water
		if not g.start_wave():
			check(false,"Launch wave "+str(waves+1))
			return {}
		var ticks:=0
		while g.phase=="wave" and ticks<2400:
			if first:pilot.act(g,true,ticks)
			else:pilot.act(g,ticks)
			for frame in 6:
				g.step(1./60.)
				frames+=1
				if g.phase!="wave":break
			g.events.clear()
			ticks+=1
		check(g.phase!="wave","Wave stalled")
		check(water-g.water<=g.wave_limit(),"Over cap")
		check(g.scrap>=0,"Negative scrap")
		for t in g.towers:
			check(t.type in kit,"Unissued crew "+t.type)
			if not played.has(t.type):played.append(t.type)
		waves+=1
		if i>=4:Runs.Books.advance(g)
		if smoke:
			print("OPEN ",key," ",g.phase," ",g.water," ",kit)
			return {}
	var elapsed:float=(Time.get_ticks_msec()-started)/1000.
	if not first:check(pilot.failure.is_empty(),"Illegal order "+pilot.failure)
	check(g.phase=="won" and waves==g.waves.size() and g.water>0,"Lost or incomplete shift")
	if g.phase!="won":return {}
	var l=g.ledger
	check(g.scrap==opening+l.sales+l.waves+l.bounty+l.salvage+l.tags-l.spent-l.repairs,"Shift ledger")
	check(g.repairs==0 and g.spell_casts.is_empty(),"Repairs or spells")
	var stars:=1+int(g.water>=12)+int(g.water>=18)
	check(g.run_summary().stars==stars,"Result stars")
	var before:int=book.earned()
	var old_total:int=book.total()
	var expect:=0 if again else stars
	contracts_open=again
	station.report(g)
	check(contracts_open or not station.district,"Side modes not released")
	check(book.best_campaign(i)==Vector2i(stars,g.water),"Best score")
	check(book.earned()==before+expect*Book.STAR_PAY and book.balance()==book.earned(),"Stamp balance")
	check(book.total()==old_total+expect,"Total stars")
	var paid:=book._snapshot()
	station.report(g)
	check(book._snapshot()==paid and not book.stamp(i,g),"Duplicate payment")
	check(station.next==mini(i+1,Book.IDS.size()-1),"Wrong next stop")
	var final:=i==Book.IDS.size()-1
	check((station.ending!=null)==(final and not again),"Wrong ending trigger")
	reload_book()
	for contract in [1,2]:
		station.desk._set_contract(contract)
		check(station.desk.contract()==contract,"Side mode still locked")
	station.desk._set_contract(0)
	var entry:={"stop":key,"again":again,"waves":waves,"ticks":frames,"reserve":g.water,"stars":stars,
		"spent":l.spent,"scrap":g.scrap,"stamps":book.earned()-before,"bank":book.balance(),"kit":kit,"built":played,"cards":learned}
	print("JOURNEY ",JSON.stringify(entry))
	print("COMPUTE ",key," ",elapsed)
	if final:final_game=g
	return entry

func keep_going():
	var g=final_game
	var posts:Array=g.towers.duplicate()
	var paid:Dictionary=station.records._snapshot()
	check(live and not station.ending and g.phase=="won","Receipt still locked")
	check(g.keep_going() and g.line_contract==2 and g.infinite_held()==0 and g.phase=="build","Continue Infinite")
	check(not posts.is_empty() and g.towers==posts,"Continue lost posts")
	check(not station.records.stamp(station.current,g) and station.records._snapshot()==paid,"Infinite opening paid twice")
	final_game=null

func finish_film():
	var film=station.ending
	if not film:return
	endings+=1
	check(not live and film.page==0,"Film should freeze the victory receipt")
	film.set_process(false)
	for chapter in film.CREDITS+1:
		check(film.page==chapter,"Skipped credits or story plate")
		var key:=InputEventKey.new()
		key.pressed=true
		key.keycode=KEY_ENTER
		station._input(key)
	await process_frame
	check(live and station.ending==null and not station.closing,"Victory did not resume")

func run():
	smoke="opening" in OS.get_cmdline_user_args()
	var scratch:=Scratch.new(false)
	var path:=scratch._path()
	if Book.Store.exists(path) or not Book.Store.safe(path):
		push_error("Scratch path already exists")
		quit(2)
		return
	station.records=Scratch.new()
	station.set_process(false)
	root.add_child(station)
	station.set_process(false)
	board=station.desk
	root.add_child(audio)
	audio.mute(true)
	await process_frame
	check(station.records.total()==0 and station.records.balance()==0,"Paid start")
	for i in Book.IDS.size():
		var row:=play(i,false)
		if not row:break
		rows.append(row)
		if station.ending:await finish_film()
		if final_game:keep_going()
		if faults:break
	if not smoke:
		check(rows.size()==16 and endings==1,"Campaign unfinished")
		if rows.size()==16:
			replay=play(15,true)
			if final_game:keep_going()
			check(not replay.is_empty() and replay.reserve==rows[-1].reserve and replay.ticks==rows[-1].ticks,"Replay drift")
			check(station.records.results.size()==16,"Missing signed receipts")
			check(station.records.unlocked_jobs().size()==Book.ISSUE.size(),"Missing crew")
			var prior:int=station.records.balance()
			check(station.records.buy("repeater",0) and station.records.train_spell("spill",1,true),"Training purchases")
			reload_book()
			check(station.records.balance()==prior-station.records.cost(0)-1,"Training debit")
			check(station.records.reset_skills(),"Refund")
			reload_book()
			check(station.records.balance()==prior and station.records.results.size()==16,"Refund changed route")
	for suffix in ["",".new",".old",".pending"]:
		if FileAccess.file_exists(path+suffix):
			check(DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))==OK,"Cannot clear scratch")
	print("PROVED ",JSON.stringify({"cleared":rows.size(),"stars":station.records.total(),"stamps":station.records.earned(),
		"replays":int(not replay.is_empty()),"film":endings,"reloads":reloads,"checks":steps,"errors":faults.size()}))
	quit(int(not faults.is_empty()))
