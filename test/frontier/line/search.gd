extends SceneTree
## Headless Regional Line order search. One JSON object per input and result.
## -- plans [plans.jsonl] or -- input.jsonl result.jsonl [wave-limit]
## {"id":"test","site":"salt","swap":{"mortar":"rack","0":"nest"},"side":{"1":1}}
## Post 0 is the free watch. Replacing it sells it first. Other indices
## follow hire order. A numeric override wins over a whole-job swap.
## replay:false allows only first-visit crews. rotate:true swaps Q and E.
const Modes=preload("res://test/frontier/line/modes_runs.gd")
const Game=preload("res://src/game.gd")
const Commission=preload("res://src/regional/line/commission.gd")
const Book=Commission.Book
const Shifts=Modes.Shifts
const Books=Modes.Books
const East=Modes.Previous.East
const Defense=preload("res://test/defense.gd")
const BENCH:=["block","bell"]
const REPLACEMENT:={"block":"blade","bell":"nest"}
var orders:={}
var cut:=0
var sink:FileAccess
var row:={}
var source:={}
var cursor:=0
var ids:={}
var placed:={}
var wave_tick:=0
var error:=""

# These drivers retain the standard clocks, recovery orders and plant
# operation. Only the list that is visited on each purchase attempt varies.
class Western extends "res://test/defense.gd":
	var hire:Callable
	func buy():hire.call(g,refits)

class Inland extends "res://test/frontier/line/inland_pilot.gd":
	var hire:Callable
	func buy(g,_good:bool):hire.call(g,refits)

class Quay extends "res://test/frontier/line/quay_pilot.gd":
	var hire:Callable
	func buy(g,_good:bool):hire.call(g,refits)

func _order(index:int)->Dictionary:
	if orders.has(index):return orders[index]
	var g=Modes.issue(index,0)
	var site:String=Book.IDS[index]
	var desk:={"site":site,"capacity":Book.SLOTS[index],"posts":["repeater"],"side":[0],"moves":[],"sites":[g._point(g.towers[0])]}
	var team:=Book.new(false)
	for stop in Book.IDS:team.results[stop]={Book.CAMPAIGN:Vector2i(1,20)}
	desk.available=team.unlocked_jobs().filter(func(job):return job not in BENCH)
	var targeted:={}
	if index<4:
		# Read the pilot's dispatch before the first purchase. The scratch
		# desk never enters the simulation or supplies money to a candidate.
		var pilot=Modes.pilot(g,index)
		g.scrap=0
		pilot.prepare(g,true)
		for code in pilot.orders.orders:
			var place:=int(code.substr(1))
			if code[0] in ["u","v"]:
				var slot:=place-1
				if not targeted.has(slot):desk.side[slot]=int(code[0]=="v")
				targeted[slot]=true
				desk.moves.append([slot,false])
			else:
				desk.moves.append([desk.posts.size(),true])
				desk.posts.append(Defense.TYPES[code[0]])
				desk.side.append(0)
				desk.sites.append(g.map.sites[place])
	else:
		var from_site:={0:0}
		var plan:Array=East.LOCAL[site].duplicate(true)
		if site=="canal":
			plan[16]=[5,0]
			plan[17]=[7,"repeater"]
			plan.insert(22,[7,1])
		if site=="mill":plan.insert(19,[8,"repeater"])
		if site=="dock":plan=East.dock_plan()
		for step in plan:
			var plot:int=step[0]
			if step[1] is String:
				var job:String=REPLACEMENT.get(step[1],step[1])
				var physical:=plot
				if site=="canal":
					if plot==3:job="sight"
					if plot==9:job="decant"
					physical={3:5,5:3}.get(plot,plot)
				var point:Vector2=g.map.sites[physical]
				if site=="mill" and plot==2:point=Vector2(11.8,-3.5)
				from_site[plot]=desk.posts.size()
				desk.moves.append([desk.posts.size(),true])
				desk.posts.append(job)
				desk.side.append(0)
				desk.sites.append(point)
			else:
				var slot:int=from_site[plot]
				if not targeted.has(slot):desk.side[slot]=step[1]
				targeted[slot]=true
				desk.moves.append([slot,false])
	orders[index]=desk
	return desk

