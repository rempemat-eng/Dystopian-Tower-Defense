extends SceneTree
## The two return beds, auxiliary pump and boiler charge are private to
## this branch of the main. No campaign profile or save is touched.
const Order=preload("res://test/frontier/thaw/order.gd")
const Book=Order.Book
const Books=preload("res://src/regional/books.gd")
var checks:=0
var failed:=0

func want(condition:bool,detail:String):
	checks+=1
	if not condition:
		failed+=1
		push_error(detail)

func load_cab(g,key:String,index:int):
	var e:Dictionary=g._make_enemy(g.convoy[key],100)
	e.distance=g.map.distances[index]
	g._position(e)
	return e

func hire(g,site:int,branch:int):
	g.scrap=400
	want(g.build(Book.SITES[site],"condenser"),"Cold footing "+str(site))
	var t:Dictionary=g.towers[-1]
	if branch>=0:
		for i in 2:want(g.upgrade(t.id,branch),"Fitting")
	return t

func map_checks():
	var stock=Book.Game.new()
	want(not stock.convoy.has("B") and not stock.tower_types().has("condenser"),"No sign-out on the campaign")
	for mode in 3:
		var g=Book.make(mode)
		want(g.reserve_id=="oil" and g.water==[20,20,15][mode],"Separate boiler charge")
		want(g.waves.size()==10 and g.tower_types().size()==6,"Ten written calls and a sixth crew")
		var names:=[]
		for i in 10:
			var row=g.waves[i]
			want(not names.has(row.name),"Repeated name")
			names.append(row.name)
			want(row.formation.count("B")==int(i==9),"Travelling boiler only in the last convoy")
			for key in row.formation:
				want(key==" " or key in g.convoy,"Unknown cab "+key)
	var g=Book.make()
	for i in g.map.sites.size():
		var p:Vector2=g.map.sites[i]
		var distance:float=g.map.distance_to_road(p)
		want(distance>2.12 and distance<4.,"Starter can see road from pad "+str(i))
		want(g.map.reason(p)=="","Pad "+str(i)+"  "+g.map.reason(p))
		for j in i:want(g.map.sites[j].distance_to(p)>g.TOWER_SPACING,"Foundation spacing")
	for at in [Book.NORTH,Book.SOUTH,Vector2(-24.6,-6.34),Vector2(24.,2.),Vector2(8.,10.79)]:
		want(not g.can_build(at),"Keep pond, hot hose and passing bay clear")
	for i in Book.SHOPS.size():
		var item=Book.SHOPS[i]
		var gap:=INF
		for p in g.map.road:
			gap=minf(gap,((p-item[1]).abs()-item[2]).max(Vector2.ZERO).length())
		want(gap>=1.33,"Road clearance %s %f"%[item[0],gap])
		want(not g.can_build(item[1]),"Occupied area "+item[0])
		for j in i:
			var prior=Book.SHOPS[j]
			want(((item[1]-prior[1]).abs()-item[2]-prior[2]).max(Vector2.ZERO).length()>.01,"Overlapping structures")
	for point in [Book.NORTH,Book.SOUTH]:
		for d in [Vector2.RIGHT,Vector2.LEFT,Vector2.UP,Vector2.DOWN]:
			var edge:Vector2=point+d*Book.RADII
			want(g.map.distance_to_road(edge)>1.9,"Dry carriageway")
	for i in Order.PLANS.size():
		var order=Book.make()
		order.scrap=5000
		Order.issue(order,i)
		var total:=0
		for t in order.towers:total+=t.level
		want(total==Order.PLANS[i].size()+1,"Every purchase fits "+Order.NAMES[i])

