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
const AUTOMATIC:=["repeater","flak","comb","block","scale","condenser"]
var trigger:Node3D
var crank:=0.
var charge:Node3D
static var patterns:={}
static var cloth_finish:ShaderMaterial
var coat:Node3D
var sleeve:Node3D
var wrists:Array=[]
var worker:Node3D
var joint:Node3D
var prone:=false
var task:=""
var uniform:=0
var count:=-1
var contact:=-INF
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
		if not cloth_finish:
			cloth_finish=ShaderMaterial.new()
			cloth_finish.shader=preload("res://src/workwear.gdshader")
			cloth_finish.set_shader_parameter("tooth",preload("res://art/surface.png"))
		if key!="Flash":shape.material_override=cloth_finish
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
		preload("res://src/district_finish.gd").dress(post,job,"",true)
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
			"sight":seat=Vector3(-.287,-.089,.019)
			"pitch":seat=Vector3(-.107,-.292,.284)
			"flak":seat=Vector3(-.277,-.073,.303)
			"watch":seat=Vector3(-.23,-.037,.331)
			"standpipe":seat=Vector3(-.256,-.03,.235)
	if job in AUTOMATIC:
		_automatic(desk,seat)
	elif joint:
		var span:=.688 if prone else .315
		desk.beam(Vector3(0,-.017,0),seat-Y*.057,.062,.056,OIL)
		for i in [-1.,0.,1.]:
			desk.block(seat-Y*.021+Z*i*.084,Vector3(span,.04,.078),.006,PLANK)
		if prone:
			# The dark fork and profile belong to the moving head. The
			# operator rests on the canvas bed inside the near sandbag.
			desk.beam(seat+Vector3(-.261,.011,-.031),seat+Vector3(-.039,.013,-.031),.157,.018,SEAM)
		if job=="watch":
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
		var rim:=seat-Z*.211+Y*.337
		for k in [-1.,1.]:desk.pipe(rim+X*.141*k,rim+X*.141*k-Y*.36,.016,OIL)
		desk.pipe(rim-X*.159,rim+X*.159,.018,BRASS)
	preload("res://src/yard_signatures.gd").mount(desk,job,level,branch)
	piece(platform,desk,"Landing_"+job+str(level)+str(branch))
	if not trigger:
		person(platform,seat,prone,job=="watch")
		if not joint:worker.rotation.y=1.34

