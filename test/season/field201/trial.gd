extends SceneTree
## Replayable substitutions on real first-visit budgets. At most six crew
## types. The map geometry and waves are never edited. A failed placement
## rejects that variant rather than quietly omitting a requested post.
const Gate=preload("res://test/season/gate.gd")
const Book=Gate.Book
const Commission=preload("res://src/regional/line/commission.gd")
const Meter=preload("res://test/frontier/line/pressure.gd")
const R:="repeater"
const N:="nest"
const F:="ferry_hand"
const B:="ball"
const VARIANTS:=[
	# Each [job at Ratchet sites, job at Gun nest sites]. When only
	# one site fits the new rig the other copies become ordinary guns.
	["pitch",N],["mortar",N],[R,"pitch"],[R,"mortar"],
	["pitch","mortar"],["mortar","pitch"],["pitch","watch"],["watch","mortar"],
	[B,N],[R,B],[B,"watch"],["pitch",B],
	[F,N],[R,F],[F,"watch"],["pitch",F]]
# Direct replacements. One cover gun per plan when both staples leave.
# All refit priorities and original placement sites remain fixed.
const CROSS:=[
	["sight","mortar"],["sight","pitch"],["sight","watch"],
	["standpipe","mortar"],["winch","mortar"],["rack","mortar"],
	["sight",N],["standpipe",N],["winch",N],["rack",N],
	["pitch","sight"],["mortar","sight"],
	["flak","mortar"],["mortar","flak"],["sight","flak"],["flak",N]]
const SEEDS:=["good","a","b"]

func _initialize():
	var args:=OS.get_cmdline_user_args()
	if args.size()<3 or args[0] not in Gate.SITES or args[1] not in SEEDS:
		quit(2)
		return
	var id:=int(args[2])
	var mode:=args[3] if args.size()>3 else "full"
	if mode=="list":
		for i in VARIANTS.size():
			if not trial(args[0],args[1],i,mode):
				quit(1)
				return
		quit()
		return
	if id<0 or id>=56 or mode not in ["omit","full"] or not trial(args[0],args[1],id,mode):
		push_error("Bad trial "+str(args))
		quit(1)
		return
	quit()

