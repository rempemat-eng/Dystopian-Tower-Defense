extends SceneTree
const Layout=preload("res://src/regional/dock/definition.gd")
const Order=preload("res://test/frontier/dock/order.gd")
const Books=preload("res://src/regional/books.gd")
var checks:=0
var failures:=0
func check(ok:bool,what:String):
	checks+=1
	if not ok:
		failures+=1
		push_error(what)

func setup():
	var g:=Layout.make()
	g.start_wave()
	g._cursor=g.dispatch().formation.length()
	g.towers.clear()
	return g

func incoming(g,key:String,gap:=.01,side:=0)->Dictionary:
	var cab:Dictionary=g._make_enemy(g.convoy[key],2100,side)
	cab.distance=g.rules.MID-gap
	g._position(cab)
	g.enemies.sort_custom(g._ahead)
	return cab

func yard():
	var g:=Layout.make()
	check(g.map.id=="dock" and g.reserve_id=="fuel","Independent fuel contract")
	check(g.map.road[90].distance_to(Vector2(-5.,2.15))<.001 and absf(g.map.distances[90]-g.rules.MID)<.002,"Ferry road meets cage")
	check(g.map.distances[-1]==g.map.lower_distances[-1] and g.map.road.back()==g.map.DEPOT,"Both reaches share the pump")
	for site in Layout.PLOTS:
		check(g.map.reason(site)=="" and g.map.distance_to_road(site)>2.,"Clear footing "+str(site))
		check(g.rules.snap(g.map,site+Vector2(.68,.27))==site,"Nearest site")
	check(not g.can_build(Vector2(-22.,9.2)),"No floating crews in the basin")
	for shop in Layout.SHOPS:
		var margin:=INF
		if shop[0]=="intake":continue
		for road in [g.map.road,g.map.lower]:
			for p in road:margin=minf(margin,((p-shop[1]).abs()-shop[2]).max(Vector2.ZERO).length())
		check(margin>1.55,"Lane clearance at "+shop[0])
	for n in Order.PLANS.size():
		var job:=Layout.make()
		job.scrap=9999
		Order.issue(job,n)
		var total:=0
		for t in job.towers:total+=t.level
		check(total==Order.PLANS[n].size()+1,"Every post and fitting reachable "+Order.NAMES[n])
		var swapped:=Layout.make()
		swapped.scrap=9999
		Order.issue(swapped,n,true)
		var fits:=job.towers.size()==swapped.towers.size()
		for i in mini(swapped.towers.size(),job.towers.size()):
			var standard:Dictionary=job.towers[i]
			var other:Dictionary=swapped.towers[i]
			var expected:String="repeater" if standard.type=="scale" else standard.type
			if job._point(standard)!=swapped._point(other) or other.level!=standard.level or other.type!=expected or other.branch!=standard.branch:fits=false
		check(fits,"Ratchet substitute keeps sites and fittings "+Order.NAMES[n])
	for mode in 3:
		var q:=Layout.make(mode)
		check(q.waves.size()==10 and q.water==q.starting_water(),"Full book and starting reserve")
		Books.start(q,2)
		q.wave=11
		Books.advance(q)
		check(q.waves.size()==15 and q.waves.back().formation.contains("w"),"Workshop returns in Overtime")
		for row in q.waves:
			var parts:String=row.formation
			check(parts.length()==row.grades.length(),"Paired grades")
			var suitable:=true
			for i in parts.length():
				if parts[i]==" ":continue
				if row.grades[i]=="0" and not parts[i] in ["w","l","r"]:suitable=false
				if row.grades[i]=="1" and parts[i] in ["l","w"]:suitable=false
			check(suitable,"No couplings on the lift or slings on the pumps")
	var dry:=Layout.make()
	Books.start(dry,1)
	dry.start_wave()
	check(not dry.use_spill(Vector2(6.,2.15)) and dry.charged==false,"Dry shift has no auxiliary power")
	check(dry.rules.call_lift(dry) and not dry.rules.call_lift(dry),"Dry shift still has one brake")
	g.start_wave()
	var sling:=incoming(g,"l",5.)
	check(sling.height==g.rules.RISE and g.use_spill(g._point(sling)) and g._wet(sling),"Wash cargo on the high deck")
	var quay:=Layout.make()
	quay.start_wave()
	var cash:=quay.scrap
	check(quay.use_spill(Vector2(6.,2.15)) and quay.water==20 and quay.scrap==cash-quay.spell_cost("spill"),"Water pumped with scrap leaves the diesel intact")
	check(g.water==quay.water and g.spill.radius==quay.spill.radius and g.spill.duration==quay.spill.duration,"Same release before and after the lift")

