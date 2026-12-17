extends SceneTree
## bash test/survey/check.sh --all-stages [job ...]
## The campaign's own release, recoil and operator controllers. A stationary
## truck (wing/rider where required) is the only synthetic actor. Pose indices
## in a failure line are local to the named crew and stage.
const Rigs=preload("res://src/rigs.gd")
const Game=Rigs.Game
const Hands=preload("res://src/shift_hands.gd")
const Posts=preload("res://src/regional/line/posts.gd")
const Portable=preload("res://src/regional/line/portable.gd")
const Active=preload("res://src/regional/line/book.gd").ISSUE
const ANGLES=72
const STEPS=[[1,-1],[2,-1],[3,-1],[4,0],[5,0],[6,0],[4,1],[5,1],[6,1]]
var stream:FileAccess
var rigs:=Rigs.new()
var yard:=Node3D.new()
var support:=Posts.new()
var g:Game
var t:Dictionary
var body:Node3D
var western:bool
var label:String
var clock:=0.
var crew:=[]
var probes:=[]
var first:=[]
var moved:=[]
var released:=false
var errors:=0
var snapshots:=0

func _initialize():call_deferred("run")

func require(ok:bool,why:String):
	if ok:return
	if errors<16:push_error(label+" "+why)
	errors+=1

func run():
	var args:=OS.get_cmdline_user_args()
	stream=FileAccess.open(args[0],FileAccess.WRITE)
	root.add_child(rigs)
	root.add_child(yard)
	var total:=0
	for job in Active:
		if args.size()>1 and not job in args:continue
		for spec in STEPS:
			exercise(job,spec[0],spec[1])
			total+=1
		print("Stages ",job,"  ",total," fittings  ",snapshots," poses")
	stream.store_32(0)
	stream.close()
	require(total==9*(args.size()-1 if args.size()>1 else Active.size()),"missing crew")
	print("Regional Line motion: %d posts, %d samples, %d failed"%[total,snapshots,errors])
	quit(int(errors!=0))

func prepare(job:String,stage:int,branch:int):
	g=Game.new()
	g.line_contract=0
	var roles:=["repeater","mortar","comb","winch"]
	if job not in roles:roles.append(job)
	require(Portable.apply(g,roles),"commission")
	g.map.BLOCKERS=[]
	g.towers.clear()
	g._place(Vector2.ZERO,job)
	t=g.towers[0]
	t.merge(g.field_stats(job,stage,branch),true)
	g.Crews.prepare(g,t)
	if job in g.Siege.BASE:g.Siege.prepare(g,t)
	g.start_wave()
	label=job+"/"+g.stage_label(stage,branch)
	western=Game.TYPES.has(job)
	if job=="comb":
		t.strip={"x":0.,"z":1.6,"angle":0.,"width":.75,"distance":5.,"height":0.,"grade":0,"segment":0}
		t.deploy=1.
	if western:
		rigs._tower(g,t,0.,0.,true)
		body=rigs.instances[-t.id].head.get_parent()
	else:
		support.sync(yard,g,0.,2)
		body=yard.get_child(0)
	if job not in g.Siege.BASE:
		require(body.get_meta("fittings",[]).is_empty()==(stage==1),"field kit on the wrong rank")
	# Upper-line rigs mount their own hoist, carriage and loading tray.
	# The surface pass below verifies the paid kit on every post.
	clock=0.
	released=false

