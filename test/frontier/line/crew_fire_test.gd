extends "res://test/frontier/line/field_test.gd"
## The real crew roster, live commission, installation and five purchases.
## Move one vehicle relative to the actual post to isolate the targeting
## boundary. No wave order or paid progression reward is altered.
const Runs=preload("res://test/frontier/line/modes_runs.gd")
const Span=preload("res://src/bank_span.gd")
var fleet:Dictionary={}
var released:=0
var answered:=0

func _fresh(g,model:Dictionary)->Dictionary:
	g.enemies.clear()
	g.events.clear()
	g._clear_effects()
	g.towers[0]=model.duplicate(true)
	return g.towers[0]

func _cab(g,t:Dictionary,code:String,dist:=2.45)->Dictionary:
	var e:Dictionary=g._make_enemy(fleet[code],1800)
	e.velocity=0.
	e.x=t.x+dist*(-1. if t.x>0. else 1.)
	e.z=t.z
	e.height=2.55 if g.airborne(e) else 0.
	if code=="t":e.afloat=true
	if code=="c":e.burrowed=true
	if t.type=="comb":
		e.x=t.strip.x
		e.z=t.strip.z
		e.distance=t.strip.distance+.08
		e.prior=t.strip.distance-.08
		e.grade=t.strip.grade
	return e

func _release(g,t:Dictionary):
	if t.type=="comb":
		g.Crews.strip(g,t)
		return
	g._shoot(t)
	if t.type=="blade":
		for i in ceili(t.wind/g.TICK):g._shoot(t)
	if t.type=="ball":
		for i in ceili(g.Siege.SWING/g.TICK):g._shoot(t)
	if t.type=="ferry_hand" and t.haul>0.:
		for i in ceili(t.cross/g.TICK):g._shoot(t)
	if t.type=="mortar":
		for i in ceili(g.LOB_TIME/g.TICK):g._effects_step()

func _eligible(t:Dictionary,code:String)->bool:
	# On the Regional Line, drill cover and floating shields reduce damage.
	# Neither makes a cab disappear. Teeth and saws still need contact.
	var job:String=t.type
	if code in ["v","k"]:return job in ["watch","flak","repeater"] or (job=="nest" and t.stage==6 and t.branch==0)
	match job:
		"flak":return false
		"comb":return code not in ["t","c"] and not (t.stage==6 and t.branch==1 and code not in ["c","h"])
		"blade":return code!="t"
		"ball","bore":return code not in ["t","c"]
		"ferry_hand":return code!="c"
		"grit":return code=="b"
		"capstan":return code in ["t","b"]
		"decant","gang","scale":return code!="b"
	return true

