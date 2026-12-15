extends Node3D
## The patrol pickup doubles as a recovery carrier in the Exchange.
## Its rigid queue board folds forward over the tailgate on a pinned hinge.
const Board=preload("res://src/dispatch.gd")
const Batch = preload("res://src/props.gd")
const INK := Color("211f1d")
const RUBBER := Color("383530")
const STEEL := Color("918479")
const GOLD := Color("c78734")
const BLUE := Color("587e90")
const DEEP := Color("35515b")
const BONE := Color("dfd5b4")
const ORANGE := Color("d25c2d")
const RUST := Color("873820")
const WHITE := Color("ffefbb")
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const IRON := Color("53483f")
const UNIT := .277
const FRONT := .378*UNIT
const REAR := .388*UNIT
const PACK := Vector3(-2.315,1.249,0)*UNIT
var front:MeshInstance3D
var rear:MeshInstance3D
var brake:MeshInstance3D

func setup(cache:Dictionary):
	if cache.is_empty():
		cache.body = _body()
		cache.front = _tires(FRONT)
		cache.rear = _tires(REAR)
		cache.brake = _board()
	_part(cache.body,"Paint",Vector3.ZERO)
	front = _part(cache.front,"Front",Vector3(1.535*UNIT,FRONT,0))
	rear = _part(cache.rear,"Rear",Vector3(-1.405*UNIT,REAR,0))
	brake = _part(cache.brake,"BrakeBoard",PACK)
	brake.visible = false
	brake.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _part(data:Dictionary,label:String,at:Vector3) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = data.mesh
	node.material_override = data.paint
	node.position = at
	add_child(node)
	return node

func advance(metres:float,remaining:float,_yaw:float):
	front.rotation.z = -metres/FRONT
	rear.rotation.z = -metres/REAR
	brake.visible = remaining>0
	if not brake.visible: return
	var t:=maxf(0,1.5-remaining)
	var raised:=smoothstep(0,.194,t)*smoothstep(0,.164,remaining)
	brake.rotation.z=lerpf(-PI*.5,-.085,raised)

static func _batch(p:Batch) -> Dictionary:
	for i in p.colors.size():
		p.colors[i] = p.colors[i].srgb_to_linear()
	var node := p.mesh(true)
	var data := {"mesh":node.mesh,"paint":node.material_override}
	node.free()
	return data

static func _tube(p:Batch,from:Vector3,to:Vector3,r:float,paint:Color,sides:=5):
	var axis := from.direction_to(to)
	var across := axis.cross(Vector3.UP if absf(axis.y)<.9 else Vector3.RIGHT).normalized()
	var rim := PackedVector3Array()
	var end := PackedVector3Array()
	for i in sides:
		var offset := across.rotated(axis,-TAU*i/sides)*r
		rim.append(from+offset)
		end.append(to+offset)
	p.band(rim,end,paint)
	rim.reverse()
	p.cap(rim,paint)
	p.cap(end,paint)

# Stamped hubcaps are flat at game scale. Only the surrounding tyre
# needs a second face. Reuse these disks on loaders and tracked rigs.
static func disk(p:Batch,at:Vector3,normal:Vector3,r:float,c:Color,sides:=8):
	var tangent := Vector3.UP if absf(normal.y)<.9 else Vector3.RIGHT
	var ring := PackedVector3Array()
	for i in sides:
		ring.append(at+tangent.rotated(normal,-TAU*i/sides)*r)
	p.cap(ring,c)

# The salt yard crane belongs to the Union. Leave the split drop on
# its steel door. All Board traffic wears the slanted tally instead.
static func union_stamp(p:Batch,at:Vector3,out:Vector3,up:Vector3,r:float):
	var u := up.cross(out)*r
	var v := up*r
	p.triangle(at+v,at+u*.674,at-u*.674,BONE)
	p.quad(at-u*.61-v*.166,at+u*.61-v*.166,at+u*.389-v*.627,at-u*.389-v*.627,Color("80c4b5"))

