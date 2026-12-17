extends SceneTree
## Commission a trained visiting crew on the Pass. The campaign persists the
## roster and stamp ledger. Retry deliberately uses a separate in-memory page
## taken before launch, never the classic ten-wave checkpoint.
const Game=preload("res://src/game.gd")
const Commission=preload("res://src/regional/line/commission.gd")
const Book=Commission.Book
const Shifts=preload("res://src/regional/line/shifts.gd")
const Linked=preload("res://src/regional/line/linked.gd")
class Ledger extends Book:
	func _path()->String:return "user://crew-life-%d.cfg"%OS.get_process_id()

var controller:Linked
var label:=""
var checks:=0
var failures:=0
var forms:=0

func check(ok:bool,why:String)->bool:
	checks+=1
	if not ok:
		failures+=1
		if failures<20:push_error(label+" / "+why)
	return ok

func signed()->Ledger:
	var book:=Ledger.new(false)
	for id in Book.IDS:book.results[id]={Book.CAMPAIGN:Vector2i(3,19)}
	return book

func trained(job:String,perk:int)->Ledger:
	var book:=signed()
	var order:=[job]
	for other in book.loadout(0):
		if other!=job and order.size()<book.capacity(0):order.append(other)
	check(book.assign(0,order),"assign")
	var free:=book.balance()
	check(not book.buy(job,perk),"cannot skip ranks")
	for node:int in [0,1,2,perk]:check(book.buy(job,node),"train %d"%node)
	check(not book.buy(job,7-perk),"no second capstone")
	check(book.fit(job,7-perk) and book.fit(job,perk) and book.balance()==free-6,"free capstone swap")
	for spell in Game.Spells.IDS:
		for bit in [1,2,4]:check(book.train_spell(spell,bit,true),"spell fitting")
	var path:=book._path()
	check(Book.Store.stage(path,book._snapshot()) and Book.Store.install(path,false,true),"write private receipt")
	var saved:=Ledger.new()
	check(saved._snapshot()==book._snapshot() and saved.balance()==free-15,"reload order, receipts and both desks")
	check(book.reset_skills() and book.balance()==free,"refund both desks")
	return saved

func issue(book:Ledger)->Game:
	var g:=Game.new(0,Shifts.mode(0,0))
	check(Commission.issue(g,book,0),"issue from saved book")
	Shifts.apply(g,0,0)
	g.scrap=5000
	return g

func footing(g:Game,job:String)->Dictionary:
	# Use the same sight and road projection as a deployed strip. Choose
	# a real place on the asphalt, outside the mortar dead zone.
	for at:Vector2 in g.map.sites:
		if not g.legal_site(at,job):continue
		var mark:=g.comb_site(at,3.25)
		if not mark or at.distance_to(g._point(mark))<2.01 or not g.map.spill_site(g._point(mark)):continue
		return {"site":at,"mark":mark}
	return {}

func old_orders():
	label="Pre-bench order"
	var old:=signed()
	for id in Book.IDS:
		if id not in Book.FIRST_EIGHT:old.results.erase(id)
	old.rosters={"deadwater":["block","bell","blade","nest","repeater"]}
	var path:=old._path()
	check(Book.Store.stage(path,old._snapshot()),"stage old order")
	var cfg:=ConfigFile.new()
	check(cfg.load(path+".pending")==OK,"read old order")
	for field in Book.Store.ULTRA_PAGES:cfg.erase_section_key("line",field)
	cfg.set_value("line","edition",5)
	cfg.erase_section_key("line","archive")
	cfg.erase_section_key("line","seal")
	cfg.set_value("line","seal",cfg.encode_to_text().sha256_text())
	check(cfg.save(path)==OK,"seal old order")
	var book:=Ledger.new()
	var g:=issue(book)
	check(book.archive.size()==2 and book.rosters.deadwater.size()==5,"both former posts preserved in archive")
	check(not book.assign(0,old.rosters.deadwater),"old loadout cannot be reissued")
	for job in Book.ARCHIVE_ISSUE:
		var at:=footing(g,job)
		check(not at.is_empty() and job not in g.tower_types() and not g.build(at.site,job),"blocked at counter "+job)
		check(job not in book.unlocked_jobs() and not book.buy(job,0),"blocked in training "+job)
	check(g.scrap==5000 and g.ledger.spent==0 and g.towers.size()==1,"no charge for benched crews")

