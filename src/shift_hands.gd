extends Node3D
## Small travelling operators. The floor is in the post's own space.
## Only the hips, coat and working arm articulate. Meshes are shared
## across all shifts, including the training desk and field guide.
const Kit=preload("res://src/quarry_mesh.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const BOOT=Color("2a2522")
const CLOTH=Color("275057")
const SEAM=Color("51716a")
const OIL=Color("323334")
const RUST=Color("99492b")
const BRASS=Color("ca8a44")
const RIM=Color("e6d2a6")
const PLANK=Color("70513b")
const HELMET=Color("e8a13d")
const STEP:={
	"comb":Vector3(.192,.093,.449),"winch":Vector3(.049,.165,.505),
	"mortar":Vector3(-.219,.093,.364),"rack":Vector3(-.36,.114,.529),
	"gang":Vector3(-.075,.453,.561),"block":Vector3(.24,.128,.499),
	"decant":Vector3(-.19,.127,.492),"bell":Vector3(-.126,.506,.633),
	"sorter":Vector3(-.11,.263,.634),"scale":Vector3(-.02,.14,.531),
	"capstan":Vector3(-.191,.132,.526),"condenser":Vector3(.036,.137,.669),
	"grit":Vector3(-.01,.102,.534)}
static var patterns:={}
var coat:Node3D
var sleeve:Node3D
var worker:Node3D
var joint:Node3D
var prone:=false
var task:=""
var platform:Node3D

static func piece(host:Node3D,b,key:String)->MeshInstance3D:
	var shape:MeshInstance3D
	if patterns.has(key):
		shape=MeshInstance3D.new()
		shape.name=key
		shape.mesh=patterns[key][0]
		shape.material_override=patterns[key][1]
	else:
		shape=b.finish(key)
		patterns[key]=[shape.mesh,shape.material_override]
	host.add_child(shape)
	return shape

static func attend(post:Node3D,job:String,level:int,branch:int,t:Dictionary={},now:=0.,built:=1.)->void:
	var hands=post.get_node_or_null("Watch")
	if hands==null:
		hands=new()
		hands.name="Watch"
		post.add_child(hands)
		hands.station(post,job,level,branch)
	hands.visible=built>.68
	if hands.visible:hands.work(t,now)

func station(post:Node3D,job:String,level:int,branch:int):
	task=job
	prone=job=="sight"
	joint=post.get_node_or_null("Head") if not job in STEP else null
	var base=post.get_node_or_null("Plinth")
	if base and not joint:rotation.y=base.rotation.y
	var desk:=Kit.new()
	platform=Node3D.new()
	add_child(platform)
	var seat:Vector3=STEP.get(job,Vector3.ZERO)
	if joint:
		platform.position=joint.position
		match job:
			"repeater":seat=Vector3(-.322,.018,.164)
			"sight":seat=Vector3(-.36,-.119,.103)
			"pitch":seat=Vector3(-.107,-.292,.284)
			"flak":seat=Vector3(-.277,-.073,.303)
			"watch":seat=Vector3(-.23,-.037,.331)
			"standpipe":seat=Vector3(-.256,-.03,.235)
		# Slatted footboard bolted back to the rotating chair.
		var span:=.638 if prone else .315
		desk.beam(Vector3(0,-.017,0),seat-Y*.057,.062,.056,OIL)
		for i in [-1.,0.,1.]:
			desk.block(seat-Y*.021+Z*i*.084,Vector3(span,.04,.078),.006,PLANK)
		if job in ["repeater","flak","watch"]:
			desk.pipe(seat,seat+Y*.168,.037,OIL)
			desk.block(seat+Y*.18,Vector3(.15,.04,.196),.012,BOOT)
	else:
		desk.block(seat-Y*.045-Z*.065,Vector3(.36,.078,.328),.014,PLANK)
		for sign_x in [-1.,1.]:
			var foot:Vector3=seat+X*.131*sign_x
			desk.beam(foot-Y*.059,Vector3(foot.x,.013,foot.z),.042,.048,OIL)
		if seat.y>.28:
			for i in range(1,4):
				desk.beam(seat-X*.165-Y*.117*i,seat+X*.163-Y*.117*i,.031,.048,BRASS)
		# The crank and control rail are on the plant side of each landing.
		var rim:=seat-Z*.211+Y*.337
		for k in [-1.,1.]:desk.pipe(rim+X*.141*k,rim+X*.141*k-Y*.36,.016,OIL)
		desk.pipe(rim-X*.159,rim+X*.159,.018,BRASS)
		_plant(desk,job,level,branch)
	piece(platform,desk,"Landing_"+job+str(level)+str(branch))
	person(platform,seat,prone,job in ["repeater","flak","watch"])
	if not joint:worker.rotation.y=1.34

func person(parent:Node3D,seat:Vector3,flat:=false,sitting:=true):
	worker=Node3D.new()
	parent.add_child(worker)
	worker.position=seat
	var legs:=Kit.new()
	var waist:=Vector3(0,.224 if sitting else .285,0)
	if flat:waist=Vector3(-.044,.074,0)
	for side in [-1.,1.]:
		var hip:Vector3=waist+Z*side*.052
		var knee:=Vector3(.143 if sitting else .036, .164,side*.076)
		var boot:=Vector3(.15 if sitting else side*.054,.044,side*.092)
		if flat:
			knee=Vector3(-.182,.061,side*.072)
			boot=Vector3(-.324,.067,side*.096)
		legs.pipe(hip,knee,.056,CLOTH,8,.046)
		legs.pipe(knee,boot,.047,OIL,9,.033)
		legs.block(boot,Vector3(.093,.079,.072),.016,BOOT)
	piece(worker,legs,"Boots"+str(flat)+str(sitting))
	coat=Node3D.new()
	worker.add_child(coat)
	coat.position=waist
	var jacket:=Kit.new()
	jacket.pipe(Vector3.ZERO,Y*.178,.092,CLOTH,10,.116)
	jacket.pipe(Y*.033,Y*.057,.104,BOOT,10)
	jacket.pipe(Y*.128,Y*.15,.113,BRASS,10)
	jacket.pipe(Y*.16,Y*.201,.116,SEAM,10,.084)
	jacket.pipe(Y*.189,Y*.225,.082,RUST,9)
	var head:=Y*.274+X*.042
	if flat:head+=X*-.042
	jacket.pipe(head-Y*.066,head+Y*.05,.066,Color("96593c"),10,.076)
	jacket.pipe(head-Y*.022,head+Y*.017,.078,BOOT,12)
	jacket.block(head+X*.072,Vector3(.038,.026,.084),.007,Color("82918b"))
	jacket.pipe(head+Y*.017,head+Y*.038,.098,HELMET,14)
	jacket.pipe(head+Y*.037,head+Y*.091,.083,HELMET,12,.052)
	jacket.block(head+Y*.069,Vector3(.15,.051,.024),.009,RIM)
	piece(coat,jacket,"Jacket"+str(flat))
	for sign_z in [-1.,1.]:
		var limb:=Node3D.new()
		coat.add_child(limb)
		limb.position=Vector3(0,.155,.093*sign_z)
		if sign_z>0:sleeve=limb
		var arm:=Kit.new()
		var elbow:=Vector3(.061,-.1,.043*sign_z)
		var hand:=Vector3(.198,-.071,-.028*sign_z)
		if flat:
			elbow=Vector3(.015,.068,sign_z*.021)
			hand=Vector3(-.004,.214,-.035)
		arm.pipe(Vector3.ZERO,elbow,.044,SEAM,9,.036)
		arm.pipe(elbow,hand,.036,CLOTH,8,.026)
		arm.pipe(hand,hand+(hand-elbow)*.27,.036,BOOT)
		piece(limb,arm,"Glove"+str(sign_z)+str(flat))
	pose(0.,0.,0.)

func pose(kick:float,pull:float,idle:float):
	coat.rotation.z=(-1.345 if prone else -.197)+.19*kick+.035*idle
	coat.position.x=(-.044 if prone else 0.)-.047*kick
	sleeve.rotation.z=(.585 if not prone else -.5)*pull-.14*kick
	sleeve.position.x=-.065*pull
	sleeve.position.y=.155-.047*pull

func work(t:Dictionary,now:float):
	if joint:platform.rotation.y=joint.rotation.y
	var cycle:=clampf(t.get("cooldown",0.)*t.get("rate",1.),0.,1.)
	var swing:=sin((1.-cycle)*PI)
	if t.get("winding",false) or t.get("latch",-1)>=0:swing=sin(now*12.)
	pose(smoothstep(.63,.985,cycle),swing,sin(now*2.7+float(t.get("id",0))))
	if task=="pitch":coat.rotation.z-=swing*.39
	if task in ["winch","comb","gang","bell","capstan"]:sleeve.rotation.z+=.828*swing
	if task=="watch":coat.rotation.y=.27*swing

func _plant(b,job:String,level:int,branch:int):
	var q:=branch==0
	var improved:=level>1
	match job:
		"mortar":
			# Raised, scalloped blast screen behind the dugout.
			for i in range(6 if q else 4):
				var v:=Vector3(cos(-2.99+i*.412),0,sin(-2.99+i*.412))
				var mid:=v*.617
				var h:=.518 if improved and q else .383
				b.beam(mid+Y*.109,mid+Y*h,.077,.079,OIL)
				b.block(mid+Y*h*.65,Vector3(.048,h*.59,.283),.012,PLANK if i%2 else RUST,2.99-i*.412)
				b.pipe(mid+Y*h,mid+Y*(h+.04),.05,BRASS)
		"scale":
			var side:=Vector3(.468,.035,.153)
			b.beam(side,side+Y*1.34,.085,.085,OIL)
			var tip:=side+Vector3(-.276,1.49,.165)
			b.beam(side+Y*1.31,tip,.108,.093,BRASS)
			b.pipe(tip,tip-Y*.389,.019,BOOT)
			b.pipe(tip-Y*.39,tip-Y*.56,.127,RUST,8,.061)
			if improved and q:
				b.beam(tip,tip+X*.69,.077,.103,OIL)
				for n in 5:b.block(tip+X*(.031+n*.139),Vector3(.062,.125,.112),.008,HELMET)
		"bell":
			var brace:=Vector3(.098,1.25,.259)
			b.beam(brace-Y*1.213,brace+Y*.883,.073,.074,OIL)
			for i in range(2 if q or not improved else 4):
				var foot:=brace+Y*(i*.236)
				var direction:=Vector3(1. if i%2 else -1.,.164,.383)
				b.pipe(foot,foot+direction*(.94 if q else .796),.044,RUST,12,.177)
				b.pipe(foot+direction*(.94 if q else .796),foot+direction*(.952 if q else .808),.145,BOOT,12)
		"capstan","decant":
			# Offset fairlead or a twin-hose take-off.
			var point:=Vector3(.518,.131,-.245)
			var count:=2 if improved and q else 1
			for i in count:
				var line:=point-Z*.203*i
				b.beam(line,line+Y*.896,.083,.074,OIL)
				var top:=line+Y*.769
				b.pipe(top-Z*.09,top+Z*.09,.226,BRASS,18)
				b.pipe(top-Z*.107,top+Z*.107,.166,OIL,16)
				b.pipe(top-Z*.142,top+Z*.142,.082,RUST,12)
				b.pipe(top+Y*.212,top+Y*.119-X*.503,.021,BOOT)
			if improved and not q:
				b.beam(point+Y*.84,point+Y*1.309-X*.744,.091,.096,BRASS)
				b.pipe(point+Y*1.309-X*.744,point+Y*.853-X*.744,.017,OIL)
		"condenser":
			# Vertical coiled return on Q, banks of low louvers on E.
			var p:=Vector3(.652,.039,.37)
			if improved and not q:
				for n in 9:b.block(p+Y*(.191+n*.112),Vector3(.491,.044,.829),.012,SEAM)
				for side in [-1.,1.]:b.pipe(p+Z*side*.321,p+Z*side*.321+Y*1.24,.05,RUST)
			else:
				var height:=2.391 if improved else 1.312
				b.pipe(p,p+Y*height,.166,OIL,14)
				for i in range(4,17 if improved else 9):b.pipe(p+Y*.133*i,p+Y*(.133*i+.05),.187,BRASS,14)
				b.pipe(p+Y*height,p+Y*height-X*.419,.098,SEAM)
