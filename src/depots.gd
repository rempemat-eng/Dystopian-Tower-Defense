extends RefCounted
## Waterworks kit. One cached surface for each moving part. The portrait and
## the placement ghost both use the same geometry as the working machine.
const Props = preload("res://src/props.gd")
const IRON := Color("39393a")
const SOOT := Color("212429")
const STEEL := Color("808886")
const EDGE := Color("b4b4a4")
const OXIDE := Color("8b3929")
const RED := Color("c55232")
const COPPER := Color("b46d42")
const BRASS := Color("dba458")
const PAINT := Color("e2d5b4")
const MAIN := Color("42847e")
const PETROL := Color("2c5357")
const GLASS := Color("9ebfc5")
const MARINE := Color("566f7c")
const MUSTARD := Color("d39a40")
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const HEIGHT := {"repeater":.68,"arc":1.13,"mortar":.76,"winch":.83,"flare":1.04}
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
			attachment.position.y = .34*k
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

# Rings have a consistent winding, including on tilted hardware.
static func _rim(at:Vector3,normal:Vector3,r:float,n:int) -> PackedVector3Array:
	var x := normal.cross(Vector3.UP if absf(normal.y)<.95 else Vector3.LEFT).normalized()*r
	var ring := PackedVector3Array()
	for i in n:
		ring.append(at+x.rotated(normal,-TAU*i/n))
	return ring

static func _rod(p:Props,a:Vector3,b:Vector3,r:float,c:Color,n:=8,tip:=-1.,closed:=false):
	var dir := (b-a).normalized()
	var rim := _rim(b,dir,r if tip<0. else tip,n)
	var base := _rim(a,dir,r,n)
	p.band(base,rim,c)
	p.cap(rim,c)
	if closed:
		base.reverse()
		p.cap(base,c)

static func _bag(p:Props,a:float,y:float,cloth:Color):
	var pos := Vector3(.73*cos(a),y,.73*sin(a))
	var rings := []
	for i in 3:
		var ring := PackedVector3Array()
		var k := [.78,1.,.8][i] as float
		for u in 8:
			var angle := TAU*(u+.5)/8
			var corner := Vector3(.18*cos(angle)*k,i*.094,.29*sin(angle)*k)
			ring.append(pos+corner.rotated(Vector3.UP,-a))
		if i: p.band(rings.back(),ring,cloth.darkened(.21) if i==1 else cloth)
		rings.append(ring)
	p.cap(rings.back(),cloth)
	var fold := pos+Y*.195
	var along := Z.rotated(Y,-a)
	var across := X.rotated(Y,-a)
	p.line(fold+along*.128-across*.081,fold+along*.158+across*.082,.021,cloth.darkened(.29))
	p.line(fold-along*.145-across*.069,fold-along*.138+across*.077,.013,cloth.darkened(.23))

