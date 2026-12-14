extends "res://src/yard_steel.gd"
## Waterworks kit. One cached surface for each moving part. The portrait and
## the placement ghost both use the same geometry as the working machine.
const HEIGHT := {"repeater":.574,"arc":.754,"mortar":.209,"winch":.468,"flare":.827}
var _parts := {}
var _surface := StandardMaterial3D.new()

func _init():
	_surface.vertex_color_use_as_albedo = true
	_surface.roughness = 1.
	_surface.cull_mode = BaseMaterial3D.CULL_DISABLED

func spawn(key:String,container:Node,branch:int) -> Node3D:
	var type := key.left(-1)
	var level := int(key.right(1))
	var variant := key+str(branch) if level>1 else key
	var rise := 1.+.17*(level-1)
	var k := 1.+.085*(level-1)
	if not _parts.has(variant):
		var base := Props.new()
		var top := Props.new()
		var extra := Props.new()
		match type:
			"repeater": _ratchet(base,top,extra,level,branch)
			"arc": _gap(base,top,extra,level,branch)
			"mortar": _stovepipe(base,top,extra,level,branch)
			"winch": _winch(base,top,extra,level,branch)
			"flare": _glass(base,top,extra,level,branch)
		var radius := 0.
		for v in base.verts:
			radius = maxf(radius,Vector2(v.x,v.z).length())
		var width := .87*k/radius
		_parts[variant] = [_finish(base,Vector3(width,rise,width)),_finish(top,Vector3.ONE*k),
			_finish(extra,Vector3.ONE*k) if level>1 else null]
	var model := Node3D.new()
	model.name = key
	container.add_child(model)
	var parts:Array = _parts[variant]
	_mount(model,"Plinth",parts[0])
	var head := _mount(model,"Head",parts[1])
	head.position.y = HEIGHT[type]*rise
	if level>1:
		var attachment := _mount(head,"Fittings",parts[2])
		if type=="repeater" and branch==0:
			attachment.position.y = .398*k
	return model

func _mount(parent:Node,label:String,mesh:Mesh) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.name = label
	part.mesh = mesh
	part.material_override = _surface
	parent.add_child(part)
	return part

static func _finish(p:Props,scale:Vector3) -> ArrayMesh:
	for i in p.colors.size():
		p.colors[i] = p.colors[i].srgb_to_linear()
		p.verts[i] *= scale
		p.normals[i] = (p.normals[i]/scale).normalized()
	var instance := p.mesh(true)
	var mesh := instance.mesh as ArrayMesh
	instance.free()
	return mesh