func _admit(index:int):
	var book:=Book.new(false)
	for i in (Book.IDS.size() if row.replay else index):
		book.results[Book.IDS[i]]={Book.CAMPAIGN:Vector2i(1,20)}
	var swap:Dictionary=source.get("swap",{})
	var side:Dictionary=source.get("side",{})
	for dict in [swap,side]:
		for key:String in dict:
			if key in row.posts:continue
			if not key.is_valid_int() or int(key)<0 or int(key)>=row.posts.size():
				error="Unknown order slot "+key
				return null
	var crew:=[]
	for i in row.posts.size():
		var base:String=row.posts[i]
		var key:String=str(swap.get(str(i),swap.get(base,base)))
		if key in BENCH or not book.unlocked(key):
			error="Unavailable crew "+key
			return null
		row.posts[i]=key
		var branch=side.get(str(i),side.get(key,side.get(base,row.side[i])))
		if branch not in [0,1,0.,1.]:
			error="Expected refit side 0 or 1"
			return null
		row.side[i]=1-int(branch) if source.get("rotate",false) else int(branch)
		if i==0 and key=="repeater":continue
		if key not in crew:crew.append(key)
	for key:String in book.loadout(index)+book.unlocked_jobs():
		if crew.size()>=book.capacity(index):break
		if key not in crew and key not in BENCH:crew.append(key)
	if not book.assign(index,crew):
		error="Crew limit %d exceeded"%book.capacity(index)
		return null
	var g
	var mode:=Shifts.mode(index,0)
	if index<4:g=Game.new(index,mode)
	else:
		g=East.Route[row.site].make(mode)
		Books.start(g,0)
	if not Commission.issue(g,book,index):
		error="Commission rejected"
		return null
	Shifts.apply(g,index,0)
	row.kit=g.loadout.duplicate()
	return g

func _hire(g,refits):
	while cursor<row.moves.size() and not error:
		var action:Array=row.moves[cursor]
		var slot:int=action[0]
		if action[1]:
			var job:String=row.posts[slot]
			if g.scrap<g.tower_spec(job).cost:return
			var target:Vector2=row.sites[slot]
			if not g.legal_site(target,job):
				var nearest:=Vector2.INF
				# Specialist posts can move to the nearest workable verge.
				# Resolve only through the live survey, never force a site.
				for ring in range(1,21):
					for bearing in 24:
						var q:=target+Vector2.from_angle(bearing*TAU/24.)*ring*.25
						if g.legal_site(q,job):
							nearest=q
							break
					if nearest.is_finite():break
				target=nearest
			if not target.is_finite() or not g.build(target,job):
				error="No legal ground for %s at %d"%[job,slot]
				return
			ids[slot]=g.towers.back().id
			placed[slot]=[g.wave,wave_tick]
		elif not refits.fit(g,ids[slot],row.side[slot]):return
		cursor+=1

func _pilot(g,index:int):
	var owner
	if index<4:
		owner=Modes.pilot(g,index)
		var duty:=Western.new("",true)
		duty.g=g
		duty.field_orders=3
		duty.signed_out=true
		duty.use_spills=false
		duty.use_repairs=false
		duty.hire=_hire
		owner.orders=duty
	else:
		owner=Inland.new() if index<6 else Quay.new()
		owner.hire=_hire
	owner.release=false
	return owner

