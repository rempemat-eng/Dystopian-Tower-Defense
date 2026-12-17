extends SceneTree
## A paid, untrained order from one fixed kit per road. No free starter,
## reheated wave or spent spell. One row per encounter, plus the receipt.
const Entry=preload("res://test/ultra/entry.gd")
const Ultra=preload("res://src/regional/line/ultra.gd")
const Book=Entry.Book
const Pressure=preload("res://test/frontier/line/pressure.gd")
const Gate=preload("res://test/season/gate.gd")
const FIRST:=[
	[[0,"repeater"],[4,"mortar"],[6,"repeater"],[4,0],[0,1],[4,0],[10,"winch"],[6,1],[0,1],[6,1],[5,"mortar"],[5,0],[10,1]],
	[[0,"repeater"],[9,"mortar"],[5,"flak"],[9,0],[0,1],[9,0],[13,"mortar"],[0,1],[5,0],[13,0],[6,"pitch"],[6,0]],
	[[0,"repeater"],[3,"mortar"],[2,"repeater"],[1,"flak"],[3,0],[0,1],[3,0],[2,1],[1,1],[10,"sight"],[0,1],[10,1]],
	[[0,"repeater"],[8,"mortar"],[2,"flak"],[0,0],[8,0],[8,0],[0,0],[1,"mortar"],[2,1],[1,0],[6,"repeater"],[6,0]],
	[[0,"repeater"],[1,"gang"],[6,"repeater"],[5,"sight"],[0,0],[1,0],[0,0],[6,1],[6,1],[5,0],[2,"mortar"],[2,0]],
	[[0,"repeater"],[4,"watch"],[6,"sight"],[7,"repeater"],[0,0],[7,0],[0,0],[6,0],[7,0],[6,0],[2,"repeater"],[2,1]],
	[[0,"repeater"],[1,"scale"],[6,"repeater"],[0,0],[2,"capstan"],[1,0],[6,0],[0,0],[6,0],[1,0],[3,"mortar"],[3,0]],
	[[0,"repeater"],[4,"condenser"],[0,0],[0,0],[2,"grit"],[8,"sight"],[4,0],[8,1],[8,1],[5,"repeater"],[5,1],[5,1]]]
var errors:=0
var fast:=false
var setup:=false
var strict:=false
var passive:=false
var rounds:=0

func check(ok:bool,label:String):
	if ok:return
	errors+=1
	push_error(label)

static func order(g,index:int)->Array:
	var result:Array=FIRST[index].duplicate(true) if index<8 else [[0,"repeater"]]+Gate.order(g,"good")
	for slot in g.map.sites.size():
		if not result.any(func(item):return item[0]==slot):
			result.append_array([[slot,"repeater"],[slot,0]])
	return result

# A closed yard stays closed. Keep the same purchase and move its footing
# to the nearest open survey point. Never alter a production map or site.
class Buyer extends Gate:
	var sites:={}
	func buy(g,full:=true):
		while cursor<plan.size():
			var item:Array=plan[cursor]
			var home:int=item[0]
			if item[1] is String:
				var job:String=item[1]
				if job not in g.tower_types():
					failure="Unavailable crew "+job
					return
				if g.scrap<g.tower_spec(job).cost:return
				var nearest:=INF
				var peg:=Vector2.INF
				var start:Vector2=g.map.sites[home]
				for at:Vector2 in g.map.sites:
					var step:=start.distance_squared_to(at)
					if step>=nearest or not g.legal_site(at,job):continue
					nearest=step
					peg=at
					if step==0:break
				if peg==Vector2.INF:
					if sites.size()<4:failure="No position for "+job
					return
				if not g.build(peg,job):
					failure="Refused build "+job
					return
				sites[home]=g.towers.back().id
			elif not sites.has(home):
				failure="No crew on site %s"%home
				return
			elif not refits.fit(g,sites[home],item[1],full):return
			cursor+=1