func occupancy():
	var g=setup()
	var first:=incoming(g,"l",.44)
	var next:=incoming(g,"w",4.4)
	var last:=incoming(g,"l",7.31)
	var lane:=incoming(g,"h",.44,1)
	check(first.height==1.64 and lane.height==0.,"Separate deck datums")
	check(not g.rules.call_lift(Layout.make()),"Never charge outside a dispatch")
	var down:=false
	var quarrel:=false
	var gone:=false
	var moving:=false
	var sections:={}
	var overlap:=false
	for tick in 1540:
		g._move()
		var count:=0
		for cab in g.enemies:
			if cab.grade or absf(cab.distance-26.)>=2.5+.5*cab.length:continue
			count+=1
			if g.rules.fraction>0. and g.rules.fraction<1. and g.rules.occupant!=cab.id:quarrel=true
			if g.rules.occupant==cab.id:
				sections[cab.id]=true
				if absf(cab.height-1.64*(1.-g.rules.fraction))>.002:quarrel=true
		if count>1:overlap=true
		if first.distance==26. and lane.distance>28.:moving=true
		if g.rules.fraction>.85:down=true
		if last.distance>31.:gone=true;break
	check(not quarrel and not overlap,"Single berth, centred hulls, no unsupported wheel over the lip")
	check(moving,"Pump road runs while stopped")
	check(down and gone and sections.size()==3,"Three distinct loads cycle unassisted")
	check(first.armor==6 and first.damage==4,"Untouched sling lands with plates")
	check(next.armor==12 and g.rules.fitted==1 and next.halves==0,"Two-stage stop resolves once")
	for kill_at in [0.,.39,1.]:
		g=setup()
		var e:=incoming(g,"l",1.3)
		var aft:=incoming(g,"l",4.4)
		for tick in 1020:
			g._move()
			if e in g.enemies and (g.rules.loading==e.id or g.rules.occupant==e.id) and g.rules.fraction>=kill_at:g._kill(e)
			if aft.distance>=31.:break
		check(aft.distance>=31. and not e in g.enemies,"Return after losing load "+str(kill_at))

func rigging():
	var test=setup()
	test._place(Layout.PLOTS[1],"repeater")
	var freight:=incoming(test,"l")
	for i in 12:test._move()
	check(freight.secured and not test._valid(test.towers[0],freight),"Sealed load screens a Ratchet during descent")
	check(test.rules.call_lift(test) and test._valid(test.towers[0],freight) and freight.damage==2,"A manual stop opens a firing window without a scale")

	for interrupt in [false,true]:
		var g=setup()
		var e:=incoming(g,"w")
		for i in 70:g._move()
		check(e.warning>0. and e.halves==1 and g.rules.fraction==.5,"Stop level with maintenance cage")
		if interrupt:
			check(g.rules.call_lift(g) and not g.rules.call_lift(g),"Break seal once per watch")
		else:
			g._place(Layout.PLOTS[1],"scale")
			g._shoot(g.towers.back())
			check(e.warning>0.,"Do not cancel the workshop on default priority")
			check(g.set_priority(g.towers.back().id,"strongest"),"Keep the scale for the workshop")
			g._shoot(g.towers.back())
		for i in 260:g._move()
		check(e.distance>26. and not e.warning and e.armor==0 and g.rules.canceled==1,"Interrupt before plates mount")
	var lead=setup()
	var cab:=incoming(lead,"l")
	check(lead.rules.call_lift(lead) and not lead.rules.call_lift(lead),"One queued brake")
	for i in 110:lead._move()
	check(lead.rules.held>0. and cab.height==1.64 and not cab.secured and cab.damage==2,"A full hold unloads a sling")
	for i in 310:lead._move()
	check(not cab.armor and cab.distance>26. and lead.rules.inspected==1,"No duplicate payment on held sling")
	var dropped=setup()
	var old:=incoming(dropped,"l")
	for i in 19:dropped._move()
	dropped._kill(old)
	check(not dropped.rules.call_lift(dropped),"Last load gone leaves the brake available")
	dropped.rules.finish_wave(dropped)
	check(not dropped.rules.queued and not dropped.rules.held and dropped.rules.occupant<0 and dropped.rules.fraction==0.,"Wave starts at ferry level")

func branches():
	for branch in 2:
		var g=setup()
		g.scrap=231
		check(g.build(Layout.PLOTS[1],"scale"),"Hire one scale")
		var t:Dictionary=g.towers.back()
		for level in [2,3]:
			check(g.upgrade(t.id,branch) and t.level==level,"Fit branch")
		check(g.scrap==0 and t.refund==150,"Receipt and refund")
		var cab:=incoming(g,"l")
		g._shoot(t)
		check(not cab.secured and cab.damage==2 and cab.slow>0. and t.stroke>0.,"Stamp and open")
		check(not g._valid(t,cab),"Same cab cannot be checked twice")
		for i in 12:g._move()
		check(g.rules.occupant==cab.id,"Heavy is aboard before its removal")
		g._kill(cab)
		check(g.rules.latch==(2. if not branch else 0.),"Reserve once for a weighed heavy on the cage")
		for i in 45:g._move()
		check(not t.stroke,"No stale motion after firing")
		var bike:=incoming(g,"b",.1,1)
		check(g._valid(t,bike)==bool(branch),"Tare excludes empty loads")
		if branch==1:
			var tanker:=incoming(g,"h",.1,1)
			g.rules.fire(g,t,tanker)
			g._kill(tanker)
			check(g.wrecks.size()==1 and g.rules.tickets==3,"Unclaimed tank pays no premium")
			var w:Dictionary=g.wrecks.front()
			var start:int=g.scrap
			check(g.collect(w.id) and not g.collect(w.id) and g.scrap-start==w.value+10,"Recovered ticket pays once")
			check(g.rules.tickets==13,"Cash dispatch plus recovered chits")

func _initialize():
	yard()
	occupancy()
	rigging()
	branches()
	print("Dry Dock: ",checks," checks, ",failures," failed")
	quit(int(failures>0))
