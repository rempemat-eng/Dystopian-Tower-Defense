extends "res://test/frontier/line/crew_reel.gd"
## godot --headless -s test/survey/gallery.gd [-- --stress]
## Real crew, controller, barrel transforms and occluder triangles. Sweep one
## lane, an oblique crossing and a mixed air/ground engagement at every tier.
const Posts=preload("res://src/regional/line/posts.gd")
const Rank=preload("res://src/regional/line/nest_aim.gd")
const STEPS=[[1,-1],[2,-1],[3,-1],[4,0],[5,0],[6,0],[4,1],[5,1],[6,1]]
var shots:=0
var flashes:=0
var errors:=0
var tests:=0
var failures:={}
var tally:={}
var label:=""
var solids:=[]
var cache:={}



func check(ok:bool,note:String):
	tests+=1
	if ok:return
	errors+=1
	tally[note]=tally.get(note,0)+1
	var key:=label.get_slice(" ",0)+" "+note
	if failures.has(key):return
	failures[key]=1
	if failures.size()<=22:printerr(label," ",note)

func meshes(body):
	solids.clear()
	for mesh:MeshInstance3D in body.find_children("*","MeshInstance3D",true,false):
		if not mesh.mesh or mesh.name in ["Flash","Contact","Shadow"]:continue
		var owner:=-1
		for i in body.heads.size():
			if body.heads[i].is_ancestor_of(mesh):owner=i
		var key:int=mesh.mesh.get_instance_id()
		if not cache.has(key):
			var hull:=TriangleMesh.new()
			var triangles:=mesh.mesh.get_faces()
			if triangles.is_empty():continue
			hull.create_from_faces(triangles)
			cache[key]=hull
		solids.append([mesh,owner,cache[key]])

# Check the real planks, not just the seat formula. A level deck belongs
# below the top of the bags, wholly inside their inner faces. The four
# sleepers must meet the lower platform, the trimmers and the track.
func foundations(body):
	var walk:MeshInstance3D=body.rail.get_child(0)
	var yard:MeshInstance3D
	for part in solids:
		if str(part[0].get_meta("component","")).begins_with("nestYard"):
			yard=part[0]
	check(yard!=null,"missing fixed support frame")
	if not yard:return
	var ring:=0.
	for vertex in walk.mesh.get_faces():
		ring=maxf(ring,Vector2(vertex.x,vertex.z).length())
	check(ring<.641 and body.rail.position.y<.963,"firing step outside the parapet")
	check(body.rail.basis.y.is_equal_approx(Vector3.UP),"sloped firing step")
	var hull:TriangleMesh=cache[yard.mesh.get_instance_id()]
	for x:float in [-.332,.332]:
		for z:float in [-.332,.332]:
			for level:float in [.708,.822,.858,Rank.WALK-.062]:
				var point:=Vector3(x,level,z)
				check(not hull.intersect_segment(point+Vector3.UP*.015,point-Vector3.UP*.015).is_empty(),"unseated bearing at "+str(level))
	for i in body.heads.size():
		var seat:Vector3=body.rail.to_local(body.heads[i].global_position)
		check(absf(seat.y)<.001 and absf(seat.x)>.11,"station missing its stagger")
		for j in i:
			check(body.heads[i].position.distance_to(body.heads[j].position)>.488,"crowded station")
	var board:TriangleMesh=cache[walk.mesh.get_instance_id()]
	for i in body.people.size():
		for f:float in [-1.,1.]:
			var boot:Vector3=walk.to_local(body.people[i].worker.to_global(Vector3(f*.054,0.,f*.092)))
			check(not board.intersect_segment(boot+Vector3.UP*.007,boot-Vector3.UP*.007).is_empty(),"boot above unsupported edge")

func trace(body,channel:int,point:Vector3,id:int,event:Dictionary):
	var i:int=body.station(channel)
	var barrel:Transform3D=body.tools[i].global_transform
	var span:float=body.flashes[i].position.x+.004
	var muzzle:=barrel*(Vector3.RIGHT*span)
	var axis:=barrel.basis.x.normalized()
	var line:=muzzle.direction_to(point)
	check(axis.dot(line)>.999999,"barrel missed mark")
	if event:
		check(event.seat==channel and event.target_id==id,"wrong launch")
		var launch:Vector3=body.muzzle(event)
		check(launch.distance_to(muzzle)<.0001,"tracer left a different muzzle")
	for bit in solids:
		if bit[1]==i:continue
		var mesh:MeshInstance3D=bit[0]
		if not mesh.is_visible_in_tree():continue
		var inv:=mesh.global_transform.affine_inverse()
		# Include the shroud and front sight in the clearance segment.
		var a:=inv*(barrel*(Vector3.RIGHT*.271))
		var b:=inv*point
		if mesh.get_aabb().intersects_segment(a,b)==null:continue
		var hull:TriangleMesh=bit[2]
		if not hull.intersect_segment(a,b).is_empty():
			check(false,"seat %d through %s #%d"%[i,mesh.get_meta("component",mesh.name),bit[1]])
	for grip in body.people[i].wrists:
		var local:Vector3=barrel.affine_inverse()*grip[3].global_position
		var handle:=Vector3(.125,-.078,0.) if grip[7]>0. else Vector3(.276,-.081,0.)
		check(local.distance_to(handle)<.0001,"hand off gun")