static func _ratchet(p:Props,t:Props,f:Props,l:int,b:int):
	# Staggered rows of ballast sacks around a patched pump mounting.
	_rod(p,Vector3.ZERO,Vector3(0,.14,0),.78,IRON,10)
	for i in range(-3,5):
		_bag(p,i*.73,.035,Color("ae9672") if i%3 else Color("8e7759"))
	for i in range(-1,1+l):
		_bag(p,(i+.5)*.73,.21,Color("c0a987") if i%2 else Color("aa8968"))
	p.box(Vector3(0,.29,0),Vector3(.7,.35,.64),OXIDE)
	p.box(Vector3(0,.46,0),Vector3(.78,.09,.71),STEEL)
	for s:float in [-1.,1.]:
		p.box(Vector3(.03,.3,s*.34),Vector3(.115,.3,.08),RED)
	_wear(p,Vector3(.379,.511,.29),-Z*.25,-X*.087)
	_weld(p,Vector3(-.338,.507,.317),Vector3(-.038,.507,.317))
	_rod(p,Vector3(0,.49,0),Vector3(0,.68,0),.33,SOOT)
	_rod(p,Vector3(0,.53,0),Vector3(0,.61,0),.35,RED)
	t.box(Vector3(0,.09,0),Vector3(.69,.18,.6),IRON)
	t.box(Vector3(-.12,.315,0),Vector3(.85,.3,.37),SOOT)
	t.box(Vector3(-.2,.365,0),Vector3(.63,.31,.43),RED)
	t.box(Vector3(-.48,.395,0),Vector3(.13,.29,.45),OXIDE)
	t.box(Vector3(-.38,.522,.01),Vector3(.1,.015,.4),PAINT)
	t.box(Vector3(-.1,.529,.17),Vector3(.22,.03,.049),EDGE)
	t.box(Vector3(-.09,.532,-.19),Vector3(.11,.031,.06),OXIDE)
	_rod(t,Vector3(-.12,.517,0),Vector3(-.12,.548,0),.131,MAIN)
	for angle in [0.,PI*.5]:
		t.box(Vector3(-.12,.56,0),Vector3(.19,.03,.042),PAINT,angle)
	t.box(Vector3(-.19,.17,.407),Vector3(.49,.3,.235),STEEL)
	t.box(Vector3(-.19,.304,.407),Vector3(.52,.057,.27),IRON)
	t.box(Vector3(-.295,.171,.527),Vector3(.154,.099,.012),PETROL)
	t.box(Vector3(-.312,.171,.538),Vector3(.031,.082,.015),PAINT)
	t.box(Vector3(-.272,.171,.538),Vector3(.016,.083,.015),PAINT)
	for i in 5:
		t.box(Vector3(-.18,.345+.083*sin(i*.73),.23+.062*i),Vector3(.226,.053,.048),BRASS)
	if l==1 or b==1:
		_rod(t,Vector3(.17,.34,0),Vector3(1.14,.34,0),.087,STEEL)
		_rod(t,Vector3(.88,.34,0),Vector3(1.17,.34,0),.119,IRON)
		_rod(t,Vector3(.17,.34,0),Vector3(.53,.34,0),.135,IRON)
	if l==1: return
	if b==0:
		# Keep the stationary casing and the clutch wheels on the rocking
		# head. The existing fittings joint turns about the centre of the
		# striped drum, so the revolving assembly costs no extra draw.
		_rod(t,Vector3(.12,.34,0),Vector3(.44,.34,0),.273,OXIDE,10)
		_rod(t,Vector3(.34,.34,0),Vector3(.47,.34,0),.282,RED,10)
		for i in 5:
			var offset := Vector3(0,.149*cos(TAU*i/5),.149*sin(TAU*i/5))
			_rod(f,offset+X*.453,offset+X*1.17,.069,STEEL,6)
		_rod(f,X*.84,X*.99,.234,SOOT,10)
		_rod(f,X*.86,X*.9,.24,EDGE,10)
		f.box(Vector3(.922,.223,0),Vector3(.087,.029,.115),BRASS)
		if l==3:
			_rod(f,X*.55,X*.63,.229,IRON,10)
			_rod(f,X*.557,X*.594,.236,COPPER,10)
			t.box(Vector3(-.57,.344,0),Vector3(.372,.35,.6),RED)
			for s:float in [-1.,1.]:
				_rod(t,Vector3(-.46,.31,s*.17),Vector3(-.46,.31,s*.56),.307,IRON,10)
				_rod(t,Vector3(-.46,.31,s*.48),Vector3(-.46,.31,s*.61),.255,RED,10)
				_rod(t,Vector3(-.46,.31,s*.6),Vector3(-.46,.31,s*.64),.102,BRASS)
	else:
		# The sky watch salvaged these listening dishes from a weather station.
		for s:float in ([-1.,1.] if l==3 else [-1.]):
			var hub := Vector3(-.23,.64,.4*s)
			_rod(f,Vector3(-.24,.1,s*.24),hub,.068,STEEL)
			var axis := Vector3(.62,.8,0).normalized()
			var rim := _rim(hub+axis*.14,axis,.35,10)
			f.band(_rim(hub,axis,.086,10),rim,PAINT)
			f.band(rim,_rim(hub+axis*.19,axis,.355,10),COPPER)
			_rod(f,hub,hub+axis*.29,.039,IRON)
		if l==3:
			_rod(f,Vector3(.23,.34,0),Vector3(.77,.34,0),.16,RED)
			for i in 3:
				var center := Vector3(.31+.13*i,.34,0)
				_rod(f,center,center+Vector3.RIGHT*.047,.18,IRON)

