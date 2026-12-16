extends "res://src/regional/site.gd"
## Dry Dock 12. The shore road runs on the old slip. Fuel trucks entering
## on the ferry berth come down on a chain lift, one load at a time.
const B=preload("res://src/fieldworks.gd")
const Local=preload("res://src/regional/regions/site_kit.gd")
const Paint=preload("res://src/yard_steel.gd")
const Foam=preload("res://src/regional/dock/harbour.gdshader")
const Drawing=preload("res://src/regional/dock/shops.gd")
const Freight=preload("res://src/regional/dock/rules.gd")
const Workshop=preload("res://src/trial_fleet.gd")
const Rigs=preload("res://src/rigs.gd")
const Board=preload("res://src/map.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const S=[-1.,1.]
const BONE=Color("dfd0ab")
const GOLD=Color("cc9442")
const ALLOY=Color("879793")
const ZINC=Color("5a706e")
const TIDE=Color("356664")
const FALL=Color("344a53")
const RED=Color("93392c")
const TAR=Color("25292b")
const STEEL=Color("3d4241")
const TIMBER=Color("68483b")
const YARD=Color("847e6f")
const GLASS=Color("243536")
const CLAY=Color("915039")
const DECK=Vector3(-5.,0.,2.15)
const WATER:=-.86
const DRIVE:=-.024
const SHIP=Vector3(-15.53,0.,8.21)
const MOORINGS:=[Vector3(-7.661,0.,5.16),Vector3(-3.034,0.,9.99)]
const LENGTH:={"sling":1.99,"shop":3.42}
const BODY=preload("res://src/regional/dock/quay.res")
var lift:MeshInstance3D
var drum:MeshInstance3D
var fuel:MeshInstance3D
var alarm:MeshInstance3D
var water:ShaderMaterial
var rng:=RandomNumberGenerator.new()
var hardware:={}
var session:=-1
var tier:=2
var last_stock:=0
var arrival:=-99.
var marks:=[]
var contact:MeshInstance3D

func light(sun,camera):
	sun.position=Vector3(-14.3,11.4,6.52)
	sun.light_color=Color("ffe7c6")
	sun.light_energy=1.19
	camera.environment.ambient_light_color=Color("c7d7e2")
	camera.environment.ambient_light_energy=.48

func _fd_pave(b,path:Array,layer:float):
	var first:int=b.verts.size()
	# The road is laid over old concrete. A worn patch strip at each
	# joint replaces the loose ochre sand of the inland sites.
	super._fd_pave(b,path if path[0].y<0. else path.slice(6*18),layer)
	for i in range(first,b.verts.size()):
		var v:Vector3=b.verts[i]
		if v.y<.021:b.colors[i]=b.colors[i].lerp(Color("75766e"),.66 if v.y<.012 else .04)

func _piece(b:B,tag:String,at:Vector3)->MeshInstance3D:
	var part:=b.finish(tag)
	part.position=at
	add_child(part)
	return part

func _quay(b:B,a:float,c:float,low:float,high:float,tone:Color):
	var dx:=X*(c-a)
	var dz:=Z*(high-low)
	var top:=Vector3(a,DRIVE,low)
	var n:=ceili((c-a)/2.261)
	var k:=ceili((high-low)/1.958)
	dx/=n
	dz/=k
	var dirt:=Color("484941")
	var noise:=FastNoiseLite.new()
	noise.seed=491
	noise.frequency=.113
	for i in n:
		for j in k:
			var p:=top+dx*i+dz*j
			var col:=tone.lerp(Color("98886e"),clampf(.42+noise.get_noise_2d(p.x,p.z)*.61,0.,1.))
			var f:float=1.-smoothstep(.1,6.,high-p.z)
			col=col.darkened(.044+rng.randf_range(-.075,.114)+f*.142)
			b.quad(p,p+dx,p+dx+dz,p+dz,col.darkened(.26))
			var q:=p+Y*.002
			var u:=dx-X*rng.randf_range(.017,.04)
			var v:=dz-Z*rng.randf_range(.013,.029)
			b.quad(q,q+u,q+u+v,q+v,col)
			for r in rng.randi_range(1,5):
				var s:=q+u*rng.randf_range(.04,.77)+v*rng.randf_range(.01,.89)+Y*.002
				var w:=X*rng.randf_range(.016,.298)+Z*rng.randf_range(-.086,.072)
				b.triangle(s,s+Z*rng.randf_range(.022,.095),s+w,col.darkened(rng.randf_range(-.13,.14)))
			if rng.randf()<.26:
				var p1:=q+u*rng.randf_range(.19,.62)+Y*.004
				var steer:=X*rng.randf_range(-.12,.12)
				for m in rng.randi_range(4,8):
					var p2:=p1+Z*rng.randf_range(.096,.23)+steer+X*rng.randf_range(-.092,.092)
					b.line(p1,p2,rng.randf_range(.011,.026),dirt)
					p1=p2
	var end:=top+dz*k
	b.quad(end,end-Y*1.711,end+dx*n-Y*1.711,end+dx*n,STEEL)

func _coping(b:B,a:Vector3,c:Vector3,side:Vector3):
	var n:=ceili(a.distance_to(c)/1.43)
	for i in n:
		var s:=a.lerp(c,float(i)/n)
		var e:=a.lerp(c,(i+.99)/n)
		var ox:=YARD.lerp(ALLOY,rng.randf()*.65)
		b.beam(s-Y*.766,e-Y*.766,.276,1.39,ox.darkened(.39))
		b.beam(s-Y*.187,e-Y*.187,.297,.372,ox.darkened(.23))
		b.beam(s,e,.311,.144,ox)
		# Interrupted salvage paint and salt along the high-water mark.
		var run:=s.direction_to(e)
		var end:=s.lerp(e,.56+.16*sin(s.x*7.1+s.z))
		b.beam(s+Y*.074,end+Y*.074,.103,.015,BONE if i%3 else GOLD)
		for j in 3:
			var foot:=s.lerp(e,j/3.)+side*.14
			var toe:=s.lerp(e,(j+1.)/3.)+side*.14
			var wet:=foot-Y*(.678+.089*sin(foot.x*2.54+foot.z))
			var next:=toe-Y*(.678+.089*sin(toe.x*2.54+toe.z))
			b.quad(wet,next,next-Y*.251,wet-Y*.251,Color("324341"))
			var crust:=.612+.37*sin(11.23*wet.x-3.28*wet.z)
			if crust>.34:
				b.quad(wet,wet+Y*.046,wet.lerp(next,crust)+Y*.009,wet.lerp(next,crust),Color("86816a"))
		var joint:=s+run*.128+side*.09
		b.pipe(joint+Y*.053,joint+Y*.079,.039,STEEL,7)
		if i%2==0:
			var foot:=s.lerp(e,.561)+side*.186
			b.beam(foot+Y*.081,foot-Y*1.172,.237,.212,TIMBER)
			for y:float in [.04,-.529]:b.pipe(foot+Y*y,foot+Y*y+side*.126,.041,TAR,7)
		for j in 3:
			var q:=s.lerp(e,rng.randf_range(.07,.89))+side*.154
			b.triangle(q,q+side*.004-Y*rng.randf_range(.17,.61),q+(c-a).normalized()*.081,TIMBER)

func _bollard(b:B,p:Vector3):
	b.block(p+Y*.025,Vector3(.507,.141,.406),.051,STEEL)
	b.pipe(p+Y*.073,p+Y*.486,.127,CLAY,12)
	b.pipe(p+Y*.387,p+Y*.48,.165,GOLD,14)
	b.pipe(p+Y*.477,p+Y*.561,.20,STEEL,14)
	for j in 4:
		var q:=p+X.rotated(Y,PI*(j*.5+.25))*.221
		b.pipe(q,q+Y*.14,.028,CLAY,6)

# Pin each tyre in the clear bay between two timbers. The contact
# surface stands proud of the wet wall. A bridle runs over the cap
# to each hanger instead of crossing the coping below ground.
const FENDERS:=[Vector3(1.86,0.,6.92),Vector3(7.747,0.,6.92),Vector3(10.397,0.,6.92),
	Vector3(18.126,0.,8.15),Vector3(25.695,0.,8.15)]
const TYRE_HUB:=Z*.278-Y*.524
func _fender(b:B,cap:Vector3):
	var rubber:=Color("302d28")
	var hub:=cap+TYRE_HUB
	for j in 30:
		var a:=X.rotated(Z,TAU*j/30.)
		var c:=a.rotated(Z,TAU/30.)
		b.pipe(hub+a*.344,hub+c*.344,.097,rubber,9)
		# Sidewall bead and worn tread, each attached to the casing.
		var bead:=hub+Z*.057
		b.pipe(bead+a*.288,bead+c*.288,.026,TAR,6)
		if j%2:
			var lug:=hub+a*.43
			b.beam(lug+Z*.064+(c-a)*.067,lug-Z*.064-(c-a)*.078,.025,.047,TAR)
	for side:float in S:
		var eye:=cap+X*.236*side+Y*.087-Z*.049
		b.block(eye,Vector3(.103,.041,.129),.015,ALLOY)
		b.pipe(eye,eye+Y*.046,.026,CLAY,7)
		var roller:=eye+Z*.276
		b.pipe(eye+Y*.016,roller+Y*.016,.022,STEEL,7)
		var end:=hub+X*.214*side+Y*.273
		b.pipe(roller+Y*.018,end,.021,STEEL,7)
		b.pipe(end-Z*.111,end+Z*.109,.029,CLAY,8)
		b.pipe(end+Z*.096,end+Z*.118,.046,ALLOY,8)

func _shore(b:B):
	var sea:=B.new()
	sea.quad(Vector3(-37,WATER,-26),Vector3(37,WATER,-26),Vector3(37,WATER,28),Vector3(-37,WATER,28),Color.WHITE)
	var plane:=sea.mesh()
	water=ShaderMaterial.new()
	water.shader=Foam
	water.set_shader_parameter("deep",Color("264a4a").srgb_to_linear())
	water.set_shader_parameter("crest",Color("527a74").srgb_to_linear())
	water.set_shader_parameter("foam_colour",Color("73938d").srgb_to_linear())
	plane.material_override=water
	plane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(plane)
	var bank:=[Vector3(-33.,0.,.493),Vector3(-8.15,0.,.493),Vector3(-8.15,0.,5.53),
		Vector3(-3.52,0.,5.53),Vector3(-3.52,0.,10.43),Vector3(.07,0.,10.43),
		Vector3(.07,0.,6.92),Vector3(15.62,0.,6.92),Vector3(15.62,0.,8.15),Vector3(33.,0.,8.15)]
	for j in range(0,bank.size()-1,2):
		var a:Vector3=bank[j]
		var c:Vector3=bank[j+1]
		_quay(b,a.x,c.x,-14.91,c.z,YARD if j==2 else Color("697373"))
	for j in bank.size()-1:
		var a:Vector3=bank[j]
		var c:Vector3=bank[j+1]
		_coping(b,a,c,a.direction_to(c).cross(Y))
	for p:Vector3 in [MOORINGS[0],MOORINGS[1],Vector3(2.51,0.,6.49),Vector3(11.16,0.,6.51),
			Vector3(16.547,0.,7.64),Vector3(22.18,0.,7.666)]:
		_bollard(b,p)
	for cleat:Vector3 in FENDERS:_fender(b,cleat)
	# Faded timber ferry trestle. Continuous pilings land below low water.
	for i in 9:
		var x:=-7.824-i*2.88
		for s:float in S:
			var o:=Vector3(x,0.,2.15+s*1.219)
			if i==0:b.block(o+Y*.076,Vector3(.504,.151,.512),.045,STEEL)
			b.pipe(o-Y*(1.679 if i else 0.),o+Y*1.297,.213,TIMBER,11)
			for h:float in [-.63,.69,1.144]:
				if i or h>0.:b.pipe(o+Y*h,o+Y*(h+.111),.228,STEEL,11)
			b.beam(o-Y*(.431 if i else 0.),o+Y*1.279-Z*s*1.419,.128,.203,CLAY)
			if i:
				b.beam(o+Y*1.239,o+X*2.88+Y*(.266 if i==1 else -.413),.128,.203,STEEL)
				b.beam(o-Y*.287,o+X*2.88+Y*1.079,.131,.173,TIMBER)
		b.beam(Vector3(x,1.178,.733),Vector3(x,1.178,3.567),.249,.217,STEEL)
	for s:float in S:
		var a:=Vector3(-31.,1.42,2.15+1.329*s)
		b.beam(a,a+X*23.494,.199,.382,RED)
		b.beam(a-Y*.18,a+X*23.494-Y*.18,.339,.056,STEEL)
		for h:float in [.213,.547]:
			if s<0.:b.beam(a+Y*h,a+Y*h+X*23.495,.069,.083,ALLOY)
			else:
				b.beam(a+Y*h,a+Y*h+X*6.88,.069,.083,ALLOY)
				b.beam(a+Y*h+X*8.04,a+Y*h+X*23.495,.069,.083,ALLOY)
		for i in 21:
			var p:=a+X*(.189+1.152*i)
			if s>0. and i==6:p.x=-24.12
			if s>0. and i==7:p.x=-22.96
			b.beam(p,p+Y*.598,.061,.084,GOLD if i%3==0 else STEEL)
			b.pipe(p+Y*.05,p+Y*.05+Z*s*.127,.037,ALLOY,6)
		for i in 4:
			var u:=a+X*(.7+i*6.05)
			b.pipe(u+Y*.43,u+Y*.732,.034,CLAY)
			b.pipe(u+Y*.716,u+Y*.803,.076,BONE)
	for i in 114:
		var a:=Vector3(-31.+23.5*(i+.5)/114.,Freight.RISE-.039,2.15)
		b.beam(a-Z*1.325,a+Z*1.325,.203,.121,Color("76583f").darkened(rng.randf_range(-.116,.162)))
		for s:float in S:
			var at:=a+Z*s*.663+Y*.065
			b.line(at-X*.104,at+X*.104,.429,STEEL if i%6 else FALL)
			at+=Y*.003+Z*s*.384
			b.line(at-X*.103,at+X*.103,.058,GOLD if i%5 else BONE)

func _lift(b:B):
	# A fixed guide at each corner and a moving sill resting on four rams.
	var bed:=B.new()
	for side:float in S:
		var v:=Z*side
		var lip:=v*1.299
		bed.beam(lip-X*2.484-Y*.129,lip+X*2.484-Y*.129,.19,.298,CLAY)
		for h:float in [.189,.428]:bed.pipe(lip-X*2.381+Y*h,lip+X*2.381+Y*h,.034,ALLOY,6)
		for i in 7:
			var f:=lip+X*(i-3)*.794
			bed.beam(f,f+Y*.467,.063,.071,STEEL)
		for j:float in S:
			var foot:=DECK+X*j*2.234+v*1.59
			b.block(foot+Y*.058,Vector3(.581,.283,.503),.073,YARD)
			b.beam(foot,foot+Y*2.881,.275,.246,STEEL)
			b.beam(foot-v*.122,foot-v*.122+Y*2.668,.079,.12,ALLOY)
			b.block(foot+Y*2.717,Vector3(.473,.496,.416),.047,RED)
			for k in 6:
				var notch:=foot+Y*(.354+k*.365)
				b.beam(notch+v*.148-X*.112,notch+v*.148+X*.112,.063,.093,GOLD)
			var q:=foot-DECK-v*.295
			bed.block(q+Y*.179,Vector3(.339,.584,.189),.029,RED)
			bed.beam(q+Y*.167,q+Y*.461-X*j*.717,.14,.123,CLAY)
			# The four corner actuators have independent guides. A crosshead
			# would hide the truck and the dial whenever the cage descended.
			b.pipe(foot+Y*2.95,foot+Y*3.03,.203,ALLOY,16,.174)
			b.pipe(foot+Y*3.026,foot+Y*3.046,.107,TAR,12)
			b.pipe(foot+Y*.133+X*j*.177,foot+Y*2.652+X*j*.177,.041,ALLOY,9)
			for k in 4:
				var stud:=foot+Y*3.025+X.rotated(Y,PI*k*.5)*.136
				b.pipe(stud,stud+Y*.043,.019,STEEL,6)
			bed.pipe(q-X*.117,q+X*.117,.084,ALLOY,9)
			# Bronze scuff shoes on the moving corners face the guides.
			var shoe:=q+v*.103+Y*.16
			bed.block(shoe,Vector3(.221,.448,.039),.013,TIMBER)
			for h:float in [-.146,.146]:
				var pin:=shoe+Y*h
				bed.pipe(pin,pin+v*.034,.032,ALLOY,6)
		bed.line(lip-X*2.485-v*.678+Y*.033,lip+X*2.485-v*.678+Y*.033,.346,TAR)
	bed.block(-Y*.114,Vector3(4.973,.259,2.568),.094,ZINC)
	for i in 27:
		var a:=X*(i-13)*.184+Y*.023
		bed.line(a-Z*1.251,a+Z*1.251,.163,STEEL if i%5 else FALL)
		for s:float in S:
			var p:=a+Z*s*1.083+Y*.012
			bed.line(p-X*.081-Z*.082,p+X*.082+Z*.083,.108,GOLD if i%2 else TAR)
	Paint._stamp(bed,Y*.041,X*.161,-Z*.119,"12")
	lift=_piece(bed,"Cradle",DECK+Y*Freight.RISE)
	var head:=Vector3(-6.984,.402,4.493)
	b.block(head-Y*.217,Vector3(1.72,.448,.911),.069,STEEL)
	for s:float in S:
		var foot:=head+X*s*.536
		b.block(foot+Y*.19,Vector3(.163,.431,.408),.041,OX)
		b.pipe(foot+Y*.37-X*.144,foot+Y*.37+X*.144,.118,ALLOY,12)
		if s<0:
			b.pipe(foot-Z*.132,DECK-X*2.235+Z*1.636+Y*.304,.048,GOLD)
	var cog:=B.new()
	cog.pipe(-X*.457,X*.457,.316,RED,17)
	for i in 11:
		var q:=X*(i-5)*.064
		cog.pipe(q-X*.031,q+X*.031,.349,STEEL if i%3 else TIMBER,18)
	for s:float in S:
		var rim:=X*.429*s
		cog.pipe(rim-X*.028,rim+X*.028,.425,CLAY,18)
		for i in 6:
			var end:=(Y*.379).rotated(X,TAU*i/6.)
			cog.beam(rim+X*s*.043,rim+X*s*.043+end,.051,.041,ALLOY)
	for i in 5:
		var d:=Y.rotated(X,i*TAU/5.)
		var at:=d*.35
		cog.beam(at-X*.114,at+X*.114,.036,.035,BONE if i==0 else CLAY)
	drum=_piece(cog,"Brake",head+Y*.372)
const OX=Color("753d31")

# The raised deck can mask a survey preview at low tilt. The physical
# rail keeps its depth. Plot identifiers belong to the viewport only.
var rail_sites:={}
# The ferry rail is above the repair apron. Set the removable pit back on
# a short crib, keeping the surveyed footing and the old save coordinates.
const CRIB:=Vector3(0.,.68,-.235)
var loading_foot:Vector2
var crib:MeshInstance3D
var preview_crib:=false
var installed_crib:=false

func footing_offset(job:String,at:Vector2)->Vector3:
	return CRIB if job=="mortar" and at.is_equal_approx(loading_foot) else Vector3.ZERO

func preview_footing(job:String,at:Vector2):
	preview_crib=footing_offset(job,at)!=Vector3.ZERO
	crib.visible=preview_crib or installed_crib

func _repair_crib(at:Vector2):
	loading_foot=at
	var base:=B.new()
	base.block(Y*.274,Vector3(1.894,.642,1.691),.197,Color("746c5e"))
	base.block(Y*.599,Vector3(2.055,.157,1.746),.181,TIMBER)
	for side:float in S:
		var bar:=Z*.844*side+Y*.593
		base.beam(bar-X*.828,bar+X*.828,.094,.116,STEEL)
		for x:float in [-.739,-.422,.408,.703]:
			var lug:=bar+X*x
			base.pipe(lug,lug+Z*side*.062,.029,ALLOY,7)
	# Access from the west, along the apron rather than through the rail.
	for i in 3:
		var h:=.16*(i+1)
		var toe:=-X*(1.51-.212*i)+Y*h
		base.block(toe-Y*h*.5,Vector3(.23,h+.044,.651),.022,CLAY)
		base.beam(toe-Z*.337,toe+Z*.337,.229,.046,STEEL)
	crib=_piece(base,"QuayCrib",Vector3(at.x,0.,at.y+CRIB.z))
	crib.hide()


func masks_site(foot:Vector2)->bool:
	if not rail_sites.has(foot):return false
	var top:=Board.projected_foot(Vector3(foot.x,2.107,.812))
	return foot.y+.89>=top.y

func _working_lane(b:B,map):
	for i in [1,2,3,9]:rail_sites[map.sites[i]]=true
	for i in map.SPILL_SITES:
		var p:Vector2=map.road[i]
		var q:=Vector3(p.x,.048,p.y)
		var d:Vector2=map.road[i-1].direction_to(map.road[i+1])
		var along:=Vector3(d.x,0.,d.y)
		var side:=along.cross(Y)
		b.line(q-side*.821,q+side*.821,.329,TAR)
		for j in 17:
			var bar:=q+side*(j-8)*.098+Y*.006
			b.line(bar-along*.172,bar+along*.172,.053,ALLOY)
		for s:float in S:
			var a:=q+side*s*.867
			b.line(a-along*.291,a+along*.292,.158,TIDE.lightened(.211))
			for z:float in S:
				var corner:=a+along*z*.231
				b.line(corner-side*s*.036,corner-side*s*.592,.046,BONE)
	# Recess the two forks under the final carrier's nose.
	for j in 22:
		var plate:=Vector3(23.995+.205*j,.014,-6.199)
		b.beam(plate-Z*1.221,plate+Z*1.221,.199,.04,STEEL if j%3 else FALL)
		for s:float in S:
			var lane:=plate+Z*s*.969+Y*.024
			b.line(lane-X*.102,lane+X*.102,.079,BONE if j%5 else GOLD)
	for y in [-7.01,2.15]:
		for i in 3:
			var start:=Vector3(-25.22+i*.484,1.698 if y>0. else .049,y)
			for s:float in S:b.line(start-X*.289+Z*s*.319,start+X*.067,.096,Color("ebbf79"))

func _tank(b:B,p:Vector3,r:float,h:float,skin:Color,code:String):
	Paint._turn(b,p,Y,[[-.064,r*1.096],[.137,r*1.096],[.19,r],[.344,r],[h-.247,r],
		[h,r],[h+.293,r*.233],[h+.331,r*.233]],
		[STEEL,ALLOY,OX,skin,skin.darkened(.166),skin.lightened(.108),STEEL],42)
	for t:float in [.151,.491,.912]:
		var f:=p+Y*t*h
		b.pipe(f,f+Y*.062,r+.029,CLAY if t>.7 else STEEL,34)
	for i in 31:
		var v:=X.rotated(Y,TAU*i/31.)
		var o:=p+v*r
		b.beam(o+Y*.158,o+Y*(h-.242),.033,.048,skin.darkened(.173))
		if i%2:
			var run:=o+v*.025+Y*(h-.287)
			b.triangle(run,run+Y*.042+v.cross(Y)*.061,run+v*.008-Y*rng.randf_range(.1,.717),CLAY)
		var tip:=o+Y*h
		b.beam(tip,p+Y*(h+.298)+v*r*.24,.039,.037,ALLOY if i%2 else skin)
	var badge:=p+Y*h*.714+Z*(r+.078)
	for side:float in S:
		var stud:=badge+X*.297*side
		b.beam(stud-Z*.017,stud-Z*.163,.046,.073,STEEL)
	Local.plate(b,badge,code,.898,.243,OX,.125)
	Local.tank_access(b,p,r,h,Local.DIESEL_FACE,.137,STEEL)
	var fill:=p+Y*(h+.322)
	b.pipe(fill,fill+Y*.35,.138,RED,13)
	b.pipe(fill+Y*.294,fill+Y*.354,.176,STEEL,13)

func _receiving(b:B):
	var foot:=Vector3(22.28,0.,-2.14)
	_tank(b,foot,1.734,2.957,RED,"DIESEL")
	_tank(b,Vector3(23.62,0.,-10.05),1.497,2.356,ZINC,"RES 12")
	# The local diesel repeater has two small takeoffs on the west side.
	var at:=foot-X*2.63+Z*.412
	Local.sight(b,at,STEEL)
	for y:float in [.275,1.167]:
		var elbow:=at+Y*y-Z*.159
		b.pipe(at+Y*y-Z*.104,elbow,.026,STEEL)
		b.pipe(elbow,elbow+X*.963,.026,ALLOY)
		b.pipe(elbow+X*.712,elbow+X*.773,.051,CLAY,10)
	fuel=_piece(Local.level(Color("f1b45e")),"Diesel",at+Z*.1+Y*Local.GLASS_Y)
	var hood:=at+Y*Local.LID
	Local.cage(b,hood)
	alarm=_piece(Local.light(),"Shortfall",hood)
	var entry:=Vector3(24.68,0.,-6.2)
	for side:float in S:
		var p:=entry+Z*side*1.615
		b.block(p+Y*.168,Vector3(.611,.438,.433),.063,YARD)
		b.beam(p,p+Y*2.693,.194,.207,STEEL)
		b.beam(p+Y*1.701,p+Y*2.623-Z*side*.651,.117,.123,OX)
		b.fence(p+X*2.244,p+X*3.761,2)
		for i in 4:
			var j:=p+Y*(i*.262+.54)
			b.beam(j,j+.119*Y,.212,.231,GOLD)
		var cap:=p+Y*2.694
		b.beam(cap,cap+X*2.126,.224,.183,OX)
		b.beam(cap-Y*.646,cap+X*.738,.117,.112,STEEL)
		b.beam(cap+X*1.985,cap+X*1.985-Y*2.728,.167,.167,STEEL)
	b.beam(entry+Y*2.626-Z*1.717,entry+Y*2.626+Z*1.717,.227,.162,STEEL)
	# Pack the high side of the sloping canopy up from the portal.
	# The low end bears directly on the southern beam.
	for x:float in [0.,1.985]:
		var north:=entry+X*x-Z*1.615
		b.beam(north+Y*2.704,north+Y*2.919,.142,.129,OX)
		b.beam(north+Y*2.909,north+Z*3.23+Y*2.7,.146,.104,STEEL)
	b.roof(entry+X*1.069+Y*2.978-Z*1.826,Z*3.701-Y*.238,2.426,[RED,OX,CLAY,RED])
	var at_sign:=entry+Y*2.612+Z*1.766
	for side:float in S:
		var lug:=at_sign+X*.286*side
		b.beam(lug-Z*.018,entry+Z*1.611+Y*2.614,.057,.071,OX)
	Local.plate(b,at_sign,"BERTH 12",.982,.223,STEEL,.108)
	# High dry break-filling arm with a gravity return to the tank.
	var bent:=entry+Z*1.746-X*.669
	b.pipe(foot+Y*.378+Vector3(.976,0.,-1.304),bent+Y*.378,.119,RED)
	b.pipe(bent+Y*.364,bent+Y*2.416,.119,RED,11)
	b.pipe(bent+Y*2.408,bent+Y*2.408-Z*1.774,.116,RED,11)
	b.pipe(bent+Y*2.452-Z*1.774,bent+Y*2.26-Z*1.774,.125,TAR)
	var return_leg:=entry-X*.669-Z*1.885
	b.pipe(Vector3(23.868,.451,-8.631),return_leg+Y*.451,.125,ZINC)
	b.pipe(return_leg+Y*.451,return_leg-Y*.117,.123,FALL)
	b.sleeve(return_leg,bent,STEEL,FALL,.041)
	for z in [-2.97,-1.47]:
		b.supply(Vector3(24.858,.478,z),Vector3(32.,.478,z),.164,0.,CLAY)
		b.pipe(Vector3(24.862,.478,z),Vector3(23.,.478,z),.161,CLAY)
		b.pipe(Vector3(24.647,.349,z),Vector3(24.647,.72,z),.064,STEEL)
		var hub:=Vector3(24.647,.713,z)
		for i in 14:
			var p:=X.rotated(Y,i*TAU/14.)*.279
			b.pipe(hub+p,hub+p.rotated(Y,TAU/14.),.031,RED,6)
			if i%2==0:b.pipe(hub,hub+p,.021,CLAY,6)

func _lighter(b:B):
	# A stranded coastal tanker, held alongside for a hull repair.
	# Each frame tapers towards the bow. Salty copper marks the last draft.
	var p:=SHIP
	var stations:=[[-9.04,.815],[-8.23,1.535],[-7.63,1.837],[-6.72,1.956],
		[4.601,1.953],[6.419,1.826],[7.49,1.462],[8.95,.463],[9.481,.018]]
	for s:float in S:
		var old:=[]
		for row in stations:
			var c:Vector3=p+X*row[0]
			var width:Vector3=Z*s*row[1]
			var a:=c+width*.799-Y*1.41
			var a1:=c+width*.964-Y*.743
			var d:=c+width-Y*.42
			var edge:=c+width+Y*(.162+maxf(0,row[0]-5.1)*.067)
			var n:=c+Y*(.162+maxf(0,row[0]-5.1)*.067)
			if old:
				b.quad(old[0],a,a1,old[1],OX)
				b.quad(old[1],a1,d,old[2],CLAY)
				b.quad(old[2],d,edge,old[3],FALL)
				b.quad(old[3],edge,n,old[4],Color("665347"))
				b.beam(old[3],edge,.14,.132,CLAY)
				b.beam(old[1],a1,.082,.102,STEEL)
				# Keep an actual opening onto the stair from the trestle.
				if s>0 or row[0]<-9. or row[0]>-7.63:
					b.beam(old[3]+Y*.426,edge+Y*.426,.031,.042,ALLOY)
				var count:=ceili(edge.distance_to(old[3])/.968)
				for k in count:
					var v:=edge.lerp(old[3],k/float(count))
					if s>0 or v.x<=p.x-8.843 or v.x>=p.x-7.63:
						b.pipe(v-Y*.042,v+Y*.444,.022,ZINC)
					if k%3==0:
						b.beam(v-Y*.013,v-Y*.827-Z*s*.03,.077,.081,TIMBER)
			old=[a,a1,d,edge,n]
		b.beam(p-X*8.859+Z*.79*s,p-X*9.04,.115,.127,TIMBER)
		b.pipe(p-X*9.04+Z*.815*s+Y*.162,p-X*9.04+Z*.815*s+Y*.598,.022,ZINC)
		# Coaming, line of valves and the discharge trunk over the deck.
		var q:=p+Y*.423+Z*s*1.268
		b.supply(q-X*3.788,q+X*5.61,.111,.152,OX if s>0 else ZINC)
		for j in 3:
			var t:=q+X*(3.92-j*2.801)
			b.pipe(t-Z*.207*s,t+Z*.104*s,.083,CLAY)
			b.pipe(t,t+Y*.199,.064,ZINC)
			b.pipe(t+Y*.184,t+Y*.226,.148,RED,12)
		for x:float in [-4.3,5.62]:
			var end:=q+X*x
			b.pipe(end+Y*.016,end-Y*.282,.131,STEEL)
			if x<0:b.pipe(end,end+X*.561,.113,STEEL)
	var stern:=p-X*9.04
	b.quad(stern-Z*.818-Y*.998,stern+Z*.818-Y*.998,stern+Z*.818+Y*.172,stern-Z*.818+Y*.172,FALL)
	for j in 3:
		var q:=p+X*(3.954-2.807*j)
		b.block(q+Y*.243,Vector3(2.488,.236,1.946),.12,RED)
		b.block(q+Y*.378,Vector3(2.365,.082,1.856),.059,CLAY)
		for i in 7:
			var rail:=q+Y*.442+X*.313*(i-3)
			if abs(i-3)<=1:
				for side:float in S:b.beam(rail+Z*.59*side,rail+Z*.941*side,.061,.084,OX)
			else:b.beam(rail-Z*.941,rail+Z*.941,.061,.084,OX)
		b.pipe(q+Y*.42,q+Y*.621,.563,STEEL,17)
		b.pipe(q+Y*.62,q+Y*.677,.496,ZINC,17)
		b.pipe(q+Y*.659,q+Y*.764,.146,CLAY,12)
	var cab:=p-X*5.889
	b.block(cab+Y*.67,Vector3(3.208,1.038,2.77),.194,BONE)
	b.block(cab+Y*1.239,Vector3(3.41,.148,3.01),.191,OX)
	b.block(cab+X*.466+Y*1.672,Vector3(2.228,.739,2.98),.286,ALLOY)
	for i in 5:
		var seat:=cab-X*.331+X*i*.39+Y*1.787
		for s:float in S:b.block(seat+Z*1.498*s,Vector3(.326,.296,.079),.054,GLASS)
		b.block(cab+X*1.564+Z*(i-2)*.484+Y*1.787,Vector3(.112,.316,.421),.044,GLASS)
	b.block(cab+X*.471+Y*2.026,Vector3(2.487,.161,3.219),.292,ZINC)
	var flue:=cab-X*1.21-Z*.454
	b.pipe(flue+Y*1.311,flue+Y*2.541,.494,FALL,17,.372)
	b.pipe(flue+Y*1.952,flue+Y*2.307,.46,OX,17,.43)
	b.pipe(flue+Y*2.53,flue+Y*2.594,.311,TAR,17)
	var mast:=cab+Y*2.106+X*.716+Z*.778
	b.pipe(mast,mast+Y*1.751,.054,ALLOY,9,.023)
	b.beam(mast+Y*1.239-X*.511,mast+Y*1.239+X*.534,.057,.06,STEEL)
	b.lead(mast+Y*1.202-X*.509,cab+X*1.609+Z*1.331+Y*2.069,.183)
	_ship_skin(b)
	var boll:=p+X*6.766
	_bollard(b,boll+Y*.255)
	b.lead(boll+Y*.678,MOORINGS[0]+Y*.369,.382,.039)
	var bit:=p+X*8.809+Y*.409
	b.pipe(bit,bit+Y*.253,.099,STEEL)
	b.pipe(bit+Y*.231,bit+Y*.303,.141,OX)
	b.lead(bit+Y*.182,MOORINGS[1]+Y*.374,.324,.035)
	# Dry dock mooring stairs reach the stern. Lifelines return to deck cleats.
	var gang:=p-X*8.166-Z*.879+Y*.212
	var pier:=Vector3(-23.54,1.64,3.512)
	b.beam(gang,pier,.916,.118,TIMBER)
	for i in 19:
		var riser:=gang.lerp(pier,i/18.)+Y*.069
		b.beam(riser-X*.466,riser+X*.466,.133,.066,CLAY if i in [3,6,9,12] else YARD)
	for s:float in S:
		var start:=gang+X*s*.42
		var end:=pier+X*s*.42
		b.pipe(start+Y*.564,end+Y*.564,.029,GOLD)
		for i in 6:
			var side:=start.lerp(end,i*.2)
			b.pipe(side,side+Y*.568,.027,STEEL)
		b.beam(start,start-Z*.794-Y*.02,.116,.088,TIMBER)

func _derrick(b:B):
	var foot:=Vector3(-1.781,0.,8.317)
	for sign_:float in S:
		var a:=foot+Z*.958*sign_
		b.beam(a-X*1.338,a+X*1.343,.334,.288,YARD)
		for n:float in S:
			var end:=a+X*n*1.067
			b.beam(end,foot+Y*1.863+Z*.438*sign_+X*.39*n,.261,.287,OX)
			b.block(end+Y*.117,Vector3(.412,.212,.403),.061,STEEL)
			b.beam(end+Y*.249,foot+Y*1.583+Z*.494*sign_-X*.482*n,.111,.099,ALLOY)
	var head:=foot+Y*1.802
	b.pipe(head-Y*.217,head+Y*.07,.971,STEEL,23)
	b.pipe(head+Y*.063,head+Y*.192,.825,GOLD,23)
	b.block(head+Y*.292,Vector3(3.247,.294,2.18),.079,OX)
	b.block(head+Y*.927+X*.914,Vector3(1.293,1.033,1.955),.093,RED)
	for s:float in S:
		var hood:=head+X*.981+Z*s*.994+Y*.954
		for i in 6:
			var at:=hood+Y*(i-2)*.078
			b.beam(at-X*.426,at+X*.426,.041,.045,TAR)
	var cab:=head-X*.88+Z*.669
	b.block(cab+Y*.903,Vector3(1.033,.981,.857),.061,ALLOY)
	b.block(cab+Y*1.06,Vector3(1.069,.509,.89),.127,GLASS)
	b.block(cab+Y*1.411,Vector3(1.163,.111,.99),.071,GOLD)
	for i in 3:
		var post:=cab+Z*.443-X*.419+X*i*.412
		b.beam(post+Y*.81,post+Y*1.423,.032,.044,OX)
	var root_:=head-X*1.207+Y*.621-Z*.54
	var tip:=root_+Vector3(-5.641,2.259,2.231)
	var wire:=head+Y*2.979+X*.666
	for s:float in S:
		var a:=root_+Z*.374*s
		b.block(a-Y*.148,Vector3(.298,.131,.119),.023,STEEL)
		var c:=tip+Z*.134*s
		var pin:=wire+Z*.242*s
		b.pipe(a-Z*.073,a+Z*.072,.165,STEEL)
		b.beam(a,c,.121,.137,GOLD)
		b.beam(a+Y*.721,c+Y*.279,.087,.126,GOLD)
		var mount:=head+Y*1.467+Z*s*.621+X*1.339
		b.block(mount,Vector3(.29,.089,.285),.021,OX)
		b.beam(pin,mount,.111,.133,RED)
		b.beam(pin,head+Y*.385+Z*s*.546-X*.194,.112,.127,OX)
		b.lead(pin,c+Y*.21,.071,.036)
		for j in 13:
			var left:=a.lerp(c,j/13.)
			var right:=a.lerp(c,(j+1)/13.)
			var up:=Y*(.724-.441*j/13.)
			b.beam(left+(up if j%2 else Vector3.ZERO),right+(Vector3.ZERO if j%2 else up),.062,.062,CLAY)
			if not j%2:b.beam(left,left+up,.039,.056,TIMBER)
	b.pipe(tip-Z*.262,tip+Z*.262,.264,STEEL,16)
	b.pipe(wire-Z*.356,wire+Z*.356,.362,CLAY,16)
	b.lead(tip+Y*.259,wire+Y*.359,.066,.029)
	var winch:=head+Y*.67-X*.033
	b.pipe(winch-Z*.16,winch+Z*.16,.244,STEEL,14)
	b.lead(wire+Y*.351,winch+Y*.225,.089,.029)
	for s:float in S:b.pipe(tip+X*s*.133,tip+X*s*.103-Y*3.01,.021,TAR)
	b.block(tip-Y*3.142,Vector3(.512,.268,.423),.047,GOLD)
	b.pipe(tip-Y*3.233,tip-Y*3.682,.041,STEEL,7)
	b.pipe(tip-Y*3.682,tip-Y*3.574+X*.143,.043,OX,7)
	# Ladder up the apron face, between cab and drive.
	var sill:=foot-X*.026+Z*1.252
	for s:float in S:
		var stile:=sill+X*.191*s
		b.pipe(stile,stile+Y*2.71,.028,STEEL)
		for y:float in [.083,2.117]:
			b.pipe(stile+Y*y,stile+Y*y-Z*.257,.024,STEEL)
	for j in 11:
		var rung:=sill+Y*(j+.8)*.21
		b.pipe(rung-X*.193,rung+X*.193,.022,GOLD)

func _workshop(b:B,p:Vector3):
	# A roll-up shutter faces the turning apron. The shed's tank repair
	# rails terminate against the old block outside the machine bay.
	b.block(p+Y*.093,Vector3(7.451,.276,4.257),.126,YARD)
	b.block(p+Y*1.234,Vector3(7.291,2.137,4.01),.064,FALL)
	for s:float in S:
		var hip:=p+X*3.632*s+Y*2.293
		b.triangle(hip-Z*2.024,hip+Y*.846,hip+Z*2.024,ZINC)
		b.roof(p+Y*3.179,Z*s*2.25-Y*.865,7.628,[CLAY,OX,ALLOY,CLAY,RED,CLAY,ZINC,CLAY,OX])
		var eave:=p+Z*2.025*s
		b.beam(eave-X*3.682+Y*2.251,eave+X*3.682+Y*2.251,.163,.173,CLAY)
		for j in 17:
			var post:=eave+X*(j-8)*.445
			b.beam(post,post+Y*2.187,.093,.132,ZINC)
	for x:float in [-1.794,1.801]:
		var sill:=p+X*x+Z*2.044
		b.block(sill+Y*.991,Vector3(2.561,1.976,.181),.063,STEEL)
		for j in 11:
			var s:=sill+Y*(.269+j*.141)+Z*.106
			b.beam(s-X*1.223,s+X*1.231,.04,.132,Color("63655e") if j%3 else ZINC)
		for s:float in S:
			var q:=sill+X*1.197*s
			b.beam(q+Y*.291+Z*.13,q+Y*.724+Z*.13,.097,.113,GOLD)
			var rail:=sill+X*.578*s+Z*.149+Y*.008
			b.beam(rail,rail+Z*2.291,.058,.053,CLAY)
			for i in 6:
				var foot:=rail+Z*(i*.346+.283)-Y*.016
				b.beam(foot-X*.119,foot+X*.119,.089,.019,TIMBER)
			var buffer:=rail+Z*2.247
			b.block(buffer+Y*.041,Vector3(.156,.142,.168),.021,STEEL)
			b.beam(buffer+Y*.117-X*.068,buffer+Y*.117+X*.068,.154,.019,GOLD)
		var bar:=sill+Y*2.058+Z*.127
		for side:float in S:
			var stud:=bar+X*.243*side
			b.beam(stud-Z*.017,stud-Z*.251,.068,.067,STEEL)
		Local.plate(b,bar,"PLATE" if x<0 else "WELD",.816,.199,OX,.099)
	for i in 3:
		var vent:=p+X*(i-1)*1.864+Y*3.063
		b.pipe(vent-Y*.049,vent+Y*.309,.333,ZINC,14)
		b.pipe(vent+Y*.207,vent+Y*.267,.357,TAR,14)
		b.pipe(vent+Y*.289,vent+Y*.493,.441,CLAY,14,.198)

# Rescue ladders are on the passenger side of the capstan apron,
# each between fender piles. Marks below the tide sit on the wet face.
const RESCUE:=[Vector3(4.812,0.,6.92),Vector3(13.956,0.,6.92),Vector3(23.347,0.,8.15)]
func _rescue(b:B):
	for at:Vector3 in RESCUE:
		for s:float in S:
			var leg:=at+X*.252*s+Z*.396
			var toe:=leg-Z*.46
			b.beam(leg-Y*1.12,leg+Y*.238,.049,.051,CLAY)
			# Rolled steel return with a palm-width patch of enamel on top.
			var a:=leg+Y*.231
			var centre:=a-Z*.084
			for step in 4:
				var c:=centre+Z.rotated(X,-PI*(step+1)/8.)*.084
				b.pipe(a,c,.022,ZINC,8)
				a=c
			b.pipe(a,toe+Y*.315+Z*.084,.022,ZINC)
			b.pipe(a-Z*.083,a-Z*.209,.023,GOLD)
			centre=toe+Y*.231+Z*.084
			a=centre+Y*.084
			for step in 4:
				var c:=centre+Y.rotated(X,-PI*(step+1)/8.)*.084
				b.pipe(a,c,.022,ZINC,8)
				a=c
			b.pipe(a,toe+Y*.072,.022,ZINC,8)
			b.block(toe+Y*.079,Vector3(.109,.031,.106),.018,STEEL)
			for y:float in [-.165,-.73]:
				b.beam(leg+Y*y,leg+Y*y-Z*.271,.085,.054,ZINC)
		for i in 4:
			var rung:=at-Y*(.163+i*.275)+Z*.4
			b.beam(rung-X*.247,rung+X*.247,.083,.047,STEEL)
		var foot:=at+X*.792-Z*.384
		b.block(foot+Y*.022,Vector3(.237,.095,.277),.037,STEEL)
		b.beam(foot,foot+Y*1.088,.096,.107,ALLOY)
		var hub:=foot+Y*.683+Z*.089
		b.beam(hub+Y*.257-Z*.12,hub+Y*.257+Z*.073,.049,.051,STEEL)
		for i in 24:
			var v:=X.rotated(Z,TAU*i/24.)*.281
			b.pipe(hub+v,hub+v.rotated(Z,TAU/24.),.068,BONE if i%6<2 else RED,7)
		# No diagonal paint across the grip. A narrow tread plate takes the boot.
		var landing:=at-Z*.24
		b.block(landing-Y*.008,Vector3(.476,.053,.146),.016,ALLOY)
		for i in 4:
			var rib:=landing+Z*(i-1.5)*.031+Y*.023
			b.beam(rib-X*.216,rib+X*.216,.011,.011,STEEL)

# Riveted waterline plates, dipped draft numbers and inspection bolts.
# The streaks follow the hull's two slopes rather than hanging vertically.
func _ship_skin(b:B):
	for s:float in S:
		var along:=Vector3(11.321,0.,-.003*s)
		var sheer:=SHIP-X*6.72+Z*s*1.956
		for i in 13:
			var q:=sheer+along*(i/13.)+Z*s*.004
			var d:=along/13.
			var edge:=q-Y*.418
			var low:=edge-Y*.326-Z*s*.069
			var paint:=FALL.lightened(.021+.074*absf(cos(i*3.77)))
			b.quad(edge,edge+d,edge+d+Y*.504,edge+Y*.504,paint)
			# Stagger seams between courses. The salt terminates at the
			# old draught where the steel alternates between wet and dry.
			b.quad(low,low+d,low+d+Y*.052+Z*s*.011,low+Y*.052+Z*s*.011,Color("959982"))
			for j in 3:
				var rivet:=edge+Z*s*.007+Y*(.067+.146*j)
				b.pipe(rivet-Z*s*.011,rivet+Z*s*.016,.026,ALLOY,6)
			var toe:=edge+Z*s*.008+Y*.478+d*(.41+.23*sin(i*1.64))
			b.triangle(toe,toe+d*.129,toe-Y*(.144+.306*absf(cos(i*7.1))),OX)
		for i in 5:
			var at:=sheer+along*.118-Y*(.071+i*.076)+Z*s*.017
			b.quad(at,at+Y*.032,at+Y*.032+X*(.116 if i%2 else .189),at+X*(.116 if i%2 else .189),BONE)
	for j in 3:
		var cap:=SHIP+X*(3.954-2.807*j)+Y*.673
		for i in 8:
			var bolt:=cap+X.rotated(Y,TAU*i/8.)*.412
			b.pipe(bolt,bolt+Y*.036,.028,ALLOY,6)
		for s:float in S:
			var hinge:=cap+X*.556*s-Y*.119
			b.beam(hinge-Z*.117,hinge+Z*.117,.107,.079,CLAY)
	# A weathered board makes the hull number visible on canvas paint.
	var plate:=SHIP-X*5.623+Y*.767+Z*1.401
	Local.plate(b,plate,"H 21",.747,.256,FALL,.141)
	var roof:=SHIP-X*5.427+Y*2.108
	for i in 2:
		var fan:=roof-X*.719-Z*(i*.481-.12)
		b.block(fan+Y*.04,Vector3(.512,.094,.373),.024,STEEL)
		for j in 4:
			var slat:=fan+Y*.094+Z*((j-1.5)*.077)
			b.beam(slat-X*.209,slat+X*.209,.043,.039,ALLOY)
	# One launch-side lifeline, with the aerial staying across the roof.
	var p:=roof-Z*1.468
	for s:float in S:
		b.beam(p+X*s*.826,p+Y*.273+X*s*.826,.044,.045,CLAY)
	b.pipe(p+X*.845+Y*.266,p-X*.845+Y*.266,.029,ALLOY,7)

func _fittings(b:B,map):
	_workshop(b,Vector3(6.7,0.,-8.67))
	b.bay(Vector3(-22.8,0.,-1.947),[OX,CLAY,ZINC,STEEL,CLAY])
	for row in [Vector3(-8.98,0.,-8.79),Vector3(17.88,0.,2.98)]:
		for i in 5:
			var centre:Vector3=row+X*(i-2)*1.137+Y*.671
			b.block(centre-Y*.611,Vector3(.977,.151,1.891),.044,TIMBER)
			for s:float in S:
				var p:=centre+X*.408*s-Y*.471
				b.beam(p-Z*.777,p+Z*.777,.123,.14,CLAY)
				for z:float in S:
					var nut:=p+Z*.718*z
					b.pipe(nut+Y*.061,nut+Y*.103,.036,STEEL,6)
			b.pipe(centre-Z*.671,centre+Z*.671,.464,STEEL,20)
			for j in 16:
				var u:=centre+Z*(j-7.5)*.069
				b.pipe(u,u+Z*.061,.484,CLAY if i%2 else ZINC,19)
			for sign_:float in S:
				var q:=centre+Z*.612*sign_
				b.pipe(q-Z*.057,q+Z*.057,.536,OX if i<2 else YARD,22)
				b.pipe(q-Z*.106,q+Z*.106,.16,TAR,12)
				for m in 7:
					var f:=q+Z*.064*sign_
					b.beam(f,f+X.rotated(Z,m*TAU/7)*.441,.045,.054,TIMBER)
	for p in [Vector3(-20.,0.,-1.851),Vector3(16.72,0.,5.73),Vector3(21.54,0.,3.337)]:
		b.pump_motor(p)
	for track in [[Vector2(7.29,-3.691),Vector2(10.941,-3.067),Vector2(13.661,-2.36)],
		[Vector2(14.209,-.683),Vector2(16.04,.461),Vector2(18.47,.789)],
		[Vector2(-24.4,-7.42),Vector2(-23.56,-8.841),Vector2(-19.89,-10.171),Vector2(-12.81,-10.55)]]:
		_FDWear.new(true).tracks(b,track,-.012,YARD,TIMBER,int(track[0].x*56.))
	b.fence(Vector3(-29.,0,-11.847),Vector3(-2.486,0,-12.019),13)
	b.fence(Vector3(10.931,0,-12.163),Vector3(27.652,0,-12.071),8)
	b.park(Vector3(-18.947,-.018,-9.938),-.031,0,OX)
	b.park(Vector3(21.366,-.018,5.63),-.38,1,TIDE)
	b.park(Vector3(12.269,-.021,-9.621),.914,2,ZINC)

func build_site(map):
	rng.seed=121034
	var b:=B.new()
	b.fixed_upright=true
	_shore(b)
	_lift(b)
	_lighter(b)
	_derrick(b)
	_working_lane(b,map)
	_repair_crib(map.sites[2])
	_receiving(b)
	_fittings(b,map)
	_apron(b)
	_rescue(b)
	_hose_stores(b)
	_yard_stock(b,preload("res://src/regional/workyards.gd").dock)
	fixed_surface.add_child(b.finish("Pier"))
	contact=Rigs._shadow_mesh()
	add_child(contact)
	contact.hide()
	var marker:=B.new()
	marker.pipe(Vector3.ZERO,Y*.111,.23,GOLD,14)
	var chock:=_piece(marker,"BrakeFlag",DECK+Vector3(-2.233,2.976,-1.59))
	marks.append(chock)

class Actor extends Node3D:
	var bed:=Workshop.Bed.new()
	var key:String
	var unit:float
	var sighted:=true
	var last_hp:=0
	var last_impact:=-12.
	func _init(job:String,shade:MeshInstance3D):
		key=job
		bed.assemble(BODY.get_meta("quay")[key])
		add_child(bed)
		var tower:=not LENGTH.has(key)
		var basis:=Basis(Y,PI)
		unit=.42 if tower else LENGTH[key]/bed.limits.size.x
		var point:=bed.limits.get_center()
		point.y=bed.limits.position.y
		var axes:=basis.scaled(Vector3.ONE*unit)
		bed.transform=Transform3D(axes,-(axes*point))
		if not tower:
			Workshop.Trim.fit(bed.paint,key,bed.transform)
			bed.enamel.set_shader_parameter("char_level",.94)
		bed.contact=shade.duplicate()
		add_child(bed.contact)
		bed.mark(bed.transform,-.002,true)

	func fire(t,tier_:int):
		bed.finish(tier_,0.,0.)
		var t0:=1.-float(t.get("stroke",0.))/.42
		var sweep:=sin(PI*t0)*(1.2-.66*t0)
		for j in bed.joints:
			match j.kind:
				"needle":j.swing(Basis(Z,1.065-sweep*2.45))
				"beam":j.swing(Basis(Z,.061-sweep*.184))
				"look":j.swing(Basis(Y,-.271+.341*sweep))

	func run(e,time:float,tier_:int):
		if e.hp<last_hp:last_impact=time
		last_hp=e.hp
		var hit:=1.-smoothstep(.012,.112,time-last_impact)
		bed.finish(tier_,hit,clampf(1.-float(e.hp)/e.max_hp,0.,1.))
		bed.loose_plate(e.distance)
		for j in bed.joints:
			match j.kind:
				"wheel":j.swing(Basis(Z,fposmod(e.distance/(j.radius*unit),TAU)))
				"look":j.swing(Basis(Y,.121*sin(e.distance*.68)))
				"guard":j.visible=e.get("secured",false)
				"plate":j.visible=e.armor>=j.radius
				"alarm":j.visible=e.warning>0. and sin(time*19.)>.01

func _mount(id:int,key:String)->Actor:
	var shape:Actor=hardware.get(id)
	if shape and shape.key!=key:
		shape.free()
		shape=null
	if not shape:
		shape=Actor.new(key,contact)
		hardware[id]=shape
		add_child(shape)
	shape.sighted=true
	return shape

func post_model(_job:String)->Node3D:
	var post:=Actor.new("scale1",contact)
	post.bed.contact.hide()
	return post

func sync_local(g,time:float):
	_clear_stock(g.towers)
	if session!=g.get_instance_id():
		session=g.get_instance_id()
		for shape in hardware.values():shape.free()
		hardware.clear()
		arrival=-99.
		last_stock=g.water
	if raided(g,last_stock):arrival=time
	last_stock=g.water
	fuel.scale.y=maxf(.001,float(g.water)/g.starting_water())
	alarm.visible=time-arrival<.88
	lift.position.y=Freight.RISE*(1.-g.rules.fraction)
	drum.rotation.x=g.rules.fraction*5.451
	marks.front().visible=g.rules.held>0. or g.rules.queued or g.rules.latch>0.
	for body in hardware.values():body.sighted=false
	installed_crib=false
	for t in g.towers:
		if footing_offset(t.type,Vector2(t.x,t.z))!=Vector3.ZERO:installed_crib=true
		if t.type!="scale":continue
		var key:="scale1" if t.level==1 else "scale%d%d"%[t.level,t.branch]
		var rig:=_mount(-t.id,key)
		rig.position=Vector3(t.x,.019,t.z)
		rig.fire(t,tier)
		preload("res://src/shift_hands.gd").attend(rig,t.type,t.level,t.branch,t,time)
	crib.visible=preview_crib or installed_crib
	for e in g.enemies:
		if e.type not in ["sling","shop"]:continue
		var rig:=_mount(e.id,e.type)
		rig.position=Vector3(e.x,e.height+.041,e.z)
		rig.rotation.y=-e.angle
		rig.run(e,time,tier)
		preload("res://src/haul_trim.gd").ride(rig,e,time,g.map.id)
	for id in hardware.keys():
		if not hardware[id].sighted:
			hardware[id].free()
			hardware.erase(id)
	advance(time)

func advance(time:float):
	if water:water.set_shader_parameter("clock",time)

func set_quality(mode:int):
	tier=mode

func _apron(b:B):
	# A buried feed crosses beneath the short approach. Keep the wash
	# points and rollers off the moving lift and the timber trestle.
	var valve:=Vector3(26.65,.43,2.685)
	var tap:=Vector3(26.65,.478,-1.47)
	# The old pump could read as embedded in the lower fence at Low.
	# Move the entire skid back. Both suction and delivery stay in the bay.
	var skid:=valve-X*.954-Y*.436
	b.pump_motor(skid)
	b.pipe(skid+Y*.423+X*.483,valve,.089,STEEL)
	var strain:=Vector3(26.65,.447,7.791)
	b.pipe(strain,strain-Y*1.65,.121,STEEL,14)
	for side:float in S:
		var boll:=Vector3(24.348,0,3.546+1.853*side)
		b.block(boll+Y*.165,Vector3(.228,.42,.253),.036,YARD)
		b.pipe(boll,boll+Y*.759,.071,OX,9)
		b.pipe(boll+Y*.59,boll+Y*.713,.079,GOLD,9)
		b.fence(boll+X*.283,boll+X*4.684,3)
		# Each return dives under the chain link. No pipes through posts.
		var bore:=Vector3(valve.x,.43,boll.z)
		var upper:=bore-Z*.441
		var lower:=bore+Z*.441
		b.sleeve(upper,lower,STEEL,CLAY,.013)
		b.pipe(upper,upper-Y*.511,.114,STEEL)
		b.pipe(lower,lower-Y*.511,.114,STEEL)
		if side<0.:
			var rest:=tap.lerp(upper,.43)
			b.pipe(tap,upper,.112,CLAY)
			b.beam(rest-Y*.483,rest-Y*.087,.181,.236,TIMBER)
			b.pipe(lower,valve,.112,CLAY)
		else:
			b.pipe(valve,upper,.104,STEEL)
			b.pipe(lower,strain,.104,STEEL)
	# Out-of-service discharge line behind the welding shed.
	for k in 2:
		var a:=Vector3(-30.,.451,-11.117+k*.371)
		var c:=Vector3(-7.35,.451,-11.051+k*.373)
		b.supply(a,c,.133,0.,ZINC if k else RED)
		b.pipe(c+Y*.039,c-Y*.512,.149,STEEL)
	for j in 3:
		var foot:=Vector3(-4.83+j*1.795,.09,-10.853)
		b.block(foot+Y*.067,Vector3(1.603,.377,.957),.05,STEEL)
		for s:float in S:
			var pad:=foot+Y*.254+X*.433*s
			b.pipe(pad,pad+Y*.981,.337,RED if j==2 else TIDE,17)
			for dy:float in [.19,.61,.931]:
				b.pipe(pad+Y*dy,pad+Y*(dy+.038),.368,STEEL,15)
			b.pipe(pad+Y*.977,pad+Y*1.037,.091,GOLD)
	for p in [Vector3(-21.61,-.016,-3.643),Vector3(17.91,-.016,1.108),Vector3(-8.97,-.016,-7.408)]:
		for i in 12:
			var a:Vector3=p+X*(i-5.5)*.381
			b.line(a,a+X*.177-Z*.204,.096,Color("be9967"))
	for j in 9:
		var at:=Vector3(2.032+j*1.299,-.012,5.975)
		b.line(at,at+X*.738,.061,BONE)
	for q in [Vector3(-9.01,0,-6.79),Vector3(17.654,0,.454),Vector3(-23.176,0,-4.267)]:
		var point:Vector3=q-Y*.014
		b.line(point-X*.888,point+X*.888,.58,STEEL)
		for s:float in S:
			var lip:=point+Z*.276*s+Y*.002
			b.line(lip-X*.886,lip+X*.886,.031,YARD)
		for i in 17:
			var u:=point+Y*.004+X*(i-8)*.098
			b.line(u-Z*.26,u+Z*.26,.059,FALL)
	# Service track around the roller store.
	for track in [[Vector2(12.,1.61),Vector2(13.412,.396),Vector2(18.22,.623),Vector2(22.282,1.538),Vector2(22.517,4.75)],
		[Vector2(-24.679,-7.011),Vector2(-24.92,-5.517),Vector2(-23.87,-4.241),Vector2(-20.631,-4.721)],
		[Vector2(14.057,-3.85),Vector2(12.761,-5.58),Vector2(12.824,-8.792)]]:
		for s:float in S:
			var row:=[]
			for step:Vector2 in track:row.append(step+Vector2(.146,.198)*s)
			_FDWear.new(true).tracks(b,row,-.008,YARD,TIMBER,72+int(s*2))

func _hose_stores(b:B):
	# Suction hose rack facing the maintenance lane. The central
	# triangle between the road and depot stays clear for the crew.
	for point:Vector3 in [Vector3(8.219,DRIVE,-3.948),Vector3(-.979,DRIVE,-8.984)]:
		for face:float in [-1.,1.]:
			var stanchion:=point+X*face*.837
			b.block(stanchion,Vector3(.353,.148,1.023),.022,YARD)
			b.beam(stanchion-Z*.437,stanchion+Z*.437,.119,.174,STEEL)
			for edge:float in [-1.,1.]:
				var toe:=stanchion+Z*.413*edge
				b.beam(toe,toe+Y*1.186,.083,.094,CLAY)
				b.beam(toe+Y, toe+Y*1.154,.087,.1,GOLD)
			b.beam(stanchion+Z*.431+Y*.679,stanchion-Z*.431+Y*.679,.081,.079,STEEL)
		for j in 2:
			for k in 2:
				var centre:=point+Y*(.293+.622*j)+Z*(.374*k-.187)
				var end:=centre+X*(1.196+.133*sin(j+k))
				b.pipe(centre-X*1.216,end,.184,STEEL if k==j else Color("453f3a"),16)
				b.pipe(end-X*.124,end,.199,CLAY,16)
				b.pipe(end,end+X*.009,.14,Color("242325"),16)
