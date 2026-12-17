extends SceneTree
## Exercise every issued job on each route, then inspect one road action
## per branch in isolation and together with the live freight providers.
const Game=preload("res://src/game.gd")
const Crew=preload("res://src/regional/line/portable.gd")
const Trade=preload("res://src/regional/line/trade.gd")
const Freight=preload("res://src/regional/line/local_freight.gd")
const Routes=preload("res://test/frontier/relief/order.gd").DESKS
const EXTRA:=["canal","mill","dock","thaw"]
var checks:=0
var failed:=0
func check(result:bool,message:String):
	checks+=1
	if not result:
		failed+=1
		push_error(message)

func route(i:int)->Game:
	return Game.new(i) if i<4 else Routes[EXTRA[i-4]].make()

func manifest():
	for row in [[],["block","winch","watch"],["bell","grit","bell","pitch"],["gang",null,"watch","block"],["grit","winch","watch","dock"],Trade.KEYS]:
		var clean:=Game.new()
		check(not Crew.apply(clean,row) and clean.postings==null and clean.tower_types()==Game.Stock.defaults(0),"Reject the entire invalid order")
	for i in 8:
		var pristine:=route(i)
		var roster:=pristine.tower_types().duplicate()
		for first in [0,5,10,15]:
			var g:=route(i)
			Freight.apply(g)
			var keys:=Trade.KEYS.slice(first,first+6 if first==15 else first+5)
			var hand:=keys.duplicate()
			var old=g.rules
			check(Crew.apply(g,hand),"Issue a team on "+g.map.id)
			hand.clear()
			check(keys==g.tower_types() and old==g.rules,"Frozen order, no silent sixth crew")
			check(not Crew.apply(g,keys),"One captain per duty")
			for job in keys:
				var spec:=g.tower_spec(job)
				check(spec.name==Trade.NAMES[job] and spec.description.length()>6,"Matching "+job+" plate")
				var forks:=g.tower_paths(job)
				check(forks.size()==2 and forks[0].cap_name!=forks[1].cap_name,"Both refits "+job)
				for side in 2:
					var bill:int=spec.cost
					for level in range(1,4):
						var panel:=g.tower_stats(job,level,side)
						if job in Crew.VISITORS:check(panel.get("summary","").ends_with(" m"),"Support reach readout "+job)
						check(panel.range>0 and panel.rate>0 and panel.refund==floori(.65*bill),"Prices and reach "+job)
						bill+=panel.upgrade_cost
					if job not in Crew.VISITORS:continue
					var ok:=false
					g.scrap=1200
					var points:Array=g.map.sites.duplicate()
					if not points:
						for pos in [Vector2(-8.,2.),Vector2(0.,2.),Vector2(-8.,-2.),Vector2(5.,2.)]:points.append(pos)
					for p in points:
						if not g.build(p,job):continue
						var t:Dictionary=g.towers.back()
						ok=g.upgrade(t.id,side) and g.upgrade(t.id,1-side) and t.level==3 and t.branch==side and g.scrap==1200-bill
						ok=ok and g.sell(t.id) and g.scrap==1200-bill+floori(.65*bill)
						break
					check(ok,"Build and return %s path %d at %s"%[job,side,g.map.id])
			check(pristine.postings==null and pristine.tower_types()==roster,"No dispatch leak")
			check(g.start_wave(),"Wave can start")
			g.step(.1)
			check(not Crew.apply(g,keys),"No reissue after launch")

func trial(job:String,branch:int,at:=0)->Game:
	var g:=route(at)
	Freight.apply(g)
	check(Crew.apply(g,[job,"winch","repeater","mortar"]),"In service on "+g.map.id)
	g.scrap=1000
	g._place(Vector2(0.,0.),job)
	g.towers[0].x=0.
	g.towers[0].z=1.
	if branch>=0:check(g.upgrade(2,branch) and g.upgrade(2,branch),"Two refits")
	g.start_wave()
	return g

func cab(g:Game,code:String,delta:=0.)->Dictionary:
	var e:=g._make_enemy(g.convoy[code],300)
	e.x=1.+delta
	e.z=.3
	e.distance=15.+delta
	return e

