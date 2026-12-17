extends RefCounted
## Union service sponsons. II fastens a job-specific supply to the skids.
## III adds a feed or service tool. Each branch retains both and adds a
## handling rig (Q) or weather/splinter protection (E) on its second buy.
## Existing carriage upgrade and final assemblies still travel independently.
const Stock=preload("res://src/regional/line/refit_shapes.gd")
const Metal=preload("res://src/quarry_mesh.gd")
const Mark=preload("res://src/union_mark.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const OIL=Color("2f302e")
const EDGE=Color("cbc1a3")
const STRAP=Color("514239")
const OX=Color("773e2e")
const GREEN=Color("58706a")
const BRASS=Stock.BRASS
const IRON=Stock.IRON
const STEEL=Stock.STEEL
const CANVAS=Stock.CANVAS
# Keep the trap tracks clear. The condenser carries its supply to
# port, opposite the sight glass and clear of the fan housing.
const REAR=["comb","block"]
const SIZES={
	"mortar":Vector3(.70,1,1),"winch":Vector3(1,.85,1),
	"pitch":Vector3(1,.61,1),"rack":Vector3(1,.72,1),
	"standpipe":Vector3(1,.85,.82),"gang":Vector3(1,1,.82),
	"bell":Vector3(.83,1,1),"sorter":Vector3(1,.72,1),
	"condenser":Vector3(.70,1,1),"capstan":Vector3(1,1,.82),"grit":Vector3(.70,1,1),
	"blade":Vector3(.83,1,1),"nest":Vector3(1,.61,1)}
static var cache:={}
static var finish:ShaderMaterial

static func fit(post:Node3D,job:String,stage:int,branch:int,built:=1.):
	var kit:MeshInstance3D=post.get_node_or_null("FieldKit")
	if stage<2 and not kit:return
	var change:bool=not kit or kit.get_meta("stage")!=stage or kit.get_meta("branch")!=branch
	if change:
		# Projected shadows hold a static list of mesh instances. Rebuild
		# only when the inventory changes, never during aiming or recoil.
		var stamp:=post.get_node_or_null("CrewProjection")
		if not stamp and post.get_parent():stamp=post.get_parent().get_node_or_null("CrewProjection")
		if stamp:stamp.free()
		if stage<2:
			kit.free()
			return
		if not kit:
			kit=MeshInstance3D.new()
			kit.name="FieldKit"
			post.add_child(kit)
		var key:=job+str(mini(3,stage))+(str(branch) if stage>=5 else "")
		if not cache.has(key):cache[key]=_supply(job,stage,branch)
		if not finish:
			finish=ShaderMaterial.new()
			finish.shader=preload("res://src/workwear.gdshader")
			finish.set_shader_parameter("tooth",preload("res://art/surface.png"))
		kit.mesh=cache[key]
		kit.material_override=finish
		kit.set_meta("stage",stage)
		kit.set_meta("branch",branch)
		kit.set_meta("component","Field_"+key)
		var bed:Node3D=post.get_node_or_null("Plinth")
		var face:float=bed.rotation.y if bed else 0.
		if job in REAR:face+=PI*.5
		if job=="condenser":face+=PI
		kit.scale=SIZES.get(job,Vector3.ONE)
		kit.rotation.y=face
		# A narrower case shifts out to the same perimeter.
		kit.position=(X*(.994-.995*kit.scale.x)).rotated(Y,face)
	kit.visible=built>.68

static func _supply(job:String,stage:int,branch:int)->ArrayMesh:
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
	match job:
		"repeater","nest","flak","mortar","rack":
			_case(b,front,.295,GREEN if job!="rack" else CANVAS)
		"sight","grit","sorter":
			_bundle(b,front,Color("79605a") if job=="sorter" else CANVAS)
		"pitch","watch","condenser","standpipe":
			Stock.flask(b,front,.291,.125,OX if job in ["pitch","watch"] else GREEN)
		"winch","gang","comb","capstan","ferry_hand","ball":
			Stock.roll(b,front+Y*.131,.135,BRASS if job in ["capstan","gang"] else STEEL)
		"block","scale","decant":
			for i in 3:
				b.block(front+Y*(.052+i*.101),Vector3(.262,.101,.298),.023,IRON.lightened(.08*i))
			for d:float in [-.095,.095]:
				b.beam(front+X*d-Z*.145,front+X*d+Z*.145+Y*.324,.035,.04,paint)
		"blade","bell":_case(b,front,.27,paint)
	if stage>=3:_tools(b,job,back,paint)
	if stage>=5:_cover(b,job,o,paint,branch)
	var instance:=b.finish("Fittings")
	var result:=instance.mesh as ArrayMesh
	instance.free()
	return result

static func _case(b,p:Vector3,h:float,coat:Color):
	b.block(p+Y*h*.48,Vector3(.276,h*.96,.296),.02,coat)
	b.block(p+Y*(h-.018),Vector3(.286,.05,.308),.009,coat.lightened(.15))
	for d:float in [-.084,.084]:
		b.block(p+Y*h*.51+Z*d,Vector3(.288,h*1.04,.032),.007,STRAP)
		b.block(p+X*.145+Y*h*.8+Z*d,Vector3(.027,.06,.04),.005,STEEL)
	b.block(p+Y*(h+.018),Vector3(.038,.028,.136),.006,EDGE)
	b.block(p+Z*.15+Y*h*.65,Vector3(.127,.038,.009),.003,EDGE)

static func _bundle(b,p:Vector3,coat:Color):
	for i in 2:
		var v:=p+Y*(.079+i*.151)
		b.block(v,Vector3(.282,.158,.294),.046,coat.lightened(i*.15),i*.09)
		for d:float in [-.084,.084]:
			b.block(v+Z*d,Vector3(.289,.162,.029),.013,STRAP)
	b.beam(p+Y*.306-X*.13,p+Y*.321+X*.121,.043,.037,EDGE)

static func _tools(b,job:String,p:Vector3,paint:Color):
	match job:
		"mortar","flak","rack","repeater","nest":
			_case(b,p,.201,STEEL)
			var n:=3 if job in ["mortar","rack"] else 5
			for i in n:
				var heel:=p+Z*(i-(n-1)*.5)*.29/n+Y*.214
				var r:=.117/n
				var neck:=heel+Y*(.206 if n==3 else .165)
				b.pipe(heel,neck,r,GREEN if job=="rack" else BRASS,10)
				b.pipe(neck,neck+Y*.086,r,OX if job=="rack" else STEEL,10,r*.36)
			b.block(p+Y*.284,Vector3(.142,.041,.308),.006,IRON)
			if job=="nest":b.pipe(p+Y*.32-X*.132,p+Y*.32+X*.132,.106,IRON,14)
		"standpipe","sight","watch":
			var top:=p+Y*.469
			b.block(p+Y*.046,Vector3(.172,.096,.167),.015,IRON)
			b.beam(p,top,.097,.093,STEEL)
			if job=="standpipe":
				b.pipe(p,top,.082,GREEN,14)
				b.pipe(top,top+Y*.054,.14,paint,12)
				b.pipe(top+Y*.053,top+Y*.071,.041,BRASS,6)
			elif job=="sight":
				for d:float in [-.068,.068]:
					b.pipe(top+Z*d-X*.145,top+Z*d+X*.122,.049,OIL,12,.067)
					b.pipe(top+Z*d+X*.119,top+Z*d+X*.142,.071,BRASS,12)
				b.beam(top-Z*.063,top+Z*.063,.049,.057,STEEL)
			else:Stock.lantern(b,top,Z,.128)
		"grit","block":
			_case(b,p,.18,STEEL)
			var head:=p+Y*.453
			if job=="grit":
				b.pipe(p+Y*.18,head,.074,paint,8,.149)
				b.pipe(head,head+Y*.02,.151,IRON,8)
				b.pipe(head+Y*.019,head+Y*.024,.125,CANVAS,8)
			else:
				for d:float in [-.096,0.,.096]:
					b.beam(p+Z*d+Y*.177-X*.1,head+Z*d+X*.072,.064,.093,STEEL)
					b.block(head+Z*d+X*.07,Vector3(.12,.084,.073),.009,paint)
		"blade","scale","comb","winch","capstan","gang","sorter","ball","ferry_hand":
			_case(b,p,.213,IRON)
			var hub:=p+Y*.369
			var load:=STEEL if job in ["blade","scale","comb","ball"] else CANVAS
			if job=="sorter":load=Color("684d65")
			Stock.roll(b,hub,.151,load)
			for d:float in [-.149,.149]:
				b.beam(p+Y*.19+Z*d,hub+Z*d,.051,.045,paint)
			if job=="blade":
				for i in 11:
					var v:=X.rotated(Z,i*TAU/11.)
					b.beam(hub+v*.125,hub+v*.17,.037,.04,EDGE)
		"bell","pitch","condenser","decant":
			Stock.flask(b,p,.458,.129,STEEL if job=="condenser" else paint)
			if job=="bell":
				b.pipe(p+Y*.517,p+Y*.673,.032,BRASS,12,.093)
			elif job=="condenser":
				for i in 5:
					var at:=p+Y*(.152+i*.041)
					b.pipe(at,at+Y*.016,.148,Color("956143"),14)

static func _cover(b,job:String,p:Vector3,paint:Color,branch:int):
	# Keep the rotating saw, firing platform and cableway inside clear air.
	var low:=job in ["blade","ball","nest","ferry_hand","comb"]
	var high:=p+Y*(.59 if low else .888)
	if branch==0:
		# Chain fall for lifting awkward stock into the carriage.
		var head:=high-Z*.29
		b.beam(p-Z*.3,head,.082,.086,IRON)
		b.beam(head,head+Z*.548,.084,.067,paint)
		b.beam(head-Y*.183,head+Z*.156,.044,.046,STEEL)
		var pulley:=head+Z*.469
		b.pipe(pulley-X*.07,pulley+X*.07,.083,IRON,12)
		b.pipe(pulley+X*.071,pulley+X*.083,.059,BRASS,12)
		var ring:=pulley-Y*(.154 if low else .312)
		b.pipe(pulley,ring,.012,OIL,6)
		b.pipe(ring-X*.034,ring+X*.034,.052,BRASS,8)
	else:
		# Lean-to over the reserve load with a hinged front lip.
		for d:float in [-.309,.308]:
			b.beam(p+Z*d+X*.126,high+Z*d+X*.126,.046,.042,STEEL)
		var near:=high+Z*.327-Y*.093
		var far:=high-Z*.326
		Stock.slats(b,near,far,.309,GREEN if job in ["watch","sight","sorter"] else STEEL,7)
		b.beam(near-X*.156,near+X*.156,.05,.092,paint)