func _matrix(g,post:Dictionary):
	var job:String=post.type
	for code in ["h","b","k","v","t","c","d"]:
		var t:=_fresh(g,post)
		var e:=_cab(g,t,code)
		var ok:=_eligible(t,code)
		var tag:String=code+" "+e.type+" "
		if job!="comb":expect(g._valid(t,e)==ok,tag+"eligibility")
		_release(g,t)
		expect((t.shots>0)==ok,tag+"release")
		if ok:
			answered+=1
			if t.damage:
				expect(e.hp<1800 and t.dealt==1800-e.hp,tag+"live hit and credit")
			elif job=="watch":expect(e.get("spot",0.)>0.,tag+"lamp")
			else:expect(t.marks>0,tag+"service applied")
		else:
			expect(t.dealt==0 and t.marks==0 and e.hp==1800,tag+"ineligible target unaffected")
	var key:="k" if job=="flak" else ("b" if job in ["capstan","grit"] else "h")
	for test in ["boundary","outside","dead","departed","doomed","wall","sold"]:
		# A strip reacts to the crossed line, not an aiming point or
		# forecast. An aircraft cannot be killed by a pending ground shell.
		if job=="comb" and test in ["boundary","outside","doomed","wall"]:continue
		if job=="flak" and test=="doomed":continue
		var t:=_fresh(g,post)
		var e:=_cab(g,t,key)
		var ok:=false
		match test:
			"boundary":
				e.x=t.x
				e.z=t.z+t.range
				ok=true
			"outside":e.z=t.z+t.range+.03
			"dead":e.hp=0
			"departed":e.departed=true
			"sold":t.sold=true
			"doomed":
				g.pending.append({"kind":"lob","tower":{"type":"mortar","branch":0,"level":1},
					"damage":2100,"time":.19,"target":e.id,"x":e.x,"z":e.z,"height":0.,"radius":2.4,"sound":false})
			"wall":
				g.map.SCENERY=[["wall",g._point(t).lerp(g._point(e),.5),Vector2(.11,.2),0.]]
				g.map.BLOCKERS=[0]
				ok=job in ["mortar","flak"]
				if job=="mortar":expect(g.blast_radius(t,e)==t.radius*.5,"obstructed blast size")
		if test=="doomed":g._shoot(t)
		else:_release(g,t)
		expect((t.shots>0)==ok and (ok or t.lock<0),test+" firing boundary")
		if test=="wall" and job=="mortar":expect(t.cooldown>1./t.rate,"covered reload delay")
		g.map.BLOCKERS=[]
	var t:=_fresh(g,post)
	if job!="comb":
		var dray:=_cab(g,t,"d",4.12)
		expect(g.concealed(dray),"dray out of sentry reach")
		expect(g._valid(t,dray)==(job=="watch"),"only a lamp can find a hidden dray")
		dray.lamp_until=1.
		expect(g._valid(t,dray)==(t.range>=4.12 and _eligible(t,"d")),"lamp does not bypass reach or training")
		var point:Vector2=g._point(t)
		t.x=Span.CROSS
		t.z=2.85
		var cab:=_cab(g,t,key)
		cab.x=Span.CROSS
		cab.z=.4
		cab.segment=0
		cab.height=0.
		var home=g.rules
		g.rules=preload("res://src/rules/tidal.gd").new()
		expect(g._valid(t,cab)==(job!="mortar"),"flyover shields the lower lane from lobs")
		cab.height=Span.RISE
		cab.segment=Span.TOE+24
		expect(g._valid(t,cab)==(job not in ["blade","ball"]),"no ground swings onto a raised deck")
		g.rules=home
		t.x=point.x
		t.z=point.y
	_fresh(g,post)
	released+=1

func _audit_roster():
	for i in Book.IDS.size():
		var jobs:=Book.ISSUE.keys().filter(func(job):return Book.ISSUE[job]==i)
		var g=_issue(i,jobs)
		context=Book.IDS[i]
		expect(g!=null and g.line_contract==0 and g.postings,"live issue")
		if not g:continue
		expect(g.sell(g.towers[0].id),"remove supplied sentry")
		g.scrap=BUDGET
		for job:String in jobs:
			for side in 2:
				g.phase="build"
				var site:=_site(g,job)
				if not site.is_finite() or not g.build(site,job):
					expect(false,"hire "+job)
					continue
				var blocks:Array=g.map.BLOCKERS
				var props:Array=g.map.SCENERY
				g.map.BLOCKERS=[]
				for rank in range(1,7):
					context="%s %s %s"%[Book.IDS[i],job,g.stage_label(rank,side)]
					if rank!=1:expect(g.upgrade(g.towers[0].id,side if rank==4 else -1),"purchase")
					if side and rank<4:continue
					g.phase="wave"
					_matrix(g,g.towers[0].duplicate(true))
				g.map.SCENERY=props
				g.map.BLOCKERS=blocks
				expect(g.sell(g.towers[0].id),"clear test site")

func _initialize():
	fleet=Game.CONVOY.duplicate(true)
	fleet.t=Runs.issue(3,0).convoy.t
	var cloth=Runs.issue(5,0)
	fleet.d=cloth.convoy.d
	fleet.v=cloth.convoy.v
	_audit_roster()
	_online()
	_shells()
	_water()
	expect(released==Book.ISSUE.size()*9,"all active fittings")
	print("Live fire | %d poses | %d accepted contacts | %d checks | %d failures"%[released,answered,checks,failed])
	quit(int(failed>0))

