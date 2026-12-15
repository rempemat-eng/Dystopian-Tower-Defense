extends RefCounted
## Haul Board, unissued jobs. Static studies only. Draw in shop metres
## before applying the same compression used on the haul road.
const ENTRIES := {
	"trike":["Water trike","bike",["Can round","Wash drum","Tank tender"]],
	"sedan":["Depot sedan","buggy",["Chief clerk","Gate marshal","Line surveyor"]],
	"van":["Service van","hauler",["Tyre shop","Joint crew","Motor pool"]],
	"bus":["Crew bus","hauler",["Day shift","Quarry shuttle","Night shift"]],
	"train":["Road train","boss",["Town draw","Kiln return","Split load"]]
}
const P=preload("res://src/props.gd")
const Body=preload("res://src/coachwork.gd")
const Shop=preload("res://src/buggy.gd")
const Steel=preload("res://src/fittings.gd")
const Ticket=preload("res://src/dispatch.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const TAR:=Color("252527")
const GLASS:=Color("20333a")
const SKY:=Color("577077")
const IRON:=Color("524941")
const TIN:=Color("958b7b")
const RUST:=Color("87452d")
const OXIDE:=Color("ad5234")
const PRIMER:=Color("74564b")
const BONE:=Color("dccdac")
const OCHRE:=Color("c28b42")
const BLUE:=Color("4d7081")
const PINE:=Color("316260")
const LENS:=Color("fff0cd")
const AMBER:=Color("e79938")
const LEATHER:=Color("684332")
var p:=P.new()
var mark:=0

static func fit(key:String,variant:int,model:Node3D)->void:
	var study:=new()
	study.mark=variant
	var unit:=Shop.UNIT
	match key:
		"trike":
			study._trike()
			unit=.333
		"sedan":
			study._sedan()
			unit=.291
		"van":study._van()
		"bus":study._bus()
		"train":study._train()
		_:return
	for child in model.get_children():
		if child is Node3D:child.visible=false
	var sheet:P=study.p
	for i in sheet.verts.size():
		sheet.verts[i]*=unit
		sheet.colors[i]=sheet.colors[i].srgb_to_linear()
	var batch:=sheet.mesh(true)
	batch.name="Study"
	model.add_child(batch)

func _box(x:float,y:float,z:float,l:float,h:float,w:float,c:Color):
	p.box(Vector3(x,y,z),Vector3(l,h,w),c)

func _rod(a:Vector3,b:Vector3,r:float,c:Color,n:=4):
	Body.tube(p,a,b,r,c,n)

func _strip(at:Vector3,u:Vector3,v:Vector3,c:Color):
	Shop.plate(p,at,u,v,c)

func _wheels(x:float,r:float,outer:float,hub:Color,mudguard:Color,tread:=.24):
	for s:float in [-1.,1.]:
		var axle:=Vector3(x,r,0)
		Body.wheel(p,axle,s,r,outer-tread,outer,hub if s<0 else hub.darkened(.12),12)
		Body.arch(p,axle+Z*s*(outer+.014),r+.032,s,mudguard)

# Two crossed sets of flat bars over the glass. Cut every diagonal to
# the opening rather than letting a continuous grille obscure the driver.
func _mesh(at:Vector3,u:Vector3,v:Vector3,n:int):
	for hand:float in [-1.,1.]:
		var dx:=hand*v.length()/u.length()
		for j in range(-n,n+1):
			var x:=float(j)/n*(1.+absf(dx))*.91
			var a:=clampf(((-hand)-x)/dx,-1.,1.)
			var b:=clampf((hand-x)/dx,-1.,1.)
			var low:=at+u*(x+a*dx)+v*a
			var high:=at+u*(x+b*dx)+v*b
			var edge:=u.normalized()*.011
			p.quad(low-edge,low+edge,high+edge,high-edge,TIN if hand>0 else IRON)

# Joined rings give sloping shoulders rather than stacked boxes.
func _shell(rows:Array,paints:Array):
	var prev:=PackedVector3Array()
	for i in rows.size():
		var r:Array=rows[i]
		var rim:=Shop.deck(r[0],r[1],r[2],r[3],r[4])
		if i:p.band(prev,rim,paints[i-1])
		prev=rim
	p.cap(prev,paints.back())

func _bottle(at:Vector3,r:float,h:float,c:Color):
	Body.collar(p,at,h,r,c,9)
	for height:float in [.22,.77]:
		Body.tube(p,at+Y*h*height,at+Y*(h*height+.037),r+.009,IRON,9)
	Body.collar(p,at+Y*h+X*r*.55,.041,r*.18,TIN,6)

func _beacon(at:Vector3):
	Body.collar(p,at,.054,.106,IRON,8)
	Body.collar(p,at+Y*.053,.142,.096,AMBER,8,.073)

func _spare(at:Vector3,n:Vector3,r:float):
	Steel._shaft(p,at,at+n*.194,r,TAR,-1,14)
	Shop.disk(p,at+n*.197,n,r*.64,TIN,11)
	Shop.disk(p,at+n*.201,n,r*.43,IRON,10)
	var tang:=Z if absf(n.x)>.5 else X
	_strip(at+n*.208,tang*.041,n.cross(tang)*r,OCHRE)

func _rack(at:Vector3,length:float,width:float,height:float):
	var across:=Z*width*.5
	var along:=X*length*.5
	for s:float in [-1.,1.]:
		var a:=at+across*s
		_rod(a-along+Y*height,a+along+Y*height,.038,IRON)
		_rod(a-along+Y*.062,a+along+Y*.062,.033,TIN)
		for t:float in [-1.,0.,1.]:
			_rod(a+along*t-Y*.015,a+along*t+Y*height,.043,RUST)
		_rod(at+along*s-across+Y*height,at+along*s+across+Y*height,.045,IRON)
		_rod(at+along*s-across+Y*.059,at+along*s+across+Y*.059,.056,IRON)

# A courier has lost the pillion and gained the rear axle of a handcart.
# The load stays between its wheels. No wide outriggers at the shoulders.
func _trike():
	var paint:Color=[OCHRE,BLUE,OXIDE][mark]
	var frame:Color=[BLUE,OXIDE,PINE][mark]
	_wheels(-.834,.304,.622,mark_colour(),frame,.16)
	_box(-.863,.691,0,.921,.093,1.211,IRON)
	_box(-.849,.314,0,.125,.099,1.01,TAR)
	_box(-.809,.555,0,.296,.248,.487,RUST)
	_box(-.04,.475,0,1.573,.126,.247,frame)
	_box(.306,.531,0,.297,.239,.25,IRON)
	_box(.035,.801,0,.568,.122,.241,LEATHER)
	for i in 4:_strip(Vector3(.307,.471+i*.052,.129),-X*.115,Y*.011,TIN)
	var front:=Vector3(.99,.354,0)
	Steel._shaft(p,front-Z*.071,front+Z*.071,.354,TAR,-1,14)
	var old:=front-X*.382
	for i in 7:
		var end:=front+Y.rotated(Z,1.57-.436*i)*.393
		if i:p.quad(old-Z*.102,end-Z*.102,end+Z*.102,old+Z*.102,paint)
		old=end
	for s:float in [-1.,1.]:
		var out:=Z*s
		Shop.disk(p,front+out*.073,out,.241,IRON,12)
		Shop.disk(p,front+out*.078,out,.105,TIN)
		_rod(front+out*.093,Vector3(.734,1.116,.093*s),.039,TIN,5)
		_rod(Vector3(.736,1.106,.104*s),Vector3(.609,1.145,.389*s),.027,IRON)
		_rod(Vector3(.783,.902,.083*s),Vector3(.299,.438,.095*s),.048,frame)
		_rod(Vector3(-.839,.321,.369*s),Vector3(.206,.414,.09*s),.043,TIN)
		var leg:=Vector3(.319,.714,.188*s)
		_rod(Vector3(.042,.915,.11*s),leg,.109,IRON,6)
		_rod(leg,Vector3(.152,.361,.205*s),.086,LEATHER,6)
		var elbow:=Vector3(.372,1.114,.292*s)
		_rod(Vector3(.266,1.348,.168*s),elbow,.104,paint,6)
		_rod(elbow,Vector3(.619,1.144,.349*s),.084,LEATHER,6)
		_box(-1.32,.713,.443*s,.045,.074,.139,OXIDE)
	_rod(Vector3(.813,.996,0),Vector3(.981,.996,0),.13,frame,8)
	Shop.disk(p,Vector3(.982,.996,0),X,.127,LENS)
	var jacket:=p.ring(.044,.846,0,.139,.203,8)
	for row in [[.093,1.047,.167,.177,paint],[.132,1.145,.159,.186,BONE],
			[.248,1.402,.179,.249,paint],[.298,1.477,.132,.112,paint],
			[.369,1.527,.171,.134,IRON],[.389,1.675,.165,.142,GLASS],
			[.36,1.762,.12,.119,BONE],[.36,1.797,.059,.07,frame]]:
		var rim:=p.ring(row[0],row[1],0,row[2],row[3],8)
		p.band(jacket,rim,row[4])
		jacket=rim
	p.cap(jacket,BONE)
	_strip(Vector3(.502,1.696,0),X*.109,Z*.15,BONE)
	var floor:=Vector3(-.863,.737,0)
	match mark:
		0:
			for i in 3:
				var can:=floor+Z*(i-1)*.33
				Body.press(p,can+Y*.249,Vector3(.586,.516,.307),[PINE,BLUE,TIN][i],.044)
				_rod(can-X*.134+Y*.537,can+X*.134+Y*.537,.038,IRON)
			_box(-.89,.978,0,.769,.058,1.129,LEATHER)
		1:
			_bottle(floor-Z*.241,.221,.622,OXIDE)
			_bottle(floor+Z*.241,.221,.622,BLUE)
		2:
			Steel._shaft(p,floor+Y*.337-Z*.462,floor+Y*.337+Z*.462,.326,BLUE,-1,12)
			for s:float in [-1.,1.]:
				Body.tube(p,floor+Y*.337+Z*s*.272,floor+Y*.337+Z*s*.318,.339,TIN,12)
			Body.collar(p,floor+Y*.643,.073,.115,PINE)
	_box(-.854,.859,.589,.878,.246,.038,frame)
	Ticket.ticket(p,Vector3(-.84,.861,.611),-X*.179,Y*.105,2+mark)

func mark_colour()->Color:
	return [RUST,TIN,OCHRE][mark]

func _mirror(base:Vector3,s:float,length:float):
	var tip:=base+Z*length*s+Y*.104
	_rod(base,tip,.029,IRON)
	p.box(tip,Vector3(.097,.163,.153),TAR)
	_strip(tip-X*.052,Y*.062,Z*.054,TIN)

func _lights(x:float,h:float,across:float,width:float):
	_strip(Vector3(x,h,0),-Z*across,Y*.178,TAR)
	for i in 4:
		_strip(Vector3(x+.007,h+.081*(i-1.5),0),-Z*across*.941,Y*.014,TIN)
	for s:float in [-1.,1.]:
		var pnt:=Vector3(x+.01,h,(across+width*.534)*s)
		_strip(pnt,-Z*width*.47,Y*.113,TAR)
		_strip(pnt+X*.006,-Z*width*.408,Y*.072,LENS)
		_strip(pnt+X*.012+Z*width*s*.322,-Z*width*.086,Y*.066,AMBER)

# The officer's car is still a coachbuilt four-door. Keep the long bonnet,
# nickel strips, thin rear pillars and a matching set of tyres.
func _sedan():
	var paint:Color=[Color("343e43"),Color("455c58"),Color("77503c")][mark]
	var top:Color=[BONE,OCHRE,Color("b8aa8c")][mark]
	_box(0,.294,0,4.265,.184,1.353,TAR)
	_shell([[-2.238,2.256,.293,.805,.203],[-2.312,2.327,.471,.879,.18],
		[-2.351,2.302,.726,.917,.152],[-2.322,2.24,.911,.896,.201],
		[-2.263,2.181,.993,.818,.161]],[paint.darkened(.27),paint,paint,paint])
	_shell([[-1.797,1.102,.971,.815,.188],[-1.189,.586,1.522,.701,.178],
		[-1.132,.531,1.581,.662,.174],[-.941,.412,1.623,.542,.135]],
		[GLASS,top,top])
	# The raked front and back screens have a painted border along the seal.
	var glass:=Vector3(.844,1.253,0)
	var rake:=Vector3(-.23,.25,0)
	_strip(glass+X*.008,-Z*.531,rake,SKY)
	_strip(glass+X*.114-Y*.115,-Z*.532,rake*.519,GLASS)
	_mesh(glass+X*.026,-Z*.521,rake*.967,5)
	for s:float in [-1.,1.]:
		var side:=Z*s
		var sill:=Vector3(-.24,.738,.925*s)
		_strip(sill,-X*s*2.015,Y*.024,TIN)
		_strip(sill+Y*.078,-X*s*1.872,Y*.031,top)
		for row in [[-1.62,-1.022,.103],[-.313,-.302,.072],[.917,.409,.047]]:
			var foot:=Vector3(row[0],.984,.814*s)
			_rod(foot,Vector3(row[1],1.53,.702*s),row[2],paint)
		for door:float in [-1.127,-.268,.832]:
			var handle:=Vector3(door,.792,.934*s)
			_strip(handle-X*.045-Y*.174,X*.011,Y*.223,TAR)
			if door<0:_strip(handle+X*.128-Y*.135,-X*s*.078,Y*.017,TIN)
		_mirror(Vector3(.681,1.033,.803*s),s,.176)
		_box(1.56,1.005,.456*s,1.144,.031,.043,TIN)
		_box(-2.344,.708,.556*s,.048,.151,.336,OXIDE)
		_box(-2.161,.384,.779*s,.181,.197,.117,TAR)
		# Clear hood stripe next to the dispatch emblem.
		_strip(Vector3(1.611,1.001,.289*s),X*.501,Z*.031,top)
	_wheels(-1.476,.349,.953,TIN,paint)
	_wheels(1.483,.349,.953,TIN,paint)
	_lights(2.327,.649,.435,.279)
	_box(2.34,.421,0,.13,.154,1.725,TIN)
	_box(-2.325,.44,0,.135,.133,1.687,IRON)
	Ticket.ticket(p,Vector3(1.646,1.015,0),X*.326,Z*.204,7+mark)
	Ticket.ticket(p,Vector3(.288,.596,.934),-X*.19,Y*.119,7+mark)
	_rod(Vector3(-1.991,.965,-.488),Vector3(-2.264,1.801,-.488),.017,IRON)
	match mark:
		0:
			# Twin loudhailers carry the clerk's order across the scale.
			_box(-.139,1.663,0,.34,.086,1.151,IRON)
			for z:float in [-.388,.388]:
				var horn:=Vector3(.286,1.816,z)
				Steel._shaft(p,horn-X*.51,horn,.094,BONE,.187,10)
				Shop.disk(p,horn+X*.003,X,.155,TAR,10)
			_beacon(Vector3(-.146,1.707,0))
		1:
			_box(.057,1.712,0,.318,.186,1.279,TAR)
			for s:float in [-1.,1.]:
				_box(.058,1.754,.436*s,.33,.159,.431,AMBER)
				_box(2.425,.591,.473*s,.096,.692,.077,IRON)
			_box(2.434,.859,0,.082,.074,1.281,TIN)
			_mesh(Vector3(-.796,1.227,.777),X*.341,Y*.201-Z*.043,4)
		2:
			_rack(Vector3(-.322,1.62,0),1.312,1.123,.206)
			_spare(Vector3(-.473,1.689,0),Y,.347)
			_beacon(Vector3(.189,1.686,-.33))
			for j in 3:
				var tool:=Vector3(-1.06,1.865,.414+.048*j)
				_rod(tool,tool+X*1.474,.049,OCHRE if j==1 else TIN,6)

# Windscreen, split mirrors and the diagonal catch rails fitted at the
# service depot. The two uprights take contact before a lamp or radiator.
func _cab_face(x:float,y:float,w:float,h:float,rake:float,bar:Color):
	var foot:=Vector3(x+.014,y,0)
	var slope:=(Y*h-X*rake)*.5
	_strip(foot+slope,-Z*w,slope,GLASS)
	_strip(foot+slope*1.785+X*.008,-Z*w*.992,slope*.17,SKY)
	_mesh(foot+slope+X*.029,-Z*w*.927,slope*.934,6)
	_rod(foot+X*.042,foot+slope*2.+X*.042,.04,bar)
	for s:float in [-1.,1.]:
		var base:=foot+Z*w*.801*s
		_rod(base+X*.04,base+X*.04-Z*.428*s+slope*.34,.022,IRON)
		_mirror(base+Z*.147*s,s,.246)
	_box(x-rake+.063,y+h+.021,0,.211,.066,w*2.25,bar)

func _bumper(x:float,y:float,width:float,paint:Color):
	_box(x,y,0,.176,.204,width*2.,IRON)
	_box(x+.049,y+.113,0,.127,.056,width*1.981,TIN)
	for s:float in [-1.,1.]:
		_box(x+.051,y+.284,width*.714*s,.117,.626,.097,paint)
		_strip(Vector3(x+.091,y,s*width*.491),Z*.157+Y*.044,Y*.049,BONE)
	_box(x+.069,y+.532,0,.119,.079,width*1.573,IRON)

func _ladder(at:Vector3,length:float):
	for side:float in [-1.,1.]:
		p.box(at+Z*side*.233,Vector3(length,.094,.069),TIN)
	for i in 9:
		var rung:=at+X*(i-4)*length*.112
		_rod(rung-Z*.233,rung+Z*.233,.034,BONE)
	for side:float in [-1.,1.]:
		var point:=at+X*length*side*.277+Y*.051
		_strip(point,X*.057,Z*.293,LEATHER)

# Sliding side door, short bonnet and rain gutter. All three fitters can
# reach their work through the side or rear without lowering the roof kit.
func _van():
	var enamel:Color=[PINE,Color("496f76"),Color("5a7064")][mark]
	var patch:Color=[TIN,OCHRE,OXIDE][mark]
	_box(-.12,.342,0,5.286,.204,1.657,TAR)
	_shell([[-2.892,2.731,.383,.926,.192],[-2.932,2.784,.697,1.022,.142],
		[-2.904,2.732,1.276,1.003,.19],[-2.823,2.636,1.37,.957,.174]],
		[IRON,enamel,enamel])
	_shell([[-2.901,2.21,1.335,.995,.124],[-2.858,1.647,2.244,.911,.149],
		[-2.774,1.608,2.392,.871,.198],[-2.589,1.51,2.456,.728,.177]],
		[BONE,enamel,BONE])
	_cab_face(2.222,1.337,.789,.878,.531,enamel)
	_lights(2.775,1.,.517,.313)
	_bumper(2.824,.56,1.01,patch)
	_wheels(-1.857,.399,1.061,patch,IRON,.28)
	_wheels(1.862,.403,1.061,TIN,enamel,.27)
	for s:float in [-1.,1.]:
		var side:=Z*s
		var post:=Vector3(.911,1.377,1.004*s)
		var up:=Y*.777-side*.071
		var mid:=post+X*.336+up*.5
		_strip(mid,-X*s*.391,up*.5,GLASS)
		_strip(mid+up*.325+side*.007,-X*s*.389,up*.123,SKY)
		p.quad(post+X*.723,post+X*1.147,post+X*.684+up,post+X*.617+up,GLASS)
		_strip(post-X*.113,Y*.781-side*.069,X*.047,enamel)
		_strip(Vector3(-.263,.977,1.025*s),-X*s*1.041,Y*.264,patch)
		_strip(Vector3(-.997,1.106,1.036*s),-X*s*1.721,Y*.062,BONE)
		_strip(Vector3(-1.973,1.678,.982*s),-X*s*.621,Y*.269-side*.022,enamel)
		for i in 5:
			_strip(Vector3(-2.372+.179*i,1.684,.989*s),X*.019,Y*.184-side*.015,IRON)
		_box(-.24,.426,1.059*s,1.612,.085,.176,TIN)
		_box(.57,1.438,1.02*s,.189,.071,.089,TAR)
		_box(-2.876,1.078,.852*s,.161,.317,.133,OXIDE)
		Shop.wear(p,Vector3(-.946,.839,1.03*s),X*.548,Y*.161,RUST)
		_strip(Vector3(-.475,2.239,.932*s),X*2.224,Y*.032,TIN)
	# The painted open-end spanner is visible with the door shut.
	var spanner:=Vector3(-.631,1.578,.997)
	_rod(spanner,spanner+X*.683+Y*.337-Z*.029,.089,IRON)
	for s:float in [-1.,1.]:
		var jaw:=spanner+X*.661+Y*.323-Z*.029
		_rod(jaw,jaw+X*.143+Y*.112*s,.066,IRON)
	Ticket.ticket(p,Vector3(1.213,1.119,1.046),-X*.185,Y*.139,mark+3)
	_rack(Vector3(-.65,2.452,0),3.589,1.462,.232)
	_ladder(Vector3(-.527,2.584,-.459),3.656)
	_beacon(Vector3(1.127,2.476,.562))
	match mark:
		0:
			_spare(Vector3(-1.648,2.534,.208),Y,.376)
			_spare(Vector3(-.798,2.534,.208),Y,.376)
			_box(.253,2.707,.191,.982,.356,.563,RUST)
			_spare(Vector3(-2.91,1.464,0),-X,.373)
		1:
			for s:float in [-1.,1.]:
				var root:=Vector3(-2.301,2.726,.273+.201*s)
				Steel._shaft(p,root,root+X*2.312,.179,OXIDE if s>0 else PINE,-1,10)
				for j in 2:
					_rod(root+X*(.438+j*1.471),root+X*(.555+j*1.471),.193,IRON,10)
			_box(.519,2.697,.21,.734,.312,.583,OCHRE)
		2:
			var hub:=Vector3(-1.465,2.935,.238)
			Steel._shaft(p,hub-Z*.304,hub+Z*.305,.343,LEATHER,-1,12)
			for s:float in [-1.,1.]:
				Steel._shaft(p,hub+Z*.309*s,hub+Z*.356*s,.407,OXIDE,-1,12)
				Shop.disk(p,hub+Z*.362*s,Z*s,.102,TIN)
			_box(.18,2.804,.153,1.282,.548,.713,enamel)
			_box(.19,3.083,.154,1.288,.072,.734,IRON)

# Folded dispatch bike in two retaining forks on the tail platform.
func _carrier():
	var center:=Vector3(-3.876,1.013,0)
	p.box(center-Y*.286,Vector3(.529,.124,2.027),IRON)
	for s:float in [-1.,1.]:
		var hub:=center+Z*s*.601
		Steel._shaft(p,hub-X*.058,hub+X*.058,.258,TAR,-1,10)
		Shop.disk(p,hub-X*.06,-X,.162,TIN)
		_rod(hub,center+Y*.183,.055,OXIDE)
		_rod(hub,center+Z*s*.361+Y*.466,.033,TIN)
		_rod(hub-X*.117-Y*.29,hub-X*.086+Y*.359,.05,OCHRE)
	_box(center.x,1.453,0,.211,.136,.581,LEATHER)
	_box(center.x,1.251,0,.309,.187,.281,GLASS)

# Glazing follows the long waist of a coach. Small broken curtains and
# paired headrests separate it from an extended delivery van.
func _bus():
	var coat:Color=[Color("9b4430"),OCHRE,Color("395462")][mark]
	var stripe:Color=[BONE,Color("705948"),OXIDE][mark]
	_box(.017,.434,0,6.934,.269,1.776,TAR)
	_shell([[-3.645,3.657,.413,1.081,.205],[-3.637,3.709,.72,1.16,.179],
			[-3.583,3.632,1.517,1.149,.193],[-3.57,3.629,1.691,1.149,.19],
			[-3.508,3.425,2.591,1.1,.176],[-3.458,3.347,2.762,1.038,.222],
			[-3.344,3.294,2.84,.913,.248],[-3.21,3.201,2.896,.67,.293]],
		[IRON,coat,stripe,BONE,stripe,BONE,BONE])
	_wheels(-2.023,.452,1.192,TIN,IRON,.294)
	_wheels(2.043,.452,1.192,OCHRE if mark==1 else TIN,coat,.294)
	_cab_face(3.633,1.701,.931,.847,.186,coat)
	_lights(3.693,.966,.536,.358)
	_bumper(3.725,.559,1.095,IRON)
	_box(3.472,2.681,0,.124,.257,1.423,TAR)
	for i in 3:
		_strip(Vector3(3.541,2.679,(i-1)*.294),Z*.076+Y*.032,Y*.068,AMBER)
	for s:float in [-1.,1.]:
		var out:=Z*s
		var up:=Y-out*.051
		for i in 7:
			var window:=Vector3(-2.904+i*.863,2.121,1.139*s)
			_strip(window,-X*s*.391,up*.369,TAR)
			_strip(window+out*.006,-X*s*.352,up*.332,GLASS)
			_strip(window+out*.012+up*.236,-X*s*.351,up*.064,SKY)
			if i in [1,4,6]:
				p.triangle(window+out*.013-X*.346+up*.311,window+out*.013-X*.077+up*.311,
					window+out*.013-X*.341-up*.309,PRIMER if mark else TIN)
			else:
				_strip(window+out*.011-up*.24-X*.088,-X*s*.101,up*.099,IRON)
		# Boarding door ahead of the front wheels. White edges on the
		# fold and a low step tell the player which end opens.
		var door:=Vector3(2.953,1.481,1.174*s)
		_strip(door,-X*s*.416,Y*1.021,TAR)
		for h:float in [-1.,1.]:
			var leaf:=door+X*h*.188+out*.008
			_strip(leaf,-X*s*.158,Y*.976,GLASS)
			_strip(leaf+out*.004,-X*s*.023,Y*.97,TIN)
		_box(2.941,.401,1.174*s,.854,.097,.266,TIN)
		_strip(Vector3(-.336,1.518,1.162*s),-X*s*2.807,Y*.045,BONE)
		for j in 3:
			var panel:=Vector3(-.909+.871*j,.831,1.17*s)
			_strip(panel,-X*s*.416,Y*.252,coat.lightened(.062*j))
			_strip(panel+out*.01+Y*.117,-X*s*.105,Y*.031,IRON)
		for j in 5:
			_strip(Vector3(-3.061,.866+.098*j,1.16*s),-X*s*.275,Y*.025,IRON)
		Shop.wear(p,Vector3(-1.191,.622,1.185*s),X*.541,Y*.19,RUST)
	Ticket.ticket(p,Vector3(.938,1.294,1.183),-X*.262,Y*.17,5+mark)
	_carrier()
	match mark:
		0:
			_rack(Vector3(-1.324,2.883,0),3.185,1.437,.373)
			for i in 4:
				var bag:=Vector3(-2.421+i*.719,3.076,.039)
				Body.press(p,bag,Vector3(.713,.334+.063*(i%2),1.183),[IRON,BLUE,OCHRE,RUST][i],.096)
				p.box(bag+Y*.21,Vector3(.069,.038,1.271),LEATHER)
			_spare(Vector3(1.027,2.899,0),Y,.452)
		1:
			# The quarry shuttle brings the overlapping steel sun canopy.
			for i in 3:
				_box(-1.972+i*1.796,2.982,0,.079,.304,1.711,IRON)
			Body.press(p,Vector3(-.208,3.127,0),Vector3(6.005,.089,2.267),TIN,.029)
			for i in 7:_strip(Vector3(-.213,3.179,(i-3)*.318),X*2.931,Z*.026,PRIMER)
			_mesh(Vector3(-1.16,2.13,1.164),X*1.955,Y*.32-Z*.017,10)
		2:
			for x:float in [-2.219,-.311,1.807]:
				Body.press(p,Vector3(x,2.951,0),Vector3(1.127,.179,1.204),BLUE,.061)
				for j in 5:
					_strip(Vector3(x+.152*(j-2),3.046,0),X*.032,Z*.467,TAR)
			_beacon(Vector3(2.741,2.901,0))
			for j in 3:_bottle(Vector3(-3.063+j*.532,2.85,.746),.195,.453,IRON)

func _tank(x:float,length:float,r:float,ink:Color,cover:Color):
	var mid:=Vector3(x,1.206+r,0)
	var axis:=X*length
	var a:=mid-axis*.5
	var end:=mid+axis*.5
	var last:=Steel._loop(a,X,r*.716,16)
	p.cap(last,IRON)
	for row in [[.041,.941],[.086,1.],[.914,1.],[.959,.941],[1.,.716]]:
		var ring:=Steel._loop(a+axis*row[0],X,r*row[1],16)
		p.band(last,ring,ink if row[0]<=.914 else ink.darkened(.143))
		last=ring
	p.cap(last,TIN)
	for s:float in [-1.,1.]:
		var band:=mid+axis*.293*s
		Body.tube(p,band-X*.055,band+X*.055,r+.029,IRON,16)
		var pad:=mid+Z*r*s
		# Replacement quarter sheets on deep saddles protect the lower
		# tank from ballast spray. The fill ledge stays accessible.
		_box(band.x,1.281,0,.254,.399,r*1.901,IRON)
		for k in 3:
			var part:=pad+X*(k-1)*length*.274-Y*r*.446
			var wall:Color=cover if k!=1 else cover.lightened(.109)
			Body.press(p,part,Vector3(length*.267,r*.986,.134),wall,.037)
			_strip(part+Z*.074*s+Y*.309,-X*s*length*.123,Y*.036,BONE)
			Shop.wear(p,part+Z*.079*s-Y*.242-X*length*.095,X*.286,Y*.254,RUST)
		var ladder:=a+X*.246+Z*s*(r+.062)
		for dx:float in [-.15,.15]:
			_rod(ladder+X*dx-Y*.931,ladder+X*dx+Y*.665,.043,TIN)
		for j in 5:
			var rung:=ladder+Y*(.308*j-.768)
			_rod(rung-X*.153,rung+X*.152,.038,IRON)
	var cap:=mid+Y*(r-.031)
	Body.collar(p,cap,.207,.263,IRON,12)
	Body.collar(p,cap+Y*.194,.081,.316,cover,12)
	for s:float in [-1.,1.]:
		var step:=cap+Z*.552*s
		_box(step.x,step.y,step.z,length*.825,.105,.373,TIN)
		for j in 3:
			var peg:=step+X*length*.381*(j-1)
			_rod(peg-Y*.272,peg+Y*.379,.033,IRON)
		_rod(step-axis*.381+Y*.377,step+axis*.381+Y*.377,.034,RUST)

# A short rigid tank draws a second bowser on a pivoted drawbar. Leave
# daylight above the pin and six loose chain links beside it.
func _train():
	var cab:Color=[Color("b44e2e"),PRIMER,BLUE][mark]
	var skirt:Color=[PINE,RUST,Color("746449")][mark]
	var body:Color=[BONE,Color("857b70"),Color("925848")][mark]
	_box(2.817,.776,0,5.166,.317,1.896,IRON)
	_box(-3.144,.824,0,4.131,.291,1.87,RUST)
	for x:float in [1.633,-3.147]:
		_box(x,1.039,0,2.778 if x>0 else 4.359,.157,2.19,TAR)
	for x:float in [-4.311,-2.067,.903,2.066,4.643]:
		_wheels(x,.494,1.219,TIN if x>0 else RUST,skirt,.378)
	for s:float in [-1.,1.]:
		var start:=Vector3(-1.633,.749,.714*s)
		var eye:=Vector3(-.172,.754,.072*s)
		_rod(start,eye,.113,TIN)
		_rod(eye,Vector3(.793,.728,.591*s),.121,IRON)
		var prev:=Vector3(-1.163,.901,.779*s)
		for i in range(1,7):
			var t:=i/6.
			var next:=Vector3(-1.163+t*1.594,.89-.427*sin(PI*t),.779*s)
			var loop:Vector3=(Z*s if i%2 else Y)*.067
			_rod(prev,prev.lerp(next,.5)+loop,.029,TIN)
			_rod(prev.lerp(next,.5)+loop,next,.029,TIN)
			_rod(prev,prev.lerp(next,.5)-loop,.029,IRON)
			_rod(prev.lerp(next,.5)-loop,next,.029,IRON)
			prev=next
	Steel._drum(p,Vector3(-.186,.634,0),.319,.157,OXIDE,-1,8)
	_shell([[3.092,5.296,.765,1.019,.157],[3.08,5.326,1.186,1.181,.169],
			[3.082,5.284,2.014,1.167,.159],[3.172,5.126,2.933,1.08,.155],
			[3.298,5.022,3.066,1.005,.198]],[skirt,cab,cab,cab])
	_cab_face(5.289,2.017,.979,.869,.133,TIN)
	_lights(5.323,1.413,.561,.398)
	_bumper(5.417,.824,1.19,skirt)
	for s:float in [-1.,1.]:
		var out:=Z*s
		var pane:=Vector3(4.19,2.461,1.147*s)
		_strip(pane,-X*s*.837,Y*.374-out*.035,GLASS)
		_strip(pane+out*.008,-X*s*.059,Y*.379-out*.035,TIN)
		_mesh(pane+out*.023,-X*s*.802,Y*.348-out*.035,6)
		_box(3.734,1.514,1.185*s,.938,.607,.073,skirt)
		_box(3.592,.589,1.136*s,.716,.117,.398,TIN)
		_bottle(Vector3(2.941,1.207,.986*s),.122,1.929,IRON)
		_rod(Vector3(2.941,3.109,.986*s),Vector3(2.719,3.296,.986*s),.109,TIN,8)
		_beacon(Vector3(4.122,3.066,.72*s))
	Ticket.ticket(p,Vector3(3.749,1.534,1.232),-X*.231,Y*.186,7+mark)
	_tank(1.501,2.481,.868,body,skirt)
	_tank(-3.203,4.031,.929,body if mark!=2 else TIN,skirt)
	match mark:
		0:
			# White service fleet keeps its platforms clear and its twin
			# standpipes bundled down the centre line.
			for s:float in [-1.,1.]:
				Steel._shaft(p,Vector3(3.413,3.19,.17*s),Vector3(4.943,3.19,.17*s),.114,TIN,-1,10)
		1:
			# Kiln trucks wear a corrugated heat shield on the return tank.
			_box(-3.197,3.491,0,3.41,.088,1.46,PRIMER)
			for j in 9:
				_box(-3.197,3.547,(j-4)*.166,3.311,.061,.069,TIN)
			_rack(Vector3(4.098,3.081,0),1.408,1.678,.303)
			_spare(Vector3(4.082,3.162,0),Y,.491)
		2:
			# Split-load run carries two hose chests and a sealed sample case.
			for x:float in [-4.168,-2.289]:
				Body.press(p,Vector3(x,3.342,0),Vector3(1.121,.586,.911),BLUE,.081)
				for s:float in [-1.,1.]:
					_box(x+s*.375,3.647,0,.094,.036,.872,BONE)
			_rack(Vector3(4.118,3.061,0),1.537,1.726,.184)
			_box(4.186,3.391,0,1.147,.479,1.346,skirt)