func contact(g:Game,t:Dictionary,mark:Dictionary):
	var key:String={"flak":"k","grit":"b","capstan":"b"}.get(t.type,"h")
	if t.type=="comb":
		# The opened reel needs a quarter-second to deploy.
		for i in 16:g.Crews.strip(g,t)
	var cab:=g._make_enemy(g.convoy[key],12000)
	cab.distance=mark.distance
	g._position(cab)
	if key=="k":
		# A passing Glider directly above the designated stretch.
		cab.x=mark.x
		cab.z=mark.z
	if t.type=="comb":
		cab.prior=t.strip.distance-.1
		cab.distance=t.strip.distance+.01
		g.Crews.strip(g,t)
		if t.branch==1 and t.stage==6:check(t.teeth==0 and cab.no_shunt,"one heavy empties E3")
		# Follow closely enough to check a real recovery in progress.
		cab.distance=t.strip.distance+1.5
		cab.prior=t.strip.distance+.05
		for i in 6:g.Crews.strip(g,t)
	elif t.type=="ball":
		for i in 4:g._shoot(t)
		check(t.lock==cab.id and t.wind>0. and t.wind<g.Siege.SWING,"ball descending")
	elif t.type=="ferry_hand":
		# Only the post ticks in this fixture. A parked cab must also
		# report zero speed or the gunner predicts a moving target.
		cab.velocity=0.
		for i in ceili(t.cross/g.TICK)+2:
			g._shoot(t)
			if t.shots:break
	elif t.type=="nest":
		for i in 14:g._shoot(t)
	elif t.type=="blade":
		for i in 6:g._shoot(t)
		check(t.lock==cab.id and t.drop>0. and t.drop<t.wind_span,"blade descending")
	else:
		g._shoot(t)
	if t.type not in ["blade","ball"]:check(t.shots>0,"real release before transaction")

func pause(g:Game,t:Dictionary):
	controller.game=g
	controller.overlay.game=g
	controller.selected=t.id
	controller.action("pause")
	var before:=g.towers.duplicate(true)
	var purse:=g.scrap
	var ticks:=g.spell_timers.duplicate()
	var elapsed:=controller.clock
	for key in ["upgrade","alternate","sell","spill","charge","blockade","launch"]:
		controller.action(key)
	controller._process(.13)
	check(controller.modal=="pause" and controller.clock==elapsed and g.towers==before and g.scrap==purse
		and ticks==g.spell_timers,"pause halts actions, shots and cooldowns")
	controller.action("resume")
	check(controller.modal.is_empty(),"resume")

func buying(g:Game,t:Dictionary,fork:int):
	var original:=t.duplicate(true)
	var money:=g.scrap
	var upgrade:int=fork if t.stage==3 else -1
	if t.stage>=3:
		check(not g.upgrade(t.id,-1 if t.stage==3 else 1-fork) and original==t and g.scrap==money,"fork exclusive")
	if t.stage==6:
		check(not g.upgrade(t.id) and t==original and g.scrap==money,"capstone final")
		return
	if not check(g.upgrade(t.id,upgrade),"refit during action"):return
	check(t.paid==original.paid+original.upgrade_cost and g.scrap==money-original.upgrade_cost,"quoted debit")
	check(t.shots==original.shots and t.lock==original.lock and t.stage==original.stage+1,"release and lock stay with post")
	check(is_equal_approx(t.cooldown*t.rate,original.cooldown*original.rate),"keep reload fraction")
	if t.type=="nest":
		for i in t.chairs.size():
			var hand:Dictionary=t.chairs[i]
			var prior:Dictionary=original.chairs[i]
			check(is_equal_approx(hand.rest*t.rate,prior.rest*original.rate) and
				is_equal_approx(hand.pulse*t.rate,prior.pulse*original.rate),"seat reload and recoil fraction")
	if t.type=="blade":check(t.drop==original.drop and t.wind_span==original.wind_span,"no duplicate windup")
	if t.type=="ball":check(t.wind==original.wind and t.hit==original.hit,"keep swing phase")
	if t.type=="comb":
		check(t.teeth==original.teeth,"no free strip")
		check(is_equal_approx(t.idle*t.rate,original.idle*original.rate),"strip reset fraction")

