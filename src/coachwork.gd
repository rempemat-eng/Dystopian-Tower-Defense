extends RefCounted
## Folded pressings and wrapped glazing used by the local workshops.
## All parts go straight into the existing indexed, vertex-painted batches.
const P = preload("res://src/props.gd")
const Shop = preload("res://src/buggy.gd")
const Steel = preload("res://src/fittings.gd")
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const BOSS_SIZE := Vector3(1.,.76,.73)
const RUBBER := Color("242425")
const GLASS := Color("1d3036")
const SKY := Color("43575d")
const LINER := Color("393939")

static func _corners(at:Vector3,size:Vector3,r:float) -> PackedVector3Array:
	var a := X*size.x*.5
	var b := Z*size.z*.5
	return PackedVector3Array([
		at-a-b+X*r,at+a-b-X*r,at+a-b+Z*r,at+a+b-Z*r,
		at+a+b-X*r,at-a+b+X*r,at-a+b-Z*r,at-a-b+Z*r])

static func press(p:P,at:Vector3,size:Vector3,paint:Color,fold:float):
	var bottom := at-Y*size.y*.5
	var edge := at+Y*size.y*.5
	var wall := _corners(edge-Y*fold,size,fold*1.6)
	var lid := _corners(edge,size-(X+Z)*(fold*2.),fold)
	p.band(_corners(bottom,size,fold*1.6),wall,paint)
	p.band(wall,lid,paint.lightened(.069))
	p.cap(lid,paint)

# Near-black rubber rebate, narrow reflection with a raked leading post.
# The harbour wheelhouse leans forward to keep spray off its windows.
static func screen(p:P,at:Vector3,size:Vector3,rake:float,frame:Color):
	var lower := _corners(at-Y*size.y*.5,size,.045)
	var upper := _corners(at+Y*size.y*.5-X*rake*.5,size-X*rake-Z*.036,.047)
	for i in 8:
		var j := (i+1)%8
		var a:=lower[i]
		var b:=lower[j]
		var c:=upper[j]
		var d:=upper[i]
		if i%2:
			p.quad(a,b,c,d,frame)
		else:
			var left:=a.lerp(d,.83)
			var right:=b.lerp(c,.68)
			p.quad(a,b,right,left,GLASS)
			p.quad(left,right,c,d,SKY)
			if i==2 or size.x>.74:
				var n:=Y.cross((b-a).normalized())*.004
				# Gaskets sit just outside the glass.
				p.quad(a.lerp(b,.484)+n,a.lerp(b,.516)+n,d.lerp(c,.516)+n,d.lerp(c,.484)+n,RUBBER)

# Only the exposed end needs a cap where the base is let into sheet metal.
static func collar(p:P,at:Vector3,h:float,r:float,ink:Color,n:=10,tip:=-1.):
	var low:=p.ring(at.x,at.y,at.z,r,r,n)
	var outer:=r if tip<0 else tip
	var high:=p.ring(at.x,at.y+h,at.z,outer,outer,n)
	p.band(low,high,ink)
	p.cap(high,ink)

# Concealed backs share the chassis shadow. Dark stamped holes break the
# slip of the hub against the sidewall without modelling individual bolts.
static func wheel(p:P,center:Vector3,side:float,r:float,inside:float,outside:float,hub:Color,n:=14):
	var axis:=Z*side
	var face:=center+axis*outside
	var rim:=Steel._loop(face,axis,r,n)
	p.band(Steel._loop(center+axis*inside,axis,r,n),rim,RUBBER)
	p.cap(rim,RUBBER)
	Shop.disk(p,face+axis*.004,axis,r*.64,LINER,n)
	Shop.disk(p,face+axis*.009,axis,r*.534,hub,10)
	Shop.disk(p,face+axis*.013,axis,r*.248,LINER,8)
	for j in (5 if n>10 else 0):
		var mark:=face+axis*.015+Y.rotated(axis,TAU*j/5)*r*.386
		Shop.disk(p,mark,axis,r*.073,RUBBER,4)

# Wheel opening lip folded around the upper quarter of the tyre.
static func arch(p:P,hub:Vector3,r:float,side:float,paint:Color):
	var last:=Vector3.ZERO
	for i in 7:
		var a:=Y.rotated(Z,(i-3)*.419)
		if i:
			p.quad(hub+last*r,hub+a*r,hub+a*(r+.025),hub+last*(r+.025),paint)
			p.quad(hub+a*(r+.025),hub+last*(r+.025),hub+last*(r+.025)-Z*.135*side,hub+a*(r+.025)-Z*.135*side,paint.darkened(.14))
		last=a

# Scale the sheet in its local frame before skinning the hinged part.
static func form(p:P,dimensions:Vector3):
	for i in p.verts.size():
		p.verts[i]*=dimensions
		p.normals[i]=(p.normals[i]/dimensions).normalized()

# Restore the circular profile of wheels and flues as the cab narrows.
static func turning_radius(p:P,start:int,center:Vector3,k:float):
	for i in range(start,p.verts.size()):
		p.verts[i].x=center.x+(p.verts[i].x-center.x)*k
		p.normals[i]=(p.normals[i]/Vector3(k,1.,1.)).normalized()

# Hollow tubes for welded runs. Use a capped fitting at exposed ends.
static func tube(p:P,a:Vector3,b:Vector3,r:float,ink:Color,n:=8):
	var axis:=a.direction_to(b)
	p.band(Steel._loop(a,axis,r,n),Steel._loop(b,axis,r,n),ink)

static func rim(p:P,at:Vector3,axis:Vector3,r:float,width:float,ink:Color):
	var inner:=Steel._loop(at,axis,r-width*.5,16)
	var outer:=Steel._loop(at,axis,r+width*.5,16)
	p.band(inner,outer,ink)
	p.band(outer,Steel._loop(at-axis*width,axis,r+width*.5,16),ink)
