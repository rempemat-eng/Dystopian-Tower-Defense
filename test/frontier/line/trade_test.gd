extends SceneTree
## A practice stays independent of the two on-site refits. Test the actual
## order, previews, shots, resets, handling and payout on both refit sides.
const Game=preload("res://src/game.gd")
const Trade=preload("res://src/regional/line/trade.gd")
const Crew=preload("res://src/regional/line/portable.gd")
const Yards=preload("res://test/frontier/relief/order.gd").DESKS
var checks:=0
var failed:=0
var visits:=0

func check(ok:bool,reason:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(reason)

func new_post(g:Game,job:String)->Dictionary:
	g._place(Vector2.ZERO,job)
	var t:Dictionary=g.towers.back()
	g.towers.pop_back()
	g.towers.resize(1)
	g.towers.append(t)
	return t

func order(g:Game,job:String,t:Dictionary,node:int):
	var tag:=job+" %d"%node
	var spec:=g.tower_spec(job)
	check(t.range==spec.range and t.rate==spec.rate and t.damage==spec.damage,tag+" actual figures on preview")
	var terms:Dictionary=Trade.effects(job,node)
	var rank:=mini(3,node+1)
	var stat:="range_factor" if job in Trade.REACH else "cycle"
	check(is_equal_approx(terms[stat],1.+.05*rank),tag+" cumulative rank")
	check(Trade.JOBS[job][rank-1][1].contains("+%d%% total"%(5*rank)),tag+" desk agrees with issued rank")
	check(t.training==rank,tag+" stripes never reset on fitting a capstone")
	if node>=3:
		var expected:=Trade.effects(job,2)
		expected.merge(Trade.PERKS[job][node-3][2])
		check(terms==expected and terms!=Trade.effects(job,7-node),tag+" one distinct capstone only")
	else:check(terms.size()==1,tag+" one plain stat")
	var ledger:=g.tower_paths(job)
	check(ledger.size()==2 and ledger[0].name!=ledger[1].name and ledger[0].cap_name!=ledger[1].cap_name,tag+" separate branches")
	for branch in 2:
		if branch:t=new_post(g,job)
		for level in range(1,4):
			var preview:=g.tower_stats(job,level,branch)
			if level>1:
				t.cooldown=.44/t.rate
				var before:=g.scrap
				var due:int=t.upgrade_cost
				check(g.upgrade(t.id,branch) and g.scrap==before-due,tag+" charge once")
				check(is_equal_approx(t.cooldown*t.rate,.44),tag+" preserve partial cycle")
			elif branch:continue
			var stock:=g._stock_stats(job,level,branch)
			check(t.level==level and t.branch==(-1 if level==1 else branch) and t.practice==terms,tag+" active chain survives both refits")
			check(t.range==preview.range and t.rate==preview.rate and t.damage==preview.damage and t.refund==stock.refund,tag+" refit preview agrees")
			check(is_equal_approx(t.range,stock.range*terms.get("range_factor",1.)+terms.get("reach",0.)) and is_equal_approx(t.rate,stock.rate*terms.get("cycle",1.)),tag+" fresh rates at every level")
			check(t.damage==roundi(stock.damage*terms.get("hit",1.)),tag+" posted hit")
			action(g,t,node)
			visits+=1

func cab(g:Game,code:String,x:=2.5)->Dictionary:
	var e:=g._make_enemy(Game.CONVOY[code],5000)
	e.x=x
	e.z=0.
	e.distance=17.+x
	e.grade=0
	e.velocity=e.speed
	e.jammed=true
	return e

func action(g:Game,t:Dictionary,node:int):
	# One work cycle in range. Calls are made through normal targeting,
	# except the comb, which listens to road contacts rather than aiming.
	g.enemies.clear()
	g.pending.clear()
	g._burning.clear()
	g.wrecks.clear()
	g.events.clear()
	t.cooldown=0.
	t.lock=-1
	t.idle=2.5
	t.focus=0
	t.erase("last_cab")
	t.x=0.
	t.z=0.
	var job:String=t.type
	var tag:="%s practice %d, level %d"%[job,node,t.level]
	var code:="h"
	if job in ["grit","block","capstan","standpipe","pitch"]:code="b"
	if job=="flak" or (job in ["watch","repeater"] and node==3):code="k"
	var e:=cab(g,code)
	var old:=g.scrap
	var q:bool=t.branch==0
	var m:Dictionary=t.practice
	if job=="comb":
		t.strip={"distance":e.distance-.1,"grade":0,"width":.75,"height":0.,"x":e.x,"z":0.}
		e.prior=e.distance-.23
		t.teeth=1
		t.deploy=1.
		g.Crews.strip(g,t)
		check(e.hp==5000-t.damage*(2 if node==4 else 1),tag+" last crossing")
		check(is_equal_approx(e.slow,2.5 if node==3 else 1.8),tag+" strip time")
		check(is_equal_approx(e.drag,.45),tag+" grip")
		return
	if job=="flak":
		cab(g,"k",2.7)
		cab(g,"k",2.9)
		cab(g,"k",3.1)
	if job=="rack":e.armor=100
	if job=="pitch":
		e.x=1.7
		g.wrecks.append({"x":2.18,"z":.0,"value":20,"owner":-1,"hooked":false})
	if job=="nest":t.erase("chairs")
	if job=="ferry_hand":
		t.yaw=0.
		t.side=1
		t.haul=0.
		t.arrived=true
		g._shoot(t)
		var first:=roundi(t.damage*(2 if q and t.level==3 else 1)*(1.2 if node==3 else 1.))
		var other:=roundi(t.damage*(1.1 if node==4 else 1.))
		check(t.shots==1 and not t.arrived and e.hp==5000-first,tag+" trained arrival consumed once")
		t.cooldown=0.
		g._shoot(t)
		check(t.shots==2 and e.hp==5000-first-other,tag+" trained stationed shot")
		check(t.min_damage==mini(first,other) and t.max_damage==maxi(first,other),tag+" trained preview spans both states")
		return
	if job=="ball":
		g._shoot(t)
		check(t.lock==e.id and t.wind>0.,tag+" wind up")
		while t.wind>g.TICK+.00001:g._shoot(t)
	if job=="blade":
		g._shoot(t)
		check(t.lock==e.id and t.shots==0,tag+" cast commits")
		while t.drop>g.TICK+.00001:g._shoot(t)
	g._shoot(t)
	check(t.shots==1 and t.cooldown>0.,tag+" completes a cycle")
	if t.shots!=1:return
	var normal:=1./float(t.rate)
	match job:
		"nest","blade","ball","bore":
			var expected:int=roundi(t.damage*g.Practice.factor(m,m.victim,e)) if m.has("victim") else t.damage
			check(e.hp==5000-expected,tag+" trained hit")
		"repeater":
			var extra:=.065 if node==3 and t.branch!=1 else 0.
			check(is_equal_approx(t.cooldown,normal/(1.15 if node>=3 else 1.)+extra),tag+" fire rate bonus")
		"mortar":
			var packet:Dictionary=g.pending.pop_front()
			check(is_equal_approx(packet.radius,2.7 if q else 2.4),tag+" blast radius")
			g._impact(packet)
			check(e.hp==5000-roundi(roundi(t.damage*(1.15 if node==4 else 1.))*1.35),tag+" primary in jam")
			e.x=1.9
			check(g._valid(t,e),tag+" blind approach")
		"winch":
			var duration:=1.4 if q else (.43 if t.branch==1 else .7)
			check(is_equal_approx(t.line_time,duration+(.5 if node==3 else 0.)),tag+" contact duration")
			check(is_equal_approx(e.drag,(.44 if q else .58)-(.12 if node==4 else 0.)),tag+" contact speed")
		"sight":
			check(e.hp==5000-roundi(t.damage*[1.,1.,1.,1.2,1.15][node]),tag+" first reading")
			t.cooldown=0.
			var second:int=e.hp
			g._shoot(t)
			check(second-e.hp==roundi(roundi(t.damage*1.5)*(1.15 if node==4 else 1.)),tag+" second reading")
		"pitch":
			check(is_equal_approx(e.burn,2.25 if node==3 else 1.75),tag+" burn duration")
			if t.branch!=1:check(g.wrecks[0].value==(20 if node==4 else 15),tag+" loose scrap")
		"flak":
			var count:=0
			for wing in g.enemies:
				if wing.hp<5000:count+=1
			check(count==(3 if q else 2),tag+" secondary wings")
			if node==3:check(g.enemies.back().hp==5000-t.damage,tag+" leading wing in a tied group")
			if node==4:check(is_equal_approx(t.cooldown,normal/.8),tag+" group pause")
		"rack":
			var hits:=1 if t.branch==1 else (3 if q and t.level==2 else 2)
			check(e.armor==100-hits*(5 if node==3 else 4),tag+" plate count")
		"watch":
			g._hit(g.towers.front(),e,100,false)
			check(e.hp==4900-(45 if node>=3 else 30),tag+" mark bonus")
			var linger:=.58 if t.branch==-1 else (.97 if q else (1.5 if t.level==2 else 2.5))
			check(is_equal_approx(e.spot,linger),tag+" mark time")
		"standpipe":
			check(is_equal_approx(19.5-e.distance,(1.125 if node==3 else .9)*(2 if q else 1)),tag+" real displacement")
			if node==4:check(5000-e.hp==roundi(1.2*t.damage)*(2 if q else 1),tag+" jammed rider")
		"gang":
			check(g.scrap==old+(3 if node==4 else 0),tag+" strap receipt")
			if node==3:check(e.drag==0. and is_equal_approx(e.slow,1.3 if q and t.level==3 else .6),tag+" pin")
		"bell":
			var base:=2.72 if q else .84
			check(is_equal_approx(e.relay_until,base+.5 if node==3 else base*.5 if node==4 else base),tag+" partner call")
		"scale":
			var base:=2.2 if q else 1.16
			check(is_equal_approx(e.slow,base+(.5 if node==3 else 0.)),tag+" freight brake")
			if node==4:check(is_equal_approx(t.cooldown,normal/1.25),tag+" freight cycle")
		"condenser":
			var base:=3.25 if q else 1.95
			check(is_equal_approx(e.rinse,base+int(node==3)),tag+" rinse")
			if node==4:check(is_equal_approx(t.cooldown,normal/1.25),tag+" steam vent")
		"block":
			check(is_equal_approx(e.slow,2.33 if q else 1.29),tag+" axle brake")
			check(is_equal_approx(e.drag,.1 if node==3 else .19),tag+" brake force")
		"sorter":
			if node==3:check(e.slow==1.,tag+" brake after stripping")
			check(g.scrap==old+int(node==4)*3+int(t.branch==1)*7,tag+" cover receipts")
		"decant":
			var base:=2. if q else .93
			check(is_equal_approx(e.slow,base+(.5 if node==3 else 0.)),tag+" hold after seal")
			if node==4:check(is_equal_approx(t.cooldown,normal/1.25),tag+" seal jammed Bowser")
		"capstan":
			var base:=2.6 if q else 1.3
			check(is_equal_approx(e.slows.get(.21,0.),base+(.5 if node==3 else 0.)),tag+" anchor time")
			if node==4:check(is_equal_approx(t.cooldown,normal),tag+" unshielded")
		"grit":
			var base:=3. if q else 1.73
			check(is_equal_approx(e.slow,base+(.5 if node==3 else 0.)),tag+" grit hold")
			check(is_equal_approx(e.rinse,(3. if q else 2.)+2*int(node==4)),tag+" grit clears spray")

func issue():
	var stock:=Game.new()
	var original:=stock.towers[0].duplicate(true)
	check(Trade.KEYS==Trade.JOBS.keys() and Trade.KEYS==Trade.NAMES.keys() and Trade.KEYS==Trade.PERKS.keys(),"Stable keys")
	for node in 5:
		for first in range(0,Trade.KEYS.size(),6):
			var jobs:=Trade.KEYS.slice(first,first+6)
			var active:={}
			for key in jobs:
				var word:Array=Trade.JOBS[key][node]
				check(word.size()==2 and word[0].length()<=22 and word[1].length()<=65,key+" copy")
				active[key]=node
			var g:=Game.new()
			check(Crew.apply(g,jobs),"Valid crew book")
			check(Trade.apply(g,active),"Apply once")
			active.clear()
			check(not Trade.apply(g,{}),"Cannot issue training twice")
			g.scrap=200000
			g.towers[0].x=0.
			g.towers[0].z=.3
			for key in jobs:
				check(g.tower_spec(key).description==Trade.JOBS[key][node][1],"Active practice on "+key+" card")
				var t:=new_post(g,key)
				if key=="repeater":check(t.practice==g.towers[0].practice and t.range==g.towers[0].range,"Starter and new watch match")
				order(g,key,t,node)
			check(stock.towers[0]==original and stock.tower_spec("repeater")==Game.TYPES.repeater,"No cross-run changes")
	check(visits==Trade.KEYS.size()*25,"All practices at level one and both in-wave levels on Q and E")
	var next:=Game.new()
	check(not Trade.apply(next,{"repeater":-1}) and not Trade.apply(next,{"winch":"1"}) and not Trade.apply(next,{"tower":0}),"Malformed practice rejected")
	check(Trade.apply(next,{}) and next.towers[0]==original,"Restart without a stamp is stock")
	var later:=Game.new()
	later.start_wave()
	check(not Trade.apply(later,{"repeater":2}),"No mid-wave practice swaps")

func _initialize():
	quit(1)
	issue()
	print("Crew practices: ",checks," checks, ",failed," failed")
	quit(int(failed>0))