func _automatic(frame,foot:Vector3):
	var mover:=Kit.new()
	var bearing:=foot
	match task:
		"condenser":
			bearing=Vector3(-.056,1.297,.697)
			for n in 8:
				var v:=X.rotated(Z,n*TAU/8)
				mover.beam(v*.061,v.rotated(Z,.341)*.412,.037,.148,BRASS if n==0 else SEAM.lightened(.21))
		"repeater","flak":
			# Rotating cradle carries a weather hood and a flag showing each cycle.
			var can:=foot+Vector3(.025,.226,.137)
			frame.beam(Vector3.ZERO,can,.091,.079,OIL)
			frame.block(can,Vector3(.324,.257,.222),.031,SEAM)
			frame.block(can+Y*.144,Vector3(.36,.052,.25),.014,BRASS)
			for i in 4:
				var at:=can+Vector3(i*.068-.116,0.,.114)
				frame.beam(at-Y*.082,at+Y*.082,.017,.019,OIL)
			bearing=can+Y*.221
			frame.pipe(can,bearing,.043,OIL)
			if task=="flak":
				for k in [-.23,.23]:
					var cup:=Vector3(k,.061,0)
					mover.beam(Vector3.ZERO,cup,.033,.045,RIM)
					mover.pipe(cup,cup+Y*.12,.054,BRASS,14,.141)
					mover.pipe(cup+Y*.118,cup+Y*.125,.115,OIL,14)
			else:
				mover.pipe(-X*.086,X*.113,.085,OIL,12)
				mover.pipe(X*.11,X*.161,.095,BRASS,12)
				mover.pipe(X*.16,X*.178,.071,RIM,12)
		"block","comb","scale":
			bearing=foot+Y*(.468 if task=="scale" else .283)
			frame.beam(foot-Y*foot.y,bearing,.092,.091,OIL)
			frame.pipe(bearing-Z*.129,bearing,.112,SEAM,12)
			mover.pipe(Vector3.ZERO,Z*.063,.082,BRASS,12)
			for i in 4:
				mover.beam(Vector3(-.071*i,0,.036),Vector3(-.071*(i+1),0,.036),.064,.077,RUST if i%2 else RIM)
			mover.block(Vector3(.09,0,.034),Vector3(.109,.149,.126),.012,OIL)
	trigger=piece(platform,mover,"Trip_"+task)
	trigger.position=bearing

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
	# A Union shoulder stripe is common. The head profile identifies the job.
	var hood:=task in ["watch","grit","capstan"] or task=="nest" and uniform==2
	var peak:=task in ["bell","decant","gang"] or task=="nest" and uniform==1
	var visor:=task in ["pitch","blade","sorter"]
	var cloth:=CLOTH
	var cap:=HELMET
	if flat:
		cloth=Color("ad9b72")
	elif hood:
		cap=Color("c39243") if task=="watch" else SEAM
		cloth=Color("b28142") if task=="watch" else Color("798580")
	elif visor:
		cap=Color("53443c")
		cloth=Color("846550")
	elif peak:
		cap=Color("a55631")
		cloth=Color("718272")
	elif task in ["rack","mortar"]:
		cloth=Color("677465")
		cap=RIM
	elif task=="nest":
		cloth=SEAM if uniform==0 else Color("875435")
	jacket.pipe(Vector3.ZERO,Y*.178,.092,cloth,10,.116)
	jacket.pipe(Y*.033,Y*.057,.104,BOOT,10)
	jacket.pipe(Y*.128,Y*.15,.113,BRASS,10)
	jacket.pipe(Y*.16,Y*.201,.116,RIM if flat else SEAM,10,.084)
	jacket.pipe(Y*.189,Y*.225,.082,RUST,9)
	var head:=Y*.274+X*.042
	if flat:
		# The prone torso turns its local X axis towards the floor.
		# Keep the head upright and the single cloth peak over the eyes.
		var up:=Vector3(-.976,.218,0)
		var ahead:=Vector3(.218,.976,0)
		head=Y*.277-X*.004
		jacket.pipe(head-up*.066,head+up*.048,.065,Color("995c43"),11,.073)
		jacket.pipe(head-up*.018,head+up*.021,.077,BOOT,12)
		jacket.beam(head+ahead*.072-Z*.048,head+ahead*.072+Z*.048,.022,.032,Color("839b90"))
		jacket.pipe(head+up*.021,head+up*.078,.083,Color("ac7046"),14,.059)
		var bill:=head+up*.034+ahead*.053
		jacket.beam(bill-Z*.059,bill+Z*.059,.106,.017,Color("654838"))
	else:
		jacket.pipe(head-Y*.066,head+Y*.05,.066,Color("96593c"),10,.076)
		jacket.pipe(head-Y*.022,head+Y*.017,.078,BOOT,12)
		jacket.block(head+X*.072,Vector3(.038,.026,.084),.007,Color("82918b"))
	if hood:
		jacket.pipe(head-X*.037-Y*.102,head-X*.026+Y*.059,.105,cap,12,.094)
		jacket.pipe(head-X*.023+Y*.053,head-X*.018+Y*.094,.096,cap,10,.055)
		jacket.pipe(head-Y*.073,head-Y*.033,.099,RUST,12)
	elif peak:
		jacket.pipe(head+Y*.019,head+Y*.067,.084,cap,12,.073)
		jacket.block(head+Y*.027+X*.081,Vector3(.111,.019,.144),.008,cap)
	elif visor:
		jacket.pipe(head+Y*.016,head+Y*.082,.086,cap,12,.064)
		jacket.beam(head+Y*.057-X*.031,head+Y*.074+X*.1,.119,.025,OIL)
		jacket.pipe(head-Z*.092,head+Z*.092,.027,BRASS,9)
	elif not flat:
		jacket.pipe(head+Y*.017,head+Y*.038,.098,cap,14)
		jacket.pipe(head+Y*.037,head+Y*.091,.083,cap,12,.052)
		jacket.block(head+Y*.069,Vector3(.15,.051,.024),.009,RIM)
	if task=="nest":
		if uniform%2==0:
			for k in [-1.,1.]:
				var lens:Vector3=head+X*.078+Z*.037*k
				jacket.pipe(lens,lens+.026*X,.037,OIL,9)
				jacket.pipe(lens+.026*X,lens+.033*X,.028,Color("9cb4b1"),9)
		else:
			jacket.pipe(head-Y*.077,head-Y*.023,.096,RUST,11)
	# One carry stripe in every job, including the covered faces.
	jacket.pipe(Y*.13,Y*.159,.119,HELMET,12)
	# Yard leather, high-visibility shoulder tabs and task-specific kit.
	for side in [-1.,1.]:
		jacket.pipe(Vector3(-.032,.156,side*.099),Vector3(.041,.159,side*.097),.044,RIM)
	match task:
		"sight":
			jacket.pipe(Y*.17,Y*.222,.103,Color("ae5132"),10,.077)
			jacket.beam(-X*.093+Y*.19,-X*.133-Y*.032,.087,.027,RUST)
		"mortar","rack":
			jacket.pipe(head-Z*.107,head+Z*.107,.046,OIL,12)
			for side in [-1.,1.]:
				var p:Vector3=head+Z*.104*side
				jacket.pipe(p,p+Z*.021*side,.036,BRASS,10)
		"pitch","blade","sorter":
			jacket.block(Vector3(.098,.038,0),Vector3(.041,.271,.186),.016,Color("914c2e"))
			jacket.block(head+X*.093,Vector3(.041,.13,.164),.016,OIL)
			jacket.block(head+X*.117,Vector3(.011,.066,.131),.004,Color("94b7b0"))
		"watch","grit":
			jacket.pipe(-Y*.089,Y*.083,.144,cloth,12,.102)
			jacket.pipe(Y*.165,Y*.213,.114,BRASS,10,.095)
		"nest":
			for i in (9 if uniform!=1 else 0):
				var belt:=Vector3(.085,i*.023,.077-i*.02)
				jacket.pipe(belt,belt+X*.054,.014,BRASS,6)
		"winch","gang","capstan","decant","bell","standpipe":
			for side in [-1.,1.]:
				jacket.beam(Vector3(-.098,0,-.047*side),Vector3(-.09,.202,.084*side),.021,.034,BRASS)
				jacket.beam(Vector3(.102,.021,side*.046),Vector3(.089,.187,side*.087),.032,.033,BRASS)
	piece(coat,jacket,"Jacket_"+task+str(uniform))
	for sign_z in [-1.,1.]:
		var limb:=Node3D.new()
		coat.add_child(limb)
		limb.position=Vector3(0,.155,.093*sign_z)
		if sign_z>0:sleeve=limb
		var arm:=Kit.new()
		var elbow:=Vector3(.061,-.1,.043*sign_z)
		if flat:
			elbow=Vector3(.015,.068,sign_z*.021)
		arm.pipe(Vector3.ZERO,elbow,.044,RIM if flat else SEAM,9,.036)
		piece(limb,arm,"Sleeve"+str(sign_z)+task)
		var lower:=Kit.new()
		lower.pipe(Vector3.ZERO,X,.036,cloth,8,.026)
		if task in ["pitch","blade","winch","gang","capstan","sorter"]:
			lower.pipe(X*.432,X,.043,Color("b76f37"),10,.037)
		var fore:=piece(limb,lower,"Cuff"+task+str(uniform))
		var glove:=Kit.new()
		glove.pipe(-X*.019,X*.036,.036,BOOT)
		var palm:=piece(worker,glove,"Grip")
		var carry:bool=task in ["rack","mortar"] and sign_z>0
		var grip:=Vector3(.218,waist.y+.069,sign_z*.068)
		if prone:grip=Vector3(.293 if sign_z>0 else .423,.099,sign_z*.025-.018)
		if task=="nest":grip=Vector3(.181,.361,.042*sign_z)
		if task=="blade":grip=Vector3(.24,.325,.036*sign_z)
		var lever:MeshInstance3D
		if not carry and not prone and task!="nest":
			var shaft:=Kit.new()
			shaft.pipe(Vector3.ZERO,X,.013,OIL,7)
			shaft.pipe(.79*X,X,.019,BRASS,8)
			lever=piece(worker,shaft,"Lever")
			if sign_z>0 and task in ["winch","capstan","gang"]:
				var axle:=Kit.new()
				var hub:=Vector3(.205,.279,.094)
				axle.beam(hub-Z*.059,Vector3(.205,.0,.035),.037,.042,OIL)
				axle.pipe(hub-Z*.076,hub+Z*.012,.026,BRASS)
				piece(worker,axle,"CrankStand")
		if carry:
			var load:=Kit.new()
			load.pipe(-Y*.075,Y*.103,.039,RIM,10)
			load.pipe(Y*.103,Y*.183,.039,BRASS,10,.014)
			charge=piece(palm,load,"Carry_"+task)
		wrists.append([limb,elbow,fore,palm,grip,lever,carry,sign_z])
	pose(0.,0.,0.)