static func _beam(p:Props,a:Vector3,b:Vector3,w:float,c:Color):
	_rod(p,a,b,w,c,4,-1.,true)

static func _cable(p:Props,points:Array,w:float,c:Color):
	for i in range(1,points.size()):
		_rod(p,points[i-1],points[i],w,c,5)

# Chipped edges and broken raised welds. Offset the flakes from a face by
# a real depth so they survive the orthographic camera at any zoom.
static func _wear(p:Props,edge:Vector3,along:Vector3,inward:Vector3):
	if inward.cross(along).y<0:
		edge += along*1.51
		along = -along
	p.quad(edge,edge+along,edge+.73*along+inward*.44,edge+.16*along+inward,COPPER)
	var bright := edge+Y*.006
	p.triangle(bright+.11*along,bright+.74*along,bright+.32*along+inward*.73,EDGE)
	p.triangle(edge+along*1.22,edge+along*1.51,edge+along*1.32+inward*.62,IRON)

static func _weld(p:Props,a:Vector3,b:Vector3):
	var ab := b-a
	for i in 4:
		_beam(p,a+ab*(i*.25),a+ab*(i*.25+.19),.023,STEEL if i%3 else EDGE)

static func _gap(p:Props,t:Props,f:Props,l:int,b:int):
	# A skid-mounted generator. Porcelain and rusted copper do the work of
	# the old glow, even in the unpowered state between trains.
	for s:float in [-1.,1.]:
		p.box(Vector3(0,.122,s*.44),Vector3(1.48,.244,.22),IRON)
		p.box(Vector3(.52,.15,s*.44),Vector3(.18,.25,.224),BRASS)
	p.box(Vector3(0,.293,0),Vector3(1.41,.13,1.14),PETROL)
	p.box(Vector3(-.126,.692,0),Vector3(.967,.696,1.08),MAIN)
	p.box(Vector3(-.13,.995,0),Vector3(1.09,.125,1.186),PETROL)
	_wear(p,Vector3(-.57,1.066,.59),X*.31,-Z*.131)
	_weld(p,Vector3(.411,1.054,.52),Vector3(.411,1.054,.07))
	for s:float in [-1.,1.]:
		p.box(Vector3(-.165,.67,s*.549),Vector3(.703,.408,.048),IRON)
		for i in 4:
			p.box(Vector3(-.16,.535+i*.094,s*.58),Vector3(.634,.04,.068),STEEL)
	for i in 3:
		_rod(p,Vector3(.525,.37,(i-1)*.295),Vector3(.525,.799,(i-1)*.295),.122,COPPER,6)
		_rod(p,Vector3(.525,.74,(i-1)*.295),Vector3(.525,.84,(i-1)*.295),.13,STEEL,6)
	# A cloth-bound lead sags outside the vent and back into the case.
	_cable(p,[Vector3(-.53,.9,.46),Vector3(-.51,.677,.67),
		Vector3(-.42,.408,.711),Vector3(-.215,.37,.662),Vector3(.024,.41,.505)],.039,SOOT)
	p.box(Vector3(.23,.687,.549),Vector3(.072,.362,.03),BRASS)
	_rod(p,Y*1.05,Y*1.13,.44,IRON)
	t.box(Y*.072,Vector3(.58,.144,1.02),MAIN)
	t.box(Y*.149,Vector3(.59,.053,1.05),EDGE)
	_wear(t,Vector3(.293,.181,.462),-Z*.232,-X*.119)
	for s:float in [-1.,1.]:
		var foot := Z*.336*s
		_porcelain(t,foot,.17,3,.165)
		var tip := foot+Y*.866
		_rod(t,tip-Y*.103,tip+Y*.121,.117,COPPER,6)
		_cable(t,[tip,tip+Y*.209-Z*s*.08,Y*1.231+Z*s*.071],.046,BRASS)
		_cable(t,[foot+Y*.32,foot+Y*.26-X*.274,foot-Y*.06-X*.395,Y*-.249-X*.275],.041,SOOT)
	if l==1: return
	if b==0:
		# Twin posts add an outboard pair. Bus bar ties all three banks
		# into a stoneware comb with a broad, overhanging copper spine.
		for s:float in [-1.,1.]:
			var outer := Vector3(-.3,.121,.583*s)
			_beam(f,Y*.072,outer,.094,MAIN)
			_porcelain(f,outer,0.,3,.139)
			_rod(f,outer+Y*.55,outer+Y*.98,.068,COPPER,6)
			_rod(f,outer+Y*.758,outer+Y*.961,.117,BRASS,6)
			_cable(f,[outer+Y*.68,outer+Y*.621-X*.175,Y*.086-X*.41],.041,SOOT)
		if l==3:
			f.box(Vector3(-.334,1.092,0),Vector3(.194,.166,1.48),COPPER)
			f.box(Vector3(-.334,1.174,0),Vector3(.165,.042,1.49),BRASS)
			for i in 3:
				var seat := Vector3(-.334,1.18,(i-1)*.553)
				_rod(f,seat,seat+Y*.114,.121,PAINT,6)
				_rod(f,seat+Y*.102,seat+Y*.19,.08,IRON,6)
			_beam(f,X*-.58+Y*.13,Vector3(-.33,1.04,0),.118,PETROL)
			_beam(f,X*-.6+Y*.13,Y*.13,.117,STEEL)
	else:
		# Cold start has a ribbed cooler and a diving bottle. Black ice
		# doubles the reservoir and wraps it with a return pipe.
		f.box(Vector3(-.42,.382,0),Vector3(.36,.71,.89),PETROL)
		for i in 5:
			f.box(Vector3(-.42,.487,-.403+i*.2),Vector3(.441,.666,.058),MARINE)
		for s:float in ([1.,-1.] if l==3 else [1.]):
			var foot := Vector3(-.25,.045,s*.647)
			_beam(f,Y*.064,foot,.1,STEEL)
			_rod(f,foot,foot+Y*.81,.191,MARINE)
			_rod(f,foot+Y*.8,foot+Y*.98,.19,GLASS,8,.074)
			_rod(f,foot+Y*.959,foot+Y*1.065,.074,COPPER,6)
			for y in [.16,.61]:
				_rod(f,foot+Y*y,foot+Y*(y+.093),.202,PAINT)
		if l==3:
			_cable(f,[Vector3(-.25,1.10,.647),Vector3(-.5,1.26,.56),
				Vector3(-.5,1.26,-.56),Vector3(-.25,1.1,-.647)],.062,COPPER)
			for s:float in [-1.,1.]:
				_cable(f,[Vector3(.06,.13,.39*s),Vector3(.384,.2,.57*s),
					Vector3(.395,.61,.48*s),Vector3(.115,.76,.36*s)],.052,EDGE)

