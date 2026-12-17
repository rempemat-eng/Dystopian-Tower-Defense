extends SceneTree
## Run in a field.py mount. The two gates are real approaches and the
## curtain state advances on the game's own 60 Hz mechanical clock.
const Gate=preload("res://test/season/gate.gd")
const Road=preload("res://src/road_crews.gd")
var failures:={}
var count:=0

func expect(ok:bool,why:String):
	count+=1
	if not ok and not failures.has(why):
		failures[why]=true
		push_error(why)

func mechanism(site,g):
	# Follow a real parked lorry on both roads. A rear panel may overhang
	# a bumper in X but its track must pass to the outside of the next cab.
	for lane in 2:
		var truck:Dictionary=g.convoy.q.duplicate()
		truck.merge({"id":299+lane,"age":0.,"grade":lane,"segment":0,"height":0.,
			"tow":-1,"hook":-1,"burrowed":false,"delay":0.,
			"distance":g.map.distances.back()-g.rules.APPROACH+.02})
		g.enemies.clear()
		g.enemies.append(truck)
		g._position(truck)
		var extended:=false
		for j in 344:
			truck.age+=g.TICK
			if lane==1 and j==90:
				expect(Road.displace(g,truck,.27),"Shunt from loading bay")
			g.rules.step(g)
			site.sync_local(g,truck.age)
			if lane==1 and j==90:expect(not truck.parking and not g.rules.curtains,"Shunt leaves a blocking plane")
			var rig=site.fleet[truck.id]
			var boxes:=[]
			for leaf in rig.wings:
				boxes.append((rig.lift.transform*leaf.transform)*leaf.get_aabb())
			for i in 2:
				var door:AABB=boxes[i]
				expect(not door.intersects(boxes[i+1]),"Stacked leaves intersect")
				expect(door.end.x>boxes[i+1].position.x,"Open gap in screen")
			var front:AABB=boxes[2]
			if front.end.x>.384:
				expect(front.position.y>.969,"Front leaf enters cab roof")
			var rear:AABB=boxes[0]
			expect(rear.end.z<-.52,"Outside guide enters following cab track")
			expect(rig.lift.position.y-.163<.92,"Lift rods leave their sleeves")
			if truck.screen>=.66:
				extended=true
				expect(absf(rear.position.x+1.62)<.024 and absf(front.end.x-.86)<.024,"Leaves miss blocking interval")
				var out:Vector3=rig.basis*rig.lift.position
				expect(Vector2.from_angle(truck.angle).orthogonal().dot(Vector2(out.x,out.z))<-.38,"Curtain faces the wrong lane")
		expect(extended and is_zero_approx(truck.screen),"Park and stow")
		g.rules.remove(g,truck)
	g.enemies.clear()
	site.sync_local(g,6.)
	expect(site.fleet.is_empty(),"Orphaned lorry")

func check():
	var g=Gate.issue("draw")
	var site=Gate._file("draw","scenery").new(g.map)
	root.add_child(site)
	site.fixed_surface.hide()
	site.sync_local(g,0.)
	for part in site.racks+site.fans+site.ripples+site.alarms+[site.drum,site.cage]:
		expect(not site.fixed_surface.is_ancestor_of(part),"Moving clinic part in static capture")
	for frame in 841:
		site.advance(frame/60.)
		var load_box:AABB=site.cage.transform*site.cage.get_aabb()
		expect(load_box.position.y>.064 and load_box.end.y<1.36,"Cage intersects platform or drum")
		for lead in site.hoist_lines:
			expect(is_equal_approx(lead.scale.y+site.cage.position.y,lead.position.y),"Hoist lead unseated")
	g.water=11
	site.sync_local(g,14.)
	site.advance(14.04)
	expect(site.racks.filter(func(box):return box.is_visible_in_tree()).size()==11 and site.alarms[0].is_visible_in_tree(),"Medicine count and gate receipt")
	mechanism(site,g)
	site.free()
	print("First draw visual checks ",count,", faults ",failures.size())
	quit(0 if failures.is_empty() else 1)

func _initialize():call_deferred("check")