# Each cuff spans the moving elbow and the hand at the lever. A carried
# load follows its own palm. Use local coordinates so a full pan or top
# deck recoil cannot leave a hand at yesterday's control position.
static func _span(part:Node3D,base:Vector3,end:Vector3):
	var d:=end-base
	if d.length_squared()<.000001:return
	var rotation_=Basis(Quaternion(X,d.normalized()))
	part.transform=Transform3D(rotation_.scaled_local(Vector3(d.length(),1,1)),base)

func reach(kick:float,pull:float):
	for parts in wrists:
		var elbow:Vector3=parts[1]
		var grip:Vector3=parts[4]
		var s:float=parts[7]
		if prone:
			grip.x-=kick*.048
			if s>0.:grip+=Vector3(-.056,.016,.012)*pull
		elif parts[6]:
			grip+=Vector3(-.058,.125,-.063)*pull
		elif task=="nest":
			grip+=Vector3(-.058*kick,.012*kick-.012*pull,0.)
		elif parts[5] and s>0. and task in ["winch","capstan","gang"]:
			# One rotation per winding stroke. The other hand holds
			# the brake lever. The grip and rod share one pivot.
			grip=Vector3(.205,.279,.094)+Vector3(.072*cos(crank),.072*sin(crank),0.)
		elif parts[5] and s>0.:
			grip+=Vector3(-.062,.034,0.)*pull
		if parts[5]:
			var base:=Vector3(.205,.017,.068*s)
			if s>0. and task in ["winch","capstan","gang"]:base=Vector3(.205,.279,.094)
			if task=="blade":base=Vector3(.255,.039,.036*s)
			_span(parts[5],base,grip)
		parts[3].position=grip
		var shoulder:Transform3D=coat.transform*parts[0].transform
		_span(parts[2],elbow,shoulder.affine_inverse()*grip)

