extends RefCounted
## The four plant operators use their home animator on their own ground.
## A travelling crew takes the same castings, joints and shadow to a new site.
const Canal=preload("res://src/regional/canal/scenery.gd")
const Dock=preload("res://src/regional/dock/scenery.gd")
const Mill=preload("res://src/regional/mill/stock.gd")
const Thaw=preload("res://src/regional/thaw/stock.gd")
const Rigs=preload("res://src/rigs.gd")
const HOME:={"bore":"line","ball":"line","ferry_hand":"line","nest":"line","blade":"line","gang":"canal","bell":"mill","scale":"dock","condenser":"thaw"}
var returns=preload("res://src/regional/return/works.gd").new()
var relief=preload("res://src/regional/relief/works.gd").new()
var live:={}
var session:=-1
var prior:=0.
var map
var preview_job:=""

func reset(g):
	for post in live.values():
		if is_instance_valid(post):post.free()
	live.clear()
	returns.reset()
	relief.reset()
	session=g.get_instance_id()
	map=g.map
	prior=0.

# Retain the issue fitting until each payment. A model from the same
# carriage level can have a different purchase stage or a different fork.
static func _grade(post:Dictionary)->int:
	if post.type in ["ball","ferry_hand","bore"]:
		return 3*post.get("stage",[0,1,4,6][post.level])+post.branch
	return post.level

func _plant(job:String,level:int,branch:int,stage:=0)->Node3D:
	if stage==0:stage=[0,1,4,6][level]
	if job=="ball":return preload("res://src/regional/line/siege/ball.gd").new(branch if level>1 else -1,stage)
	if job=="bore":return preload("res://src/regional/line/siege/bore.gd").new(branch if level>1 else -1,stage)
	if job=="ferry_hand":return preload("res://src/regional/line/siege/ferry.gd").new(branch if level>1 else -1,stage)
	if job in ["blade","nest"]:return preload("res://src/regional/line/watch_model.gd").new(job,level,branch)
	if job=="bell":return Mill.station(level,branch)
	if job=="condenser":return Thaw.condenser(level,branch)
	var shadow:=Rigs._shadow_mesh()
	var key:=job+("1" if level==1 else "%d%d"%[level,branch])
	var post:Node3D
	if job=="gang":post=Canal.Assembly.new(key,shadow)
	else:post=Dock.Actor.new(key,shadow)
	shadow.free()
	return post

func post_model(job:String)->Node3D:
	preview_job=job
	if job in ["block","sorter"]:return returns.post_model(job)
	if not job in HOME:return relief.post_model(job)
	var post:=_plant(job,1,-1)
	if job in ["gang","scale"]:post.bed.contact.hide()
	return post

func post_yaw(ground,at:Vector2)->float:
	if preview_job=="ferry_hand":
		var yaw:=preload("res://src/regional/line/siege/duty.gd").alignment(ground,at)
		return yaw if is_finite(yaw) else 0.
	return 0. if preview_job in ["bell","condenser","scale"] else returns.post_yaw(ground,at)

func sync(host:Node3D,g,time:float,tier:int):
	if session!=g.get_instance_id():reset(g)
	var dt:=maxf(0.,time-prior)
	prior=time
	returns.sync(host,g,time,tier)
	relief.sync(host,g,time,tier)
	for id in live.keys():
		var post:Dictionary=g.tower_at(id)
		if not post or live[id].get_meta("grade")!=_grade(post):
			live[id].free()
			live.erase(id)
	for post in g.towers:
		if not post.type in HOME or HOME[post.type]==map.id:continue
		if not live.has(post.id):
			var frame:=_plant(post.type,post.level,post.branch,post.get("stage",0))
			frame.set_meta("grade",_grade(post))
			frame.position=Vector3(post.x,.014,post.z)
			if post.type=="gang":frame.rotation.y=returns.post_yaw(map,Vector2(post.x,post.z))
			host.add_child(frame)
			live[post.id]=frame
		var body:Node3D=live[post.id]
		if post.type in ["blade","nest","ball","ferry_hand","bore"]:
			body.act(post,dt,time)
			continue
		preload("res://src/shift_hands.gd").attend(body,post.type,post.level,post.branch,post,time)
		match post.type:
			"gang":body.winch(post,tier)
			"scale":body.fire(post,tier)
			"bell":
				var hit:float=post.get("sounded",0.)
				body.get_node("Bell").rotation.z=.75*sin((.43-hit)*14.)*minf(1.,hit*4.)
			"condenser":
				var stroke:float=post.get("stroke",0.)
				body.get_node("Impeller").rotation.y-=dt*31.*stroke
				body.get_node("Wheel").rotation.z=sin(stroke*PI/.45)*1.67
				if post.level>1 and post.branch==0:body.get_node("Level").scale.y=maxf(.008,post.get("water",0.))