# Pair tests isolate the exceptions which a lone target cannot exercise.
# Use purchased fittings and the regular firing and delayed-effect clocks.
func _rig(g,job:String,stage:=1,side:=0)->Dictionary:
	g._place(Vector2.ZERO,job)
	var t:Dictionary=g.towers.back()
	for rank in range(1,stage):expect(g.upgrade(t.id,side if rank==3 else -1),"fit "+job)
	return t

func _lane(index:=0):
	var g=Runs.issue(index,0)
	g.towers.clear()
	g.map.BLOCKERS=[]
	g.phase="wave"
	g.scrap=20000
	return g

func _paint(g,x:float):
	g.map.SCENERY=[["wall",Vector2(x,0.),Vector2(.12,.4),0.]]
	g.map.BLOCKERS=[0]

func _online():
	context="second gun and follow-up"
	var g=_lane()
	var flak:=_rig(g,"flak",6)
	var air:=_cab(g,flak,"k",flak.range-.2)
	var balloon:=_cab(g,flak,"v",flak.range+.15)
	_paint(g,1.5)
	g._shoot(flak)
	expect(air.hp<1800 and balloon.hp==1800,"high fire clears walls but stays inside the gun's arc")
	g._effects_step()
	expect(balloon.hp==1800,"waiting burst cannot extend the range")
	balloon.x=air.x-.1
	g._effects_step()
	expect(balloon.hp==1800-flak.damage,"the waiting burst fires when the wing enters range")
	var low:=_rig(g,"flak",6,1)
	g.enemies.clear()
	var rider:=_cab(g,low,"b")
	rider.weave=.92
	expect(not g._valid(low,rider),"Low pass cannot hit through cover")
	g.map.BLOCKERS=[]
	expect(g._target(low)==rider,"Low pass with clear sky")
	var wing:=_cab(g,low,"k")
	expect(g._target(low)==wing,"sky retains priority")
	g=_lane()
	var sight:=_rig(g,"sight",6,1)
	var first:=_cab(g,sight,"h",2.)
	var last:=_cab(g,sight,"r",4.)
	var tube:=_rig(g,"mortar")
	last.hp=10
	g._blast(tube,last)
	expect(g._aligned(sight,first).is_empty(),"do not reserve a second hit on an incoming kill")
	last.armor=1
	expect(g._aligned(sight,first)==last,"the plate will absorb it")
	g=_lane()
	var blade:=_rig(g,"blade")
	last=_cab(g,blade,"r")
	last.hp=10
	g._shoot(blade)
	g._blast(_rig(g,"mortar"),last)
	for k in 33:g._shoot(blade)
	expect(last.hp==10 and blade.shots==0,"saw rechecks the original cab on contact")
	g=_lane()
	var scale:=_rig(g,"decant",6)
	first=_cab(g,scale,"h",2.)
	last=_cab(g,scale,"h",4.)
	last.hp=10
	g._blast(_rig(g,"mortar"),last)
	g._shoot(scale)
	expect(first.has("sealed") and not last.has("sealed"),"second seal ignores an incoming kill")
	g=_lane()
	var guns:=_rig(g,"nest")
	var cooler:=_rig(g,"condenser")
	last=_cab(g,guns,"r")
	g._shoot(guns)
	var next:float=guns.chairs[0].rest
	var unused:float=guns.chairs[1].rest
	g._shoot(cooler)
	expect(is_equal_approx(guns.chairs[0].rest,next-.08/guns.rate) and guns.chairs[1].rest==unused,"cool the actual reloading hand, preserve the opening stagger")
	g.postings.cool(g,cooler,false)
	expect(is_equal_approx(guns.chairs[0].rest,next-.08/guns.rate),"one cooldown improvement per shot")
	g=_lane(7)
	var tap:=_rig(g,"condenser",6)
	tap.water=1.
	var worker:Dictionary=g._make_enemy(g.convoy.values().filter(func(f):return f.type=="flush").front(),1500)
	worker.distance=g.map.distances[g.map.equipment.service_stops[0]]
	worker.x=2.4
	worker.z=0.
	_paint(g,1.)
	g.rules.worker(g,worker)
	expect(worker.working and tap.water==1.,"full condenser cannot interrupt a valve through a shed")
	g.map.BLOCKERS=[]
	g.rules.worker(g,worker)
	expect(worker.used and tap.water==0.,"full condenser stops a visible worker")

