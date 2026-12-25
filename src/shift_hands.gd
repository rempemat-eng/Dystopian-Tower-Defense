extends Node3D
## Small travelling operators. The floor is in the post's own space.
## Only the hips, coat and working arm articulate. Meshes are shared
## across all shifts, including the training desk and field guide.
const Tailor=preload("res://src/tailor.gd")
const Mark=preload("res://src/union_mark.gd")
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
	"watch":Vector3(.012,.669,.935),"standpipe":Vector3(-.161,.196,.798),
	"pitch":Vector3(-.109,.584,.858),
	"comb":Vector3(-.08,.21,-.048),"winch":Vector3(.049,.286,.872),
	"mortar":Vector3(-.219,.264,.953),"rack":Vector3(-.36,.224,.985),
	"gang":Vector3(-.075,.719,.974),"block":Vector3(.24,.128,.499),
	"decant":Vector3(-.19,.381,.882),"bell":Vector3(-.126,.644,.967),
	"sorter":Vector3(-.11,.487,.971),"scale":Vector3(-.02,.14,.531),
	"capstan":Vector3(-.191,.225,.883),"condenser":Vector3(.036,.137,.669),
	"grit":Vector3(-.01,.209,.878)}
const AUTOMATIC:=["repeater","flak","comb","block","scale","condenser"]
var trigger:Node3D
var crank:=0.
var charge:Node3D
static var patterns:={}
static var cloth_finish:ShaderMaterial
static var stencil_finish:ShaderMaterial
var coat:Node3D
var sleeve:Node3D
var wrists:Array=[]
var carried_lmg:Node3D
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
		if key.begins_with("Shield_") or key.begins_with("Witness_"):
			if not stencil_finish:
				stencil_finish=cloth_finish.duplicate()
				stencil_finish.set_shader_parameter("stencil",true)
			shape.material_override=stencil_finish
		elif key!="Flash":shape.material_override=cloth_finish
		patterns[key]=[shape.mesh,shape.material_override]
	shape.set_meta("component",key)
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
	training(hands.get_child(0),t)
	if t.has("stage"):preload("res://src/field_kit.gd").fit(post,job,t.stage,branch,built)
	hands.visible=built>.68
	if hands.visible:hands.work(t,now)

static func badge(sill:Node3D,job:String,level:int):
	var b:=Kit.new()
	Mark.badge(b,job,level)
	var face:=piece(sill,b,"Shield_"+job+str(level))
	sill.set_meta(&"shield_face",face)

static func training(sill:Node3D,t:Dictionary):
	var face:=sill.get_meta(&"shield_face") as Node3D
	# Local decks have several pre-rotations. Road comb also follows the
	# lane. Resolve the front in map space even at nonuniform Fit depth.
	var frame:=sill.global_basis if sill.is_inside_tree() else sill.basis
	var yaw:=atan2(frame.x.z,frame.z.z)
	if not is_equal_approx(face.rotation.y,yaw):face.rotation.y=yaw
	if t.has("stage") and t.has("id"):preload("res://src/stage_plate.gd").register(face,t.id)
	var turns:int=t.get("training",0)
	if turns==0 or face.has_meta("training"):return
	var b:=Kit.new()
	Mark.training(b,turns)
	piece(face,b,"Witness_"+str(turns))
	face.set_meta("training",turns)