# Open timber watch deck. The sheet patches close in the taller upgrades,
# leaving daylight under the first platform and a clear ladder opening.
static func _deck(p:Props,l:int,sky:bool):
	var landing:=Y*.502
	for s:float in [-1.,1.]:
		for e:float in [-1.,1.]:
			var post:=Vector3(.602*s,0,.471*e)
			p.box(post+Y*.064,Vector3(.181,.128,.168),SLAB)
			p.box(post+Y*.29,Vector3(.084,.37,.083),BARK)
			_strut(p,post+Y*.173,post+landing-X*s*.224,.046,PINE)
			_strut(p,post+Y*.208,post+landing-Z*e*.217,.039,WOOD)
			var corner:=Vector3(.68*s,0,.536*e)
			_strut(p,corner+landing-Y*.067,corner+landing+Y*.331,.025,STEEL)
			if l==3:
				var foot:=corner*1.148
				p.box(foot+Y*.019,Vector3(.106,.041,.107),IRON)
				_strut(p,foot,corner+landing,.037,STEEL)
		p.box(landing+Vector3(0,-.054,.508*s),Vector3(1.419,.081,.071),WOOD)
		p.box(landing+Vector3(.619*s,-.063,0),Vector3(.076,.089,1.145),BARK)
		_strut(p,Vector3(.606*s,.096,.498),Vector3(-.6*s,.454,.51),.042,IRON if s>0 else PINE)
		_strut(p,Vector3(.626*s,.11,.48),Vector3(.62*s,.456,-.477),.042,WOOD)
		_strut(p,Vector3(.68*s,.826,-.541),Vector3(.68*s,.826,.541),.021,RUST)
	for i in 12:
		var at:=landing+Z*((i-5.5)*.096)+X*(.012*sin(i*4.26))
		_face(p,at,X*.714,-Z*.0466,[PINE,WOOD,WOOD,BARK,WOOD][i%5])
	_face(p,landing-Y*.01,X*.694,-Z*.562,BARK)
	for h:float in [.675,.827]:
		_strut(p,Vector3(-.678,h,-.536),Vector3(.679,h,-.536),.021,IRON)
	_rib(p,Vector3(-.671,.658,-.111),Z*.376,Y*.145,WATER)
	# A canted bottom rung and polished ladder edges at the points of wear.
	for s:float in [-1.,1.]:
		var x:float=-.366+.111*s
		_strut(p,Vector3(x,0,.713),Vector3(x,.676,.582),.029,WOOD)
		_strut(p,Vector3(x,.47,.623),Vector3(x,.668,.586),.031,PINE)
	for i in 6:
		var rung:=Vector3(-.368,.067+.1*i,.712-.019*i)
		_strut(p,rung-X*.134,rung+X*.134,.025,PINE if i%3 else WOOD)
	_case(p,Vector3(-.465,.51,-.211),.137,.097,.163,OLIVE)
	for i in (3 if l==1 else 1):
		_sack(p,landing+Vector3(-.585,0,.368-.295*i),-Z*.16,X*.078,.112,CLOTH if i==1 else SACK)
	if l==1:
		for i in 5:
			var at:=landing+Vector3(.496-.331*(i%3)-.155*int(i>2),.063*int(i>2),.475-.019*cos(i))
			_sack(p,at,X*.182,Z*.109,.121,SACK if i%2 else Color("ae9169"))
	else:
		_rib(p,Vector3(.247,.256,.538),X*.35,Y*.199,STEEL,11)
		_rib(p,Vector3(.666,.616,.013),-Z*.47,Y*.136,OXIDE)
		_rib(p,Vector3(-.668,.251,.101),Z*.362,Y*.171,MAIN)
		_rib(p,Vector3(.252,.638,-.514),X*.301,Y*.124,RUST)
		_face(p,Vector3(.135,.324,.577),X*.19,Y*.076,PETROL)
		_stamp(p,Vector3(.135,.324,.583),X*.153,Y*.046,"DP / 06")
		for i in 2:
			var at:=Vector3(.107+.368*i,.612,.577)
			_panel(p,at,X*.187,Y*(.162 if l==3 else .135),.025,OXIDE if i==0 else IRON)
			for s:float in [-1.,1.]:
				_disk(p,at+X*.144*s+Y*.083+Z*.005,Z,.012,EDGE,5)
		_stamp(p,Vector3(.107,.6,.585),X*.128,Y*.048,"R-0"+str(l))
		_case(p,Vector3(-.468,.686,-.211),.124,.094,.146,STEEL)
		if l==2:
			var slope:=X*.223-Y*.058
			var hood:=Vector3(-.444,.932,-.27)
			_face(p,hood,slope,-Z*.263,MAIN)
			_face(p,hood+Y*.004-Z*.114,slope,-Z*.023,PAINT)
			_stamp(p,hood+Z*.063+Y*.008,slope*.317,-Z*.072,"06")
			for z:float in [-.501,-.024]:
				_strut(p,Vector3(-.65,.491,z),Vector3(-.65,.996,z),.024,IRON)
		else:
			_rib(p,Vector3(-.167,.269,.532),X*.071,Y*.143,RUST,3)
			_case(p,Vector3(-.491,.506,.101),.124,.081,.142,OLIVE)
			for s:float in [-1.,1.]:
				var pole:=Vector3(.632*s,.481,-.516)
				_strut(p,pole,pole+Y*.586,.026,STEEL)
				_strut(p,pole+Y*.368,pole+Y*.576+Z*.181,.021,IRON)
			var old:=Vector3.ZERO
			for i in 13:
				var pt:=Vector3(-.668+.111*i,1.091-.067*sin(PI*i/12.)+.007*cos(i*2.7),-.368)
				if i:
					var drop:=Vector3(0,-.073,-.296)
					var canvas:=WATER if i<3 or i>10 else PAINT if i==10 else SACK
					p.quad(old,pt,pt+drop,old+drop,canvas)
					_strut(p,old,pt,.012,BARK)
				old=pt
	if sky and l>1:
		_dish(p,Vector3(-.417,1.183,-.361),.278 if l==3 else .244)
		if l==3:_dish(p,Vector3(.377,1.088,-.393),.212)
		_wire(p,[Vector3(-.42,1.161,-.37),Vector3(-.367,.697,-.313),Vector3(-.178,.562,0)],.024,SOOT)

static func _dish(p:Props,hub:Vector3,r:float):
	_strut(p,Vector3(hub.x,.503,hub.z),hub,.042,STEEL)
	var axis:=Vector3(.364,.81,.465).normalized()
	var x:=Y.cross(axis).normalized()
	var y:=axis.cross(x)
	var center:=hub+axis*.064
	var old:=x*r
	for i in range(1,21):
		var v:=(x*r).rotated(axis,TAU*i/20.)
		p.quad(center+old,center+v,center+v*.908,center+old*.908,PAINT)
		if i%2==0:_strut(p,hub,center+v,.012,STEEL)
		if i%5==0:_strut(p,center+v,center+axis*.138,.014,IRON)
		old=v
	for i in range(-4,5):
		var u:=i*.2
		var reach:=sqrt(1.-u*u)*r*.93
		var row:=center+y*r*u
		var col:=center+x*r*u
		_face(p,row,x*reach,y*.004,EDGE)
		_face(p,col+y*.003,y*reach,-x*.004,STEEL)
	_disk(p,center+axis*.138,axis,.034,OXIDE)

