extends "res://test/frontier/line/search.gd"
## First-visit replacement survey. No replay-only crew, Training, spell or
## free opener. Keep the GOOD sites, salvage and buying clock. The first
## job replaces the starter. Later rapid guns alternate through the rest.
const Meter=preload("res://test/frontier/line/pressure.gd")
const ROTAS:={
	"deadwater":["mortar winch","winch mortar","mortar winch mortar"],
	"limekiln":["flak pitch","pitch flak","mortar flak","pitch comb","winch flak","mortar pitch comb"],
	"salt":["flak sight","pitch flak","sight flak","rack flak","mortar flak","flak comb","winch flak","mortar sight","sight rack","flak pitch rack"],
	"coast":["standpipe flak","flak standpipe","pitch rack","sight flak","flak sight","mortar flak","mortar standpipe","rack flak","pitch standpipe","watch sight","mortar rack standpipe","flak comb standpipe"],
	"canal":["pitch blade","sight blade","flak blade","mortar sight","standpipe sight","rack sight","winch sight","sight mortar","pitch mortar","sight flak","flak mortar","flak sight"],
	"mill":["pitch sight","blade sight","mortar sight","standpipe sight","flak sight","rack flak","sight flak","flak mortar","mortar blade","sight mortar","pitch flak","watch sight"],
	"dock":["pitch sight","standpipe sight","blade sight","mortar sight","flak sight","mortar flak","rack flak","flak mortar","pitch mortar","sight flak","sight pitch","flak blade"],
	"thaw":["pitch sight","blade sight","standpipe sight","mortar sight","flak sight","condenser sight","sight condenser","grit sight","sight flak","standpipe flak","rack sight","pitch flak"]}

func trial(index:int,label:String,style:String)->void:
	error=""
	var site:String=Book.IDS[index]
	row={"site":site,"replay":false,"id":label,"rota":style}
	row.merge(_order(index).duplicate(true))
	source={"swap":{}}
	var n:=0
	var jobs:=style.split(" ",false)
	for slot in row.posts.size():
		if row.posts[slot] not in ["repeater","nest"]:continue
		source.swap[str(slot)]=jobs[n%jobs.size()]
		n+=1
	var g=_admit(index)
	if not g:return
	var opening:int=g.scrap
	var refund:int=g.towers[0].refund
	if not g.sell(g.towers[0].id):
		error="Cannot sell Ratchet"
		return
	row.moves.push_front([0,true])
	cursor=0
	ids.clear()
	placed.clear()
	var pilot=_pilot(g,index)
	var meter:=Meter.new()
	row.reserve=[]
	row.waves=[]
	while g.phase=="build" and row.reserve.size()<g.waves.size():
		wave_tick=0
		var frames:=0
		var water:int=g.water
		meter.start(g)
		pilot.prepare(g,true)
		if error:return
		if not g.start_wave():
			error="Cannot launch"
			return
		while g.phase=="wave" and wave_tick<2000:
			pilot.act(g,true,wave_tick)
			if error:return
			meter.sample(g)
			for tick in 6:
				g.step(1./60.)
				frames+=1
				if g.phase!="wave":break
			for e in g.events:
				if e.kind in ["leak","cutoff"]:meter.gate(e)
			g.events.clear()
			wave_tick+=1
		if g.phase=="wave" or water-g.water>g.wave_limit():
			error="Wave duration or reserve limit"
			return
		meter.finish(g)
		var r:=meter.current
		row.reserve.append(g.water)
		row.waves.append([frames,r.reach,r.left,r.idle,g.scrap,r.spent,r.purchases])
		if index>=4:Books.advance(g)
		if cut and row.reserve.size()>=cut:break
	var l=g.ledger
	if g.repairs or g.spell_casts or g.scrap<0 or l.sales!=refund or g.scrap!=opening+l.sales+l.waves+l.tags+l.salvage+l.bounty-l.spent:
		error="Illegal budget"
		return
	_record(g)
	var cost:=0
	for post in row.installed:
		if post.job in ["repeater","nest"] or post.job not in g.loadout or Book.ISSUE[post.job]>index:
			error="Illegal crew"
			return
		for stage in range(1,post.stage+1):
			cost+=g.field_stats(post.job,stage,maxi(post.branch,0)).stage_cost
		post.erase("shots")
	if cost!=row.spent or row.installed.size()!=g.towers.size():
		error="Unpaid crew"
		return
	for key in ["available","capacity","jobs","moves","sites"]:row.erase(key)

func _initialize():
	var args:=OS.get_cmdline_user_args()
	if args.size()<1 or args[0] not in ROTAS:
		quit(2)
		return
	var site:String=args[0]
	if args.size()>=3:cut=int(args[2])
	var count:=0
	for i in ROTAS[site].size():
		if args.size()>1:
			var part:=args[1].split("/")
			if i%int(part[1])!=int(part[0]):continue
		trial(Book.FIRST_EIGHT.find(site),site+"-"+str(i+1),ROTAS[site][i])
		if error:
			push_error(site+" "+str(i+1)+": "+error)
			quit(1)
			return
		print("EARLY ",JSON.stringify(row))
		count+=1
	quit(int(count==0))