func _run():
	var host:=Node3D.new()
	root.add_child(host)
	for step in STEPS:
		var g:=Game.new()
		g.line_contract=0
		g.map.BLOCKERS=[]
		check(Portable.apply(g,["repeater","comb","mortar","nest"]),"commission")
		g.towers.clear()
		g._place(Vector2.ZERO,"nest")
		var t:Dictionary=g.towers.back()
		t.merge(g.field_stats("nest",step[0],step[1]),true)
		g.Crews.prepare(g,t)
		g.start_wave()
		var support:=Posts.new()
		support.sync(host,g,0.,2)
		var body=support.live[t.id]
		meshes(body)
		label=g.stage_label(step[0],step[1])
		foundations(body)
		var clock:=0.
		for pattern in range(4):
			var count:int=1 if pattern==0 else t.hands
			if pattern==3 and t.hands!=5:continue
			for angle in 12:
				var yaw:=angle*TAU/12.+.083
				label="%s set %d heading %d"%[g.stage_label(step[0],step[1]),pattern,angle]
				g.enemies.clear()
				t.erase("chairs")
				var targets:={}
				for i in count:
					var air:=pattern==3 and i==count-1
					var e:=g._make_enemy(g.convoy["k" if air else "h"],100000+i)
					e.height=0.
					e.flight=1.
					e.distance=8.+i
					targets[e.id]=e
				var released:={}
				var first:={}
				var second:={}
				for tick in 32:
					for i in count:
						var e:Dictionary=g.enemies[i]
						var p:=Vector2(2.05 if pattern==0 else 2.41,(i-.5*(count-1))*1.23+.021*tick)
						if pattern==2 and i%2:p=p.rotated(PI-.22)
						if pattern==3:p=Vector2.from_angle(i*TAU/5.)*3.4
						p=p.rotated(yaw)
						e.x=p.x
						e.z=p.y
					g.events.clear()
					g._shoot(t)
					clock+=g.TICK
					support.sync(host,g,clock,2)
					var events:={}
					for event in g.events:
						if event.kind!="shot":continue
						var cab:Dictionary=targets[event.target_id]
						var goal:=Vector3(cab.x,.32+.30*Game.RoadMap.vehicle_height(),cab.z)
						if g.airborne(cab):goal.y=Game.RoadMap.glider_height(cab.flight)+.51*Game.RoadMap.vehicle_height()
						released[event.seat]=[goal,cab.id]
						events[event.seat]=event
						first[event.seat]=cab.id
						shots+=1
					for i in t.hands:
						if not body.flashes[body.station(i)].visible:continue
						flashes+=1
						if t.chairs[i].pulse*t.rate<.84:second[i]=true
						trace(body,i,released[i][0],released[i][1],events.get(i,{}))
				check(first.size()==t.hands and second.size()==t.hands,"missing gunner or second pulse")
				var unique:={}
				for id in first.values():unique[id]=true
				check(unique.size()==count,"target split")
		support.reset(g)
		print("Gallery ",label.get_slice(" ",0),"  ",shots," shots  ",flashes," burst poses  ",errors," failures")
	for side in 2:reel(host,side)
	if "--stress" in OS.get_cmdline_user_args():
		for sample in [20,60]:reel(host,0,true,sample)
	host.free()
	if errors:print(tally)
	print("Traced %d shots at %d flash poses"%[shots,flashes])
	print("Nest lines: %d checks, %d failed"%[tests,errors])
	quit(int(errors>0))


# Match the recorded live exercise: same controller, moving targets,
# deployment and 20 Hz sampling. It includes a late group crossing the line.
func reel(host:Node3D,side:int,stress:=false,sample:=20):
	var take:Dictionary={"start":0} if stress else scout("nest",side)
	var g=prepare("nest",side)
	# Replace the close reel's first departure with the unmodified ninth
	# route dispatch, leaving one fully paid Q3 on the same crossing.
	if stress:
		g.phase="build"
		g.wave=9
		check(g.start_wave(),"start campaign wave 9")
	var post:Dictionary=g.towers[0]
	for tick in take.start:
		g.step(1./60.)
		g.events.clear()
	var support:=Posts.new()
	var clock:float=take.start/60.+2.
	support.sync(host,g,clock-1.,2)
	support.sync(host,g,clock,2)
	var body=support.live[post.id]
	meshes(body)
	var hits:=0
	var swept:=0.
	for frame in (sample*150 if stress else 80):
		if g.phase!="wave":break
		label="Live %s %d"%[g.stage_label(6,side),frame]
		var prior:float=body.traverse
		g.step(1./sample)
		g.events.clear()
		clock+=1./sample
		support.sync(host,g,clock,2)
		swept=maxf(swept,absf(angle_difference(prior,body.traverse)))
		for channel in post.hands:
			if not body.flashes[body.station(channel)].visible:continue
			var hand:Dictionary=post.chairs[channel]
			var mark:Vector3=body.transform*Rank.raised(hand.released,hand.air_release)
			trace(body,channel,mark,0,{})
			hits+=1
	check(hits>500 if stress else hits>10,"missing volley")
	check(swept<deg_to_rad(15.),"turntable snapped")
	print("Wave 9" if stress else "Reel "+str(side)," ",sample," Hz flash poses ",hits," max step ",rad_to_deg(swept))
	support.reset(g)