func _shells():
	context="committed shell"
	for side in 2:
		var g=_lane()
		var t:=_rig(g,"mortar",5,side)
		var e:=_cab(g,t,"c")
		var expected:int=t.damage if side else ceili(.5*t.damage)
		g._shoot(t)
		expect(g.upgrade(t.id),"live refit during flight")
		expect(g.Aim.remaining(g,e)==1800-expected,"predict using the departing round")
		for tick in 26:g._effects_step()
		expect(e.hp==1800-expected and t.dealt==expected and e.drag==1. and not e.has("drill_echo"),"new refits must not rewrite a shell in flight")
	var g=_lane()
	var light:=_rig(g,"mortar")
	var heavy:=_rig(g,"mortar",6)
	var cab:=_cab(g,light,"r")
	cab.armor=1
	g._blast(light,cab)
	g._blast(heavy,cab)
	var forecast:int=g.Aim.remaining(g,cab)
	expect(forecast==1800-light.damage and cab.armor==1,"equal-time impacts resolve in reverse order with one plate")
	for tick in 26:g._effects_step()
	expect(cab.hp==forecast and not cab.armor,"predicted landing and plate consumption")
	g=_lane()
	var lamp:=_rig(g,"watch")
	light=_rig(g,"mortar")
	cab=_cab(g,lamp,"d")
	g._shoot(lamp)
	g._blast(light,cab)
	forecast=g.Aim.remaining(g,cab)
	expect(forecast==1800-light.damage-roundi(light.damage*.4),"include a lamp that lasts through impact")
	cab.spot=.1
	expect(g.Aim.remaining(g,cab)==1800-light.damage,"a fading mark cannot spend allied ammunition")
	cab.spot=.56
	for tick in 26:g._effects_step()
	expect(cab.hp==forecast and lamp.dealt+light.dealt==1800-cab.hp,"expected combined shot and lamp credit")

func _water():
	context="spill and tether"
	for code in ["t","c"]:
		var g=_lane()
		var t:=_rig(g,"winch")
		var e:=_cab(g,t,code)
		g._shoot(t)
		g.Crews.line(g,t)
		expect(t.latch==e.id and e.drag<1.,"line follows visible "+e.type)
		e.x=t.range+.1
		g.Crews.line(g,t)
		expect(t.latch<0 and e.drag==1.,"release when leaving winch reach")
	var g=_lane()
	var point:Vector2=g.map.road[35]
	var t:=_rig(g,"pitch")
	t.x=point.x-2.
	t.z=point.y
	var cab:=_cab(g,t,"r")
	var air:=_cab(g,t,"k")
	var auger:=_cab(g,t,"c")
	for unit in [cab,air,auger]:
		unit.x=point.x
		unit.z=point.y
	cab.screen=true
	g._shoot(t)
	expect(cab.get("burn",0.)>0.,"dry vehicle catches fire")
	cab.erase("screen_open")
	expect(g.cast_spell("spill",point),"paid cast on the road")
	expect(g._wet(cab) and not g._wet(air) and not g._wet(auger),"water affects the road, not wings or drills")
	g._effects_step()
	expect(not cab.has("burn") and cab.get("screen_open",false),"extinguish pitch and open the core")
	t.cooldown=0.
	g._shoot(t)
	expect(not cab.has("burn"),"do not relight a flooded cab")
