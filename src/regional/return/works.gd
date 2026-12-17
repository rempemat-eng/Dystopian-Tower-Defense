extends RefCounted
## One articulated fitting per live participant. Release on sale, unload
## or restart, including a level change which replaces the frame.
const Duty=preload("res://src/regional/return/duty.gd")
const Pose=preload("res://src/regional/line/freight_pose.gd")
var fixtures:={}
const Lock=preload("res://src/regional/return/lock_model.gd")
const Mill=preload("res://src/regional/return/mill_kit.gd")
var latch:={}
func reset():
	for frame in fixtures.values():frame.free()
	fixtures.clear()
	latch.clear()

# A visiting crew may work alongside the home crew and both cabs.
static func issue(job:String,level:int,branch:int)->Node3D:
	var stock:String=Duty.EXTRA.get(job,job)
	return Lock.model(stock,level,branch) if job in ["block","pinch"] else Mill.model(stock,level,branch)

func post_model(job:String)->Node3D:
	return issue(job,1,-1)

func post_yaw(map,foot:Vector2)->float:
	var near:=Vector2.INF
	for road in [map.road,map.lower,map.third]:
		for v in road:
			if foot.distance_squared_to(v)<foot.distance_squared_to(near):near=v
	return -foot.angle_to_point(near)

func sync(host,g,now:float,tier:int):
	var visible:={}
	for a in g.towers+g.enemies:
		if a.type not in ["block","sorter","pinch","carrier"]:continue
		var level:int=a.get("level",0)
		var id:int=-a.id if level else a.id
		if fixtures.has(id) and (fixtures[id].get_meta("revision")!=level or fixtures[id].get_meta("job")!=a.type):
			fixtures[id].free()
			fixtures.erase(id)
		if not fixtures.has(id):
			var frame:Node3D=issue(a.type,maxi(1,level),a.get("branch",-1))
			frame.set_meta("revision",level)
			frame.set_meta("job",a.type)
			host.add_child(frame)
			fixtures[id]=frame
			if level:frame.rotation.y=post_yaw(g.map,Vector2(a.x,a.z))
		visible[id]=true
		var body:Node3D=fixtures[id]
		if not level:preload("res://src/haul_trim.gd").ride(body,a,now,g.map.id)
		if level:preload("res://src/shift_hands.gd").attend(body,a.type,a.level,a.branch,a,now)
		var impact:=.0
		if level:body.position=Vector3(a.x,.02,a.z)
		else:impact=Pose.seat(body,a,now,.012)
		var swing:=0.
		if level:
			var age:float=1./a.rate-maxf(0.,a.cooldown)
			swing=smoothstep(0.,.08,age)*(1.-smoothstep(.08,.47,age))
		if a.type in ["block","pinch"]:
			var bed=body.get_node("Bed")
			bed.finish(tier,impact,0. if level else 1.-float(a.hp)/a.max_hp)
			if not level:bed.loose_plate(a.distance)
			for j in bed.joints:
				match j.kind:
					"wheel":j.swing(Basis(Vector3.BACK,a.distance/(bed.transform.basis.x.length()*j.radius)))
					"sled":j.position=Vector3(.15*swing,0,0)
					"spool":j.swing(Basis(Vector3.BACK,swing*.9))
					"weight":j.position=Vector3(0,.14*swing,0.)
					"needle":j.swing(Basis(Vector3.BACK,-swing*1.2))
		elif level:
			for key in ["Drum","Second","Hoist"]:
				if body.has_node(key):body.get_node(key).rotation.z=swing*(.69 if key=="Hoist" else -2.1)
		else:
			if not a.rolls and not latch.has(id):latch[id]=now
			for node in body.get_children():
				if node.has_meta("wheel"):node.rotation.z=-a.distance/node.get_meta("wheel")
				if not node.has_meta("seat"):continue
				var fall:=smoothstep(0.,.29,now-latch.get(id,now))
				node.visible=fall<1.
				node.position=node.get_meta("seat")+Vector3(-.6*fall,.22*sin(fall*PI)-.4*fall,0.)
				node.rotation.z=fall*1.37
	for id in fixtures.keys():
		if visible.has(id):continue
		fixtures[id].free()
		fixtures.erase(id)
		latch.erase(id)