func footprint():
	var g=Book.make()
	var ledge:=Vector2(-12.15,-4.18)
	want(g.legal_site(ledge,"repeater") and not g.legal_site(ledge,"condenser"),"Barrel leaves clearance to the ridge")
	var lane:=Vector2(-14.66,-5.62)
	var east:=lane+Vector2(2.1,0.)
	want(g.build(east,"repeater") and g.legal_site(lane,"repeater") and not g.legal_site(lane,"condenser"),"Reserve the fitting against the east neighbour")
	g=Book.make()
	want(g.build(lane,"condenser") and not g.legal_site(east,"repeater"),"Same reservation in reverse order")
	want(g.legal_site(east+Vector2(.31,0.),"repeater"),"Release the rest of the pad")

func valves():
	for tag in ["v","B"]:
		for action in ["leave","spill","kill","wash"]:
			var g=Book.make()
			var r=g.rules
			var index:int=g.map.equipment.service_stops[0 if tag=="v" else 1]
			var t=hire(g,4 if tag=="v" else 3,0)
			g.start_wave()
			var cab=load_cab(g,tag,index-1)
			r.step(g)
			want(not cab.has("working"),"No remote purge")
			cab.distance=g.map.distances[index]
			g._position(cab)
			r.step(g)
			want(cab.working and g._drive(cab)==0.,"Stopped at the service point")
			var length:int=132 if tag=="v" else 192
			for i in length-2:r.step(g)
			want(cab.valve>0. and cab.valve==cab.warning and cab.working,"Visible warning throughout last tick")
			match action:
				"spill":
					var point:Vector2=g._point(cab)+Vector2(.21,.18)
					var cash:int=g.scrap
					want(g.use_spill(point) and g.water==20 and g.scrap==cash-g.spell_cost("spill"),"Pay scrap, leave the oil alone")
					want(g._point(g.spill)==point and g._wet(cab),"Wash covers the cab without snapping to its service stop")
				"kill":g._kill(cab)
				"wash":t.water=1.
			r.step(g)
			if action!="kill":want(cab.used and not cab.working and cab.valve==0. and cab.warning==0.,"Resumes on time")
			want((r.surge>0.)==(action=="leave"),"Only an uninterrupted valve can surge")
			want(r.thaw==(tag=="B" and action=="leave"),"Only boiler thaws side road")
			want(r.stopped==int(tag=="v" and action!="leave"),"Count each van once")
			if action=="wash":want(t.water==0. and r.checks==1,"Tank empties after Backwash")
			if r.thaw:
				var bike=load_cab(g,"b",344)
				r.step(g)
				want(bike.speed>6.9 and r.rider_lane(g,bike)<-1.6,"Reopen sliding lane")
				for i in 28:
					r.step(g)
					g.map.traffic.advance(g)
				var prior=bike.weave
				bike.weave=1.03
				r.step(g)
				want(r.rider_lane(g,bike)>0.,"Never weave through a truck when the lane opens")
				bike.weave=prior
				want(bike.weave< -1.35 and bike.z>9.6,"Runners keep to the cleared verge")
				bike.distance=g.map.distances[421]
				g._position(bike)
				for i in 30:
					r.step(g)
					g.map.traffic.advance(g)
				want(is_equal_approx(bike.speed,4.3) and is_zero_approx(bike.weave),"Return to grade before depot")
			for i in 30:r.step(g)
			want(r.purges+r.melted==int(action=="leave"),"Never reopen a spent valve")
			r.finish_wave(g)
			want(not r.thaw and not r.surge,"Each shift begins cold")

func instructions():
	var g=Book.make()
	g.start_wave()
	var r=g.rules
	load_cab(g,"v",95)
	r.step(g)
	want("wash the cab with B" in r.warning_text(g),"Show the live wash command")
	g.water=1
	want("with B" in r.warning_text(g),"The Spillway can save the last oil")
	var cash:int=g.scrap
	g.scrap=g.spell_cost("spill")-1
	want("with B" not in r.warning_text(g),"No wash order without scrap")
	g.scrap=cash
	g.challenge=true
	want("with B" not in r.warning_text(g),"No wash under Dry shift")
	g.challenge=false
	var boiler=load_cab(g,"B",218)
	r.step(g)
	want(r.warning_text(g).begins_with("Boiler"),"Prioritise the thaw over a routine purge")
	r._stop(boiler)
	want(r.warning_text(g).begins_with("Van"),"Keep the second job visible")
	r._stop(g.enemies[0])
	want("stayed frozen" in r.warning_text(g),"No order to stop an interrupted valve")
	g._kill(boiler)
	want("off the road" in r.warning_text(g),"Never target a broken machine")
	r.finish_wave(g)
	want(not r.warning_text(g),"Clear the last alert between waves")

