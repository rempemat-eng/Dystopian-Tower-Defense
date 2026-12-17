extends SceneTree
## Inspect the moving components against the route and gate measurements.
## No grants or fixtures from this script are used for the grid captures.
const Book=preload("res://src/regional/thaw/register.gd")
const Site=preload("res://src/regional/thaw/scenery.gd")
var checked:=0
var failures:=0
func check(ok:bool,what:String):
	checked+=1
	if not ok:
		push_error(what)
		failures+=1

func gauge(g,boiler:bool):
	var vehicle:=Site.Stock.vehicle(boiler,13)
	var size:=Vector3.ZERO
	var wheels:=0
	var bogies:=0
	var tracks:=0
	for part in vehicle.get_children():
		if not part is Site.Stock.Crawler:continue
		tracks+=1
		# The service van has one front axle. On each rear bogie it is
		# the moving tread, not the sprocket, that contacts the asphalt.
		for phase in [0.,.026,.052]:
			var foot:=INF
			for i in part.multimesh.instance_count:
				var link:Transform3D=part.transform*Site.Stock.Crawler.link(i,phase)
				var cleat:AABB=link*part.multimesh.mesh.get_aabb()
				foot=minf(foot,cleat.position.y)
			check(foot>=0. and foot<.03,"Tread meets road throughout the roll")
	for part in vehicle.find_children("*","MeshInstance3D",true,false):
		if part.name=="Contact":continue
		var limits:AABB=part.get_aabb()
		var mount:Transform3D=part.transform
		var parent:=part.get_parent()
		while parent!=vehicle:
			mount=parent.transform*mount
			parent=parent.get_parent()
		var extent:=mount*limits
		size=size.max(extent.position.abs()).max(extent.end.abs())
		if part.has_meta("radius"):
			if not boiler and part.position.x<0.:
				bogies+=1
				check(absf(extent.position.y-.059)<.005,"Bogie sits inside its track")
			else:
				wheels+=1
				check(absf(extent.position.y-.024)<.013,"Rolling plane follows the asphalt")
	check(wheels==(8 if boiler else 2),"Road wheel count")
	check(bogies==(0 if boiler else 6) and tracks==(0 if boiler else 2),"Half-track running gear")
	check(size.y<2.18 and size.z+.3<g.map.shoulder,"Clear feed spout, arch and passing riders")
	# Include the plough and lookout overhang, and compare against the
	# bumper envelope used by the live queue instead of the donor cab.
	var cab:Dictionary=g.convoy.B if boiler else g.convoy.v
	check(size.x+g._span(cab)*.5<g._gap(cab,cab),"Overhang leaves room for the next cab")
	vehicle.free()

func _initialize():
	var g=Book.make()
	gauge(g,false)
	gauge(g,true)
	var site=Site.new(g.map)
	g.scrap=4000
	check(site.rooms.size()==20,"One window per charge on Standard")
	for index in 5:
		var pair:Array=[[1,-1],[2,0],[3,0],[2,1],[3,1]][index]
		check(g.build(g.map.sites[index+1],"condenser"),"Cold collector has ground")
		var t:Dictionary=g.towers.back()
		for j in pair[0]-1:check(g.upgrade(t.id,pair[1]),"Branch fits")
		t.water=.64
	var service:Dictionary=g._make_enemy(g.convoy.v,85)
	var boss:Dictionary=g._make_enemy(g.convoy.B,611)
	for e in [service,boss]:
		e.distance=g.map.distances[g.map.equipment.service_stops[0 if e==service else 1]]
		g._position(e)
		e.working=true
	g.rules.surge=.5
	for tier in [2,0,1]:
		site.set_quality(tier)
		site.sync_local(g,.05)
		check(site.wisps.size()==2,"Each obscured cab gets one breath")
		check(site.spray[0][0].visible and site.spray[1][0].visible,"Steam survives surge on all presets")
		check(site.cases.size()==7,"Five stations, two local arrivals")
		check(site.plate.visible,"Shoulder still frozen during warning")
		for t in g.towers:
			if t.type!="condenser":continue
			var body:Node3D=site.cases[-t.id]
			check(body.has_node("Impeller") and body.has_node("Wheel"),"Collector gearing")
			check(body.has_node("Level")==bool(t.branch==0),"Backwash sight glass")
			if t.branch==0:check(is_equal_approx(body.get_node("Level").scale.y,.64),"Rinse indicator")
	boss.rinse=2.
	g.rules.surge=0.
	g.rules.thaw=true
	g.water=14
	site.sync_local(g,.11)
	check(not site.plate.visible and not site.wisps.back().visible,"Thaw clears shelf and rinse exposes cab")
	check(not site.open[0].visible and site.open[1].visible,"Ice remains on cold return")
	check(site.witness.visible and is_equal_approx(site.gauge.scale.y,.7),"Charge stolen at the gate")
	check(site.rooms.filter(func(part):return part.visible).size()==14,"Six windows out")
	site.sync_local(Book.make(),0.)
	check(site.plate.visible and site.cases.is_empty() and not site.witness.visible,"Restart clears fixtures")
	site.free()
	print("Thaw fittings: %d checks, %d failed"%[checked,failures])
	quit(int(failures>0))
