extends SceneTree
## Staged orders. Use -- siphon good,a,b,weak,spam,mortar 1,2 strict
## No progression, training, spells, purchases of reserve, retries or cheats.
const Gate=preload("res://test/season/gate.gd")
const Pressure=preload("res://test/frontier/line/pressure.gd")
# Optional final-wave evidence. The speed field is the commanded value.
# Use successive road distances to measure actual movement in a queue.
var census:=false
var strict:=false
var errors:=0
var runs:=0
var last_wave:=0
var tag:=""

func check(ok:bool,why:String,gate:=false):
	if ok:return
	print("FLAG ",tag," ",why)
	if not gate or strict:errors+=1

func shift(site:String,style:String,speed:int):
	tag="%s %s %dx"%[site,style,speed]
	var g=Gate.issue(site,style)
	check(g!=null,"commission")
	if not g:return
	runs+=1
	var pilot:=Gate.new()
	pilot.plan=Gate.order(g,style)
	check(not pilot.plan.is_empty(),"empty plan")
	var starter_paid:int=g.ledger.spent
	var opening_price:int=g.tower_spec(Gate.starter(site,style)).cost
	check(opening_price==starter_paid,"actual opening cost")
	var opening:int=g.scrap+starter_paid
	var initial:int=g.water
	var weak:=style=="weak"
	var rows:=[]
	var frames:=0
	var meter:=Pressure.new()
	var streak:=0
	var easy:=0
	var band:=0
	var idle:=0
	var foremen:=[]
	var hull:Dictionary={}
	var gate_hp:="none"
	var thirds:=[0.,0.,0.]
	var sizes:=[0,0,0]
	check(g.waves.size()>=25 and initial==20,"book length and reserve")
	for i in g.waves.size():
		var w:Dictionary=g.waves[i]
		if w.has("foreman") and w.formation.contains(w.foreman):foremen.append(i+1)
		check(w.get("brief","")!="","Missing decision at wave %d"%(i+1),true)
	if style=="mortar":check(g.sell(g.towers[0].id),"sell starter before mortar-only order")
	while g.phase=="build" and rows.size()<g.waves.size():
		var ticks:=0
		var leaks:={}
		meter.start(g)
		pilot.prepare(g,weak)
		if not g.start_wave():
			check(false,"launch")
			break
		while g.phase=="wave" and ticks<2400:
			if g.wave==g.waves.size() and not hull:
				for e in g.enemies:
					if Gate.closing(site,e):
						hull=e
						break
			if not weak:pilot.act(g,ticks)
			if not pilot.failure.is_empty():
				check(false,pilot.failure)
				return
			meter.sample(g)
			if census and g.wave==g.waves.size():
				var actors:=[]
				for e in g.enemies:
					actors.append([e.id,e.type,snappedf(e.distance,.01),e.jammed,snappedf(e.velocity,.01),snappedf(e.x,.01),snappedf(e.z,.01)])
				print("TRAFFIC ",JSON.stringify([ticks,actors]))
			for tick in range(0,6,speed):
				g.step(speed/60.)
				frames+=1
				if g.phase!="wave":break
			for ev in g.events:
				if ev.kind in ["leak","cutoff"]:meter.gate(ev)
				if ev.kind in ["leak","cutoff"] and ev.type==Gate.finale(site) and hull:
					gate_hp="%d/%d"%[hull.hp,hull.max_hp]
					meter.current.boss_hp=hull.hp
					meter.current.boss_full=hull.max_hp
				if ev.kind=="leak":leaks[ev.type]=leaks.get(ev.type,0)+1
			g.events.clear()
			ticks+=1
		check(g.phase!="wave","stalled on "+str(g.wave))
		var refits:=0
		for t in g.towers:refits+=t.get("stage",t.level)-1
		meter.finish(g)
		check(meter.classic or refits==meter.upgrades,"every paid step logged")
		check((initial if rows.is_empty() else rows.back()[0])-g.water<=g.wave_limit(),"wave loss cap")
		var span:Dictionary=meter.rows.back()
		var reach:float=span.reach
		easy=easy+1 if reach<60 else 0
		streak=maxi(easy,streak)
		band+=int(reach>=60. and reach<=80.)
		idle+=span.idle
		var third:=mini(2,rows.size()*3/g.waves.size())
		thirds[third]+=reach
		sizes[third]+=1
		rows.append([g.water,g.scrap,g.towers.size(),refits,leaks,ticks])
		var next:=""
		if pilot.cursor<pilot.plan.size():
			var step:Array=pilot.plan[pilot.cursor]
			next=str(step)
			if step[1] is String:next+=" "+g.site_reason(g.map.sites[step[0]],step[1])
		print("%s W%02d %5.1fs reach %5.1f%% idle %2d%% stock %2d scrap %3d order %d/%d %s %s %s"%[tag,rows.size(),ticks/10.,reach,100.*span.idle/maxi(ticks,1),g.water,g.scrap,pilot.cursor,pilot.plan.size(),leaks,span.purchases,next])
		if last_wave>0 and rows.size()>=last_wave:break
	var l=g.ledger
	check(g.scrap>=0 and g.scrap==opening+l.sales+l.waves+l.bounty+l.salvage+l.tags-l.spent-l.repairs,"ledger")
	check(g.repairs==0 and g.spell_casts.is_empty(),"no repairs or spells")
	var seconds:=frames*speed/60.
	var stars:int=g.run_summary().stars
	var quiet:=idle*10./maxf(seconds,.001)
	for i in 3:thirds[i]=snappedf(thirds[i]/maxi(1,sizes[i]),.1)
	print("SUM %s %s W%d %d reserve %d scrap %dm%02ds in-band %d/%d quiet %.1f%% easy %d reach %s foreman %s boss through %s"%[tag,g.phase,rows.size(),g.water,g.scrap,int(seconds/60.),int(seconds)%60,band,rows.size(),quiet,streak,thirds,foremen,gate_hp])
	print("REF ",JSON.stringify({"opener":Gate.starter(site,style),"work":meter.meta(),"pressure":meter.rows,"spells":g.spell_casts,"speed":speed,"frames":frames,"play_seconds":frames/60.,"site":site,"mode":g.mode,"contract":0,"player":style,"rows":rows,"phase":g.phase,
		"salvage":l.salvage,"spent":l.spent,"starter_paid":starter_paid,"opening_price":opening_price,"stock":initial,"saved":g.pickups.saved,"stars":stars,"seconds":seconds,"band":band,"quiet":quiet,"easy":streak,"thirds":thirds}))
	if last_wave>0:return
	check(g.phase in ["won","lost"],"unfinished")
	if style in ["good","a","b"]:check(g.phase=="won","lost",true)
	elif style in ["spam","mortar"]:check(g.phase=="lost","single crew won",true)
	if style in ["good","a","b"]:
		var opener:Dictionary=meter.rows[0]
		check(opener.get("first",INF)<=4.5,"first legal shot later than 4.5 seconds",true)
		check(opener.idle*2<=rows[0][5],"no legal target for over half the opening",true)
		check(g.scrap<150,"unspent refit",true)
	if style in ["a","b"]:
		check(band*2>=g.waves.size(),"alternative pressure under half the route",true)
	if style=="good":
		check(g.water>=12 and g.water<=17,"GOOD reserve outside 12–17",true)
		check(seconds>=1560. and seconds<=1800.,"duration",true)
		check(band>=ceil(g.waves.size()*.60),"pressure",true)
		check(quiet<30.,"idle",true)
		check(streak<=2,"easy streak",true)
		check(thirds[2]>maxf(thirds[0],thirds[1]),"last third pressure",true)
		check(foremen.any(func(w):return absf(w-g.waves.size()*.5)<=2.),"foreman",true)
	if weak:check(g.towers.size()<=4 and meter.branch_choices+meter.signature<=4 and rows.back()[3]<=12,"four posts and few refits")

func _initialize():
	var args:=OS.get_cmdline_user_args()
	strict="strict" in args
	census="census" in args
	if args.size()>3 and args[3].is_valid_int():last_wave=int(args[3])
	if args.size()==0 or (strict and last_wave>0):
		print("Use -- siphon good,a,b,weak,spam,mortar 1,2 [strict | stop_after_wave]")
		quit(2)
		return
	for site in (",".join(Gate.SITES) if args[0]=="all" else args[0]).split(","):
		for style in ("good" if args.size()<2 else (",".join(Gate.STYLES) if args[1]=="all" else args[1])).split(","):
			for speed in ("1" if args.size()<3 else args[2]).split(","):
				if site not in Gate.SITES or style not in Gate.STYLES or speed not in ["1","2"]:
					quit(2)
					return
				shift(site,style,int(speed))
	check(runs>0,"empty selection")
	print("Season shifts: %d issued, %d failed"%[runs,errors])
	quit(int(errors>0))