func conserve():
	var g=Book.make()
	g.wave=5
	g.start_wave()
	load_cab(g,"v",95)
	g.rules.step(g)
	Order.attend(g,true,true)
	want(g.charged and g.water==20,"Hold the available wash on ordinary duty")
	var cash:int=g.scrap
	Order.attend(g,true)
	want(not g.charged and g.water==20 and g.scrap==cash-g.spell_cost("spill"),"A van wash costs scrap and preserves stock")

func coils():
	var g=Book.make()
	var r=g.rules
	var t=hire(g,4,0)
	want(g.upgrade(1),"Cover the north pond")
	want(g.start_wave(),"Dispatch")
	var first=load_cab(g,"v",95)
	want(r.fogged(first) and not g._valid(g.towers[0],first),"North bank closes on the starter")
	want(r.divert(g) and not r.divert(g) and g._valid(g.towers[0],first),"Open one local bend at a time")
	for i in 275:r.step(g)
	want(not r.divert(g),"Let pipes equalise")
	r.step(g)
	want(r.divert(g),"Switch again at 4.6 seconds")
	for i in 3:
		var cab=load_cab(g,"b",95)
		want(g._valid(t,cab),"Steam collected at the bend")
		r.fire(g,t,cab)
		want(not r.fogged(cab) and g._valid(g.towers[0],cab) and cab.drag<.6,"Rain barrel exposes and brakes")
		want(not g._valid(t,cab),"No paying again for a clear cab")
	want(t.water==1.,"Three catches")
	want(g.sell(t.id),"Move the fittings to the second branch")
	t=hire(g,4,1)
	var lead=load_cab(g,"h",95)
	var rear=load_cab(g,"s",92)
	lead.jammed=true
	r.fire(g,t,lead)
	want(rear.drag<.55 and not r.fogged(rear),"Cold return reaches behind a jam")
	for how in ["reel","loose","manual"]:
		var bowser=load_cab(g,"h",95)
		g._kill(bowser)
		var w:Dictionary=g.wrecks[-1]
		var before:int=g.scrap
		if how=="manual":g._start_hook(rear,w)
		var collected:bool=g._collect(w.id,t) if how=="reel" else g.collect(w.id)
		want(collected and not g.collect(w.id),"One load once")
		want(g.scrap-before==w.value+(12 if how=="manual" else 0),"Drip receipt "+how)
	want(r.tickets==1 and rear.hook==-1,"Only a manual pull buys a drip ticket")

func contracts():
	for kind in 3:
		var g=Book.make()
		Books.start(g,kind)
		g.start_wave()
		var p:Vector2=g.map.road[95]
		want(g.use_spill(p)==(kind!=1),"Dry contract")
		g._finish_wave()
		if kind==2:
			g.wave=11
			Books.advance(g)
			want(g.waves.size()==15 and g.waves.back().formation.contains("B"),"Boiler returns every fifth extra dispatch")
			want(g.stand_down() and g.run_summary().stars==0,"Stand down")
		else:
			g.start_wave()
			g.wave=10
			g.rules.stopped=3
			g._finish_wave()
			want(g.run_summary().stars==(3 if not kind else 0),"Goals apply only on regular shifts")

func _initialize():
	map_checks()
	footprint()
	valves()
	instructions()
	conserve()
	coils()
	contracts()
	print("Thaw line: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