func encounter(index:int,book:Book,leg:int)->int:
	var id:String=Book.IDS[index]
	var g=Entry.fresh(index,book)
	var label:="%02d/%d "%[index+1,leg+1]
	check(g!=null,label+"commission")
	if not g:return 0
	Ultra.apply(g,index,leg)
	Entry.Commission.open_ground(g)
	check(g.line_contract==3 and not g.challenge and not g.overtime,label+"mode")
	check(g.tower_types()==book.ultra_loadout(index) and g.tower_types().size()==6,label+"same six")
	check(not g.towers and g.water==20 and g.scrap==Ultra.SPEND[leg],label+"fresh start")
	check(g.waves.size()==Entry.Shifts.count(index,3) and g.waves.size()==4,label+"length")
	check(g.map.equipment.ultra_note==Ultra.notes(index)[leg] and g.map.equipment.ultra_note.length()<=60,label+"brief")
	for w in g.waves:
		var form:String=w.formation
		check(not form.is_empty() and form.strip_edges()==form and not form.contains("  "),label+"groups")
		if w.has("grades"):check(w.grades.length()==form.length(),label+"route lengths")
		for code in form:
			if code!=" ":check(code in g.convoy,label+"unknown dispatch "+code)
	if leg==0:
		var area:Rect2=g.map.equipment.ultra_closed
		var yard:=false
		for peg:Vector2 in g.map.sites:
			if not area.has_point(peg):continue
			yard=true
			check(not g.can_build(peg),label+"closed ground")
		check(yard,label+"closure missed every survey position")
	if leg==2:
		check(g.waves[-1].formation.contains(Ultra.ESCORT[index][0]+" "),label+"escort")
		check(g.waves[-1].formation.contains(Ultra.ESCORT[index][2]),label+"final machine")
	var p:=Buyer.new()
	p.plan=order(g,index)
	var meter:=Pressure.new()
	var elapsed:=0
	var held:=[]
	var pressure:=[]
	var wave_seconds:=[]
	var spends:=[]
	var speed:=2 if fast else 1
	var opening:int=g.scrap
	while g.phase=="build" and held.size()<4:
		meter.start(g)
		var start:=elapsed
		if not passive:
			p.prepare(g,false)
			check(not g.towers.is_empty(),label+"opening")
		if leg==1:
			for post in g.towers:
				if post.get("detector",false) or post.type=="winch":continue
				check(post.priority==Ultra.PRIORITY[index] and not g.set_priority(post.id,"smart"),label+"dial")
		if setup:return 20
		if not g.start_wave():
			check(false,label+"launch")
			return 0
		var clock:=0
		while g.phase=="wave" and clock<2000:
			if not passive:p.act(g,clock)
			if p.failure:
				check(false,label+p.failure)
				return 0
			meter.sample(g)
			for tick in range(0,6,speed):
				g.step(speed/60.)
				elapsed+=speed
				if g.phase!="wave":break
			for ev in g.events:
				if ev.kind in ["leak","cutoff"]:meter.gate(ev)
			g.events.clear()
			clock+=1
		check(clock<2000,label+"stalled")
		if g.phase=="wave":return 0
		meter.finish(g)
		held.append(g.water)
		pressure.append(roundi(meter.rows.back().reach))
		spends.append(g.scrap)
		wave_seconds.append((elapsed-start)/60.)
	var l=g.ledger
	check(opening+l.bounty+l.waves+l.tags+l.salvage==g.scrap+l.spent and not l.sales,label+"ledger")
	check(not g.spell_casts and g.repairs==0,label+"paid crews only")
	if passive:check(g.phase=="lost",label+"wins with no crews")
	elif strict:check(g.phase=="won" and g.water>0 and held.size()==4,label+"defeat")
	print("ULTRA ",label,id," ",g.phase," ",held," reach ",pressure," scrap ",spends," seconds ",snappedf(elapsed/60.,.1))
	print("LEG ",JSON.stringify({"stop":id,"leg":leg+1,"kit":g.tower_types(),"held":held,"scrap":spends,"seconds":elapsed/60.,"pressure":meter.rows,"times":wave_seconds,"work":meter.meta(),"speed":speed}))
	return g.water

func _initialize():
	var args:=OS.get_cmdline_user_args()
	setup="setup" in args
	fast="fast" in args
	strict="strict" in args
	passive="passive" in args
	for i in 16:
		if args and args[0]!="all" and str(i+1) not in args[0].split(","):continue
		var book:=Entry.signed_book()
		var kit:=book.ultra_loadout(i)
		var score:=0
		var complete:=true
		var paid:=book.balance()
		for leg in 3:
			var held:=encounter(i,book,leg)
			rounds+=1
			if held>0 and complete:
				score+=held
				check(book.ultra_bank(i,leg,kit,held),"seal rejected")
				check(book.ultra_leg(i)==(leg+1)%3,"wrong checkpoint")
				if leg<2:
					check(book.ultra_reserve(i)==score,"held score")
					check(not book.ultra_assign(i,kit),"kit not locked")
				else:check(book.ultra_best(i)==score,"combined reserve")
			elif complete:
				check(book.ultra_forfeit(i) and not book.ultra_leg(i),"checkpoint held on defeat")
				complete=false
				score=0
			check(book.balance()==paid,"paid out training stamps")
			check(book.ultra_loadout(i)==kit,"crew list changed")
		if not setup:print("SCORE ",i+1," ",score)
	check(rounds>0,"empty selection")
	print("Ultra encounters: %d, errors %d"%[rounds,errors])
	quit(int(errors>0))