static func _porcelain(p:Props,v:Vector3,base:float,skirts:int,r:float):
	_rod(p,v+Y*base,v+Y*(base+.225*skirts),r*.62,MARINE,6)
	for i in skirts:
		var bottom:=v+Y*(base+i*.216+.024)
		_rod(p,bottom,bottom+Y*.14,r,PAINT if i%2 else GLASS,8,.6*r)

static func _stovepipe(p:Props,t:Props,f:Props,l:int,b:int):
	# Cast-iron feet on a disused inspection hatch. The old depot stripe
	# continues around the chipped outer jacket.
	_rod(p,Vector3.ZERO,Y*.192,.739,STEEL,10)
	_rod(p,Y*.19,Y*.32,.64,IRON,10)
	_rod(p,Y*.32,Y*.403,.57,OXIDE,10)
	for i in 3:
		var dir := X.rotated(Y,TAU*i/3+.29)
		var crossbar := dir.cross(Y)
		var at := dir*.675
		_beam(p,at+Y*.19,dir*.37+Y*.481,.182,STEEL)
		_beam(p,at+Y*.18,at+Y*.18+crossbar*.136,.071,COPPER)
		p.box(at+Y*.094,Vector3(.47,.177,.41),SOOT,TAU*i/3+.29)
		p.box(at+Y*.204,Vector3(.45,.102,.39),PAINT,TAU*i/3+.29)
		for s:float in [-1.,1.]:
			_rod(p,at+Y*.235+crossbar*s*.11,at+Y*.301+crossbar*s*.11,.046,IRON,6)
		if l>1:
			p.box(at+Y*.296,Vector3(.399,.081,.116),RED,TAU*i/3+.29)
	_weld(p,Vector3(-.182,.324,.561),Vector3(.152,.324,.561))
	_rod(p,Y*.397,Y*.659,.418,IRON)
	_rod(p,Y*.636,Y*.766,.475,PAINT,10)
	t.box(Vector3(-.031,.097,0),Vector3(.69,.193,.793),IRON)
	for s:float in [-1.,1.]:
		t.box(Vector3(-.07,.271,.34*s),Vector3(.409,.431,.137),PAINT)
		_rod(t,Vector3(-.045,.411,.36*s),Vector3(-.045,.411,.46*s),.172,OXIDE)
		_rod(t,Vector3(-.045,.411,.44*s),Vector3(-.045,.411,.492*s),.083,STEEL,6)
		_wear(t,Vector3(-.264,.492,.399*s),X*.202,-Z*s*.086)
		var face := Vector3(-.262,.181,.417*s)
		t.triangle(face,face+X*.195,face+X*.028+Y*.112,COPPER)
	# A strongly foreshortened hollow silhouette with uneven rust at the lip.
	var mouth := Vector3(.34,1.32,0)
	var up := Vector3(.393,.92,0).normalized()
	_rod(t,mouth-up*1.314,mouth-up*.21,.278,STEEL,10)
	_rod(t,mouth-up*.808,mouth-up*.372,.291,PAINT,10)
	_rod(t,mouth-up*.609,mouth-up*.472,.301,OXIDE,10)
	_rod(t,mouth-up*.375,mouth-up*.186,.298,IRON,10)
	if l<2 or b==1:
		_throat(t,mouth,up,.296,.316,STEEL)
	if l==1:return
	if b==0:
		_throat(f,mouth,up,.332,.482,PAINT)
		f.band(_rim(mouth-up*.157,up,.417,10),_rim(mouth-up*.059,up,.463,10),OXIDE)
		if l==3:
			for s:float in [-1.,1.]:
				var side := Vector3(-.158,.262,s*.376)
				_rod(f,side,side+Z*s*.314,.332,SOOT,10)
				_rod(f,side+Z*s*.286,side+Z*s*.352,.257,STEEL,10)
				_rod(f,side+Z*s*.35,side+Z*s*.394,.105,RED,6)
				for i in 9:
					var tread := (Y*.363).rotated(Z,TAU*i/9.)
					_beam(f,side+tread,side+tread+Z*s*.265,.089,PAINT)
	else:
		# A little green survey glass above a bracket. Core drill adds
		# orange survey spindles and the exposed flutes of a bore head.
		var sight := Vector3(-.362,.85,.323)
		_beam(f,Vector3(-.131,.422,.289),sight,.079,RED)
		_rod(f,sight-X*.281,sight+X*.232,.159,IRON,8,-1.,true)
		_rod(f,sight+X*.122,sight+X*.258,.18,COPPER)
		_rod(f,sight+X*.256,sight+X*.28,.126,MAIN)
		_rod(f,sight+X*.28,sight+X*.291,.076,GLASS)
		if l==3:
			for s:float in [-1.,1.]:
				var foot := Vector3(.18,.06,s*.519)
				_beam(f,Y*.11,foot+Y*.266,.093,STEEL)
				_rod(f,foot,foot+Y*.572,.091,IRON,6)
				_rod(f,foot+Y*.55,foot+Y*.83,.13,RED,8,.104)
				_rod(f,foot+Y*.824,foot+Y*.867,.105,PAINT,6)
				for i in 7:
					var a := (X*.111).rotated(Y,i*PI*.5)
					var next := a.rotated(Y,PI*.5)
					_beam(f,foot+Y*.069*i+a,foot+Y*.069*(i+1)+next,.044,EDGE)