func station(post:Node3D,job:String,level:int,branch:int):
	task=job
	var sill:=Kit.new()
	Mark.foundation(sill,job,level)
	badge(piece(self,sill,"Yard_"+job+str(level)),job,level)
	prone=job=="sight"
	joint=post.get_node_or_null("Head") if not job in STEP else null
	var base=post.get_node_or_null("Plinth")
	if base and joint:get_child(0).rotation.y=base.rotation.y
	if base and not joint:rotation.y=base.rotation.y
	var desk:=Kit.new()
	platform=Node3D.new()
	add_child(platform)
	var seat:Vector3=STEP.get(job,Vector3.ZERO)
	# The long Q3 burner sweeps past the pourer's shoulder. Move
	# his whole walkboard, including the controls and its two braces.
	if job=="pitch" and level==3 and branch==0:seat+=Z*.077
	if joint:
		platform.position=joint.position
		match job:
			"repeater":seat=Vector3(-.322,.018,.164)
			"sight":
				var slide:float=preload("res://src/depots.gd").SIGHT_SLIDE*joint.get_meta("assembly").size
				seat=Vector3(-.244+slide,-.056,.13)
			"pitch":seat=Vector3(-.107,-.292,.284)
			"flak":seat=Vector3(-.277,-.073,.303)
			"watch":seat=Vector3(-.23,-.037,.331)
			"standpipe":seat=Vector3(-.256,-.03,.235)
	if job in AUTOMATIC:
		_automatic(desk,seat)
	elif prone:
		desk.beam(Vector3(0,-.167,0),seat-Y*.061,.091,.058,OIL)
		# Lay the bearer under the heels and shoulder. A fold in the
		# canvas takes the forearms on the two outside boards.
		for i in [-1.,0.,1.]:
			desk.block(seat-Y*.044-X*.073+Z*i*.115,Vector3(.601,.046,.111),.006,PLANK)
		desk.block(seat-Y*.015-X*.126,Vector3(.468,.022,.331),.009,Color("806746"))
		desk.block(seat-Y*.003+X*.166,Vector3(.121,.04,.333),.009,Color("907454"))
		for s in [-1.,1.]:
			desk.block(seat-Y*.004+X*.079+Z*s*.122,Vector3(.065,.04,.091),.008,Color("71624b"))
	else:
		# A separate walkboard occupies the near side of the foundation.
		# It is fixed to the deck even when the head turns through 180°.
		for i in 4:
			desk.block(seat-Y*.033-Z*(i*.114-.112),Vector3(.396,.06,.109),.009,PLANK if i%2 else Color("998261"))
		for sign_x in [-1.,1.]:
			var foot:Vector3=seat+X*.168*sign_x
			desk.beam(foot-Y*.059,Vector3(foot.x,.013,foot.z),.041,.045,OIL)
			desk.beam(foot-Y*.064+Z*.09,foot-Y*.064-Z*.494,.051,.061,OIL)
			desk.beam(foot-Y*.12,foot-Y*.048-Z*.297,.035,.044,SEAM)
			desk.block(Vector3(foot.x,.023,foot.z),Vector3(.101,.05,.103),.005,SEAM)
		if seat.y>.28:
			var steps:=ceili(seat.y/.115)
			for i in range(1,steps):
				var step:=seat-Y*(seat.y*i/steps)+Z*.026
				desk.beam(step-X*.165,step+X*.163,.026,.044,BRASS)
		if job in ["pitch","watch","standpipe"]:
			for edge in [-.156,.156]:
				var toe:Vector3=seat+X*edge-Y*.068-Z*.217
				desk.beam(toe,Vector3(toe.x,toe.y,.274),.064,.086,OIL)
				desk.beam(toe,Vector3(toe.x,.084,.266),.044,.06,SEAM)
		if job=="watch":
			desk.pipe(seat,seat+Y*.068,.021,OIL)
			desk.block(seat+Y*.08,Vector3(.126,.033,.135),.009,BOOT)
	preload("res://src/yard_signatures.gd").mount(desk,job,level,branch)
	# The comb no longer has a roof to carry the old high reels or stop bar.
	# Its branch hardware now lives on the skid and the two roadside carriers.
	if job!="comb":
		preload("res://src/regional/line/refit_shapes.gd").mount(desk,job,level,branch)
	piece(platform,desk,"Landing_"+job+str(level)+str(branch))
	if not trigger:
		person(platform,seat,prone,job=="watch")
		if not joint:worker.rotation.y=PI*.5