func record_meshes()->Array:
	crew.clear()
	probes.clear()
	first.clear()
	moved.clear()
	for h in body.find_children("*","Node3D",true,false):
		if not h is Hands:continue
		if h.worker:crew.append(h)
		if h.trigger:probes.append(h.trigger)
		if h.coat:probes.append(h.coat)
	var expected:=0 if t.type in Hands.AUTOMATIC else 1
	if t.type=="nest":expected=t.hands+int(t.branch==1)
	if t.type=="ferry_hand" and t.branch==1:expected=2
	require(crew.size()==expected and probes.size()==maxi(expected,1),"operator / automatic trigger count")
	for node in probes:
		first.append(node.transform)
		moved.append(false)
	var parts:=[]
	for mesh:MeshInstance3D in body.find_children("*","MeshInstance3D",true,false):
		if not mesh.mesh or mesh.name in ["Flash","Shadow","Underside","Contact"]:continue
		var part:=str(mesh.get_meta("component",mesh.name))
		# The flash cone begins over the bore, just like the other muzzle flashes.
		if t.type=="ferry_hand" and mesh==body.flash:continue
		var owner:=0
		for i in crew.size():
			if crew[i].worker.is_ancestor_of(mesh):
				owner=i+1
				if part.begins_with("Carry_") or part in ["Lever","CrankStand"]:owner=-owner
				break
		parts.append([mesh,part,owner])
	stream.store_pascal_string(label)
	stream.store_32(parts.size())
	var at:=stream.get_position()
	stream.store_32(0)
	for part in parts:
		stream.store_pascal_string(part[1])
		stream.store_32(part[2])
		var raw:PackedVector3Array=part[0].mesh.get_faces()
		stream.store_32(raw.size()/3)
		stream.store_buffer(raw.to_byte_array())
	return [parts,at]

func sample(parts:Array):
	var base:=body.global_transform.affine_inverse()
	for p in parts:
		var node:MeshInstance3D=p[0]
		stream.store_32(int(node.is_visible_in_tree()))
		var tr:Transform3D=base*node.global_transform
		require(tr.is_finite(),"nonfinite pose "+str(p[1]))
		stream.store_buffer(PackedVector3Array([tr.basis.x,tr.basis.y,tr.basis.z,tr.origin]).to_byte_array())
	snapshots+=1
	for i in probes.size():
		# A breathing loop alone must never qualify as a working stroke.
		var rest:Transform3D=first[i]
		var pose:Transform3D=probes[i].transform
		if rest.origin.distance_to(pose.origin)>.018 or rest.basis.x.distance_to(pose.basis.x)>.09:
			moved[i]=true
	for hand in crew:
		for arm in hand.wrists:
			var end:Vector3=arm[2].global_transform*Vector3.RIGHT
			require(end.distance_to(arm[3].global_position)<.0001,"glove left cuff")
			if arm[5]:require((arm[5].global_transform*Vector3.RIGHT).distance_to(end)<.0001,"free lever")

func sync():
	for event in g.events:
		if event.kind in ["shot","act"] and event.get("tower_id")==t.id:
			released=true
			require(is_finite(event.tx+event.tz) and event.target_id>0,"invalid release target")
		if western:rigs.animate(event,clock)
	g.events.clear()
	if western:
		rigs._tower(g,t,clock,g.TICK,true)
		rigs._shots.clear()
		rigs._callbacks.clear()
		rigs._echoes.clear()
	else:support.sync(yard,g,clock,2)
	clock+=g.TICK

func target(angle:float,reach:=2.25)->Dictionary:
	var code:String={"flak":"k","capstan":"b","grit":"b","pitch":"b"}.get(t.type,"h")
	var e:=g._make_enemy(Game.CONVOY[code],100000)
	var radius:=minf(reach,t.range*.94)
	e.x=radius*cos(angle)
	e.z=radius*sin(angle)
	e.velocity=0.
	e.height=0.
	e.distance=5.
	if t.type=="comb":
		e.x=t.strip.x
		e.z=t.strip.z
		e.prior=4.95
	return e

func fire():
	if t.type=="comb":g.Crews.strip(g,t)
	else:g._shoot(t)