static func _throat(p:Props,m:Vector3,axis:Vector3,base:float,r:float,c:Color):
	var rim := _rim(m,axis,r,10)
	var lip := _rim(m,axis,r*.74,10)
	var well := _rim(m-axis*.172,axis,r*.66,10)
	p.band(_rim(m-axis*.287,axis,base,10),rim,c)
	p.band(rim,lip,EDGE)
	p.band(lip,well,IRON)
	p.cap(well,SOOT)
	for i in [2,5,6]:
		p.triangle(rim[i],rim[i+1],lip[i]+axis*.013,COPPER)

static func _winch(p:Props,t:Props,f:Props,l:int,b:int):
	# A wrecker's bed with the back wheels chocked. The jib carries the
	# same hazard stripe as the yard crane.
	for s:float in [-1.,1.]:
		p.box(Vector3(0,.229,s*.311),Vector3(1.441,.274,.135),IRON)
		for a in [-1.,1.]:
			var axle := Vector3(a*.437,.244,s*.416)
			_rod(p,axle,axle+Z*s*.226,.261,SOOT,8,-1.,true)
			_rod(p,axle+Z*s*.213,axle+Z*s*.256,.154,STEEL,6)
			_rod(p,axle+Z*s*.253,axle+Z*s*.31,.09,IRON,6)
		p.box(Vector3(0,.523,s*.551),Vector3(1.46,.122,.326),MUSTARD)
		for i in 3:
			p.box(Vector3(-.523+i*.18,.537,s*.712),Vector3(.093,.123,.026),IRON)
		_wear(p,Vector3(.21,.591,s*.708),X*.311,-Z*.121*s)
	p.box(Vector3(0,.416,0),Vector3(1.5,.374,.804),IRON)
	p.box(Vector3(.738,.367,0),Vector3(.07,.122,.778),STEEL)
	for s:float in [-1.,1.]:
		p.box(Vector3(.761,.488,s*.262),Vector3(.053,.104,.142),RED)
		p.box(Vector3(.748,.375,s*.124),Vector3(.065,.114,.103),PAINT)
	p.box(Y*.624,Vector3(1.302,.113,.89),COPPER)
	_weld(p,Vector3(-.589,.679,.385),Vector3(-.589,.679,-.129))
	_rod(p,Y*.68,Y*.83,.391,SOOT)
	# Pair of side plates and a spool.
	t.box(Y*.09,Vector3(.906,.18,.761),MUSTARD)
	_wear(t,Vector3(.449,.186,.367),-Z*.272,-X*.127)
	for s:float in [-1.,1.]:
		t.box(Vector3(-.274,.266,s*.31),Vector3(.286,.465,.116),MUSTARD)
		_rod(t,Vector3(-.27,.387,s*.282),Vector3(-.27,.387,s*.383),.213,IRON)
		_rod(t,Vector3(-.27,.387,s*.382),Vector3(-.27,.387,s*.431),.116,COPPER,6)
	_rod(t,Vector3(-.27,.387,-.31),Vector3(-.27,.387,.295),.168,STEEL)
	for i in 4:
		_rod(t,Vector3(-.27,.387,-.24+.135*i),Vector3(-.27,.387,-.17+.135*i),.181,IRON)
	var boom := Vector3(.086,.173,0)
	var nose := Vector3(1.03,1.04,0)
	_beam(t,boom,nose,.207,MUSTARD)
	for i in 3:
		var k := .544+.118*i
		_beam(t,boom.lerp(nose,k),boom.lerp(nose,k+.052),.216,IRON)
	_cable(t,[Vector3(-.28,.524,0),Vector3(.022,1.108,0),nose],.037,SOOT)
	_beam(t,boom,Vector3(.022,1.108,0),.078,STEEL)
	_rod(t,nose-Z*.167,nose+Z*.177,.161,IRON,8,-1.,true)
	_rod(t,nose+Z*.173,nose+Z*.195,.079,BRASS,6)
	_rod(t,nose+X*.101,nose+Vector3(.094,-.419,0),.034,IRON,5)
	var claw := nose+Vector3(.093,-.368,0)
	if l<2 or b==0:
		_cable(t,[claw,claw-Y*.165,claw-Y*.184-X*.144,claw-X*.169-Y*.095],.057,OXIDE)
	if l==1:return
	if b==0:
		# Parts bin starts as one open crate. The cap adds a second,
		# divided bed of alternating brass scraps and separator fingers.
		for s:float in ([1.,-1.] if l==3 else [1.]):
			var bed := Vector3(-.207,.129,.56*s)
			f.box(bed,Vector3(.789,.121,.363),IRON)
			f.box(bed+Vector3(0,.163,.178*s),Vector3(.795,.233,.064),MUSTARD)
			for i in 2:
				f.box(bed+Vector3(.092+i*.119,.166,.213*s),Vector3(.065,.212,.014),IRON)
			for a in [-1.,1.]:
				f.box(bed+Vector3(.363*a,.129,0),Vector3(.076,.304,.339),STEEL)
			for i in 3:
				f.box(bed+Vector3(-.246+.215*i,.198,0),Vector3(.158,.248,.199),OXIDE if i==1 else EDGE,i*.286)
			if l==3:
				for i in 4:
					f.box(bed+Vector3(-.323+.215*i,.24,0),Vector3(.044,.308,.398),IRON)
				f.box(bed+Y*.395,Vector3(.714,.057,.057),BRASS)
	else:
		_rod(f,claw+Y*.131,claw-Y*.041,.15,MUSTARD,6)
		for s:float in [-1.,1.]:
			var elbow := claw+Vector3(.185*s,-.108,0)
			_beam(f,claw,elbow,.077,IRON)
			_beam(f,elbow,claw+Vector3(.076*s,-.29,0),.067,STEEL)
			if l==3:
				var seat := boom+Vector3(0,.04,.254*s)
				_rod(f,seat,nose+Z*.236*s,.104,OXIDE,8,.071)
				_rod(f,seat,seat+Vector3(.63,.562,0),.113,RED)
				_beam(f,elbow+Z*s*.085,claw+Vector3(-.148*s,-.413,s*.057),.076,EDGE)
		if l==3:
			_rod(f,claw-Z*.145,claw+Z*.162,.102,RED,6,-1.,true)