func _automatic(frame,foot:Vector3):
	var mover:=Kit.new()
	var bearing:=foot
	match task:
		"condenser":
			bearing=Vector3(-.056,1.297,.697)
			for n in 8:
				var v:=X.rotated(Z,n*TAU/8)
				mover.beam(v*.061,v.rotated(Z,.341)*.412,.037,.148,BRASS if n==0 else Color("948879") if n%3 else Color("ac9d7c"))
		"repeater":
			# Elevated red traverse above the deck has a distinct exposed
			# undercarriage, unlike the low covered prone post.
			frame.pipe(-Y*.363,Y*.028,.148,OIL,20)
			frame.pipe(-Y*.293,-Y*.057,.165,Color("545655"),20)
			for ring in [-.321,-.088]:
				frame.pipe(Y*ring,Y*(ring+.029),.17,OIL,20)
			for k in 3:
				var brace:=X.rotated(Y,k*TAU/3.)
				frame.beam(brace*.214-Y*.313,brace*.158-Y*.128,.042,.032,Color("494344"))
				var nut:=brace*.176-Y*.302
				frame.pipe(nut,nut+Y*.022,.012,Color("9e8c71"),6)
			var tray:=Vector3(-.237,.288,.189)
			frame.beam(Vector3.ZERO,tray,.068,.057,OIL)
			frame.block(tray,Vector3(.199,.129,.137),.017,Color("665740"))
			for d in [-1.,1.]:
				frame.block(tray+X*.069*d,Vector3(.017,.144,.143),.004,SEAM)
			frame.block(tray+Z*.071,Vector3(.074,.022,.009),.003,RIM)
			frame.block(tray+Y*.071,Vector3(.201,.018,.142),.004,SEAM)
			var prev:=tray+Vector3(.079,.07,-.058)
			for i in range(1,13):
				var f:=float(i)/12.
				var link:Vector3=(tray+Vector3(.079,.07,-.058)).lerp(Vector3(-.068,.438,.067),f)+Vector3(.011,.009,.053)*sin(f*PI)
				frame.beam(prev,link,.044,.014,OIL)
				frame.pipe(link-X*.023,link+X*.02,.005,Color("b49353"),7)
				prev=link
			bearing=Vector3(.14,.116,-.184)
			frame.beam(Vector3.ZERO,bearing,.047,.048,OIL)
			mover.pipe(-Z*.042,Z*.045,.069,SEAM,11)
			mover.beam(Vector3.ZERO,Vector3(.106,.105,0),.036,.025,RUST)
			mover.block(Vector3(.106,.105,0),Vector3(.055,.048,.065),.006,Color("4f5046"))
			mover.block(Vector3(.106,.13,0),Vector3(.041,.006,.017),.002,Color("bf8543"))
		"flak":
			bearing=Vector3(-.184,.233,.0)
			frame.beam(-X*.03,bearing,.067,.065,OIL)
			# Paired survey glass in a narrow sliding weather case.
			mover.block(Vector3.ZERO,Vector3(.107,.104,.672),.014,OIL)
			for s in [-1.,1.]:
				var lens:Vector3=Z*.322*s
				var axis:=Vector3(.82,.57,0)
				mover.pipe(lens-axis*.073,lens+axis*.107,.072,SEAM,16,.065)
				mover.pipe(lens+axis*.089,lens+axis*.126,.069,BRASS,16)
				mover.pipe(lens+axis*.126,lens+axis*.128,.056,Color("192928"),16)
				mover.pipe(lens+axis*.129+Y*.015,lens+axis*.132+Y*.015,.019,RIM,10)
		"comb":
			# A sprung trip pawl on the gear case lifts on contact. Its
			# arc stays behind the live teeth, clear of the moving drum.
			bearing=foot+Y*.13
			frame.beam(foot,bearing,.039,.047,SEAM)
			frame.pipe(bearing-Z*.054,bearing,.044,OIL,12)
			mover.pipe(Vector3.ZERO,Z*.039,.037,BRASS,12)
			mover.beam(Z*.019,X*.124+Z*.019,.029,.031,SEAM)
			mover.pipe(X*.121-Z*.011,X*.121+Z*.05,.026,BRASS,10)
		"block","scale":
			bearing=foot+Y*(.468 if task=="scale" else .283)
			frame.beam(foot-Y*foot.y,bearing,.092,.091,OIL)
			frame.pipe(bearing-Z*.129,bearing,.112,SEAM,12)
			mover.pipe(Vector3.ZERO,Z*.063,.082,BRASS,12)
			for i in 4:
				mover.beam(Vector3(-.091*i,0,.036),Vector3(-.091*(i+1),0,.036),.079,.095,Color("907854") if task=="scale" else Mark.tint(task) if i%2 else Mark.CHALK)
			mover.block(Vector3(.09,0,.034),Vector3(.109,.149,.126),.012,OIL)
	trigger=piece(platform,mover,"Trip_"+task)
	trigger.position=bearing

