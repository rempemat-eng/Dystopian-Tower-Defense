extends SceneTree
## godot --headless -s test/board/regulars_test.gd
## Exercise each modified work rig in motion, independent of the proof
## photographer. A pose must never slip back to a stock cached surface.
const Kit:=preload("res://src/regulars.gd")
const Rigs:=preload("res://src/rigs.gd")
var fleet:=Rigs.Fleet.new()
var exchange:=Rigs.Exchange.new()
var quarry:=Rigs.Kiln.new()
var coast:=Rigs.Final.new(exchange)
var cache:={}

func spawn(key:String)->Node3D:
	if key=="tipper":return quarry.tipper()
	if key=="flatbed":return exchange.flatbed()
	if key=="tender":return coast.make("tender")
	if key=="buggy":
		var truck:=Rigs.Buggy.new()
		truck.setup(cache)
		return truck
	return fleet.make(key)

var checks:=0
var failed:=0

func check(ok:bool,where:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(where)

func fingerprint(mesh:Mesh)->int:
	var data:=mesh.surface_get_arrays(0)
	return hash([data[Mesh.ARRAY_VERTEX],data[Mesh.ARRAY_COLOR],data[Mesh.ARRAY_INDEX]])

func _initialize():
	quit(1)
	var count:=0
	for key:String in Kit.ENTRIES:
		var shapes:=[]
		var donor:=spawn(key)
		var original:Mesh=donor.get_node("Paint").mesh
		var before:=fingerprint(original)
		var old_vertices:=original.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size() as int
		for job in 3:
			count+=1
			var model:=spawn(key)
			var body:MeshInstance3D=model.get_node("Paint")
			var title:String=Kit.ENTRIES[key][2][job]
			var parts:=model.find_children("*","MeshInstance3D",true,false)
			var live:=Kit.fit(key,job,model)
			var total:=model.find_children("*","MeshInstance3D",true,false)
			var extra:=int(key in ["bike","hauler","scrapper","tender"])
			check(parts.size()+extra==total.size(),title+" only a split steering axle can add a draw")
			check(model.get_meta("docket")==job and not donor.has_meta("docket"),title+" never dresses the wrong donor")
			var peer:=spawn(key)
			var parked:=Kit.fit(key,job,peer)
			check(peer.get_node("Paint").mesh==body.mesh,title+" shared geometry")
			if key not in ["kite","crawler"]:
				check(parked.front!=live.front and parked.front.mesh==live.front.mesh,title+" independent front pivot")
				var parked_pose:=parked.front.transform
				live.advance(.6,.12,.9)
				var first:=live.front.transform
				check(live.front.rotation.y>.12 and absf(live.front.position.y-live.center.y)>.003,title+" steers and springs")
				live.advance(.6,.12,.9)
				check(first.is_equal_approx(live.front.transform) and parked.front.transform==parked_pose,title+" pause never moves a parked neighbour")
				live.advance(.71,-.12,2.7)
				check(live.front.rotation.y<-.12,title+" opposite lock")
			else:check(live==null,title+" has no road wheels")
			peer.free()
			check(body.mesh.get_surface_count()==1,title+" shared paint")
			check(fingerprint(original)==before,title+" changed a cached donor")
			var data:=body.mesh.surface_get_arrays(0)
			var digest:=hash(data[Mesh.ARRAY_VERTEX])
			check(not digest in shapes,title+" lacks distinct geometry")
			shapes.append(digest)
			var vc:int=data[Mesh.ARRAY_VERTEX].size()
			# The wheel donor has three open-centre spares plus its winch.
			var extra_cap:=5750 if key=="flatbed" and job==1 else 5000
			check(vc>old_vertices and vc<old_vertices+extra_cap,title+" additions "+str(vc-old_vertices))
			var box:=body.mesh.get_aabb()
			check(box.is_finite() and box.position.y>-.05 and box.end.y<1.22,title+" vertical clearance "+str(box))
			check(box.position.x> -1.081 and box.end.x<1.106,title+" overhang "+str(box))
			if model is Rigs.Fleet.Drive:
				var issued:=model as Rigs.Fleet.Drive
				for step in Rigs.Fleet.STEPS:
					issued.advance(step*TAU/Rigs.Fleet.STEPS*issued.radius,step*TAU/Rigs.Fleet.STEPS/12.9)
					# Indexed boring-head poses can have different vertex counts.
					# Compare the added tail against that pose's actual donor.
					var original_pose:Mesh=donor.frames[step]
					var first:int=original_pose.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size()
					var points:PackedVector3Array=issued.paint.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
					check(issued.pose==step and points.slice(first)==data[Mesh.ARRAY_VERTEX].slice(old_vertices),title+" lost its kit on pose "+str(step))
			elif key=="buggy":
				check(_flag_clear(body.mesh),title+" tailboard opens clear of cargo, crew and rails")
				model.advance(1.,.7,.1)
				check(model.brake.visible and model.brake.rotation.z>-.1,title+" tailboard")
			elif key=="flatbed":
				model.advance(2.,true,.4,.5)
				check(model.ramp.rotation.z>.6 and model.beacon.visible,title+" load slide")
			elif key=="tipper":
				model.advance(1.,.6)
				check(model.bed.rotation.z>.1 and model.gate.rotation.z<0,title+" chalk gate")
			elif key=="tender":
				model.advance({"afloat":true},1.,.5)
				check(model.floats[0].position.z>.6 and model.running.position.y>.16,title+" pontoons")
			print(title," +",vc-old_vertices," vertices")
			model.free()
		donor.free()
	var wrong:=spawn("hauler")
	var untouched:Mesh=wrong.paint.mesh
	for kind:String in Kit.ENTRIES:
		if kind=="hauler":continue
		check(not Kit.fit(kind,0,wrong) and wrong.paint.mesh==untouched,"A Bowser may not borrow "+kind)
	for index in [-1,3]:
		check(not Kit.fit("hauler",index,wrong) and wrong.paint.mesh==untouched,"Reject invalid kit index")
	wrong.free()
	check(count==27,"All 27 issued")
	_jam_limits()
	print("Regular vehicles: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)

# From the actual lengths in each dispatch. Measure every visible mesh at
# road speed and while braking, including steering, guards, retracted ramps
# and a raised load. The static centre gap is the simulation's own rule.
const Surveyor:=preload("res://src/surveyor.gd")
func _sweep(machine:Node3D,pose:Transform3D)->Vector2:
	var reach:=Vector2.ZERO
	if not machine.visible:return reach
	var link:=pose*machine.transform
	if machine is MeshInstance3D:
		var vertices:PackedVector3Array=machine.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for point in link*vertices:
			reach.x=maxf(reach.x,point.x)
			reach.y=maxf(reach.y,-point.x)
	for part:Node3D in machine.get_children():reach=reach.max(_sweep(part,link))
	return reach

func _jam_limits():
	var specs:={}
	for stop in Rigs.Map.MAPS.size():
		for spec in Rigs.Map.new(stop).convoy.values():
			if Kit.ENTRIES.has(spec.type):specs[spec.type]=spec
	var envelopes:=[]
	for key:String in Kit.ENTRIES:
		for job in 3:
			var title:String=Kit.ENTRIES[key][2][job]
			var vehicle:=spawn(key)
			var steer:=Kit.fit(key,job,vehicle)
			var closed:=Vector2.ZERO
			for state in 2:
				var distance:=1.63+state*.5
				match key:
					"buggy":vehicle.advance(distance,.77 if state else .0,.0)
					"flatbed":vehicle.advance(distance,false,.5,.5)
					"tipper":vehicle.advance(distance,.48)
					"tender":vehicle.advance({"afloat":false},distance,.45)
					_:vehicle.advance(distance,.25)
				if steer:
					steer.advance(distance,.14 if state else -.14,1.61*state)
					if steer.radius>0.:
						check(absf(angle_difference(steer.front.rotation.z,-distance/steer.radius))<.001,title+" front wheel speed")
					if steer.rear_radius>0.:
						check(absf(angle_difference(steer.rear.rotation.z,-distance/steer.rear_radius))<.001,title+" rear wheel speed")
				# Body kick at crawl is .021 rad, surge or shot impacts
				# are transient. The parent scale stays 1 along the road.
				for zoom:float in [1.,Surveyor.PLAY_ZOOM,Surveyor.MAX_ZOOM]:
					var orientation:=Basis.from_euler(Vector3(.034,0.,.021 if state else -.021))
					var size:=Vector3(1.,Rigs.Map.vehicle_height(zoom),1.+.05*Rigs.Map.fit_boost(zoom))
					var extents:=_sweep(vehicle,Transform3D(orientation.scaled_local(size),Vector3.ZERO))
					closed=closed.max(extents)
			envelopes.append({"spec":specs[key],"reach":closed,"name":title})
			vehicle.free()
	var least:=INF
	var pair:=""
	for rear in envelopes:
		for lead in envelopes:
			if (rear.spec.type=="kite")!=(lead.spec.type=="kite"):continue
			var free:=Rigs.Game._gap(rear.spec,lead.spec)-float(rear.reach.x)-float(lead.reach.y)
			if free<least:
				least=free
				pair=rear.name+" behind "+lead.name
	check(least>.02,"Closest jam has safe travel clearance: %s (%.3f m)"%[pair,least])
	print("Smallest bumper gap in straight traffic: %.3f m, %s"%[least,pair])

# Sweep the full quarter-disc between horizontal and upright. Exclude
# the first 15 mm at the fixed hinge, where the pin seats in the bed.
func _flag_clear(body:Mesh)->bool:
	var points:PackedVector3Array=body.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	for point in points:
		var offset:=point-Kit.Shop.PACK
		if absf(offset.z)>.24 or offset.x<.015 or offset.y<-.012:continue
		if Vector2(offset.x,offset.y).length()<.241:return false
	return true
