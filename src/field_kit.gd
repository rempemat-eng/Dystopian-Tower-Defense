extends RefCounted
## Rebuild the inventory only when a stage changes. The carrier, operator
## and gun can remain intact while a post progresses through II and III.
const Mount=preload("res://src/field_mount.gd")
const Mark=preload("res://src/union_mark.gd")
const Gun=preload("res://src/field_gunnery.gd")
const Road=preload("res://src/field_road.gd")
const Works=preload("res://src/field_works.gd")

static func fit(post:Node3D,job:String,stage:int,branch:int,built:=1.):
	if stage<2 and not post.has_meta("fitting_id"):return
	var code:int=stage*3+branch
	if code!=post.get_meta("fitting_code",-20):
		var stamp:=post.get_node_or_null("CrewProjection")
		if not stamp and post.get_parent():stamp=post.get_parent().get_node_or_null("CrewProjection")
		if stamp:stamp.free()
		if post.has_meta("fittings"):
			for part in post.get_meta("fittings"):
				if is_instance_valid(part):part.free()
			post.remove_meta("fittings")
			post.remove_meta("fitting_id")
			post.remove_meta("fitting_code")
			post.remove_meta("fitting_show")
			if post.has_meta("issue_feeds"):
				post.feeds=post.get_meta("issue_feeds")
				post.remove_meta("issue_feeds")
				for feed in post.feeds:feed.show()
		if stage<2:return
		post.set_meta("fitting_code",code)
		post.set_meta("fitting_id",job+str(code))
		post.set_meta("fittings",[])
		if job in ["block","bell"]:_retired(post,job,stage,branch)
		else:
			match Mark.DEPTS.get(job,-1):
				0:Gun.add(post,job,stage,branch)
				1:
					Road.add(post,job,stage,branch)
					if job=="gang":Works.add(post,job,stage,branch)
				2,3:Works.add(post,job,stage,branch)
	var raised:=built>.68
	if raised==post.get_meta("fitting_show",not raised):return
	post.set_meta("fitting_show",raised)
	for part in post.get_meta("fittings"):part.visible=raised

# Archived Stop block and Shift bell keep the historical service shelf.
const Stock=preload("res://src/regional/line/refit_shapes.gd")
const Metal=preload("res://src/quarry_mesh.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const OIL=Color("2f302e")
const EDGE=Color("cbc1a3")
const STRAP=Color("514239")
const BRASS=Stock.BRASS
const IRON=Stock.IRON
const STEEL=Stock.STEEL
static func _retired(post:Node3D,job:String,stage:int,branch:int):
	var b:=Metal.new()
	var paint:=Mark.tint(job).lerp(Color("744e34"),.41)
	var o:=Vector3(.824,.188,0)
	for d:float in [-.286,.286]:
		var end:=o+Z*d
		b.beam(end-X*.384-Y*.111,end-Y*.111,.101,.101,IRON)
		b.block(end-Y*.111,Vector3(.213,.142,.127),.014,STEEL)
		b.beam(end-Y*.111-X*.233,end-Y*.026,.052,.047,STRAP)
		b.pipe(end+X*.105-Y*.108,end+X*.119-Y*.108,.032,BRASS,6)
	for d:float in [-.079,.079]:
		b.block(o+X*d-Y*.036,Vector3(.154,.07,.709),.011,Color("997753"))
	b.block(o+X*.157-Y*.03,Vector3(.027,.072,.68),.006,paint)
	var front:=o+Z*.171
	var back:=o-Z*.156
	if job=="block":
		for i in 3:b.block(front+Y*(.052+i*.101),Vector3(.262,.101,.298),.023,IRON.lightened(.08*i))
		for d:float in [-.095,.095]:b.beam(front+X*d-Z*.145,front+X*d+Z*.145+Y*.324,.035,.04,paint)
		if stage>=3:
			_case(b,back,.18,STEEL)
			for d:float in [-.096,0.,.096]:
				var head:=back+Y*.453+Z*d
				b.beam(back+Z*d+Y*.177-X*.1,head+X*.072,.064,.093,STEEL)
				b.block(head+X*.07,Vector3(.12,.084,.073),.009,paint)
	else:
		_case(b,front,.27,paint)
		if stage>=3:
			Stock.flask(b,back,.458,.129,paint)
			b.pipe(back+Y*.517,back+Y*.673,.032,BRASS,12,.093)
	if stage>=5:_cover(b,o,paint,branch)
	var shape:=Mount.part(post,post,b,"archive")
	if job=="block":shape.rotation.y+=PI*.5
	else:
		shape.scale.x=.83
		shape.position=(X*.168).rotated(Y,shape.rotation.y)

static func _case(b,p:Vector3,h:float,coat:Color):
	b.block(p+Y*h*.48,Vector3(.276,h*.96,.296),.02,coat)
	b.block(p+Y*(h-.018),Vector3(.286,.05,.308),.009,coat.lightened(.15))
	for d:float in [-.084,.084]:
		b.block(p+Y*h*.51+Z*d,Vector3(.288,h*1.04,.032),.007,STRAP)
		b.block(p+X*.145+Y*h*.8+Z*d,Vector3(.027,.06,.04),.005,STEEL)
	b.block(p+Y*(h+.018),Vector3(.038,.028,.136),.006,EDGE)
	b.block(p+Z*.15+Y*h*.65,Vector3(.127,.038,.009),.003,EDGE)

static func _cover(b,p:Vector3,paint:Color,branch:int):
	var high:=p+Y*.888
	if branch==0:
		# Chain fall for lifting awkward stock into the carriage.
		var head:=high-Z*.29
		b.beam(p-Z*.3,head,.082,.086,IRON)
		b.beam(head,head+Z*.548,.084,.067,paint)
		b.beam(head-Y*.183,head+Z*.156,.044,.046,STEEL)
		var pulley:=head+Z*.469
		b.pipe(pulley-X*.07,pulley+X*.07,.083,IRON,12)
		b.pipe(pulley+X*.071,pulley+X*.083,.059,BRASS,12)
		var ring:=pulley-Y*.312
		b.pipe(pulley,ring,.012,OIL,6)
		b.pipe(ring-X*.034,ring+X*.034,.052,BRASS,8)
	else:
		# Lean-to over the reserve load with a hinged front lip.
		for d:float in [-.309,.308]:
			b.beam(p+Z*d+X*.126,high+Z*d+X*.126,.046,.042,STEEL)
		var near:=high+Z*.327-Y*.093
		var far:=high-Z*.326
		Stock.slats(b,near,far,.309,STEEL,7)
		b.beam(near-X*.156,near+X*.156,.05,.092,paint)