func exercise(job:String,stage:int,branch:int):
	prepare(job,stage,branch)
	var data:=record_meshes()
	var start:=snapshots
	var parts:Array=data[0]
	sample(parts)
	for _i in 6:
		fire()
		sync()
	sample(parts)
	require(not released,"fires at rest")
	if job in Hands.AUTOMATIC:
		require(first[0].is_equal_approx(probes[0].transform),"trigger moves at rest")
	moved.fill(false)
	# Force a full transit to the far berth before the first load.
	target(-1.04-t.yaw if job=="ferry_hand" else 1.04)
	var remaining:=120
	while not released and remaining>0:
		fire()
		sync()
		sample(parts)
		remaining-=1
	require(released,"no release")
	if job=="ferry_hand":
		# Empty each bank immediately after the shot. Sample both directions,
		# including partial recoil and the reload inside the moving cradle.
		for angle in [1.04,-1.04]:
			g.enemies.clear()
			target(angle-t.yaw)
			released=false
			var loading:=false
			for tick in 130:
				fire()
				g._effects_step()
				sync()
				sample(parts)
				if t.haul>0.:
					loading=loading or t.cooldown>0.
					require(not released and not body.flash.visible,"fired in transit")
					for streak in body.pellets:require(not streak.visible,"pellets in transit")
				if released:break
			require(loading and released,"failed reload crossing")
	var delay:int=ceili(maxf(1./t.rate,t.cooldown)/g.TICK)+16
	if job=="nest":delay+=ceili(.084*(t.hands-1)/g.TICK)
	for i in delay:
		# Retire the vehicle after the last seat has fired. A fresh
		# attack must not hide the end of the first reload.
		if job=="nest":
			if t.chairs.back().fired>0:g.enemies.clear()
			fire()
		elif job in g.Siege.BASE:
			g.enemies.clear()
			fire()
		elif job=="comb":
			g.enemies.clear()
			g.Crews.strip(g,t)
		else:
			t.cooldown=maxf(0.,t.cooldown-g.TICK)
			if job=="winch":g.Crews.line(g,t)
		g._effects_step()
		sync()
		sample(parts)
	require(not moved.has(false),"inert operator or trigger")
	if job=="ball":
		# Aim at the front bumper of the last truck in reach. The chain
		# must stay connected to the head throughout the longest stroke.
		target(0.,t.range).angle=0.
		g.enemies.back().x=t.range-.001
		released=false
		for tick in 60:
			fire()
			sync()
			sample(parts)
			var nearest:=INF
			for link in body.links:
				if link.visible:nearest=minf(nearest,link.position.length())
			require(nearest<.057,"last chain link left the pulley")
			if released:break
		require(released and is_equal_approx(t.throw,t.range+.13),"missed outer bumper")
	if job=="nest":
		for hand in t.chairs:
			require(hand.fired>0 and hand.pulse<=.0001,"seat did not complete a burst")
	if job in Hands.AUTOMATIC:
		require(first[0].is_equal_approx(probes[0].transform),"trigger did not reset")
	var sweep:=snapshots-start
	# Release at every bearing for all swivels. Fixed control stations
	# never slew in service. The gallery takes each target from rest.
	if (western and job not in ["comb","winch"]) or job in ["nest","blade","bore"]:
		# For a point-blank cut, the chain and the slide retract closer
		# to the service tank. Exercise both ends of that travel.
		var bearings:=ANGLES/2 if job=="nest" else ANGLES
		for i in bearings*(2 if job=="blade" else 1):
			g.enemies.clear()
			g.pending.clear()
			t.lock=-1
			t.cooldown=0.
			t.erase("chairs")
			if job=="nest":
				for k in t.hands:body.heads[k].rotation.y=-TAU*k/t.hands-.236
			target(TAU*(i%bearings)/bearings,1.45 if i>=bearings else 2.25)
			released=false
			for _j in (60 if job=="blade" else 1):
				fire()
				sync()
				if released:break
			require(released,"failed on bearing "+str(360*(i%bearings)/bearings))
			sample(parts)
			if job=="nest":
				for _j in 2:
					fire()
					sync()
					sample(parts)
				# Check the guns once all other seats have acquired, too.
				for _j in 28:
					fire()
					sync()
				sample(parts)
				for hand in t.chairs:
					require(hand.fired>0,"missing gunner on bearing "+str(i))
	var last:=stream.get_position()
	stream.seek(data[1])
	stream.store_32(snapshots-start)
	stream.seek(last)
	print("POSE ",label," cycle ",sweep," sweep ",snapshots-start-sweep)
	if western:
		rigs.instances[-t.id].free()
		rigs.instances.clear()
	else:support.reset(g)
