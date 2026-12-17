extends SceneTree
## Run the signed 1.5 orders against the public line, without training, spells,
## retries or purchases of water. Optional filters: -- deadwater,canal 0,1 good,weak 1,2
const Previous=preload("res://test/frontier/line/references.gd")
const Shifts=preload("res://src/regional/line/shifts.gd")
const Books=preload("res://src/regional/books.gd")
const Book=Previous.Book
var errors:=0
var runs:=0

func check(ok:bool,why:String):
	if ok:return
	push_error(why)
	errors+=1

static func issue(index:int,contract:int):
	var record:=Book.new(false)
	for i in index+int(contract!=0):record.results[Book.IDS[i]]={Book.CAMPAIGN:Vector2i(1,4)}
	var difficulty:=Shifts.mode(index,contract)
	var g
	if index<4:g=Previous.West.Game.new(index,difficulty,0,{},contract==1,contract==2)
	else:
		if index<8:g=Previous.East.Route[Book.IDS[index]].make(difficulty)
		else:g=load("res://src/regional/%s/register.gd"%Book.IDS[index]).make(difficulty)
		Books.start(g,contract)
	if not Previous.Issue.issue(g,record,index):return null
	Shifts.apply(g,index,contract)
	return g

static func pilot(g,index:int):
	var order=load("res://test/frontier/line/%s_pilot.gd"%Previous.TEAMS[index/2]).new()
	order.release=false
	if index==2 and g.challenge:
		# The only changed purchase is the location of the Cloudburst.
		# Pad 02 physically closes. Move that same post to pad 07.
		order.orders=Previous.West.Driver.new(Previous.West.ORDERS[2].replace("x1","x6"),true)
		order.orders.g=g
		order.orders.signed_out=true
		order.orders.field_orders=3
		order.orders.use_repairs=false
		order.orders.use_spills=false
	return order

func shift(site:String,contract:int,style:String,speed:int):
	var index:=Book.IDS.find(site)
	var good:=style=="good"
	var g=issue(index,contract)
	var tag:="%s %d %s"%[site,contract,style]
	check(g!=null,tag+" issue")
	if not g:return
	runs+=1
	var owner=pilot(g,index)
	var opening:int=g.scrap
	var initial:int=g.water
	var rows:=[]
	var frames:=0
	var meter:=preload("res://test/frontier/line/pressure.gd").new()
	check(g.waves.size()==Shifts.count(index,contract) and initial==20,tag+" book length and reserve")
	while g.phase=="build" and rows.size()<g.waves.size():
		var spent:=0
		var leaks:={}
		meter.start(g)
		owner.prepare(g,good)
		if not g.start_wave():
			check(false,tag+" launch")
			break
		while g.phase=="wave" and spent<2000:
			owner.act(g,good,spent)
			meter.sample(g)
			# Play at a nominal 60 Hz. Issue the same order every six
			# simulation ticks at either speed. Stop on the true clear frame.
			for tick in range(0,6,speed):
				g.step(speed/60.)
				frames+=1
				if g.phase!="wave":break
			for ev in g.events:
				if ev.kind in ["leak","cutoff"]:meter.gate(ev)
				if ev.kind=="leak":leaks[ev.type]=leaks.get(ev.type,0)+1
			g.events.clear()
			spent+=1
		check(g.phase!="wave",tag+" stalled on "+str(g.wave))
		var refits:=0
		for post in g.towers:refits+=post.get("stage",post.level)-1
		meter.finish(g)
		check(meter.classic or refits==meter.upgrades,tag+" every paid step logged")
		check((initial if rows.is_empty() else rows.back()[0])-g.water<=g.wave_limit(),tag+" wave loss cap")
		rows.append([g.water,g.scrap,g.towers.size(),refits,leaks,spent])
		if index>=4:Books.advance(g)
	var l=g.ledger
	check(g.phase in ["won","lost"] and g.scrap>=0 and g.scrap==opening+l.sales+l.waves+l.bounty+l.salvage+l.tags-l.spent-l.repairs,tag+" ledger")
	check(g.repairs==0 and g.spell_casts.is_empty(),tag+" no repairs or spells")
	var seconds:=frames*speed/60.
	var stars:int=g.run_summary().stars
	print("REF ",JSON.stringify({"work":meter.meta(),"pressure":meter.rows,"spells":g.spell_casts,"speed":speed,"frames":frames,"play_seconds":frames/60.,"site":site,"mode":g.mode,"contract":contract,"player":style,"rows":rows,"phase":g.phase,
		"salvage":l.salvage,"spent":l.spent,"stock":initial,"saved":g.pickups.saved,"stars":stars,"seconds":seconds}))
	if good:
		check(g.phase=="won" and l.salvage>0,tag+" hold the depot with earned scrap")
		if contract==1:
			check(seconds>=480. and seconds<=600.,tag+" challenge duration")
			if site in ["canal","dock"]:
				check(g.water>=12 and g.water<=17,tag+" challenge should test an experienced build")
		else:
			var streak:=0
			var band:=0
			var idle:=0
			for point in meter.rows:
				idle+=point.idle
				streak=streak+1 if point.reach<50 else 0
				check(streak<=2,tag+" more than two easy waves")
				band+=int(point.reach>=60. and point.reach<=80.)
			check(band*5>=meter.rows.size()*3,tag+" fewer than 60% of waves in the pressure band")
			check(idle<seconds*3.,tag+" too much time with nothing in range")
			var low:float=[1260.,1260.,1380.,1380.,1500.,1500.,1500.,1500.][index]
			var high:float=[1365.,1365.,1485.,1485.,1605.,1605.,1710.,1710.][index]
			check(seconds>=low and seconds<=high,tag+" campaign duration")
			if site=="canal":
				check(g.scrap<150 and g.water>=18,tag+" put recovered parts to use and hold the third star")
			check(g.water>=(18 if index<2 else 12) and stars==Book.campaign_stars(g.water),tag+" reserve and stars")
	else:
		check(g.towers.size()==4 and meter.branch_choices+meter.signature<=4 and rows.back()[3]<=12,tag+" four posts and few refits")
		if index<2:
			check(g.phase=="won" and g.water>=[6,3][index] and g.water<=[10,8][index],tag+" first two stops novice reserve")
		elif index==2:
			check(rows.size()>=14,tag+" four posts survive the first wave of Salt’s final third")
			check(rows.size()>=6 and rows[5][0]>=18,tag+" Salt opening leaves room after the first Gliders")
		elif index==3:check(rows.size()>=13,tag+" novice reaches the last third")

func _initialize():
	var args:=OS.get_cmdline_user_args()
	for site in (",".join(Book.FIRST_EIGHT) if args.is_empty() else args[0]).split(","):
		for contract in ("0,1" if args.size()<2 else args[1]).split(","):
			for style in ("good,weak" if args.size()<3 else args[2]).split(","):
				if site not in Book.FIRST_EIGHT or contract not in ["0","1"] or style not in ["good","weak"]:
					quit(2)
					return
				if contract=="1" and style=="weak":continue
				for speed in ("1,2" if args.size()<4 else args[3]).split(","):
					if speed not in ["1","2"]:
						quit(2)
						return
					shift(site,int(contract),style,int(speed))
	check(runs>0,"No orders selected")
	print("Regional shifts: %d issued, %d failed"%[runs,errors])
	quit(int(errors>0))