static func _ratchet(p:Props,t:Props,f:Props,l:int,b:int):
	_deck(p,l,b==1)
	_turn(p,Y*.501,Y,[[0,.242],[.041,.235],[.043,.194],[.073,.192]],[IRON,STEEL,STEEL],12)
	_turn(t,Vector3.ZERO,Y,[[0,.128],[.134,.097]],[PETROL],10)
	var pivot:=Y*.398
	for s:float in [-1.,1.]:
		var pin:=pivot+Vector3(0,-.033,.089*s)
		for x:float in [-.138,.118]:
			_strut(t,Vector3(x,.031,.096*s),pin,.046,STEEL if x>0 else IRON)
		_turn(t,pin,Z*s,[[0,.061],[.044,.062],[.048,.032]],[EDGE,IRON],8)
	var stock:=pivot-X*.061
	_panel(t,stock+Y*.066,X*.281,-Z*.087,.128,IRON)
	_panel(t,stock+Y*.109-X*.061,X*.215,-Z*.078,.05,RED)
	_face(t,stock+Y*.113-X*.044,X*.074,-Z*.053,EDGE)
	_face(t,stock+Y*.117-X*.138,X*.026,-Z*.077,PAINT)
	var bin:=Vector3(-.132,.098,.216)
	_strut(t,Y*.069,bin,.046,STEEL)
	_case(t,bin,.142,.081,.159,OLIVE)
	_seal(t,bin+Y*.081+Z*.084,X*.071,Y*.059)
	for i in 10:
		var u:=i/9.
		var link:=pivot+Vector3(-.154-.032*sin(PI*u),-.138+.182*sin(1.69*u),.257-.194*u)
		_strut(t,link-X*.053,link+X*.053,.026,BRASS if i%3 else RUST)
	if l==1 or b==1:
		_turn(t,pivot,X,[[.169,.058],[.394,.049],[.398,.029],[.721,.029],[.726,.042],[.792,.042],[.794,.027]],
			[STEEL,IRON,IRON,STEEL,IRON,SOOT],10)
		for i in 4:
			var v:=pivot+X*(.218+i*.048)
			_turn(t,v,X,[[0,.061],[.023,.061]],[IRON],8,false)
	if l==1:return
	var finish:=OXIDE if b==0 else MARINE
	for s:float in [-1.,1.]:
		var guard:=pivot+Vector3(.089,-.046,.187*s)
		_panel(t,guard,(Z*.102+X*.047*s),-Y*.152,.031,finish)
		_strut(t,guard+Y*.154-Z*.114-X*.049*s,guard+Y*.154+Z*.114+X*.049*s,.021,EDGE)
		if l==3:
			_panel(t,pivot+Vector3(-.081,-.069,.321*s),X*.143,Y*.153,.029,IRON if b==0 else WATER)
			for j in 3:
				_face(t,pivot+Vector3(-.19+.046*j,.09,.304*s),X*.012,-Z*.022,MUSTARD)
	if b==0:
		var reach:=.799 if l==2 else .947
		for j in 6:
			var ofs:=Y.rotated(X,TAU*j/6)*.062
			_turn(f,ofs,X,[[.194,.024],[reach,.023]],[STEEL if j%2 else IRON],7)
			_disk(f,ofs+X*(reach+.003),X,.015,SOOT,6)
		for x:float in [.161,reach-.167]:
			_turn(f,X*x,X,[[0,.103],[.027,.103],[.027,.094],[.079,.094]],[EDGE,STEEL,IRON],12)
		if l==3:
			_turn(f,X*.394,X,[[0,.091],[.042,.094],[.061,.098]],[IRON,COPPER],12,false)
			var drum:=pivot-X*.383-Z*.154
			_turn(t,drum,X,[[0,.126],[.029,.142],[.283,.142],[.309,.126]],[EDGE,IRON,EDGE],14)
			for x:float in [.049,.228]:
				_turn(t,drum+X*x,X,[[0,.147],[.024,.147]],[STEEL],12,false)
			_face(t,drum+X*.17+Y*.146,X*.09,-Z*.049,RED)
	else:
		_turn(f,pivot-X*.32,X,[[0,.097],[.103,.104],[.134,.074]],[MAIN,EDGE],10)
		if l==3:
			_turn(f,pivot,X,[[.215,.079],[.388,.072],[.451,.05]],[RED,MAIN],10)
			for i in 3:
				_turn(f,pivot+X*(.251+i*.043),X,[[0,.082],[.021,.082]],[IRON],8,false)

