extends "res://test/frontier/line/modes_runs.gd"
## Parallel control to first visits. Max out ranks on the issued six
## jobs before departure. Replay the ordinary unassisted GOOD script.
const Training=preload("res://src/regional/line/trade.gd")
func trial(site:String,tip:int):
	var index:=Book.IDS.find(site)
	var g=issue(index,0)
	var owner=pilot(g,index)
	var jobs:Dictionary={}
	for job in g.tower_types():jobs[job]=tip
	check(Training.apply(g,jobs),"Rank issue")
	var meter:=preload("res://test/frontier/line/pressure.gd").new()
	var seconds:=0.
	while g.phase=="build" and meter.rows.size()<g.waves.size():
		meter.start(g)
		owner.prepare(g,true)
		if not g.start_wave():
			check(false,"Could not launch trained wave")
			return
		var tick:=0
		while g.phase=="wave" and tick<2000:
			owner.act(g,true,tick)
			meter.sample(g)
			for i in 6:
				g.step(1./60.)
				seconds+=1./60.
				if g.phase!="wave":break
			for ev in g.events:
				if ev.kind in ["leak","cutoff"]:meter.gate(ev)
			g.events.clear()
			tick+=1
		meter.finish(g)
		if index>=4:Books.advance(g)
	var band:=0
	var reach:=[]
	for p in meter.rows:
		band+=int(p.reach>=60. and p.reach<=80.)
		reach.append(p.reach)
	check(g.phase in ["won","lost"] and g.spell_casts.is_empty(),"Trained run ended without spells")
	for p in g.towers:check(p.get("training",0)==mini(3,tip+1),"Missing issued rank on "+p.type)
	print("TRAINED ",JSON.stringify([site,tip,g.water,snappedf(seconds,.1),band,reach]))
func _initialize():
	var args:=OS.get_cmdline_user_args()
	for site in args[0].split(",") if args.size() else Book.FIRST_EIGHT:
		if site not in Book.FIRST_EIGHT:
			quit(2)
			return
		for rank in args[1].split(",") if args.size()>1 else ["2","3","4"]:
			trial(site,int(rank))
	quit(int(errors!=0))
