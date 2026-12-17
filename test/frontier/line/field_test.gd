extends SceneTree
## Buy, inspect and sell every physical pose at the stop where its crew
## first joins the player. Build via the public placement path. A generous
## starting budget isolates the refit ledger from convoy and salvage income.
const Game=preload("res://src/game.gd")
const Commission=preload("res://src/regional/line/commission.gd")
const Shifts=preload("res://src/regional/line/shifts.gd")
const Books=preload("res://src/regional/books.gd")
const East=preload("res://test/frontier/relief/order.gd").DESKS
const Book=Commission.Book
const LEVELS:=[1,1,1,2,2,3]
const STAGES:=6
const BUDGET:=100000
var checks:=0
var failed:=0
var poses:=0
var roster:={}
var context:=""

func expect(ok:bool,why:String):
	checks+=1
	if not ok:
		failed+=1
		if failed<=40:push_error(context+"  "+why)

func _issue(index:int,jobs:Array):
	var record:=Book.new(false)
	for n in index:record.results[Book.IDS[n]]={Book.CAMPAIGN:Vector2i(1,4)}
	var team:=jobs.duplicate()
	if "repeater" not in team:team.push_front("repeater")
	for key in record.loadout(index):
		if team.size()>=record.capacity(index):break
		if key not in team:team.append(key)
	if not record.assign(index,team):return null
	var mode:=Shifts.mode(index,0)
	var g:Game
	if index<4:g=Game.new(index,mode)
	elif index<8:g=East[Book.IDS[index]].make(mode)
	else:g=load("res://src/regional/%s/register.gd"%Book.IDS[index]).make(mode)
	if index>=4:Books.start(g,0)
	if not Commission.issue(g,record,index):return null
	Shifts.apply(g,index,0)
	return g

func _site(g,job:String)->Vector2:
	for p:Vector2 in g.map.sites:
		if g.legal_site(p,job):return p
	# Some specialist posts need a pipe or a strip at the verge.
	for p:Vector2 in g.map.road:
		for delta in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
			var at:Vector2=p+delta*2.35
			if g.legal_site(at,job):return at
	return Vector2.INF

func _reject(g,t:Dictionary,key:int,reason:String):
	var before:=t.duplicate(true)
	var ledger:Dictionary=g.ledger.duplicate()
	var balance:int=g.scrap
	var known:Dictionary=g.sightings.duplicate()
	var accepted:bool=g.upgrade(t.id,key)
	expect(not accepted and t==before and g.ledger==ledger and g.scrap==balance and g.sightings==known,
		reason+" must leave the post, book and scrap untouched")

func _stats(g,t:Dictionary,stage:int,side:int,paid:int):
	var path:=-1 if stage<=3 else side
	expect(t.stage==stage and t.level==LEVELS[stage-1] and t.branch==path,"Wrong purchase, model level or branch")
	expect(t.paid==paid,"Wrong cumulative spend")
	expect(t.refund==floori(paid*65./100.),"Refund must round down once on all %d scrap"%paid)
	var spec:Dictionary=g.field_stats(t.type,stage,side)
	if stage<4:
		expect(spec==g.field_stats(t.type,stage,1-side),"Future branch changed a shared refit")
	if stage in [1,4,6]:
		var old:Dictionary=g.tower_stats(t.type,t.level,0 if stage==1 else side)
		# The campaign changes cadence for paid ranks and the starting
		# Blade crew and Gun nest. Check rate against the live offer below.
		if stage==1 and t.type not in ["blade","nest"]:
			expect(old.rate==t.rate,"Opening cadence differs from stock")
		for key in ["damage","range","hands","wind","teeth","radius"]:
			if old.has(key):expect(old[key]==t.get(key),"Original machinery changed at level %d · %s"%[t.level,key])
	for key in ["damage","rate","range","base_damage","min_damage","max_damage","radius","hands","wind","teeth","upgrade_cost","refund","stage_cost"]:
		if spec.has(key):expect(t.get(key)!=null and t[key]==spec[key],"Installed "+key+" differs from preview")
	if t.type=="comb":expect(t.teeth==t.level+2,"Fresh strip at installed rig level")
	expect(t.range>0 and t.rate>0 and t.damage>=0,"Invalid live reach, rate or hit")