# Low inspection pit, poured in sections. Keep the front break in the
# parapet and the timber walk-in visible from the survey camera.
static func _stovepipe(p:Props,t:Props,f:Props,l:int,b:int):
	p.box(Y*.028,Vector3(1.419,.056,1.094),IRON)
	for x in 4:
		for z in 3:
			_face(p,Vector3((x-1.5)*.352,.06,(z-1)*.361),X*.174,-Z*.179,SLAB if (x+z)%3 else STEEL)
		var block:=Vector3((x-1.5)*.342,.255,-.463)
		p.box(block,Vector3(.338,.435,.151),SLAB if x%2 else STEEL)
		p.box(block+Y*.213,Vector3(.332,.046,.176),WOOD)
		_strut(p,block+Z*.089-Y*.092,block+Z*.089+Y*.186,.021,IRON)
		_sack(p,block+Y*.234,X*.171,Z*.079,.093,SACK)
	_face(p,Vector3(-.228,.327,-.366),X*.143,Y*.071,PETROL)
	_stamp(p,Vector3(-.228,.327,-.356),X*.115,Y*.043,"M 04")
	for s:float in [-1.,1.]:
		for i in 4:
			_sack(p,Vector3(.632*s,.064,.361-.197*i),-Z*.117,X*.079,.119,SACK if i%2 else CLOTH)
		p.box(Vector3(.579*s,.132,.018),Vector3(.042,.143,.861),WOOD)
		if l>=2:
			_rib(p,Vector3(.663*s,.23,-.047),-Z*.378*s,Y*.102,OXIDE if b==0 else WATER)
		if l==3:
			_strut(p,Vector3(.69*s,.051,-.478),Vector3(.69*s,.635,-.478),.037,STEEL)
			_strut(p,Vector3(.69*s,.582,-.478),Vector3(.69*s,.466,-.163),.028,IRON)
	for i in 6:
		_sack(p,Vector3(-.557+.227*i,.055,.505+.009*sin(i*4.)),X*.135,Z*.073,.104,SACK if i%3 else CLOTH)
		if i>0:_sack(p,Vector3(-.692+.225*i,.136,.479),X*.127,Z*.076,.102,SACK)
		if i<4:_strut(p,Vector3(-.48+.066*i,.054,.503),Vector3(-.568+.066*i,.019,.707),.055,PINE)
	_case(p,Vector3(-.45,.069,-.177),.084,.145,.167,OLIVE)
	_case(p,Vector3(-.444,.068,.172),.083,.147,.151,OXIDE)
	_case(p,Vector3(.454,.069,.192),.082,.117,.156,STEEL)
	_case(p,Vector3(-.45,.243,-.177),.084,.127,.144,OLIVE)
	for i in 3:
		_turn(p,Vector3(.462,.072,-.048-i*.101),Y,[[0,.039],[.175,.038],[.202,.034]],[OLIVE,MUSTARD],6)
	_turn(p,Y*.062,Y,[[0,.325],[.052,.321],[.093,.252],[.147,.223]],[IRON,STEEL,IRON],10)
	var axis:=Vector3(.329,.944,0).normalized()
	var o:=-X*.125
	for s:float in [-1.,1.]:
		var knee:=o+axis*.454+Z*.093*s
		var toe:=Vector3(.204,.009,.175*s)
		_strut(t,toe,knee,.051,PETROL)
		_strut(t,toe,o+axis*.14+Z*.08*s,.032,IRON)
		_disk(t,knee+Z*.036*s,Z*s,.045,EDGE)
	_turn(t,o,axis,[[0,.133],[.264,.133],[.297,.122],[.635,.113],[.733,.121],[.764,.121]],
		[IRON,STEEL,OLIVE,PAINT,STEEL],14,false)
	for offset:float in [.291,.445,.63,.736]:
		_turn(t,o+axis*offset,axis,[[0,.138],[.024,.138]],[IRON],12,false)
	var wide:=l>1 and b==0
	var r:=.219 if wide else .128
	var lip:=f if wide else t
	_turn(lip,o+axis*.762,axis,[[0,.122],[.047,r],[.083,r],[.084,r*.756],[.013,r*.702]],
		[PAINT if wide else IRON,OXIDE if wide else STEEL,EDGE,SOOT],18)
	if l==1:return
	if b==0:
		if l==3:
			for s:float in [-1.,1.]:
				var seat:=Vector3(-.011,.106,.122*s)
				_turn(f,seat,Z*s,[[0,.148],[.167,.159],[.191,.106],[.2,.063]],[IRON,STEEL,OXIDE],12)
				for i in 10:
					var cog:=Y.rotated(Z,TAU*i/10)*.162
					_strut(f,seat+cog,seat+cog+Z*.159*s,.044,PAINT)
			_rib(p,Vector3(0,.576,-.44),X*.687,-Z*.122,OXIDE,13)
	else:
		var glass:=Vector3(-.179,.566,.182)
		_strut(f,Vector3(-.081,.226,.103),glass,.041,RED)
		_turn(f,glass,X,[[-.128,.057],[-.097,.073],[.067,.069],[.128,.085],[.139,.062],[.141,.031]],
			[STEEL,IRON,COPPER,MAIN,GLASS],12)
		if l==3:
			for s:float in [-1.,1.]:
				var stem:=Vector3(.083,0,.266*s)
				_strut(f,Y*.026,stem+Y*.085,.052,IRON)
				_turn(f,stem,Y,[[0,.041],[.302,.041],[.306,.078],[.465,.072],[.5,.063]],[STEEL,IRON,RED,PAINT])
				for i in 14:
					var k:=X.rotated(Y,TAU*i/6)*.064
					_strut(f,stem+k+Y*.019*i,stem+k.rotated(Y,TAU/6)+Y*.019*(i+1),.017,EDGE)
			_wire(p,[Vector3(-.68,.599,-.461),Vector3(0,.558,-.454),Vector3(.68,.599,-.461)],.032,IRON)