func trial(site:String,seed_order:String,index:int,mode:String)->bool:
	var width:=Book.IDS.find(site)
	var sweep:=index>=40
	var support:=index>=16 and index<24 or sweep
	var replacement:Array=CROSS[index-24] if index>=24 and not sweep else VARIANTS[index] if not support else [R,N]
	var focus:=F if F in replacement or support and index>=20 and not sweep else B if B in replacement or support else ""
	if focus and Book.ISSUE[focus]>=width:return true
	var g=Gate._file(site,"register").make(1)
	var order:=Gate.new()
	var opening:int=Gate._file(site,"orders").get_script_constant_map().get("BERTH",{}).get(seed_order,0)
	var plan:=[[opening,Gate.starter(site,seed_order)]]
	plan.append_array(Gate.order(g,seed_order))
	var kit:=[]
	var used:=[]
	var roles:={}
	var match_found:=false
	var focal_slot:=-1
	# One specialist per plan. Favour a second site over replacing the
	# opener when there is more than one copy of the original job.
	var support_role:=""
	if support:
		# Keep the opening pair. Replace the third, fourth, fifth or
		# sixth distinct crew, rolling repeat purchases into the
		# original lead job. A specialist is always bought only once.
		var jobs:=[]
		for pair in plan:
			if not pair[1] is String or pair[1] in jobs:continue
			jobs.append(pair[1])
			if jobs.size()==3+index%4:
				support_role=pair[1]
				focal_slot=pair[0]
				break
		if focal_slot==-1:return true
	elif focus:
		var replaced:String=[R,N][replacement.find(focus)]
		for pair in plan:
			if pair[1] is String and pair[1]==replaced:
				focal_slot=pair[0]
				if focal_slot!=opening:break
		if focal_slot==-1:return true
	for pair in plan:
		if pair[1] is String:
			var old:String=pair[1]
			var job:String=replacement[0] if old==R else replacement[1] if old==N else old
			if index>=24 and not sweep and job=="flak" and old!=job and job in kit:
				job="mortar"
			if support and old==support_role:
				job=focus if pair[0]==focal_slot else plan[0][1]
			if focus and job==focus and pair[0]!=focal_slot:
				job="pitch" if "pitch" in replacement else ("watch" if "watch" in replacement else "mortar")
			if job!=old:match_found=true
			pair[1]=job
			roles[pair[0]]=job
			if job not in kit:kit.append(job)
			used.append(pair[0])
	if not match_found or focus and focus not in kit:return true
	var book:=Book.new(false)
	for prior in width:book.results[Book.IDS[prior]]={Book.CAMPAIGN:Vector2i(1,10)}
	for key in book.unlocked_jobs():
		if kit.size()>=6:break
		if key not in kit and key!=R and key!=N:kit.append(key)
	if kit.size()>6:return true
	if kit.size()!=6 or not book.assign(width,kit):return false
	if not Commission.issue(g,book,width):return false
	Book.Shifts.apply(g,width,0)
	Commission.open_ground(g)
	var money:int=g.scrap
	if g.towers or g.ledger.spent or g.ledger.sales or g.loadout!=kit or g.line_contract!=0:return false
	if g._training_tips or g._practices or g.spell_levels:return false
	# Reserve clearance around all fixed emplacements before finding
	# a verge for each ball or a cable run for each travelling gun.
	var new_slot:={}
	for slot in used:
		if roles[slot]!=focus:new_slot[slot]=slot
	for slot in used:
		if roles[slot]!=focus:continue
		var best:=INF
		var at:Vector2=g.map.sites[slot]
		for j in g.map.sites.size():
			var here:Vector2=g.map.sites[j]
			var delta:=at.distance_squared_to(here)
			if delta>=best or not g.legal_site(here,focus):continue
			var room:=true
			for other in new_slot:
				var gap:float=g.TOWER_SPACING+(.46 if focus==F else 0.)+(.46 if roles[other]==F else 0.)
				if here.distance_to(g.map.sites[new_slot[other]])<gap-.000001:
					room=false
					break
			if room:
				new_slot[slot]=j
				best=delta
				if delta==0.:break
		if not new_slot.has(slot):
			# A support gun can trade sites with the verge specialist.
			for other in new_slot:
				var j:int=new_slot[other]
				if roles[other] in ["blade","comb","ferry_hand","ball","standpipe"]:continue
				if not g.legal_site(g.map.sites[j],focus):continue
				var room:=true
				if at.distance_to(g.map.sites[j])<g.TOWER_SPACING+(.46 if focus==F else 0.)-.000001:continue
				for rest in new_slot:
					if rest==other:continue
					var gap:float=g.TOWER_SPACING+(.46 if focus==F else 0.)+(.46 if roles[rest]==F else 0.)
					if g.map.sites[j].distance_to(g.map.sites[new_slot[rest]])<gap-.000001:room=false
				if not room:continue
				new_slot[slot]=j
				new_slot[other]=slot
				break
			if not new_slot.has(slot):return true
	if sweep:
		# Fit the same crane on an alternative paid plot. The displaced
		# crew takes the original plot. Both are checked before wave 1.
		var swap_rank:=(index-40)>>2
		var swapped:=false
		for other in used:
			if other==focal_slot or roles[other] in ["blade","comb","ferry_hand","ball","standpipe"]:continue
			if not g.legal_site(g.map.sites[new_slot[other]],B):continue
			if not g.legal_site(g.map.sites[new_slot[focal_slot]],roles[other]):continue
			if swap_rank>0:
				swap_rank-=1
				continue
			var hold:int=new_slot[other]
			new_slot[other]=new_slot[focal_slot]
			new_slot[focal_slot]=hold
			swapped=true
			break
		if not swapped:return true
	for pair in plan:
		if mode=="omit" and roles[pair[0]]==focus:continue
		order.plan.append([new_slot[pair[0]],pair[1]])
	if order.plan.is_empty():return false
	var start:Array=order.plan.pop_front()
	if not start[1] is String:return false
	if not g.build(g.map.sites[start[0]],start[1]):return true
	if mode=="list":
		print(index)
		return true
	var span:=[]
	var meter:=Meter.new()
	var band:=0
	var ticks:=0
	var quiet:=0
	var paid:=0
	while g.phase=="build" and span.size()<g.waves.size():
		var before:int=g.water
		meter.start(g)
		order.prepare(g,false)
		if not g.start_wave():return false
		for tick in 2400:
			if g.phase!="wave":break
			order.act(g,tick)
			if order.failure:return false
			meter.sample(g)
			g.step(.1)
			for ev in g.events:
				if ev.kind in ["leak","cutoff"]:meter.gate(ev)
			g.events.clear()
		if g.phase=="wave" or before-g.water>g.wave_limit():return false
		meter.finish(g)
		var r:=meter.current
		quiet+=r.idle
		ticks+=meter.tick
		band+=int(r.reach>=60 and r.reach<=80)
		span.append([g.water,g.scrap,r.reach,r.left,meter.tick,r.idle,r.purchases])
	var l=g.ledger
	var income:int=l.waves+l.bounty+l.tags+l.salvage
	if g.spell_casts or g.repairs or l.repairs or l.sales or money+income!=g.scrap+l.spent:return false
	if g.phase not in ["won","lost"] or g.scrap<0:return false
	var posts:=[]
	var positions:=[]
	for t in g.towers:
		positions.append([snappedf(t.x,.01),snappedf(t.z,.01)])
		posts.append([t.type,t.stage,t.branch,t.dealt,t.kills,t.shots])
		if t.type==focus:paid+=1
	var schedule:=[start]
	schedule.append_array(order.plan)
	print("TRIAL ",JSON.stringify({"site":site,"policy":seed_order,"variant":index,"mode":mode,"focus":focus,"paid":paid,
		"kit":kit,"phase":g.phase,"water":g.water,"wave":span.size(),"span":span,"scrap":g.scrap,"opening":money,"income":income,
		"spent":l.spent,"positions":positions,"installed":posts,"schedule":schedule,"stars":g.run_summary().stars,"band":band,"ticks":ticks,"quiet":quiet}))
	return true
