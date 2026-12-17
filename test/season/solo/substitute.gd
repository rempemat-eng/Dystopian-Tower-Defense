extends SceneTree
## Do the upper-line orders actually need Gun nest? Replace every instance
## in one order. Keep each site, branch choice, queue and salvage decision
## the same. Prices and combat may change when later purchases are affordable.
const Gate=preload("res://test/season/gate.gd")
const Book=Gate.Book
const Commission=preload("res://src/regional/line/commission.gd")
const OPTIONS:=["pitch","repeater","flak","mortar"]

func trial(site:String,style:String,job:String,setup:bool)->bool:
	var g=Gate._file(site,"register").make(1)
	var ix:=Book.IDS.find(site)
	var pilot:=Gate.new()
	pilot.plan=Gate.order(g,style)
	var start:=Gate.starter(site,style)
	var opening:int=Gate._file(site,"orders").get_script_constant_map().get("BERTH",{}).get(style,0)
	var slots:=[]
	if start=="nest":
		start=job
		slots.append(opening)
	var kit:=[start]
	for step in pilot.plan:
		if not step[1] is String:continue
		if step[1]=="nest":
			step[1]=job
			slots.append(step[0])
		if step[1] not in kit:kit.append(step[1])
	if not slots:
		print("FREE ",site," ",style)
		return true
	var book:=Book.new(false)
	for prior in ix:book.results[Book.IDS[prior]]={Book.CAMPAIGN:Vector2i(1,10)}
	for key in book.unlocked_jobs():
		if kit.size()>=6:break
		if key!="nest" and key not in kit:kit.append(key)
	if kit.size()!=6 or "nest" in kit or not book.assign(ix,kit):return false
	if not Commission.issue(g,book,ix):return false
	Book.Shifts.apply(g,ix,0)
	Commission.open_ground(g)
	var money:int=g.scrap
	if g.towers or g.ledger.spent or g.ledger.sales or g.loadout!=kit or g.line_contract!=0:return false
	if g._training_tips or g._practices or g.spell_levels:return false
	for slot in slots:
		var at:Vector2=g.map.sites[slot]
		if not g.legal_site(at,job):
			push_error("Invalid position %s %s %s %d: %s"%[site,style,job,slot,g.site_reason(at,job)])
			return false
	if not g.build(g.map.sites[opening],start):return false
	if setup:return true
	var reserve:=[]
	var scrap:=[]
	while g.phase=="build" and reserve.size()<g.waves.size():
		var before:int=g.water
		pilot.prepare(g,false)
		if not g.start_wave():return false
		for tick in 2400:
			if g.phase!="wave":break
			pilot.act(g,tick)
			if pilot.failure:return false
			g.step(.1)
			g.events.clear()
		if g.phase=="wave" or before-g.water>g.wave_limit():return false
		reserve.append(g.water)
		scrap.append(g.scrap)
	var l=g.ledger
	var income:int=l.waves+l.bounty+l.tags+l.salvage
	if g.spell_casts or g.repairs or l.repairs or l.sales or money+income!=g.scrap+l.spent:return false
	if g.phase not in ["won","lost"] or g.scrap<0:return false
	var installed:=[]
	var replaced:=0
	for t in g.towers:
		if t.type=="nest":return false
		installed.append([t.type,t.stage,t.branch])
		if t.type==job:
			for slot in slots:
				if g._point(t).is_equal_approx(g.map.sites[slot]):replaced+=1
	print("SWAP ",JSON.stringify({"site":site,"job":job,"policy":style,"kit":kit,"phase":g.phase,"water":g.water,
		"wave":reserve.size(),"reserve":reserve,"unspent":scrap,"opening":money,"income":income,"spent":l.spent,
		"slots":slots,"installed":installed,"replaced":replaced,"stars":g.run_summary().stars}))
	return true

func _initialize():
	var args:=OS.get_cmdline_user_args()
	var setup:=args==PackedStringArray(["setup"])
	if not setup and (args.size()!=3 or args[0] not in Gate.SITES or args[1] not in ["good","a","b"] or args[2] not in OPTIONS):
		quit(2)
		return
	var played:=0
	for site in Gate.SITES:
		if not setup and args[0]!=site:continue
		for style in ["good","a","b"]:
			if not setup and args[1]!=style:continue
			for job in OPTIONS:
				if not setup and args[2]!=job:continue
				if not trial(site,style,job,setup):
					push_error("Failed check %s %s %s"%[site,style,job])
					quit(1)
					return
				played+=1
	print("Checked ",played)
	quit(0)