# The electrical skid stands between timber runners on the old works tramway.
# The walkboard is separate from the sheet-metal dynamo and exposed cooler.
static func _gap(p:Props,t:Props,f:Props,l:int,b:int):
	for s:float in [-1.,1.]:
		for x:float in [-.588,.534]:
			p.box(Vector3(x,.054,.394*s),Vector3(.294,.107,.262),SLAB)
		p.box(Vector3(-.021,.134,.387*s),Vector3(1.48,.11,.104),BARK)
		_strut(p,Vector3(-.649,.151,.448*s),Vector3(.69,.151,.448*s),.029,COPPER)
	p.box(Y*.201,Vector3(1.45,.046,1.102),IRON)
	for i in 6:
		_face(p,Vector3(0,.227,.079+.088*i),X*.711,-Z*.041,PINE if i%3==0 else WOOD)
	var bank:=Vector3(-.137,.232,-.092)
	_panel(p,bank+Z*.348+Y*.211,X*.45,Y*.213,.719,WATER)
	_panel(p,bank+Y*.448,X*.483,-Z*.394,.06,MAIN)
	_face(p,bank+Y*.452-Z*.201,X*.461,-Z*.032,PAINT)
	_stamp(p,bank+Y*.456-X*.298+Z*.061,X*.088,-Z*.081,"06")
	for s:float in [-1.,1.]:
		var door:=bank+Z*.357+X*.207*s+Y*.206
		_face(p,door,X*.192,Y*.179,MAIN)
		for j in 5:
			var blade:=door+Y*(.028*j-.044)+Z*.013
			_face(p,blade,X*.136,Y*.011,IRON)
			_face(p,blade+Y*.012,X*.14,Y*.007-Z*.014,STEEL)
		_face(p,door+Z*.011-X*.128-Y*.116,X*.032,Y*.016,MUSTARD)
	# Voltage warning and worn paint on the two access doors.
	_seal(p,bank+Z*.373-X*.207+Y*.085,X*.051,Y*.041)
	_face(p,bank+Z*.376+X*.198+Y*.081,X*.056,Y*.023,OXIDE)
	_face(p,bank+Y*.453+X*.296+Z*.23,X*.057,-Z*.082,IRON)
	# A recessed vertical radiator core with two header tanks, fins and
	# cloth-bound leads looping from the dynamo to the brass terminals.
	var core:=Vector3(.473,.408,.182)
	_panel(p,core,X*.143,Y*.173,.566,SOOT)
	for j in 8:
		var fin:=core+X*(j*.032-.112)
		_face(p,fin+Z*.012,X*.008+Z*.008,Y*.155,STEEL)
		_face(p,fin+Y*.177-Z*.268,X*.009,-Z*.259,MARINE)
	for side:float in [-1.,1.]:
		_face(p,core+X*.14*side+Z*.015,X*.011,Y*.178,COPPER)
		_face(p,core+Y*.16*side+Z*.018,X*.138,Y*.015,EDGE)
		var terminal:=Vector3(.315,.594,.041+side*.076)
		_wire(p,[terminal,terminal+Y*.084,Vector3(.397+.04*side,.523,.264),Vector3(.32+.05*side,.279,.373),Vector3(.149+.039*side,.266,.323),Vector3(.117,.337,.269)],.019,SOOT)
	_wire(p,[Vector3(.224,.629,-.351),Vector3(.606,.619,-.347),Vector3(.619,.556,.28),Vector3(.267,.518,.254)],.052,COPPER)
	_wire(p,[Vector3(-.54,.495,.257),Vector3(-.648,.241,.381),Vector3(-.329,.249,.481),Vector3(.068,.244,.297),Vector3(.247,.369,.269)],.029,SOOT)
	for s:float in [-1.,1.]:
		_strut(p,Vector3(.686*s,.209,.481),Vector3(.681*s,.526,.487),.024,IRON)
		_strut(p,Vector3(.686*s,.507,.469),Vector3(.686*s,.508,-.394),.023,STEEL)
		if l>1:
			_rib(p,Vector3(.704*s,.395,-.08),-Z*.361*s,Y*.143,IRON if b==0 else MARINE)
			_strut(p,Vector3(.701*s,.051,.492),Vector3(.649*s,.611,-.346),.038,STEEL)
		if l==3:
			_strut(p,Vector3(.571*s,.102,-.467),Vector3(.56*s,.886,-.467),.052,IRON)
			_strut(p,Vector3(.56*s,.881,-.467),Vector3(.626*s,.557,.168),.033,MAIN)
	_turn(p,Y*.68,Y,[[0,.237],[.074,.203]],[IRON],10)
	_panel(t,Y*.082,X*.143,-Z*.441,.081,MAIN)
	for s:float in [-1.,1.]:
		var foot:=Vector3(0,.081,.297*s)
		_pottery(t,foot)
		var tip:=foot+Y*.478
		_wire(t,[tip,tip+Y*.084-Z*.043*s,tip+Y*.196-Z*.181*s,Y*.725+Z*.046*s],.056,COPPER)
		_wire(t,[foot+Y*.113,foot+Y*.092-X*.201,foot-Y*.042-X*.246,-Y*.136-X*.129],.031,SOOT)
	if l==1:return
	_case(p,Vector3(-.519,.231,.41),.118,.084,.124,OLIVE)
	_rib(p,Vector3(.374,.27,.524),X*.248,Y*.081,PETROL)
	if b==0:
		for s:float in [-1.,1.]:
			var outer:=Vector3(-.258,.069,.473*s)
			_strut(f,Y*.04,outer,.07,STEEL)
			_pottery(f,outer)
			_wire(f,[outer+Y*.456,outer+Y*.579+Z*.027*s,outer+Y*.643+Z*.102*s],.051,BRASS)
		if l==3:
			_panel(f,Vector3(-.258,.799,0),X*.084,-Z*.644,.095,COPPER)
			_face(f,Vector3(-.258,.804,0),X*.027,-Z*.621,BRASS)
			for i in 3:
				var peg:=Vector3(-.258,.799,(i-1)*.541)
				_turn(f,peg,Y,[[0,.069],[.065,.059],[.108,.042]],[PAINT,IRON],7)
			_strut(f,Vector3(-.303,.04,0),Vector3(-.244,.741,0),.041,STEEL)
	else:
		_rib(f,Vector3(-.236,.232,0),-X*.11,-Z*.4,MARINE,6)
		for s:float in ([1.,-1.] if l==3 else [1.]):
			var cylinder:=Vector3(-.285,.043,.406*s)
			_strut(f,Y*.051,cylinder,.092,IRON)
			_turn(f,cylinder,Y,[[0,.104],[.052,.126],[.491,.126],[.567,.081],[.596,.034],[.657,.033]],
				[IRON,MARINE,GLASS,EDGE,COPPER],10)
			for h:float in [.121,.424]:
				_turn(f,cylinder+Y*h,Y,[[0,.133],[.04,.133]],[PAINT],10,false)
			_wire(f,[cylinder+Y*.636,cylinder+Y*.68-Z*.054*s,Vector3(-.109,.323,0)],.029,COPPER)
		if l==3:
			_wire(f,[Vector3(-.285,.695,-.406),Vector3(-.387,.733,-.312),Vector3(-.388,.737,.323),Vector3(-.285,.692,.406)],.045,BRASS)
			_rib(p,Vector3(0,.84,-.474),X*.589,-Z*.103,MARINE)

