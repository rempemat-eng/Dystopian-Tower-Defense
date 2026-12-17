extends SceneTree
## A fully funded fixture separates the refit queue from combat outcomes.
## Reference shifts use actual opening cash, recovery and convoy income.
const Runs=preload("res://test/frontier/line/modes_runs.gd")
const Pressure=preload("res://test/frontier/line/pressure.gd")
const Trade=preload("res://src/regional/line/trade.gd")
var count:=0
var errors:=0

func check(ok:bool,msg:String):
	count+=1
	if ok:return
	if errors<8:push_error(msg)
	errors+=1

func hired(index:int,good:bool,trained:bool):
	var g=Runs.issue(index,0)
	var owner=Runs.pilot(g,index)
	var tag:="%s %s "%[g.map.id,"trained" if trained else ("good" if good else "weak")]
	if trained:
		var ranks:={}
		for job in g.tower_types():ranks[job]=3
		check(Trade.apply(g,ranks),tag+"issue before purchase")
	var starter:Dictionary=g.towers.front()
	check(starter.stage==1 and g.field_stats(starter.type,2).stage_cost==starter.upgrade_cost,tag+"first price")
	var meter:=Pressure.new()
	g.scrap=100000
	for wave in (1 if good else 5):
		meter.start(g)
		owner.prepare(g,good)
		check(g.start_wave(),tag+"dispatch")
		for tick in (1800 if good else 1):
			owner.act(g,good,tick)
			meter.sample(g)
		meter.finish(g)
		var cash:=0
		var previous:=-1
		for r in meter.current.receipts:
			cash+=r[4]
			if r[2]<2:continue
			check(previous<r[0] if good else r[0]==0,tag+"distinct payment clocks")
			check(r[3]==-1 if r[2]<4 else r[3] in [0,1],tag+"choose only after III")
			var t:Dictionary=g.tower_at(r[1])
			if r[2]>=4:check(t.branch==r[3],tag+"original branch preserved")
			check(r[4]==g.field_stats(t.type,r[2],maxi(r[3],0)).stage_cost,tag+"posted price")
			previous=r[0]
		check(cash==meter.current.spent,tag+"cash receipts")
		g._finish_wave()
	if good:
		check(meter.signature>=2 and meter.branch_choices>=meter.signature,tag+"completed refits")
		check(meter.upgrades>=meter.signature*5,tag+"five payments per completed refit")
	else:
		check(g.towers.size()==4 and meter.branch_choices+meter.signature<=4 and meter.upgrades<=12,tag+"small novice order")

func _initialize():
	for index in 8:
		hired(index,true,false)
		hired(index,true,true)
		hired(index,false,false)
	print("Refit orders: %d checks, %d failed"%[count,errors])
	quit(int(errors>0))