func _pose(g,job:String,site:Vector2,goal:int,side:int):
	context="%s %s stage %d branch %d"%[g.map.id,job,goal,side]
	var start:int=g.scrap
	var spent:int=g.ledger.spent
	var sales:int=g.ledger.sales
	var paid:int=g.tower_spec(job).cost
	if not g.build(site,job):
		expect(false,"Cannot build at "+str(site))
		return
	var t:Dictionary=g.towers.back()
	if not t.has("stage"):
		expect(false,"No stage on new post")
		return
	expect(g.scrap==start-paid and g.ledger.spent==spent+paid and t.stage_cost==paid,"Wrong installation debit")
	var old_first:int=g.tower_stats(job,1).upgrade_cost
	var old_last:int=g.tower_stats(job,2,side).upgrade_cost
	var installed:=paid
	_stats(g,t,1,side,paid)
	var previous:=0
	for stage in range(1,goal):
		var price:int=t.upgrade_cost
		expect(price>previous,"Five prices must increase, %d after %d"%[price,previous])
		previous=price
		var key:=side if stage==3 else -1
		var cash:int=g.scrap
		g.scrap=price-1
		_reject(g,t,key,"One scrap short")
		g.scrap=cash
		if stage==3:
			_reject(g,t,-1,"Missing choice at the fork")
			_reject(g,t,2,"Unknown branch")
		if stage>3:_reject(g,t,1-side,"Locked refit")
		# A mid-cycle refit should preserve the fraction left to reload.
		t.shots=9+stage
		t.cooldown=.39/t.rate
		var before:=t.duplicate()
		if not g.upgrade(t.id,key):
			expect(false,"Valid refit refused at "+str(stage))
			return
		paid+=price
		_stats(g,t,stage+1,side,paid)
		expect(g.scrap==start-paid and g.ledger.spent==spent+paid,"Wrong upgrade debit")
		expect(t.stage_cost==price,"Install receipt differs from quoted price")
		if stage==3:expect(paid==installed+old_first,"Cost through the fork must match old level two")
		if stage==5:expect(paid==installed+old_first+old_last+roundi(old_last*.29),"Final price must include one signature premium")
		expect(t.shots==before.shots and is_equal_approx(t.cooldown*t.rate,.39),"Lost shot count or reload progress")
		if t.damage==0:expect(t.rate>=before.rate,"A support purchase cannot make its reset slower")
		# Utility crews may gain only reach or speed. Damage crews can
		# trade cadence for a heavier shot, e.g. the Gun nest E guns.
		expect(t.damage>before.damage or t.rate>before.rate or t.range>before.range or t.get("hands",0)>before.get("hands",0),
			"Paid step %d offers no improvement to hit, reach, cadence or crew"%stage)
	if goal==STAGES:
		expect(t.upgrade_cost==0,"Final refit still for sale")
		for key:int in [-1,0,1]:_reject(g,t,key,"Attempted sixth purchase")
	var refund:=floori(paid*65./100.)
	expect(g.sell(t.id) and g.tower_at(t.id).is_empty(),"Sale failed")
	expect(g.scrap==start-paid+refund and g.ledger.sales==sales+refund,"Wrong refund paid")
	expect(not g.sell(t.id) and not g.upgrade(t.id,side) and g.scrap==start-paid+refund,"Sold post paid twice")
	poses+=1

func _initialize():
	for i in Book.IDS.size():
		context=Book.IDS[i]
		var jobs:=Book.ISSUE.keys().filter(func(job):return Book.ISSUE[job]==i)
		var g=_issue(i,jobs)
		expect(g!=null and g.line_contract==0,"Regional campaign commission")
		if not g:continue
		expect(g.towers[0].get("stage",0)==1,"Free Ratchet also needs a stage")
		g.scrap=BUDGET
		# Validate the public order first, then mount the archived fixture
		# directly. A player cannot call either crew through Commission.
		for retired in Book.ARCHIVE_ISSUE:
			expect(retired not in g.loadout,"Archived crew in a public order")
			if Book.ARCHIVE_ISSUE[retired]==i:
				jobs.append(retired)
				g.loadout[-1]=retired
		for job:String in jobs:
			roster[job]=true
			var here:=_site(g,job)
			expect(here.is_finite(),"No valid ground for "+job)
			if not here.is_finite():continue
			var names:={}
			var fittings:={}
			for goal in range(1,STAGES+1):
				for side in (1 if goal<4 else 2):
					var label:String=g.stage_label(goal,-1 if goal<4 else side)
					var expected:String=["Issue","II","III"][goal-1] if goal<4 else ("Q" if side==0 else "E")+str(goal-3)
					expect(label==expected and not names.has(label),"Wrong or repeated stage label "+label)
					names[label]=true
					var part:String=g.FieldRefits.part(g,job,goal,-1 if goal<4 else side)
					expect(g.FieldRefits.FITTINGS.has(job) and part.strip_edges()!="","Missing part for "+job+" "+label)
					expect(part.length()<=17 and not fittings.has(part.to_lower()),"Long or repeated part for "+job+" "+label+" "+part)
					fittings[part.to_lower()]=true
					if goal<4:expect(g.FieldRefits.part(g,job,goal,1)==part,"Shared kit depends on a future branch")
					if goal in [4,6]:
						var path:Dictionary=g.tower_paths(job)[side]
						expect(part==(path.name if goal==4 else path.cap_name),"Wrong installed fitting on "+label)
					_pose(g,job,here,goal,side)
			expect(fittings.size()==9,"Need nine different kit names for "+job)
		expect(g.scrap==BUDGET-g.ledger.spent+g.ledger.sales,"Whole-stop ledger")
	expect(roster.size()==Book.ISSUE.size()+Book.ARCHIVE_ISSUE.size() and poses==roster.size()*9,"Incomplete crew or refit coverage")
	print("Field refits | %d crews | %d poses | %d checks | %d failed"%[roster.size(),poses,checks,failed])
	quit(int(failed!=0))