func _record(g):
	row.jobs={}
	row.installed=[]
	for i in ids:
		var t:Dictionary=g.tower_at(ids[i])
		var job:String=t.type
		var stats:={"shots":t.shots,"damage":t.dealt,"kills":t.kills,"support":Game.award_score(t)-t.dealt,
			"marks":t.marks,"rescues":t.rescues,"salvage":t.salvage,"braking":snappedf(t.braking,.01)}
		if not row.jobs.has(job):row.jobs[job]={"first":placed[i][0],"count":0}
		var totals:Dictionary=row.jobs[job]
		totals.count+=1
		for key in stats:totals[key]=totals.get(key,0)+stats[key]
		stats.merge({"slot":i,"job":job,"first":placed[i][0],"tick":placed[i][1],
			"stage":t.stage,"branch":t.branch,"at":[snappedf(t.x,.001),snappedf(t.z,.001)]})
		row.installed.append(stats)
	row.wave=row.reserve.size()
	row.water=g.water
	row.scrap=g.scrap
	row.phase=g.phase if g.phase in ["won","lost"] else "partial"
	row.spent=g.ledger.spent
	row.sales=g.ledger.sales
	row.stars=g.run_summary().stars

func _run(request:Dictionary):
	source=request
	error=""
	var index:=Book.FIRST_EIGHT.find(request.get("site",""))
	row={"site":request.get("site",""),"id":request.get("id",""),"probe":request.get("probe","")}
	if not request.get("side",{}) is Dictionary or not request.get("swap",{}) is Dictionary:
		error="Expected swap and side dictionaries"
		return
	if index<0:
		error="Unknown site"
		return
	row.merge(_order(index).duplicate(true))
	row.replay=request.get("replay",true)
	var g=_admit(index)
	if not g:return
	cursor=0
	ids.clear()
	placed.clear()
	var initial:int=g.scrap
	if row.posts[0]=="repeater":
		ids[0]=g.towers.front().id
		placed[0]=[1,0]
	else:
		if not g.sell(g.towers.front().id):
			error="Cannot release starter"
			return
		row.moves.push_front([0,true])
	var pilot=_pilot(g,index)
	row.reserve=[]
	while g.phase=="build" and row.reserve.size()<g.waves.size():
		wave_tick=0
		pilot.prepare(g,true)
		if error:return
		if not g.start_wave():
			error="Cannot launch"
			return
		while g.phase=="wave" and wave_tick<2400:
			pilot.act(g,true,wave_tick)
			if error:return
			g.step(.1)
			g.events.clear()
			wave_tick+=1
		if g.phase=="wave":
			error="Timeout"
			return
		row.reserve.append(g.water)
		if index>=4:Books.advance(g)
		if cut and row.reserve.size()>=cut:break
	var l=g.ledger
	if g.repairs or g.spell_casts or g.scrap<0 or g.scrap!=initial+l.sales+l.waves+l.tags+l.salvage+l.bounty-l.spent:
		error="Illegal budget"
		return
	_record(g)

func _emit(data:Dictionary):
	for key in ["moves","sites"]:data.erase(key)
	var line:=JSON.stringify(data)
	if sink:
		sink.store_line(line)
		sink.flush()
		print("SEARCH ",data.get("id","")," ",data.site," ",data.get("phase","plan")," ",data.get("water",-1))
	else:print(line)

func _initialize():
	var args:=OS.get_cmdline_user_args()
	if args.is_empty():
		print("Use -- plans [output.jsonl] or -- input.jsonl [output.jsonl] [wave-limit]")
		quit(2)
		return
	if args.size()>1 and args[1]!="-":
		if args[0]==args[1]:
			quit(2)
			return
		sink=FileAccess.open(args[1],FileAccess.WRITE)
		if not sink:
			quit(2)
			return
	if args.size()>2:cut=int(args[2])
	if args[0]=="plans":
		for i in Book.FIRST_EIGHT.size():_emit(_order(i).duplicate(true))
	else:
		var file:=FileAccess.open(args[0],FileAccess.READ)
		if not file:
			quit(2)
			return
		while not file.eof_reached():
			var raw:=file.get_line().strip_edges()
			if not raw:continue
			var input=JSON.parse_string(raw)
			_run(input if input is Dictionary else {})
			row.erase("available")
			row.erase("capacity")
			if error:
				row.phase="invalid"
				row.error=error
			_emit(row)
	if sink:sink.close()
	quit()