func selling(g:Game,t:Dictionary,at:Dictionary):
	var money:=g.scrap
	var refund:=floori(t.paid*.65)
	var sales:int=g.ledger.sales
	check(g.sell(t.id) and not g.tower_at(t.id) and g.scrap==money+refund and g.ledger.sales==sales+refund,"one exact refund")
	check(not g.sell(t.id) and not g.upgrade(t.id) and g.scrap==money+refund,"retired ID")
	check(g.build(at.site,t.type),"reuse same site with active spells")
	var replacement:Dictionary=g.towers.back()
	check(replacement.id!=t.id and replacement.stage==1 and replacement.branch==-1 and replacement.shots==0
		and replacement.training==3 and replacement.practice==t.practice,"new ID, training, no inherited shots")
	if t.type=="winch":check(t.latch==-1 and replacement.latch==-1,"release old rope")

func action(g:Game,t:Dictionary,at:Dictionary,fork:int,sale:bool):
	var save:=controller.dispatch_save
	var before:=[g.towers,g.scrap,g.water,g.ledger,g._next_tower,g._next_id].duplicate(true)
	save.take(g,42.75)
	check(g.start_wave() and save.ready(g),"dispatch")
	contact(g,t,at.mark)
	var cash:=g.scrap
	for spell in Game.Spells.IDS:
		cash-=g.spell_cost(spell)
		check(g.cast_spell(spell,g._point(at.mark)) and not g.cast_spell(spell,g._point(at.mark))
			and g.spell_cooldown(spell)>0. and g.scrap==cash,"one charge per "+spell)
	pause(g,t)
	if sale:selling(g,t,at)
	else:buying(g,t,fork)
	g.step(.6)
	check(g.spell_timers.size()==3 and g.spell_casts.size()==3 and g.charge and g.blockade and g.spill,"independent spell clocks")
	if sale:
		for packet in g.pending:check(packet.tower.id!=t.id,"no pending action from sold post")
		g.phase="lost"
	check(save.restore(g) and not save.restore(g) and save.clock==42.75,"restore exactly once")
	check(g.phase=="build" and before==[g.towers,g.scrap,g.water,g.ledger,g._next_tower,g._next_id],"retry restores crew, funds, next IDs and stock")
	check(not g.enemies and not g.pending and not g.events and not g.spell_timers and not g.spell_casts
		and not g.charge and not g.blockade and not g.spill and g.charged,"no spent spells or stale effects after retry")

func visit(job:String,fork:int):
	label=job
	var perk:=3+fork
	var book:=trained(job,perk)
	var g:=issue(book)
	var at:=footing(g,job)
	if not check(not at.is_empty() and g.build(at.site,job),"legal purchase"):return
	for stage in range(1,7):
		if stage>1:check(g.upgrade(g.towers.back().id,fork if stage==4 else -1),"next step")
		if fork==1 and stage<3:continue
		label=job+" "+g.stage_label(stage,fork)
		var t:Dictionary=g.towers.back()
		var raw:=g.FieldRefits.panel(g,job,stage,fork)
		var preview:=g.field_stats(job,stage,fork)
		var field:="range" if job in Commission.Training.REACH else "rate"
		var expected:float=raw[field]*1.15
		if field=="range":expected=snappedf(expected,.0001)
		check(t.training==3 and t.practice==Commission.Training.effects(job,perk)
			and is_equal_approx(t[field],expected) and is_equal_approx(t[field],preview[field]),"rank multiplier applied once")
		check(t.stage==stage and t.branch==(-1 if stage<4 else fork) and t.refund==floori(t.paid*.65),"branch and refund")
		if fork and stage==3:
			action(g,t,at,fork,false)
			continue
		for sale in [false,true]:action(g,g.towers.back(),at,fork,sale)
		forms+=1

func _initialize():call_deferred("run")

func run():
	old_orders()
	controller=Linked.new()
	root.add_child(controller)
	controller.set_process(false)
	controller.sound.mute(true)
	controller.modal=""
	for job in Book.ISSUE:
		if OS.get_cmdline_user_args() and job not in OS.get_cmdline_user_args():continue
		for fork in 2:visit(job,fork)
	check(forms==9*(OS.get_cmdline_user_args().size() if OS.get_cmdline_user_args() else Book.ISSUE.size()),"all field states")
	controller.free()
	var path:=Ledger.new(false)._path()
	for suffix in ["",".old",".pending",".new"]:
		if FileAccess.file_exists(path+suffix):DirAccess.remove_absolute(path+suffix)
	print("Crew lifecycle: %d forms, %d checks, %d failed"%[forms,checks,failures])
	quit(int(failures>0))