func pose(kick:float,pull:float,idle:float):
	# Transfer weight from hips to shoulders. Recompute both cuffs
	# after posing the torso so the hands stay on the controls.
	coat.rotation.z=-.197+.416*kick-.245*pull+.027*idle
	coat.rotation.y=.139*pull
	coat.rotation.x=-.073*pull
	coat.position.x=-.032*kick+.018*pull
	sleeve.rotation.z=(.585 if not prone else -.5)*pull-.14*kick
	sleeve.position.x=-.065*pull
	sleeve.position.y=.155-.047*pull
	if prone:
		sleeve.rotation.z=-.54+.084*pull
		sleeve.position=Vector3(-.021*pull,.155,.093)
		coat.rotation=Vector3(.051*pull,-.135*pull,-1.354+.074*kick+.013*idle)
		coat.position.x=-.044-.057*kick-.048*pull
	if charge:
		sleeve.rotation.z+=.724*pull
		charge.visible=kick<.21 and pull<.96
	reach(kick,pull)

func work(t:Dictionary,now:float):
	if joint:platform.rotation.y=joint.rotation.y
	var cycle:=clampf(t.get("cooldown",0.)*t.get("rate",1.),0.,1.)
	cycle=maxf(cycle,clampf(t.get("stroke",0.)/.42,0.,1.))
	cycle=maxf(cycle,clampf(t.get("sounded",0.)/.43,0.,1.))
	var shots:int=t.get("shots",0)
	if count>=0 and shots>count:contact=now
	count=shots
	if task=="comb":cycle=maxf(cycle,1.-clampf((now-contact)/.26,0.,1.))
	var idle:=sin(now*2.7+float(t.get("id",0)))
	var swing:=sin(cycle*PI) if cycle>0. and cycle<1. else 0.
	if trigger:
		match task:
			"condenser":trigger.rotation.z=TAU*(1.-smoothstep(0.,1.,cycle)) if cycle>0. else 0.
			"repeater","flak":trigger.rotation.y=.525*swing
			_:trigger.rotation.z=-.39+1.56*swing
		return
	crank=TAU*(1.-cycle)
	if t.get("winding",false) or t.get("latch",-1)>=0:crank=now*9.
	if task in ["winch","gang","capstan"]:swing=sin(crank)
	elif t.get("winding",false) or t.get("latch",-1)>=0:swing=sin(now*9.)
	pose(smoothstep(.63,.985,cycle),swing,idle)
	if task=="pitch":coat.rotation.z-=swing*.288
	if task in ["winch","gang","bell","capstan","standpipe","sorter","decant","grit"]:sleeve.rotation.z+=.36*swing
	if task in ["winch","gang","capstan"]:
		coat.rotation.y=.37*swing
		coat.rotation.x=.14*(1.-cos(crank))
	elif task in ["bell","standpipe","sorter","decant","grit"]:
		coat.rotation.z-=.166*swing
		coat.rotation.y=.288*swing
	if task=="watch":coat.rotation.y=.514*swing
	reach(smoothstep(.63,.985,cycle),swing)