func service(job:String,side:int):
	var g:=trial(job,side)
	var t:Dictionary=g.towers.back()
	var code:String={"gang":"h","bell":"h","scale":"h","condenser":"h","block":"b",
		"sorter":"h","decant":"h","capstan":"b","grit":"b"}[job]
	var e:=cab(g,code)
	var rear:=cab(g,code,-1.)
	var before:=g.scrap
	var draw:int=e.damage
	e.jammed=true
	g._shoot(t)
	check(t.shots==1 and t.cooldown>0. and t.marks>0,job+" takes the lead once")
	check(not g.postings.can_target(g,t,e),"Duplicate same-tick contact refused "+job)
	match job:
		"gang":check(e.strap and (e.drag==0. if side==0 else rear.strap) and g.scrap==before,"Hold one or two loads without printing a hidden receipt")
		"bell":
			g._hit(g.towers.front(),e,20,false)
			check(e.hp==275 and t.dealt==5 and (e.no_shunt if side else rear.has("relay")),"Only one partner gets the call")
		"scale","condenser":
			var bonus:=10 if job=="scale" else 6
			check(e.drag<1. and (not side or job=="scale" or rear.drag<1.),"Brake on the first inspection")
			g._kill(e)
			var paid:=g.scrap
			check(g.collect(e.id) and not g.collect(e.id) and g.scrap==paid+g.WRECK_BASE+(bonus if side else 0),"Pay only on a recovered tank")
		"block":check(e.checked and (rear.checked if not side else g.scrap==before+2),"Weigh or double stop")
		"sorter":check(e.stripped and e.spot>0. and (rear.stripped if not side else g.scrap==before+7),"Unwrap a pair or sell")
		"decant":check(e.damage==draw-1 and rear.damage==draw-1 and g.scrap==before+6*side,"Both tanks capped once")
		"capstan":check(e.moored and e.lane_lock>e.distance and (e.tied if not side else g.scrap==before+7),"Brake a runner or recover kit")
		"grit":check(e.gritted and e.rinse>0. and (rear.drag<1. if not side else rear.rinse>0. and g.scrap==before+5),"Brake or clear the next cab")
	var fragment:=e.duplicate()
	fragment.tank=1
	fragment.erase("age")
	check(not g.postings.can_target(g,t,fragment),"No separate ticket for a loose coupling")

func freight():
	for move in [["block",4,"p"],["sorter",5,"l"],["decant",4,"n"],["decant",5,"n"],["grit",7,"n"],["capstan",3,"n"],["capstan",6,"n"]]:
		var job:String=move[0]
		var g:=trial(job,0,move[1])
		var t:Dictionary=g.towers.back()
		var e:=cab(g,move[2])
		e.jammed=true
		if job=="capstan":e.shielded=true
		if job=="grit":
			e.x=1.05
			e.z=-.1
			g.rules.hot=0
			check(g.rules.fogged(e),"Real steaming bend")
		if job=="decant":g.freight.step(g)
		check(g._valid(t,e),"Can see "+job+" speciality on "+g.map.id)
		g._shoot(t)
		match job:
			"block":check(e.checked and e.bolt==0.,"Wind down the Pinch cab")
			"sorter":check(e.stripped and not e.rolls,"Prevent a sheet from being thrown")
			"decant":check(e.purged and e.damage==1 and not e.unfolded,"Collapse the skins")
			"grit":check(e.gritted and e.speed==3.63,"Grip even under steam")
			"capstan":check(e.moored and not e.shielded and e.tied,"Moor an enclosed van")

func tackle():
	var g:=trial("gang",1)
	var t:Dictionary=g.towers.back()
	var h:=cab(g,"h")
	g._kill(h)
	var w:=g._wreck(h.id)
	var e:=cab(g,"s")
	w.owner=e.id
	w.hooked=true
	e.tow=w.id
	# Releasing a load snaps it onto the carriageway centre.
	w.distance=15.
	g._position(w)
	e.x=w.x
	e.z=w.z
	t.x=e.x
	t.z=e.z
	g._shoot(t)
	check(e.tow==-1 and not g.wrecks and t.rescues==1 and g.pickups.saved==1,"Empty return lands the tow once")