func person(parent:Node3D,seat:Vector3,flat:=false,sitting:=true):
	worker=Node3D.new()
	parent.add_child(worker)
	worker.position=seat
	worker.scale=Vector3.ONE*(.95 if sitting else .964)
	var legs:=Kit.new()
	var waist:=Vector3(0,.224 if sitting else .298,0)
	if flat:waist=Vector3(-.044,.069,0)
	for side in [-1.,1.]:
		var hip:Vector3=waist+Z*side*.052
		var knee:=Vector3(.143 if sitting else .036, .164,side*.076)
		var boot:=Vector3(.15 if sitting else side*.054,.044,side*.092)
		if flat:
			knee=Vector3(-.182,.061,side*.072)
			boot=Vector3(-.301,.077,side*.072)
		legs.pipe(hip,knee,.056,CLOTH,8,.046)
		legs.pipe(knee,boot,.047,OIL,9,.033)
		legs.block(boot,Vector3(.091,.068,.061),.014,BOOT)
		legs.block(boot+X*.009-Y*.032,Vector3(.109,.013,.062),.005,Color("2e2927"))
		legs.pipe(knee.lerp(boot,.79),knee.lerp(boot,.57),.04,Color("664731"),10,.043)
		legs.pipe(knee.lerp(hip,.24),knee.lerp(hip,.39),.048,SEAM,10,.051)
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
		cloth=Color("d0bc8a")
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
	var paint:=Mark.tint(task)
	var shape:String={"mortar":"ear","rack":"tin","sight":"brim","watch":"rain","capstan":"hood","standpipe":"tin","winch":"cap","gang":"cap","grit":"hood","bell":"cap","decant":"wrap"}.get(task,"visor" if visor else "tin")
	if task=="nest":shape=["wrap","cap","hood","tin","cap","ear"][uniform]
	cap=paint.lerp(RIM,.28 if shape!="tin" else .47)
	if flat:cap=Color("914424")
	if task=="nest" and uniform==2:cap=Color("5d746b")
	if shape=="hood":cloth=Color("6c7c76")
	var width:float=1.+(.061 if task in ["winch","grit","pitch"] or uniform==2 else -.083 if flat or task=="bell" or uniform==1 else 0.)
	Tailor.jacket(jacket,cloth,paint,width)
	var head:=Y*.263+X*.041
	if flat:head=Y*.268-X*.006
	var ahead_dir:=Vector3(.218,.976,0.) if flat else X
	var crown:=Vector3(-.976,.218,0.) if flat else Y
	Tailor.face(jacket,head,ahead_dir,crown,cap,shape,(uniform+Mark.DEPTS[task])%4)
	match task:
		"sight":
			# A canvas yoke breaks the jacket outline viewed from above.
			jacket.beam(-X*.052+Y*.146-Z*.049,-X*.052+Y*.146+Z*.049,.022,.026,Color("66503b"))
			jacket.pipe(Y*.168,Y*.202,.069,Color("955036"),12,.052)
			jacket.beam(-X*.041+Y*.187,-X*.058+Y*.083,.039,.012,Color("733d28"))
		"pitch","blade","sorter":
			jacket.block(Vector3(.063,.069,0),Vector3(.019,.185,.135),.016,Color("914c2e"))
		"watch","grit":
			Tailor.section(jacket,Vector3.ZERO,X,Y,[[-.046,.079,.084,0.],[.03,.068,.075,0.]],cloth)
		"nest":
			for i in 9:
				var belt:=Vector3(.054,.018+i*.019,-.052+i*.016)
				jacket.pipe(belt,belt+X*.021,.008,Color("b29256"),8)
		"winch","gang","capstan","decant","bell","standpipe":
			for side in [-1.,1.]:
				jacket.beam(Vector3(-.043,0,-.047*side),Vector3(-.038,.164,.071*side),.021,.034,BRASS)
				jacket.beam(Vector3(.054,.021,side*.046),Vector3(.032,.181,side*.077),.032,.033,BRASS)
	piece(coat,jacket,"Jacket_"+task+str(uniform))
	for sign_z in [-1.,1.]:
		var limb:=Node3D.new()
		coat.add_child(limb)
		limb.position=Vector3(0,.155,(.032 if flat and sign_z<0 else .093)*sign_z)
		if sign_z>0:sleeve=limb
		var arm:=Kit.new()
		var elbow:=Vector3(.061,-.1,.043*sign_z)
		if task=="nest":elbow.z=.012*sign_z
		if flat:
			# Across the mat, underneath the shoulder in world space.
			elbow=Vector3(.055,.064,.058) if sign_z<0 else Vector3(.061,-.043,.045)
		arm.pipe(Vector3.ZERO,elbow,.041,cloth if flat else SEAM,10,.031)
		arm.pipe(elbow*.835,elbow,.034,cloth.darkened(.24),10,.032)
		piece(limb,arm,"Sleeve"+str(sign_z)+task)
		var lower:=Kit.new()
		# End the sleeve behind the palm. The annular seam separates
		# the rolled cuff from the leather at portrait distance.
		var cuff:=Color("69503f") if task in ["pitch","blade","winch","gang","capstan","sorter","watch"] else cloth.darkened(.35)
		lower.pipe(Vector3.ZERO,X*.19,.028,cloth,12,.032)
		lower.pipe(X*.185,X*.39,.032,cloth,12,.029)
		lower.pipe(X*.21,X*.27,.033,cloth.darkened(.22),12,.031)
		lower.pipe(X*.375,X*.82,.03,cloth,10,.021)
		lower.pipe(X*.755,X*.835,.023,cuff,10,.022)
		lower.pipe(X*.827,X*.966,.021,cuff.lightened(.12),10,.015)
		var fore:=piece(limb,lower,"Cuff"+task+str(uniform))
		var glove:=Kit.new()
		Tailor.glove(glove,sign_z)
		var palm:=piece(worker,glove,"Grip"+str(sign_z))
		palm.set_meta("component","Grip")
		var carry:bool=task in ["rack","mortar"] and sign_z>0
		var grip:=Vector3(.26 if task=="sorter" else .218,waist.y+.069,sign_z*.068)
		if prone:grip=Vector3(.196 if sign_z>0 else .334,.044,-.078)
		if task in ["rack","mortar"]:grip=Vector3(.231,.356 if sign_z>0 else .438,sign_z*.041)
		if task=="nest":grip=Vector3(.126 if sign_z>0 else .316,.382 if sign_z>0 else .395,.163)
		if task=="blade":grip=Vector3(.24,.325,.036*sign_z)
		var lever:MeshInstance3D
		if not carry and not prone and task not in ["nest","rack","mortar"]:
			var shaft:=Kit.new()
			shaft.pipe(Vector3.ZERO,X,.013,OIL,7)
			shaft.pipe(.79*X,X,.019,BRASS,8)
			lever=piece(worker,shaft,"Lever")
			if sign_z>0 and task in ["winch","capstan","gang"]:
				var axle:=Kit.new()
				var hub:=Vector3(.246,.292,.137)
				axle.beam(hub-Z*.108,Vector3(.246,.0,.029),.022,.025,OIL)
				axle.pipe(hub-Z*.116,hub-Z*.067,.013,BRASS)
				piece(worker,axle,"CrankStand")
		if carry:
			var load:=Kit.new()
			var centre:=-Z*.041
			load.pipe(centre-Y*.055,centre+Y*.103,.031,Color("81794f"),12)
			load.pipe(centre+Y*.103,centre+Y*.156,.031,RIM,12,.009)
			load.pipe(centre+Y*.091,centre+Y*.104,.032,BRASS,12)
			charge=piece(palm,load,"Carry_"+task)
		wrists.append([limb,elbow,fore,palm,grip,lever,carry,sign_z])
	if not prone and task not in ["mortar","rack","nest"]:
		# A two-slot quadrant bolted across the end of the walkboard.
		# The handles hinge at the quadrant instead of passing through it.
		var base:=Kit.new()
		var toe:=Vector3(.263 if task in ["blade","watch"] else .234,.017,0.)
		var reach_:=.036 if task=="blade" else .068
		base.block(toe-Y*.018,Vector3(.087,.031,.186),.007,OIL)
		base.block(toe-Y*.034-X*.058,Vector3(.201,.019,.061),.005,PLANK)
		for s:float in [-1.,1.]:
			var socket:=toe+Z*s*reach_
			base.pipe(socket-Z*.019,socket+Z*.019,.022,BRASS,10)
			base.pipe(socket-Z*.021,socket+Z*.021,.009,BOOT,8)
		piece(worker,base,"Quadrant"+task).set_meta("component","CrankStand")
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
		if prone and joint:
			# The whole bed travels under recoil. Keep the support thumb
			# on the fore-end and roll the trigger fingers over the bolt.
			var unit:float=joint.get_meta("assembly").size
			var slide:float=preload("res://src/depots.gd").SIGHT_SLIDE
			var touch:=Vector3((slide+.201)*unit,.009*unit+.012,.0515*unit+.0288)
			if s>0.:
				touch=Vector3((slide-.046)*unit-.013-.008*pull,-.045*unit+.003+.006*pull,.157*unit+.0193)
			grip=worker.transform.affine_inverse()*touch
		elif task in ["rack","mortar"]:
			grip+=Vector3(.076,.052,.012)*pull
		elif task=="nest":
			if carried_lmg:
				var socket:=Vector3(.125,-.078,0.) if s>0. else Vector3(.276,-.081,0.)
				grip=worker.transform.affine_inverse()*(carried_lmg.transform*socket)
			else:grip+=Vector3(-.037*kick,(.016 if s>0. else .029)*kick-(.01 if s>0. else .02)*pull,0.)
		elif parts[5] and s>0. and task in ["winch","capstan","gang"]:
			# One rotation per winding stroke. The other hand holds
			# the brake lever. The grip and rod share one pivot.
			grip=Vector3(.246,.292,.137)+Vector3(.072*cos(crank),.072*sin(crank),0.)
		elif parts[5] and s>0.:
			grip+=Vector3(-.024,.034,.032)*pull
		if parts[5]:
			var base:=Vector3(.263 if task in ["blade","watch"] else .234,.017,.068*s)
			if s>0. and task in ["winch","capstan","gang"]:base=Vector3(.246,.292,.137)
			if task=="blade":base=Vector3(.263 if task in ["blade","watch"] else .234,.017,.036*s)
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
	if task=="nest":coat.rotation.z=.16*kick-.374*pull-.061+.04*idle
	sleeve.rotation.z=(.585 if not prone else -.5)*pull-.14*kick
	sleeve.position.x=-.065*pull
	sleeve.position.y=.155-.047*pull
	if prone:
		sleeve.rotation.z=-.54+.084*pull
		sleeve.position=Vector3(-.021*pull,.155,.093)
		coat.rotation=Vector3(.051*pull,-.135*pull,-1.354+.074*kick+.013*idle)
		coat.position.x=-.044-.023*kick-.022*pull
	if charge:
		sleeve.rotation.z+=.724*pull
		charge.visible=kick<.21 and pull<.96
	reach(kick,pull)

func work(t:Dictionary,now:float):
	if joint:platform.rotation.y=joint.rotation.y
	if prone:platform.transform=joint.transform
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
			"comb":trigger.rotation.z=-.25+.93*swing
			_:trigger.rotation.z=-.39+1.56*swing
		return
	crank=TAU*(1.-cycle)
	if t.get("winding",false) or t.get("latch",-1)>=0:crank=now*9.
	if task in ["winch","gang","capstan"]:swing=sin(crank)
	elif t.get("winding",false) or t.get("latch",-1)>=0:swing=sin(now*9.)
	pose(smoothstep(.63,.985,cycle),swing,idle)
	if task=="pitch":coat.rotation.z+=swing*.103
	if task in ["winch","gang","bell","capstan","standpipe","sorter","decant","grit"]:sleeve.rotation.z+=.36*swing
	if task in ["winch","gang","capstan"]:
		coat.rotation.y=.37*swing
		coat.rotation.x=.14*(1.-cos(crank))
	elif task in ["bell","standpipe","sorter","decant","grit"]:
		coat.rotation.z-=.166*swing
		coat.rotation.y=.288*swing
	if task=="watch":coat.rotation.y=.514*swing
	reach(smoothstep(.63,.985,cycle),swing)
