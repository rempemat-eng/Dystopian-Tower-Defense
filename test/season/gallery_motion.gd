extends SceneTree
## Keep the shoulders free at the uphill and downhill hairpins.
## Use the same job widths, footprint probes and firing check as the game.
const Register=preload("res://src/regional/gallery/register.gd")
const Pilot=preload("res://test/season/gate.gd")
const Plans=preload("res://test/season/grey/gallery/orders.gd")
var tests:=0
var errors:=0
func check(ok:bool,label:String):
	tests+=1
	if ok:return
	if errors<20:push_error(label)
	errors+=1

func charge(g,at:float,e:Dictionary):
	e.distance=at
	e.segment=clampi(g.map.distances.bsearch(at)-1,0,g.map.road.size()-2)
	g._position(e)

func check_orders():
	for style in ["good","a","b","weak","challenge"]:
		var selected:String=style if style!="challenge" else "good"
		var g=Pilot.issue("gallery",selected)
		check(g!=null,"commission "+style)
		if not g:continue
		g.scrap=50000
		if style=="challenge":
			g.challenge=true
			g.rules.commission_cycle(g)
			check(not g.map.reason(Register.SITES[1]).is_empty(),"closed upper yard")
		var order:Array=Plans.CHALLENGE if style=="challenge" else Pilot.order(g,selected)
		for p:Array in order:
			var at:Vector2=g.map.sites[p[0]]
			if p[1] is String:
				var result:String=g.site_reason(at,p[1])
				check(g.build(at,p[1]),"%s %s %s %s"%[style,p,result,g.map.distance_to_road(at)])
		if style=="challenge":
			g.rules.lift_contract()
			check(g.map.reason(Register.SITES[1]).is_empty(),"unlocked upper yard")

func _initialize():
	var g:=Register.make()
	for site:Vector2 in Register.SITES:
		check(g.map.reason(site).is_empty(),"Unbuildable post "+str(site))
	var south:float=g.rules.lower
	var north:float=g.rules.upper
	var plough:=g._make_enemy(g.convoy.q,300)
	var rider:=g._make_enemy(g.convoy.b,38)
	for row in [[2,south,"Lower"],[3,north,"Upper"],[14,north,"Upper"]]:
		g.rules.finish_wave(g)
		g.wave=row[0]
		plough.erase("tip_at")
		plough.erase("tipped")
		charge(g,row[1]-3.,plough)
		g.rules.step(g)
		check(plough.banking>0. and plough.banking<1. and g.rules.bank_time==0.,"telegraph")
		if row[0]==2:
			check(plough.armor==2,"initial plough plates")
			plough.armor=0
			g.rules.step(g)
			check(plough.armor==0,"plates lost, never restored")
		charge(g,row[1]+.1,plough)
		charge(g,row[1]-3.7,rider)
		g.rules.step(g)
		check(g.rules.bank_time>10. and g.rules.closure==row[2],"close "+str(row))
		check(not g.rules.shoulder_clear(g,rider) and g.rules.rider_lane(g,rider)==0.,"queue behind")
		rider.weave=1.
		check(g.rules.shoulder_clear(g,rider) and g.rules.rider_lane(g,rider)>0.,"allow passing rider out")
		rider.weave=0.
		for i in 700:g.rules.step(g)
		check(g.rules.shoulder_clear(g,rider),"shoulder opens")
	charge(g,66.,rider)
	check(g.rules.under_deck(g,rider) and not g.map.line_clear(Register.SITES[2],g._point(rider)),"roof and slab shelter middle")
	charge(g,79.,rider)
	check(not g.rules.under_deck(g,rider) and g.map.line_clear(Register.SITES[2],g._point(rider)),"low turn crosses fire line")
	for unit in ["B","v"]:
		var helper:=g._make_enemy(g.convoy[unit],200)
		var sled:=g._make_enemy(g.convoy.n,53)
		charge(g,north-5.,helper)
		g.rules.step(g)
		check(sled.speed>7. and g.rules.burn_time>0.,"heated ski rush")
		sled.gritted=true
		g.rules.step(g)
		check(sled.speed<4.,"gritted runner")
		g.rules.finish_wave(g)
	check_orders()
	print("Gallery dispatch and motion ",tests," checks ",errors," failures")
	quit(int(errors!=0))