# Keep the dispatch contract active here. The archived freight providers
# above exercise their own visibility policy on unlinked orders.
func everyday():
	for job in Crew.VISITORS:
		var base:=trial(job,-1)
		base.line_contract=0
		var home:int={"gang":4,"bell":5,"scale":6,"condenser":7,"block":4,
			"sorter":5,"decant":4,"capstan":6,"grit":7}[job]
		var local:=trial(job,-1,home)
		local.line_contract=0
		check(base.tower_spec(job)==local.tower_spec(job) and base.tower_paths(job)==local.tower_paths(job),job+" consistent cards")
		for g in [base,local]:
			var t:Dictionary=g.towers.back()
			var e:=cab(g,"r")
			e.armor=0
			e.damage=2
			e.speed=4.2
			e.weave=.7
			e.cover=0.
			if job=="bell":
				# Put the partner directly next to the test cab, without
				# asking a sight line to pass through a local obstruction.
				g.towers[0].x=e.x
				g.towers[0].z=e.z
			check(g.postings.can_target(g,t,e),job+" has a useful job on "+g.map.id)
			var gun:Dictionary=g.towers.front()
			gun.cooldown=1./gun.rate
			g.postings.fire(g,t,e)
			check(t.marks>0,job+" issued in "+g.map.id)
			check(not g.postings.can_target(g,t,e),job+" cannot double tap")
			match job:
				"gang":check(e.strap and e.drag<1.,"A cargo snag slows a truck")
				"bell":
					g._hit(gun,e,20,false)
					g._hit(gun,e,20,false)
					check(e.hp==255 and t.dealt==5,"One call covers one shot")
				"scale":check(e.has("slip") and e.drag<1.,"Inspect an ordinary load")
				"condenser":
					var first:float=gun.cooldown
					Crew.cool(g,t,true)
					check(first==gun.cooldown and first<1./gun.rate,"No stacking during one reload")
					gun.shots+=1
					gun.cooldown=1./gun.rate
					Crew.cool(g,t,true)
					check(is_equal_approx(gun.cooldown,.84/gun.rate),"Steam boost on a new shot")
				"block":check(e.checked and e.drag<1.,"Brake a passing cab")
				"sorter":check(e.stripped and e.spot>0.,"Expose an unarmoured target")
				"decant":check(e.sealed and e.damage==1,"Leave one unit")
				"capstan":check(e.moored and e.lane_lock>e.distance,"Cover the shoulder")
				"grit":check(e.gritted and e.drag<1.,"Brake the quick cab")

func combinations():
	var g:=trial("block",-1)
	g.line_contract=0
	var t:Dictionary=g.towers.back()
	var heavy:=cab(g,"h")
	check(g._valid(t,heavy),"A heavy no longer ignores the shoe")
	g._shoot(t)
	check(heavy.checked and heavy.no_shunt and heavy.drag<1.,"The shoe cancels a heavy shove")
	g=trial("block",1,4)
	g.line_contract=0
	t=g.towers.back()
	var pinch:=cab(g,"p")
	var till:int=g.scrap
	g.postings.fire(g,t,pinch)
	check(g.scrap==till+4 and not g.postings.can_target(g,t,pinch),"Double ticket only once on a Pinch cab")
	g=trial("sorter",-1)
	g.line_contract=0
	t=g.towers.back()
	var van:=cab(g,"s")
	van.armor=1
	check(not g._valid(t,van),"Cannot strip steel")
	van.armor=0
	check(g._valid(t,van),"Bare Picker eligible")
	van.spot=.25
	van.observer={"type":"watch"}
	g.postings.fire(g,t,van)
	check(van.observer.type=="watch","A sorter cannot claim an existing spotlight")
	g=trial("scale",-1,6)
	g.line_contract=0
	t=g.towers.back()
	var shop:=cab(g,"w")
	shop.warning=1.
	check(g.postings.can_target(g,t,shop),"Workshop interrupt needs no priority trick")
	g.postings.fire(g,t,shop)
	check(shop.warning==0. and shop.passed,"Cancel incoming plates")
	var sling:=cab(g,"l")
	Crew._seal(sling)
	g.rules._strip(sling)
	check(sling.damage==1,"Stripping a sealed sling cannot restore capacity")
	g=trial("gang",1,4)
	g.line_contract=0
	t=g.towers.back()
	var tractor:=cab(g,"t")
	Crew._seal(tractor)
	g.postings.fire(g,t,tractor)
	check(tractor.carts==0 and tractor.damage==1 and g.wrecks.size()==2,"A double cut preserves one unit after sealing")
	g=trial("decant",-1,6)
	g.line_contract=0
	t=g.towers.back()
	var train:Dictionary=g._make_enemy(preload("res://src/dry_freight.gd").DRAW,340,1)
	check(train.damage==g.train_load(2),"Full train uses the published draw")
	g.postings.fire(g,t,train)
	for left in [1,0]:
		g._drop_tank()
		check(train.damage==maxi(1,g.train_load(left)-1),"Dropping a trailer preserves prior seals")

func _initialize():
	quit(1)
	manifest()
	for job in Crew.VISITORS:
		for side in 2:service(job,side)
	freight()
	tackle()
	everyday()
	combinations()
	print("Visiting crews   ",checks," checks, ",failed," failures")
	quit(int(failed>0))