# Two strokes of the Board's slanted load tally. The second stamp is
# clipped by the panel lip. There is no Union seal on Board equipment.
static func seal(p:Batch,at:Vector3,out:Vector3,up:Vector3,r:float):
	var u:=up.cross(out)*r
	var v:=up*r
	p.quad(at-u*.92-v*.47,at-u*.46-v*.47,at+u*.04+v*.61,at-u*.37+v*.6,BONE)
	p.quad(at-u*.22-v*.49,at+u*.286-v*.49,at+u*.71+v*.453,at+u*.207+v*.475,ORANGE)

# Layer a few chipped edges over a single plate. The worn strip narrows
# away from its source. Tangents inherited from the plate keep its fold
# and normals intact even on curved panels.
static func wear(p:Batch,a:Vector3,u:Vector3,v:Vector3,rust:Color):
	p.triangle(a,a+u,a+v*.45,rust)
	p.quad(a+u*.06,a+u*.21,a+u*.19+v*.79,a+u*.09+v,rust)
	p.triangle(a+u*.61+v*.41,a+u*.82+v*.43,a+u*.65+v*.58,rust)
	p.triangle(a+u*.27+v*.68,a+u*.33+v*.64,a+u*.31+v*.79,rust)

# All dimensions below are in metres, in the field notebook's local axes.
# Round the rims. A hub mark and three plugged holes show their rotation.
static func axle(batch:Batch,r:float,width:float,tread:float,rim:Color,n:int):
	for s:float in [-1.,1.]:
		var normal:=Z*s
		var outer:=normal*width
		var a:=PackedVector3Array()
		var b:=PackedVector3Array()
		for i in n:
			var u:=Y.rotated(normal,-TAU*i/n)*r
			a.append(outer-normal*tread+u)
			b.append(outer+u)
		batch.band(a,b,INK)
		batch.cap(b,RUBBER)
		disk(batch,outer+normal*.008,normal,r*.575,rim,n)
		disk(batch,outer+normal*.016,normal,r*.264,INK,7)
		var plug:=outer+normal*.022+Vector3(.31,.269,0)*r
		disk(batch,plug,normal,r*.091,BONE,4)
		for i in 3:
			var u:Vector3=Y.rotated(normal,TAU*i/3)*r*.413
			disk(batch,outer+normal*.016+u,normal,r*.073,INK,4)

static func _tires(radius:float) -> Dictionary:
	var p:=Batch.new()
	axle(p,radius/UNIT,.915,.255,GOLD,16)
	p.verts=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*UNIT),Vector3.ZERO)*p.verts
	return _batch(p)

# Reusable folded profiles for roofs, sill moldings and toolboxes.
static func deck(a:float,b:float,h:float,w:float,r:float) -> PackedVector3Array:
	return PackedVector3Array([
		Vector3(a+r,h,-w),Vector3(b-r,h,-w),Vector3(b,h,r-w),Vector3(b,h,w-r),
		Vector3(b-r,h,w),Vector3(a+r,h,w),Vector3(a,h,w-r),Vector3(a,h,r-w)])

static func plate(p:Batch,o:Vector3,u:Vector3,v:Vector3,c:Color):
	p.quad(o-u-v,o+u-v,o+u+v,o-u+v,c)

static func arch(p:Batch,x:float,y:float,s:float,width:float,r:float,c:Color):
	var prev:=Vector3.ZERO
	var at:=Vector3(x,y,s*width)
	var depth:=Z*s*.16
	for i in 9:
		var pt:=Vector3(cos(i*PI/8),sin(i*PI/8),0)
		if i:
			var a:=at+r*prev
			var b:=at+r*pt
			p.quad(a,b,b-depth,a-depth,RUBBER)
			p.quad(a,a+prev*.053,b+pt*.053,b,c)
		prev=pt

static func _body() -> Dictionary:
	var p:=Batch.new()
	shell(p,false)
	return _batch(p)

