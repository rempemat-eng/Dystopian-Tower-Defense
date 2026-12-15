extends SceneTree
## One dispatch body, two articulated tanks, shared quay clearance.
const Freight=preload("res://src/dry_freight.gd")
const Game=preload("res://src/game.gd")
const Quay=preload("res://test/frontier/dock/definition.gd")
const Rigs=preload("res://src/line_rigs.gd")
var checks:=0
var failures:=0

func check(ok:bool,why:String):
	checks+=1
	if not ok:
		failures+=1
		push_error(why)

func empty_dock(mode:=1)->Game:
	var g:=Quay.make(mode)
	Freight.apply(g)
	g.wave=9
	g.towers.clear()
	g.start_wave()
	g._cursor=g.dispatch().formation.length()
	return g

func train():
	var g:=empty_dock(2)
	check(g.convoy.w.name=="Floating workshop" and g.waves[9].formation.contains("w"),"The tenth dispatch still has its own machine")
	check(g.convoy.values().filter(func(e):return e.type=="boss").size()==1 and g.convoy.D.machine=="draw","Exactly one stamp for Last Draw")
	var cab:=g._make_enemy(g.convoy.D,340,1)
	check(g.remaining==1 and g.tractor.id==cab.id and g.coupling.grade==1 and not cab.has("drought_line"),"Only the tractor counts as a live arrival")
	check(g.sightings.has("v:draw") and g.coupling.hp==145,"Vehicle record and per-trailer health")
	check(g._gap(g.convoy.r,cab)>6.5,"Keep following cabs behind the ladder")
	var driver:=Rigs.new()
	root.add_child(driver)
	for job in ["o","z"]:
		var e:=g._make_enemy(g.convoy[job],100,1)
		driver._proving_rig(g.map,e,e.id,.1,0.,true)
		var rig:Rigs.Rig=driver.instances[e.id]
		check(rig.trial.job==e.type and rig.trial.beds[0].paint.mesh!=null and g.sightings.has("v:"+e.type),"Finished "+e.type+" body and guide entry")
		g._kill(e)
	cab.distance=g.map.merge-6.
	g._position(cab)
	g._align_train()
	driver._proving_rig(g.map,cab,cab.id,.2,.1,false)
	var road_train:Rigs.Rig=driver.instances[cab.id]
	var poses:=g.drawbar.follow(cab.distance)
	var point:Vector3=poses[0]*Vector3(g.Drawbar.FRONT,0.,0.)
	check(Vector2(point.x,point.z).distance_to(Vector2(cab.x,cab.z))<.0001,"Cab and articulated trace share the offset quay origin")
	check(road_train.trial.beds.size()==3 and road_train.trial.bar.point[0].distance_to(Vector2(cab.x,cab.z))<.0001,"All rolling beds follow the same grade as the simulation")
	for i in [2,1]:
		var previous:=g.coupling
		var payout:int=g.scrap
		g._kill(previous)
		check(g.scrap==payout and cab.damage==4+8*(i-1) and cab.tanks==i-1,"A detached load cuts the raid by 8 and pays no kill")
		var w:Dictionary=g.wrecks.back()
		check(w.id==previous.id and w.grade==1 and w.tank==i and w.value==g.WRECK_BASE,"Keep intact cargo and the correct road")
		driver._proving_rig(g.map,w,(1<<32)+w.id,.25,.05,false)
		var part:Rigs.Rig=driver.instances[(1<<32)+w.id]
		check(part.trial.beds[0].paint.mesh==road_train.trial.beds[i].paint.mesh,"Release the actual tank mesh")
		check(g.collect(w.id) and not g.collect(w.id),"Each tank can be salvaged once")
	driver.free()
	g.water=15
	g.step(60.)
	check(g.phase=="build" and g.wave==10 and g.water==11 and not g.tractor and not g.coupling,"Cab alone steals four and the next watch is clear")
	g=empty_dock()
	g._make_enemy(g.convoy.D,340,1)
	g.step(6.)
	g._kill(g.tractor)
	check(not g.tractor and not g.coupling and g.wrecks.size()==2 and g.enemies.is_empty(),"A direct cab kill releases both loads")
	g.step(.1)
	check(g.wrecks.size()==2 and g.wave==10 and g.phase=="build","Loose cargo survives until the next watch")

func clearance():
	var g:=empty_dock()
	g.dispatch().formation="Drrr"
	g.dispatch().grades="1110"
	g._cursor=0
	g.water=100
	var clear:=true
	var overlap:=false
	for i in 3100:
		g.step(g.TICK)
		if not g.tractor:continue
		var tail:float=g.tractor.tail
		for cab in g.enemies:
			if cab.id==g.tractor.id:continue
			if cab.grade==0 and cab.distance<g.map.merge-3.9:continue
			if cab.distance>g.tractor.distance:continue
			clear=clear and (cab.distance+cab.length*.5+.119<=tail)
		overlap=overlap or g.enemies.size()>=3
	check(clear and overlap,"The last tank reserves entry, the merge and the braking distance")
	check(g.water==74 and g.phase=="build" and not g.tractor,"One intact train plus three cabs leak once each")

func _initialize():
	call_deferred("run")
func run():
	quit(1)
	train()
	clearance()
	print("Linked freight: ",checks," checks, ",failures," failed")
	quit(int(failures>0))
