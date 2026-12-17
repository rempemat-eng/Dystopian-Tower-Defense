extends SceneTree
## Export the actual deformed hierarchy from the cycle player. No stand-in
## capsules. Store the rigid surfaces only once per revision, then poses.
## bash test/survey/check.sh --fittings --azimuth [job ...]
## This extra pass samples the release pose every ten degrees. A reported
## frame is a bearing index, starting along +X and turning towards +Z.
## bash test/survey/check.sh --acquire
## The Q3 gallery starts each approach from rest. Use the live controller
## to test the first three simulation ticks and a settled tracking pose.
const BEARINGS:=36
const SHOTS:=4
const Bench=preload("res://test/frontier/line/cycle_review.gd")
const Hands=preload("res://src/shift_hands.gd")
func _initialize():call_deferred("run")
func acquire(frame,tick:int):
	var g=frame.game
	var post:Dictionary=frame.t
	if tick==0:
		g.map.BLOCKERS=[]
		g.line_contract=0
		post.priority="smart"
		post.dealt=0
		g._make_enemy(g.convoy["h"],100000)
	if tick%SHOTS==0:
		var aim:Vector2=Vector2.from_angle(TAU*floor(tick/float(SHOTS))/BEARINGS)*frame.square.length()
		g.enemies[0].x=aim.x
		g.enemies[0].z=aim.y
		post.erase("chairs")
		for i in post.hands:frame.body.heads[i].rotation.y=-TAU*i/post.hands-.236
	for step in (60 if tick%SHOTS==3 else 1):
		g._shoot(post)
		frame.body.act(post,g.TICK,(tick+step)*g.TICK)
	for chair in post.chairs:
		if chair.lock!=g.enemies[0].id:push_error("Full gallery missed the incoming Bowser")

func run():
	var args:=OS.get_cmdline_user_args()
	var live:="--acquire" in args
	if live:args.remove_at(args.find("--acquire"))
	var around:="--azimuth" in args
	if around:args.remove_at(args.find("--azimuth"))
	var stream:=FileAccess.open(args[0],FileAccess.WRITE)
	# Preserve retired fixtures and exercise all commissioned crews too.
	var jobs:=Bench.R.WATCH.keys()
	for entry in Bench.R.Dispatch.ISSUE:
		if entry not in jobs:jobs.append(entry)
	for key in jobs:
		if args.size()>1 and not key in args:continue
		for model in [[-1,1],[0,2],[1,2],[0,3],[1,3]]:
			if live and (key!="nest" or model!=[0,3]):continue
			var option:int=model[0]
			var frame:=Bench.Stand.new()
			root.add_child(frame)
			frame.arrange(key,option,model[1])
			# The highest stage on this carriage includes earlier stock.
			frame.t.stage=[0,3,5,6][model[1]]
			frame.advance(0)
			var parts:=[]
			var people:=[]
			for p in frame.body.find_children("*","Node3D",true,false):
				if p is Hands and p.worker:people.append(p.worker)
			for mesh:MeshInstance3D in frame.body.find_children("*","MeshInstance3D",true,false):
				if mesh.mesh==null or mesh.name in ["Shadow","Contact","Underside","Flash"]:continue
				# The flash cone begins over the bore, just like the other muzzle flashes.
				if key=="ferry_hand" and mesh==frame.body.flash:continue
				var owner:=0
				for index in people.size():
					if people[index].is_ancestor_of(mesh):owner=index+1
				var label:=str(mesh.get_meta("component",mesh.name))
				var held:=label.begins_with("Carry_") or label in ["Lever","CrankStand"]
				parts.append([mesh,owner,held])
			stream.store_pascal_string(key+"/"+str(option)+"/"+str(model[1]))
			stream.store_32(parts.size())
			var length:=BEARINGS if around else Bench.STRIKE+ceili(frame.period*Bench.RATE)+12
			if live:length=BEARINGS*SHOTS
			stream.store_32(length)
			for part in parts:
				var node:MeshInstance3D=part[0]
				stream.store_pascal_string(str(node.get_meta("component",node.name)))
				stream.store_32(-part[1] if part[2] else part[1])
				var raw:PackedVector3Array=node.mesh.get_faces()
				stream.store_32(raw.size()/3)
				stream.store_buffer(raw.to_byte_array())
			for tick in length:
				if live:acquire(frame,tick)
				elif around:
					var along:=Vector2.from_angle(TAU*tick/BEARINGS)
					frame.square=along*frame.square.length()
					# Each gunner tracks an actual target, unlike the
					# central swivel which uses the middle of the lane.
					if key=="nest":
						for i in frame.targets.size():
							var p:=frame.square+along.orthogonal()*(i-(frame.targets.size()-1)*.5)*.542
							frame.targets[i].position=Vector3(p.x,0.,p.y)
					frame.advance(Bench.STRIKE)
				elif tick:frame.advance(tick)
				var base:Transform3D=frame.body.global_transform.affine_inverse()
				for part in parts:
					var node:MeshInstance3D=part[0]
					stream.store_32(int(node.is_visible_in_tree()))
					var t:Transform3D=base*node.global_transform
					stream.store_buffer(PackedVector3Array([t.basis.x,t.basis.y,t.basis.z,t.origin]).to_byte_array())
			frame.free()
	stream.store_32(0)
	stream.close()
	quit()