# A silvered rectangle in a steel frame. Cut glass catches a strip of sky.
static func _mirror(p:Props,at:Vector3,w:Vector3,h:Vector3,tarnish:Color):
	var n := h.cross(w).normalized()
	var a := at-w-h
	var b := at+w-h
	var c := at+w+h
	var d := at-w+h
	p.quad(a,b,c,d,IRON)
	var front := at+n*.043
	w *= .876
	h *= .898
	a = front-w-h
	b = front+w-h
	c = front+w+h
	d = front-w+h
	p.triangle(a,b,c,tarnish)
	p.triangle(c,d,a,PAINT)
	var lift := n*.008
	p.quad(a.lerp(b,.12)+lift,a.lerp(b,.33)+lift,c.lerp(b,.21)+lift,c.lerp(b,.07)+lift,GLASS)
	p.triangle(d+lift,d-h*.487+lift,d+w*.377+lift,COPPER)

static func _glass(p:Props,t:Props,f:Props,l:int,b:int):
	# A dockside searchlight reclaimed for its mirrors. The crank and
	# rails have the same paint as the pumping station's inspection lifts.
	for i in 3:
		var leg := X.rotated(Y,TAU*i/3+PI*.33)
		var pad := leg*.713
		p.box(pad+Y*.071,Vector3(.422,.146,.322),IRON,TAU*i/3+PI*.33)
		_beam(p,pad+Y*.11,leg*.199+Y*.901,.139,MARINE)
		_beam(p,pad+Y*.11,leg*.578+Y*.328,.161,COPPER)
		_beam(p,pad+Y*.116,pad.rotated(Y,TAU/3)+Y*.116,.071,STEEL)
		_rod(p,pad+Y*.156+leg*.137,pad+Y*.221+leg*.137,.051,EDGE,6)
		if l>1:_beam(p,pad+Y*.264,leg*.258+Y*.736,.076,BRASS)
	_rod(p,Y*.614,Y*.889,.35,COPPER,10,.462)
	_rod(p,Y*.885,Y*1.04,.486,IRON,10)
	t.box(Y*.08,Vector3(.589,.16,.947),MARINE)
	_wear(t,Vector3(.29,.167,.319),-Z*.287,-X*.12)
	_weld(t,Vector3(-.29,.162,-.223),Vector3(-.29,.162,.223))
	for s:float in [-1.,1.]:
		var pivot := Vector3(-.098,.868,s*.398)
		_beam(t,Vector3(.154,.124,.387*s),pivot,.112,COPPER)
		_beam(t,Vector3(-.247,.095,.387*s),pivot,.092,IRON)
		_rod(t,pivot-Z*.071*s,pivot+Z*.144*s,.141,BRASS)
		_rod(t,pivot+Z*.131*s,pivot+Z*.181*s,.087,IRON,6)
	var lens := Vector3(.375,1.181,0.)
	var axis := Vector3(.82,.572,0).normalized()
	var up := Z.cross(axis)
	_rod(t,lens-axis*.984,lens-axis*.266,.278,MARINE,12,.432,true)
	_rod(t,lens-axis*.92,lens-axis*.821,.326,IRON,12)
	for s:float in [-1.,1.]:
		var spring := lens-axis*.723+Z*s*.302
		_beam(t,spring+up*.08,spring-up*.106,.044,COPPER)
		_beam(t,spring+up*.036,spring+up*.115,.04,EDGE)
	_rod(t,lens-axis*.469,lens-axis*.287,.424,COPPER,12,.446)
	_rod(t,lens-axis*.288,lens-axis*.031,.461,BRASS,12,.499)
	_rod(t,lens-axis*.091,lens-axis*.012,.506,IRON,12)
	_rod(t,lens-axis*.04,lens,.431,GLASS,12)
	var rim := _rim(lens,axis,.43,12)
	for i in 12:
		t.triangle(lens+axis*.037,rim[i],rim[(i+1)%12],PAINT if i<4 else GLASS if i%2 else EDGE)
	_rod(t,lens+axis*.032,lens+axis*.089,.14,BRASS)
	_rod(t,lens+axis*.085,lens+axis*.121,.097,PAINT)
	_cable(t,[lens-axis*.88,lens-axis*1.08,X*-.672+Y*.219,Y*.068],.04,SOOT)
	if l==1:return
	if b==0:
		# A mismatched salvage array bolted to an old focusing rack.
		for s:float in [-1.,1.]:
			var mount := lens-axis*.172+Z*s*.712
			_beam(f,lens-axis*.297,mount,.079,STEEL)
			var width := Z+axis*.247*s
			_mirror(f,mount,width*.263,up*.377,GLASS if s>0 else EDGE)
			if l==3:
				var outer := lens+up*.567+Z*s*.294-axis*.219
				_beam(f,mount,outer,.061,BRASS)
				_mirror(f,outer,width*.272,(up+axis*.39)*.205,EDGE)
				_rod(f,lens+Z*s*.237,lens+Z*s*.237+axis*.186,.134,IRON)
				_rod(f,lens+Z*s*.237+axis*.184,lens+Z*s*.237+axis*.266,.115,PAINT,8,.078)
	else:
		# First light has a long spliced shade. Flashbulb adds a pair of
		# smaller inspection lamps slung below the main searchlight.
		var back := _rim(lens-axis*.031,axis,.484,12)
		var front := _rim(lens+axis*.376,axis,.555,12)
		for i in range(1,6):
			f.quad(back[i],back[i+1],front[i+1],front[i],COPPER if i==2 else MARINE)
			_beam(f,front[i],front[i+1],.04,EDGE)
		for i in 3:
			var at := lens+axis*.117+up*.167*(i-1)
			_beam(f,at-Z*.454,at+Z*.454,.033,IRON)
		if l==3:
			for s:float in [-1.,1.]:
				var light := lens+Z*.482*s-up*.421
				_beam(f,lens-axis*.233,light-axis*.229,.083,STEEL)
				_rod(f,light-axis*.396,light,.189,IRON,10,.246,true)
				_rod(f,light-axis*.1,light+axis*.061,.258,COPPER,10)
				_rod(f,light+axis*.057,light+axis*.127,.216,PAINT,10,.149)