static func _pottery(p:Props,at:Vector3):
	_turn(p,at,Y,[[0,.072],[.424,.067],[.468,.076]],[STEEL,COPPER],8)
	for i in 4:
		_turn(p,at+Y*(.038+i*.101),Y,[[0,.127],[.069,.066]],[PAINT if i%2 else GLASS],10,false)

# A salvaged wrecker chassis with its wheels chocked and the cab removed.
# The diagonal stays leave the tapered center of the jib open.
static func _winch(p:Props,t:Props,f:Props,l:int,b:int):
	for s:float in [-1.,1.]:
		p.box(Vector3(0,.207,.294*s),Vector3(1.412,.12,.109),IRON)
		for e:float in [-1.,1.]:
			var axle:=Vector3(.433*e,.185,.327*s)
			_turn(p,axle,Z*s,[[0,.174],[.155,.19],[.201,.163]],[SOOT,Color("302e2c")],14)
			_disk(p,axle+Z*.206*s,Z*s,.112,STEEL,14)
			_disk(p,axle+Z*.209*s,Z*s,.079,IRON,12)
			_disk(p,axle+Z*.214*s,Z*s,.044,COPPER,10)
			for j in 5:
				var lug:=axle+Y.rotated(Z,j*TAU/5)*.064+Z*.215*s
				_face(p,lug,X*.009,Y*.009,EDGE)
			var chock:=axle-Y*.148+X*.174*e+Z*.078*s
			p.box(chock,Vector3(.092,.078,.175),WOOD)
		var step:=Vector3(0,.366,.474*s)
		var plate:=step+Z*.071*s+Y*.036
		for i in 4:
			_face(p,plate-X*(.512-i*.099),X*.023,Y*.038-X*.022,IRON)
		_face(p,plate+X*.448,X*.08,Y*.024,OXIDE)
		_face(p,plate+X*.316,X*.021,Y*.024,PAINT)
		_wire(p,[step-X*.719-Y*.092,step-X*.607,step+X*.592,step+X*.69-Y*.123],.128,Color("a66e28"))
		for j in 5:
			var hole:=plate-X*.113+X*.061*j
			_face(p,hole,X*.017,Y*.014,SOOT)
			_face(p,hole-Y*.016,X*.017,Y*.003,EDGE)
		for j in 4:
			_face(p,step+X*(-.466+.091*j)+Y*.069,X*.019,-Z*.066+X*.044,IRON)
		if l>1:
			var foot:=Vector3(-.689,.037,.577*s)
			_strut(p,foot,Vector3(-.549,.329,.318*s),.087,COPPER)
			p.box(foot,Vector3(.197,.074,.161),IRON)
		if l==3:
			_strut(p,Vector3(.42,.181,.281*s),Vector3(.719,.026,.566*s),.063,STEEL)
			_face(p,Vector3(.719,.024,.566*s),X*.091,-Z*.107,MUSTARD)
	_panel(p,Y*.372,X*.708,-Z*.39,.117,IRON)
	for i in 7:
		_face(p,Vector3(.011,.381,(i-3)*.099),X*.67,-Z*.046,WOOD if i%3 else BARK)
	_face(p,Vector3(.709,.314,0),-Z*.324,Y*.052,MUSTARD)
	_case(p,Vector3(-.55,.39,.135),.123,.161,.129,OXIDE)
	_turn(p,Y*.378,Y,[[0,.294],[.09,.252]],[STEEL],10)
	_panel(t,Y*.072,X*.382,-Z*.322,.072,Color("a57637"))
	_face(t,Vector3(.258,.076,.219),X*.091,-Z*.059,IRON)
	_seal(t,Vector3(.258,.078,.219),X*.055,-Z*.051)
	var ticket:=Vector3(.033,.219,.56)
	_face(p,ticket,X*.158,Y*.072,PETROL)
	_stamp(p,ticket+Z*.005,X*.083,Y*.048,"T1")
	_wire(p,[ticket-X*.152,ticket-X*.149+Y*.104,ticket+X*.152+Y*.104,ticket+X*.152],.013,STEEL)
	var chip:=Vector3(.373,.076,.112)
	t.triangle(chip,chip-Z*.179,chip-X*.064-Z*.026,OXIDE)
	t.triangle(chip+Y*.004,chip-Z*.116+Y*.004,chip-X*.024-Z*.026+Y*.004,EDGE)
	var spindle:=Vector3(-.191,.247,0)
	for s:float in [-1.,1.]:
		var hub:=spindle+Z*.214*s
		_strut(t,hub,hub-Y*.181-X*.118,.081,IRON)
		_strut(t,hub,hub-Y*.174+X*.161,.077,MUSTARD)
		_disk(t,hub,Z*s,.143,IRON,12)
		_disk(t,hub+Z*.05*s,Z*s,.069,COPPER,6)
	for i in 6:
		_turn(t,spindle+Z*(i*.069-.212),Z,[[0,.123],[.066,.123]],[EDGE if i%2 else STEEL],7,false)
	var heel:=Vector3(.062,.091,0)
	var nose:=Vector3(.797,.97,0)
	var rise:=(nose-heel).normalized()
	var across:=rise.cross(Z)
	for s:float in [-1.,1.]:
		var v:=Z*.083*s
		for e:float in [-1.,1.]:
			_strut(t,heel+v+across*.092*e,nose+v+across*.038*e,.039,MUSTARD)
		var last:=heel+v+across*.092
		for j in range(1,9):
			var k:=j/8.
			var pt:=heel.lerp(nose,k)+v+across*(.092-.054*k)*(1. if j%2==0 else -1.)
			_strut(t,last,pt,.028,MUSTARD if j%3 else IRON)
			last=pt
		var peak:=Vector3(-.112,.729,.079*s)
		_strut(t,spindle+Z*.183*s,peak,.042,IRON)
		_wire(t,[spindle+Y*.094,peak,nose+v],.016,SOOT)
		_disk(t,nose+v*1.27,Z*s,.102,STEEL)
		_disk(t,nose+v*1.31,Z*s,.044,MUSTARD)
	_turn(t,nose-Z*.103,Z,[[0,.091],[.206,.091]],[IRON],10,false)
	var claw:=nose+Vector3(.077,-.378,0)
	_strut(t,nose+X*.078,claw,.024,IRON)
	if l==1 or b==0:
		_wire(t,[claw,claw-Y*.145,claw-Y*.176-X*.051,claw-X*.128-Y*.146,claw-X*.132-Y*.068],.043,RUST)
	if l==1:return
	if b==0:
		for s:float in ([1.,-1.] if l==3 else [1.]):
			var tray:=Vector3(-.093,.049,.447*s)
			_face(f,tray,X*.311,-Z*.146,IRON)
			_rib(f,tray+Y*.123+Z*.146*s,X*.321*s,Y*.107,MUSTARD,5)
			for e:float in [-1.,1.]:
				_face(f,tray+X*.319*e+Y*.111,Z*.146,Y*.119,STEEL)
			for i in 4:
				var scrap:=tray+X*(-.236+.154*i)
				_strut(f,scrap-Z*.112,scrap+Z*.066+Y*(.149+.068*cos(i*3.)),.093,EDGE if i%2 else RED)
				if l==3:_face(f,scrap+X*.069+Y*.123,Z*.142,Y*.139,IRON)
			if l==3:_strut(f,tray-X*.311+Y*.26,tray+X*.311+Y*.26,.031,BRASS)
	else:
		_turn(f,claw,Y,[[-.03,.091],[.088,.124],[.112,.069]],[MUSTARD,IRON],9)
		for s:float in [-1.,1.]:
			var elbow:=claw+Vector3(.174*s,-.093,0)
			_strut(f,claw,elbow,.068,IRON)
			_face(f,claw.lerp(elbow,.5)+Z*.041,(elbow-claw)*.48,Y*.032,IRON)
			_strut(f,elbow,claw+Vector3(.062*s,-.237,0),.052,STEEL)
			_disk(f,elbow+Z*.04,Z,.046,RUST)
			_face(f,elbow+Z*.038,X*.04,Y*.038,STEEL)
			if l==3:
				var axis:=heel+Z*.153*s
				_turn(f,axis,rise,[[0,.051],[.58,.059],[.607,.038],[1.14,.026]],[RED,IRON,EDGE],8)
				_strut(f,elbow+Z*.031*s,claw+Vector3(-.102*s,-.363,.031*s),.043,EDGE)
		if l==3:
			_turn(f,claw,Z,[[-.089,.093],[.084,.093],[.106,.061]],[OXIDE,STEEL],10)

