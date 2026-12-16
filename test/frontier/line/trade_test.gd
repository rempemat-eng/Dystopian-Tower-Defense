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
	for i in range(node-node%3,node+1):
		for key in Trade.SETS[job][i]:check(terms.has(key),tag+" retains "+key)
	if node%3:check(Trade.effects(job,node-1)!=terms,tag+" tier has a real effect")
	else:check(terms==Trade.SETS[job][node],tag+" no inheritance from other path")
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
			check(is_equal_approx(t.range,stock.range+terms.get("reach",0.)) and is_equal_approx(t.rate,stock.rate*terms.get("cycle",1.)),tag+" fresh rates at every level")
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
	if job=="winch" and node==5:code="s"
	if job=="flak" or (job=="watch" and node==2) or (job=="repeater" and node==2):code="k"
	var e:=cab(g,code)
	var old:=g.scrap
	var q:bool=t.branch==0
	var m:Dictionary=t.practice
	if job=="sorter" and node==2:
		check(not g._valid(t,e),tag+" skips jam")
		e.jammed=false
	if job=="comb":
		t.strip={"distance":e.distance-.1,"grade":0,"width":.75,"height":0.,"x":e.x,"z":0.}
		e.prior=e.distance-.23
		t.teeth=1
		t.deploy=1.
		g.Crews.strip(g,t)
		check(e.hp==5000-t.damage*(2 if node==5 else 1),tag+" last crossing")
		check(is_equal_approx(e.slow,[1.4,1.4,2.1,1.8,2.1,2.1][node]),tag+" strip time")
		check(is_equal_approx(e.drag,[.45,.38,.38,.6,.6,.6][node]),tag+" grip")
		return
	if job=="repeater" and node in [0,1,3]:t.lock=777
	if job=="flak":
		cab(g,"k",2.7)
		cab(g,"k",2.9)
		cab(g,"k",3.1)
	if job=="rack" and node in [0,2,3]:e.armor=100
	if job=="pitch":
		e.x=1.7
		g.wrecks.append({"x":2.18,"z":.0,"value":20,"owner":-1,"hooked":false})
	if job=="winch" and node==5:e.hp=5000
	if job=="nest":t.erase("chairs")
	if job=="blade":
		g._shoot(t)
		check(t.lock==e.id and t.shots==0,tag+" cast commits")
		while t.drop>g.TICK+.00001:g._shoot(t)
	g._shoot(t)
	check(t.shots==1 and t.cooldown>0.,tag+" completes a cycle")
	if t.shots!=1:return
	var normal:=1./float(t.rate)
	match job:
		"nest","blade":
			var expected:int=roundi(t.damage*g.Practice.factor(m,m.victim,e)) if m.has("victim") else t.damage
			check(e.hp==5000-expected,tag+" trained hit")
		"repeater":
			var extra:float=[.055,.0275,0.,.19,0.,0.][node]
			if node in [0,1,3]:check(is_equal_approx(t.cooldown,normal+extra),tag+" changeover")
			if node==2:check(is_equal_approx(t.cooldown,normal/1.15+(.065 if t.branch!=1 else 0.)),tag+" Glider cycle")
			if node==4:check(e.hp==5000-roundi(.85*t.damage),tag+" initial hit")
			if node==5:check(is_equal_approx(t.cooldown,normal/1.15),tag+" jam cadence")
		"mortar":
			var packet:Dictionary=g.pending.pop_front()
			check(is_equal_approx(packet.radius,(2.7 if q else 2.4)+[.5,.5,.5,-.5,-.5,-.5][node]),tag+" blast radius")
			g._impact(packet)
			check(e.hp==5000-roundi(roundi(t.damage*[1.,.75,.75,1.25,1.25,1.25][node])*1.35),tag+" primary in jam")
			e.x=1.9
			check(g._valid(t,e)==(node<4),tag+" blind approach")
		"winch":
			var duration:=1.4 if q else (.43 if t.branch==1 else .7)
			var expected:float=[duration+.4,duration+.4,(duration+.4)*2.,duration*.5,duration*.5,duration*.5][node]
			check(is_equal_approx(t.line_time,expected),tag+" contact duration")
			check(is_equal_approx(e.drag,(.44 if q else .58)+[0.,-.12,-.12,0.,.15,.15][node]),tag+" contact speed")
			check(e.hp==5000-t.damage*(2 if node==5 else 1),tag+" Picker")
		"sight":
			check(e.hp==5000-roundi(roundi(t.damage*(1.45 if node<3 else .7))*[1.,1.,.8,1.,1.,1.25][node]),tag+" first reading")
			t.cooldown=0.
			var second:int=e.hp
			g._shoot(t)
			if node==4:check(second-e.hp==t.damage*2,tag+" hit two")
			if node==1:check(is_equal_approx(t.cooldown,normal/.85),tag+" repeat cycle")
		"pitch":
			check(is_equal_approx(e.burn,[1.75,1.75,2.6,1.75,1.,1.][node]),tag+" burn duration")
			if t.branch!=1:check(g.wrecks[0].value==(20 if node==5 else 15),tag+" loose scrap")
		"flak":
			var count:=0
			for wing in g.enemies:
				if wing.hp<5000:count+=1
			var base:=3 if q else 2
			check(count==base+int(node in [1,2])-int(node>=4),tag+" secondary wings")
			if node==2:check(g.enemies.back().hp==5000-roundi(.75*t.damage),tag+" leading wing in a tied group")
			if node==5:check(is_equal_approx(t.cooldown,normal/.8),tag+" group pause")
		"rack":
			if node in [0,2,3]:
				var hits:=1 if t.branch==1 else (3 if q and t.level==2 else 2)
				check(e.armor==100-hits*[5,4,6,2,4,4][node],tag+" plate count")
			if node==1:check(is_equal_approx(t.cooldown,normal/1.2),tag+" heavy cycle")
		"watch":
			g._hit(g.towers.front(),e,100,false)
			check(e.hp==4900-[30,30,55,40,40,50][node],tag+" mark bonus")
			var linger:=.58 if t.branch==-1 else (.97 if q else (1.5 if t.level==2 else 2.5))
			check(is_equal_approx(e.spot,linger+[.5,.85,.85,0.,.3,.3][node]),tag+" mark time")
		"standpipe":
			var lead:float=[1.25,1.5,1.68,.55,.45,.3][node]
			check(is_equal_approx(19.5-e.distance,lead*(2 if q else 1)),tag+" real displacement")
			if node==5:check(5000-e.hp==roundi(1.35*t.damage)*(2 if q else 1),tag+" jammed rider")
		"gang":
			check(g.scrap==old+[2,2,2,9,6,9][node],tag+" strap receipt")
			if node==1:check(is_equal_approx(t.cooldown,normal/1.45),tag+" pulling after a lull")
			if node==2:check(e.drag==0. and is_equal_approx(e.slow,1.3 if q and t.level==3 else .6),tag+" pin")
		"bell":
			var base:=2.72 if q else .84
			check(is_equal_approx(e.relay_until,[base+.5,base+.75,(base+.75)*2.,base-.25,base-.55,(base-.55)*.5][node]),tag+" partner call")
		"scale":
			var base:=2.2 if q else 1.16
			check(is_equal_approx(e.slow,[base+.6,base+.6,(base+.6)*2.,base-.4,base-.5,base-.5][node]),tag+" freight brake")
			if node==5:check(is_equal_approx(t.cooldown,normal/1.3),tag+" freight cycle")
		"condenser":
			var base:=3.25 if q else 1.95
			check(is_equal_approx(e.rinse,[base+.75,base+1.15,(base+1.15)*2.,base-.5,base-1.1,(base-1.1)*.5][node]),tag+" rinse")
		"block":
			var base:=2.33 if q else 1.29
			check(is_equal_approx(e.slow,[base+.5,base+.5,(base+.5)*2.,base-.45,base-.45,base-.45][node]),tag+" axle brake")
			if node==5:check(is_equal_approx(t.cooldown,normal/.75),tag+" close queue")
		"sorter":
			if node==1:check(is_equal_approx(t.cooldown,normal/1.25),tag+" Bowser cadence")
			if node==4:check(e.slow==1.,tag+" brake after stripping")
			check(g.scrap==old+int(node==5)*3+int(t.branch==1)*7,tag+" cover receipts")
		"decant":
			var base:=2. if q else .93
			check(is_equal_approx(e.slow,[base+.5,base+.5,(base+.5)*2.,base-.35,base-.35,base-.35][node]),tag+" hold after seal")
			if node==5:check(is_equal_approx(t.cooldown,normal/1.4),tag+" seal jammed Bowser")
		"capstan":
			var base:=2.6 if q else 1.3
			check(is_equal_approx(e.slows.get(m.get("brake",.21),0.),[base+.6,base+.6,(base+.6)*.5,base-.45,base-.45,base-.45][node]),tag+" anchor time")
			if node==5:check(is_equal_approx(t.cooldown,normal/.8),tag+" unshielded")
		"grit":
			var base:=3. if q else 1.73
			check(is_equal_approx(e.slow,[base+.6,base+.6,(base+.6)*.5,base-.5,base-.5,base-.5][node]),tag+" grit hold")
			check(is_equal_approx(e.rinse,(3. if q else 2.)+[-.5,-.5,1.5,0.,-1.,-1.][node]),tag+" grit clears spray")
			if node==5:check(is_equal_approx(t.cooldown,normal/.8),tag+" spray settled")

func issue():
	var stock:=Game.new()
	var original:=stock.towers[0].duplicate(true)
	check(Trade.KEYS==Trade.JOBS.keys() and Trade.KEYS==Trade.NAMES.keys() and Trade.KEYS==Trade.SETS.keys(),"Stable keys")
	for node in 6:
		for first in [0,5,10,15]:
			var jobs:=Trade.KEYS.slice(first,first+6 if first==15 else first+5)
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
	check(visits==630,"All 126 practices at level one and both in-wave levels on Q and E")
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