static func shell(p:Batch,recovery:bool,staff:=false):
	var glass:=Color("344653")
	var primer:=Color("79785d")
	var lip:=Color("b6ada0")
	# Long ladder frame, deep sill and rolled wheel openings. The side
	# plates stop at the crown of each opening, exposing the tyre.
	p.box(Vector3(0,.539,0),Vector3(4.728,.371,1.325),INK)
	p.box(Vector3(.089,.738,0),Vector3(1.502,.612,1.768),DEEP)
	for s:float in [-1.,1.]:
		for i in 2:
			var x:=1.535 if i else -1.405
			var l:=.849 if i else -2.349
			var r:=2.33 if i else -.696
			var top:=1.028 if i else 1.083
			var z:=.89*s
			var prev:=Vector3(x+.437,.393,z)
			for j in range(1,9):
				var next:=Vector3(x+.437*cos(j*PI/8),.393+.437*sin(j*PI/8),z)
				p.quad(prev,Vector3(prev.x,top,z),Vector3(next.x,top,z),next,BLUE)
				prev=next
			for q:Vector2 in [Vector2(l,x-.437),Vector2(x+.437,r)]:
				p.quad(Vector3(q.x,.407,z),Vector3(q.y,.407,z),Vector3(q.y,top,z),Vector3(q.x,top,z),BLUE)
			arch(p,x,.385,s,.96,.418,STEEL if i else DEEP)
			plate(p,Vector3((l+r)*.5,.944,z+.01*s),X*((r-l)*.5),Y*.018,lip)
			plate(p,Vector3(x-.433,.298,.793*s),Y*.114,Z*.138,RUBBER)
		# Donor door, handle and rubbed edge of the step.
		plate(p,Vector3(.09,.761,.897*s),X*.621,Y*.302,INK)
		plate(p,Vector3(.09,.761,.904*s),X*.596,Y*.281,primer if s>0 else BLUE)
		plate(p,Vector3(-.311,.946,.916*s),X*.093,Y*.029,INK)
		if staff:union_stamp(p,Vector3(.357,.763,.918*s),Z*s,Y,.175)
		elif s<0:seal(p,Vector3(.357,.763,.918*s),Z*s,Y,.175)
		p.box(Vector3(.092,.392,.883*s),Vector3(1.476,.061,.229),STEEL)
		wear(p,Vector3(-.39,.497,.923*s),X*.557,Y*.097,RUST)
		wear(p,Vector3(-1.89,.921,.894*s),X*.41,-Y*.079,RUST)
	# Glazed cab. Taper on every side, including a narrow rear window.
	var belt:=deck(-.641,.925,1.078,.884,.091)
	var head:=deck(-.563,.427,1.647,.794,.074)
	p.band(deck(-.646,.951,.987,.898,.09),belt,BLUE)
	p.band(belt,head,BLUE)
	for s:float in [-1.,1.]:
		var a:=Vector3(-.468,1.104,.899*s)
		var b:=Vector3(.791,1.104,.899*s)
		var c:=Vector3(.363,1.594,.821*s)
		var d:=Vector3(-.436,1.594,.821*s)
		p.quad(a,b,c,d,INK)
		p.quad(a+Vector3(.029,.027,.004*s),b+Vector3(-.056,.027,.004*s),c+Vector3(-.011,-.024,.014*s),d+Vector3(.027,-.024,.014*s),glass)
		_tube(p,Vector3(.411,1.103,.914*s),Vector3(.355,1.604,.839*s),.021,STEEL,4)
		_tube(p,Vector3(.552,1.118,.891*s),Vector3(.613,1.251,1.091*s),.018,INK,4)
		p.box(Vector3(.618,1.239,1.086*s),Vector3(.069,.137,.206),STEEL,-s*.16)
		p.triangle(c+Z*s*.027,d+Z*s*.027,d+Vector3(.124,-.072,.038*s),Color("738688"))
	p.quad(Vector3(.911,1.129,-.79),Vector3(.911,1.129,.79),Vector3(.473,1.615,.708),Vector3(.473,1.615,-.708),glass)
	# Broken reflection and two parked wipers sit clear of the cowl.
	p.quad(Vector3(.496,1.613,-.689),Vector3(.496,1.613,.689),Vector3(.606,1.486,.688),Vector3(.519,1.589,-.674),Color("85989c"))
	p.quad(Vector3(-.656,1.142,-.703),Vector3(-.656,1.142,.703),Vector3(-.598,1.577,.672),Vector3(-.598,1.577,-.672),glass)
	for z:float in [-.411,.313]:
		plate(p,Vector3(.876,1.207,z),Z*.317,Vector3(-.014,.014,0),RUBBER)
		p.triangle(Vector3(.933,1.132,z+.142),Vector3(.885,1.205,z-.127),Vector3(.885,1.205,z-.05),IRON)
	var roof:=deck(-.522,.373,1.721,.759,.119)
	p.band(deck(-.609,.491,1.632,.851,.099),roof,BLUE)
	p.cap(roof,BLUE)
	plate(p,Vector3(-.073,1.729,-.304),X*.445,Z*.168,BONE)
	plate(p,Vector3(-.073,1.729,-.523),X*.445,Z*.024,BONE)
	for s:float in [-1.,1.]:
		plate(p,Vector3(-.084,1.729,.654*s),X*.365,Z*.019,DEEP)
	wear(p,Vector3(-.511,1.732,.291),X*.391,Z*.131,RUST)
	wear(p,Vector3(.332,1.739,-.438),-X*.196,Z*.172,BLUE)
	# Sloping bonnet with edge creases, cropped vents and water stencil.
	var hood:=deck(.853,2.328,1.146,.891,.108)
	for i in hood.size():hood[i].y-=hood[i].x*.045
	p.band(deck(.854,2.331,.955,.891,.093),hood,BLUE)
	p.cap(hood,BLUE)
	var slope:=Vector3(1,-.045,0)
	if staff:union_stamp(p,Vector3(1.68,1.093,0),Vector3(.045,1,0).normalized(),-slope.normalized(),.31)
	else:Board.ticket(p,Vector3(1.68,1.093,.082),slope*.416,Z*.329,2)
	for s:float in [-1.,1.]:
		plate(p,Vector3(1.573,1.082,.662*s),slope*.633,Z*.014,lip)
		for i in 3:
			plate(p,Vector3(1.129,1.102,.39*s)+slope*i*.103,slope*.027,Z*.171,DEEP)
	wear(p,Vector3(2.287,1.057,-.363),-slope*.25,Z*.145,RUST)
	for i in 14:
		plate(p,Vector3(.98,1.113,-.492+i*.074),slope*.04,Z*.017,IRON)
	p.box(Vector3(2.292,.718,0),Vector3(.139,.534,1.739),BLUE)
	plate(p,Vector3(2.375,.811,0),Z*.823,Y*.147,INK)
	for i in 3:plate(p,Vector3(2.391,.732+.078*i,0),Z*.536,Y*.012,STEEL)
	for s:float in [-1.,1.]:
		disk(p,Vector3(2.395,.819,.674*s),X,.133,lip,10)
		disk(p,Vector3(2.407,.819,.674*s),X,.103,WHITE,10)
		plate(p,Vector3(2.378,.586,.577*s),Y*.039,Z*.109,ORANGE)
	p.box(Vector3(2.355,.47,0),Vector3(.193,.159,1.874),STEEL)
	plate(p,Vector3(2.464,.476,0),Z*.172,Y*.062,BONE)
	for s:float in [-1.,1.]:
		p.box(Vector3(2.421,.491,.451*s),Vector3(.106,.241,.092),INK)
		plate(p,Vector3(2.186,.887,.916*s),X*.067,Y*.031,ORANGE)
	# Ribbed open bed with a hose roll at the headboard,
	# spare utility wheel, battered jerry cans and planked side rails.
	p.box(Vector3(-1.521,.632,0),Vector3(1.65,.106,1.67),STEEL)
	for i in 10:plate(p,Vector3(-1.491,.694,.133*i-.598),X*.784,Z*.024,IRON)
	for x:float in [-.743,-2.309]:
		p.box(Vector3(x,.843,0),Vector3(.096,.481,1.76),BLUE)
	p.box(Vector3(-2.346,.476,0),Vector3(.168,.144,1.836),STEEL)
	for s:float in [-1.,1.]:
		p.box(Vector3(-1.518,1.069,.799*s),Vector3(1.636,.072,.189),BLUE)
		p.box(Vector3(-1.493,1.172,.793*s),Vector3(1.58,.131,.072),Color("8d6d4f"))
		plate(p,Vector3(-2.37,.832,.778*s),Y*.144,Z*.069,ORANGE)
		_tube(p,Vector3(-1.456,1.109,.816*s),Vector3(-.813,1.654,.651*s),.038,STEEL,4)
		_tube(p,Vector3(-.811,1.092,.694*s),Vector3(-.813,1.654,.651*s),.042,STEEL,4)
		wear(p,Vector3(-2.298,1.112,.836*s),X*.493,Z*.038*s,RUST)
	_tube(p,Vector3(-.813,1.654,-.681),Vector3(-.813,1.654,.681),.039,STEEL,4)
	if staff:return # Parked utility bodies get their own equipment before scaling.
	if recovery:
		p.verts=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*UNIT),Vector3.ZERO)*p.verts
		return
	_tube(p,Vector3(-2.315,1.249,-.869),Vector3(-2.315,1.249,.869),.05,STEEL,7)
	for side:float in [-1.,1.]:
		_tube(p,Vector3(-2.315,1.064,.779*side),Vector3(-2.315,1.25,.779*side),.048,RUST,4)
	var hub:=Vector3(-1.767,.942,-.184)
	_tube(p,hub-Y*.241,hub,.381,RUBBER,14)
	disk(p,hub+Y*.011,Y,.196,GOLD,12)
	disk(p,hub+Y*.021,Y,.068,INK,8)
	for i in 5:disk(p,hub+Y*.018+X.rotated(Y,i*TAU/5)*.135,Y,.029,IRON,4)
	for i in 2:
		var can:=Vector3(-1.543-i*.371,.946,.416)
		p.box(can,Vector3(.328,.462,.207),ORANGE if i==0 else GOLD)
		p.box(can+Y*.254,Vector3(.176,.057,.059),INK)
	p.box(Vector3(-1.076,.881,0),Vector3(.413,.39,1.241),RUST)
	_tube(p,Vector3(-1.073,1.214,-.573),Vector3(-1.073,1.214,.573),.154,Color("b09874"),10)
	for s:float in [-1.,1.]:
		_tube(p,Vector3(-1.073,1.214,.269*s),Vector3(-1.073,1.214,.352*s),.161,IRON,9)
	p.verts=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*UNIT),Vector3.ZERO)*p.verts

static func _board() -> Dictionary:
	var p:=Batch.new()
	p.box(Y*.119,Vector3(.019,.237,.483),IRON)
	for s:float in [-1.,1.]:
		var face:=Vector3(s*.011,.12,0)
		plate(p,face,Y*.097,Z*.227,BONE)
		for z:float in [-.195,-.086,.023,.132]:
			var a:=face+Z*z-Y*.097+X*s*.003
			var b:=a+Y*.194+Z*.046
			p.quad(a,a+Z*.046,b+Z*.046,b,ORANGE)
		wear(p,face+X*s*.005-Y*.097+Z*.074,-Z*.103,Y*.034,IRON)
		p.box(Vector3(0,.024,.178*s),Vector3(.031,.064,.051),STEEL)
	return _batch(p)