# A narrow harbour light on a triangular trestle. A caged ladder reaches
# the one-sided service landing. The brass hoop throws a cool sky reflection.
static func _glass(p:Props,t:Props,f:Props,l:int,b:int):
	for i in 3:
		var d:=X.rotated(Y,i*TAU/3+.454)
		var u:=d.cross(Y)
		var toe:=d*.633
		var next:=toe.rotated(Y,TAU/3.)
		var crown:=d*.245+Y*.696
		p.box(toe+Y*.066,Vector3(.336,.133,.294),SLAB,i*TAU/3+.454)
		_face(p,toe+Y*.136,d*.127,-u*.113,IRON)
		_strut(p,toe+Y*.123,crown,.088,MARINE)
		_strut(p,toe+Y*.116,crown+u*.071,.038,COPPER)
		_strut(p,toe+Y*.19,next+Y*.19,.042,IRON)
		_strut(p,toe+Y*.18,d.rotated(Y,TAU/3.)*.279+Y*.62,.028,STEEL)
		for side:float in [-1.,1.]:
			_disk(p,toe+Y*.141+u*.085*side,Y,.026,EDGE,6)
		if l>1:
			_strut(p,crown,toe+u*.127+Y*.102,.043,BRASS)
		if l==3:
			_strut(p,crown,d*.72+Y*.14-u*.117,.042,WATER)
	_panel(p,Y*.707,X*.482,-Z*.381,.057,IRON)
	for j in 8:
		var board:=Vector3(-.394+.111*j,.712,.009*sin(j*7.53))
		_face(p,board,X*.052,-Z*.341,WOOD if j%3 else BARK)
	_face(p,Vector3(.002,.687,.391),X*.442,Y*.028,WATER)
	_face(p,Vector3(.246,.67,.394),X*.149,Y*.084,PETROL)
	_stamp(p,Vector3(.246,.67,.403),X*.087,Y*.056,"06")
	for j in 3:
		_face(p,Vector3(.33,.718,.176-j*.118),X*.064,Z*.023+X*.034,BRASS)
	for j in 7:
		_face(p,Vector3(-.523,.705,-.344+j*.114),X*.146,-Z*.052,WOOD if j%2 else PINE)
	for s:float in [-1.,1.]:
		_strut(p,Vector3(-.591,.704,.331*s),Vector3(-.211,.315,.31*s),.039,MARINE)
		_strut(p,Vector3(-.67,.643,.344*s),Vector3(-.67,.94,.344*s),.026,STEEL)
		_strut(p,Vector3(-.54+.084*s,0,.53),Vector3(-.54+.084*s,.811,.358),.027,BRASS)
	for j in 7:
		var rung:=Vector3(-.54,.075+.101*j,.521-.022*j)
		_strut(p,rung-X*.101,rung+X*.101,.026,STEEL)
	_strut(p,Vector3(-.669,.912,-.351),Vector3(-.669,.912,.351),.028,RUST)
	_case(p,Vector3(-.501,.712,-.213),.116,.098,.163,WATER)
	_turn(p,Y*.707,Y,[[0,.269],[.07,.246],[.12,.204]],[COPPER,IRON],12)
	_panel(t,Y*.067,X*.213,-Z*.319,.068,MARINE)
	if l>1:
		_rib(p,Vector3(.229,.826,-.366),X*.241,Y*.123,MAIN)
		_strut(p,Vector3(.364,.658,-.349),Vector3(.364,.927,-.347),.03,COPPER)
		_case(p,Vector3(.327,.724,-.25),.088,.077,.151,OXIDE)
	var axis:=Vector3(.773,.634,0).normalized()
	var up:=Z.cross(axis)
	var lens:=Vector3(.316,.645,0)
	for s:float in [-1.,1.]:
		var pin:=lens-axis*.397+Z*.266*s
		_strut(t,Vector3(-.164,.059,.269*s),pin,.062,COPPER)
		_strut(t,Vector3(.142,.058,.269*s),pin,.049,IRON)
		_turn(t,pin,Z*s,[[0,.091],[.055,.091],[.068,.063]],[BRASS,STEEL],8)
	_turn(t,lens,axis,[[-.741,.153],[-.639,.213],[-.426,.248],[-.301,.273],[-.166,.313],[-.045,.327],[0,.326],[.003,.289],[.036,.154],[.045,.079]],
		[IRON,STEEL,MARINE,BRASS,COPPER,IRON,EDGE,GLASS,PAINT],16)
	_disk(t,lens+axis*.052,axis,.053,BRASS,10)
	_wire(t,[lens-axis*.71,lens-axis*.841,-X*.441+Y*.129,-X*.145+Y*.081],.028,SOOT)
	for i in 6:
		var stud:=up.rotated(axis,TAU*i/6)*.304
		_disk(t,lens+stud+axis*.008,axis,.013,BRASS,6)
	for s:float in [-1.,1.]:
		var corner:=lens+axis*.023+up*.162*s
		t.triangle(corner+up*.054,corner+Z*.139,corner-up*.046,CHALK)
	if l==1:return
	if b==0:
		for s:float in [-1.,1.]:
			var bracket:=lens-axis*.122+Z*.459*s
			_strut(f,lens-axis*.217,bracket,.042,STEEL)
			var width:=(Z+axis*.29*s)*.169
			_reflector(f,bracket,width,up*.224)
			if l==3:
				var crown:=lens+up*.411+Z*.198*s-axis*.158
				_strut(f,bracket,crown,.04,BRASS)
				_reflector(f,crown,width,(up+axis*.321)*.133)
				_turn(f,lens+Z*.138*s,axis,[[0,.087],[.113,.084],[.148,.052]],[IRON,PAINT])
	else:
		for i in range(-4,4):
			var a:=up.rotated(axis,i*.374)
			var v:=up.rotated(axis,(i+1)*.374)
			var back:=lens-axis*.034
			var fore:=lens+axis*.256
			f.quad(back+a*.328,back+v*.328,fore+v*.354,fore+a*.354,COPPER if i==1 else MARINE)
			_strut(f,fore+a*.354,fore+v*.354,.022,EDGE)
		for i in 3:
			var pt:=lens+axis*.075+up*.141*(i-1)
			_strut(f,pt-Z*.274,pt+Z*.274,.022,IRON)
		if l==3:
			for s:float in [-1.,1.]:
				var light:=lens+Z*.337*s-up*.302
				_strut(f,lens-axis*.181,light-axis*.211,.059,STEEL)
				_turn(f,light,axis,[[-.246,.1],[-.06,.152],[.023,.154],[.054,.123],[.07,.084]],[IRON,COPPER,BRASS,PAINT],12)
			_rib(p,Vector3(-.522,.872,-.346),X*.199,Y*.132,WATER,6)

static func _reflector(p:Props,a:Vector3,x:Vector3,h:Vector3):
	var n:=h.cross(x).normalized()
	_panel(p,a,-x,h,.025,IRON)
	var edge:=a+n*.007
	_panel(p,edge,-x*.907,h*.923,0.,GLASS)
	var sky:=edge+n*.009
	p.quad(sky-h*.851+x*.31,sky-h*.851+x*.712,sky+h*.85-x*.219,sky+h*.85-x*.527,PAINT)
	_strut(p,edge-x*.915,edge+x*.915,.021,BRASS)
