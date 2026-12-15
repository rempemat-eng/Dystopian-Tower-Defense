extends RefCounted
## Load-bearing frames, stamped signs and rolled stock for the water crews.
## Dimensions use the same local space as each of the animated depot joints.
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
const CHALK := Color("ebe9df")
const SLAB := Color("a09782")
const BARK := Color("584032")
const WOOD := Color("90664a")
const PINE := Color("b0855b")
const SACK := Color("bca27a")
const CLOTH := Color("967654")
const OLIVE := Color("62684e")
const LIGHT := Color("eac05c")
const RUST := Color("914728")
const WATER := Color("375957")

# Narrow angle stock. The two webs meet on an edge so the silhouette stays
# visible from the side as the head slews. Also used for rail and ladder rungs.
static func _strut(p:Props,a:Vector3,b:Vector3,w:float,c:Color):
	var d:=(b-a).normalized()
	var x:=d.cross(Y if absf(d.y)<.96 else Z).normalized()*w*.5
	var y:=d.cross(x)
	p.quad(a-x+y,b-x+y,b+x+y,a+x+y,c)
	p.quad(a+x+y,b+x+y,b+x-y,a+x-y,c.darkened(.14))

static func _wire(p:Props,pts:Array,w:float,c:Color):
	for i in range(1,pts.size()):
		_strut(p,pts[i-1],pts[i],w,c)

static func _face(p:Props,a:Vector3,w:Vector3,h:Vector3,c:Color):
	p.quad(a-w-h,a-w+h,a+w+h,a+w-h,c)

# Folded face with four clipped corners and an exposed metal edge.
static func _panel(p:Props,a:Vector3,x:Vector3,y:Vector3,thickness:float,c:Color,cut:=.15):
	var n:=x.cross(y).normalized()
	var rim:=PackedVector3Array([a-x*(1.-cut)-y,a-x-y*(1.-cut),a-x+y*(1.-cut),a-x*(1.-cut)+y,
		a+x*(1.-cut)+y,a+x+y*(1.-cut),a+x-y*(1.-cut),a+x*(1.-cut)-y])
	p.cap(rim,c)
	if thickness<=0:return
	var back:=PackedVector3Array()
	for v in rim:back.append(v-n*thickness)
	p.band(back,rim,c.darkened(.19))

# Turning a profile preserves the smooth cylindrical edge without extra
# tessellation. Equal stations are flat annular bands. Offset along axis
# is the first coordinate, the outside radius is the second.
static func _turn(p:Props,o:Vector3,d:Vector3,profile:Array,coats:Array,n:=10,cap:=true):
	var rad:=d.cross(Y if absf(d.y)<.94 else -X).normalized()
	var ring:=PackedVector3Array()
	for i in profile.size():
		var a:float=profile[i][0]
		var r:float=profile[i][1]
		var step:=PackedVector3Array()
		for j in n:step.append(o+d*a+rad.rotated(d,-TAU*j/n)*r)
		if i:
			var start:=p.verts.size()
			p.band(ring,step,coats[i-1])
			var offset:float=a-profile[i-1][0]
			if absf(offset)>.002:
				var slope:float=(profile[i-1][1]-r)/offset
				for j in range(start,p.verts.size()):
					var v:=p.verts[j]-o
					p.normals[j]=((v-d*v.dot(d)).normalized()*signf(offset)+d*slope*signf(offset)).normalized()
		ring=step
	if cap:p.cap(ring,coats[-1])

static func _disk(p:Props,ctr:Vector3,d:Vector3,r:float,c:Color,n:=8):
	var rad:=d.cross(Y if absf(d.y)<.94 else -X).normalized()*r
	var points:=PackedVector3Array()
	for i in n:points.append(ctr+rad.rotated(d,-TAU*i/n))
	p.cap(points,c)

static func _rib(p:Props,a:Vector3,w:Vector3,h:Vector3,c:Color,bays:=7):
	var n:=w.cross(h).normalized()
	for j in bays:
		var edge:=a-w+w*(2.*j/bays)
		var end:=edge+2*w/bays
		var fold:=edge.lerp(end,.21)+n*.022
		p.quad(edge-h,edge+h,fold+h,fold-h,c.darkened(.19))
		p.quad(fold-h,fold+h,end+h,end-h,c if j%5 else c.darkened(.09))
		if j%3==1:
			var patch:=fold+h*.73
			p.triangle(patch,patch+w*.081,patch-h*.38,RUST)

# Flatten the actual Barlow outlines into the same indexed part as the
# backboard. The labels have no second material, draw or billboard pass.
static func _stamp(p:Props,a:Vector3,x:Vector3,y:Vector3,value:String):
	var sign_mesh:=TextMesh.new()
	sign_mesh.font=preload("res://art/fonts/barlow-900.ttf")
	sign_mesh.font_size=16
	sign_mesh.curve_step=2.
	sign_mesh.depth=0.
	sign_mesh.text=value
	var bounds:=sign_mesh.get_aabb()
	var raw:=sign_mesh.get_mesh_arrays()
	var ids:PackedInt32Array=raw[Mesh.ARRAY_INDEX]
	var verts:PackedVector3Array=raw[Mesh.ARRAY_VERTEX]
	var glyph:=PackedVector3Array()
	for v in verts:
		var k:=v-bounds.get_center()
		glyph.append(a+x*(2*k.x/bounds.size.x)+y*(2*k.y/bounds.size.y))
	for j in range(0,ids.size(),3):
		var v:=glyph[ids[j]]
		var u:=glyph[ids[j+1]]
		var w:=glyph[ids[j+2]]
		# The inside return of a compact Barlow G can collapse onto its
		# neighbour when translated to world coordinates. A sliver that
		# closed has no visible ink and cannot supply a face normal.
		if (u-v).cross(w-v).length_squared()>=1e-15:
			p.triangle(v,u,w,CHALK)

static func _seal(p:Props,a:Vector3,x:Vector3,y:Vector3):
	var n:=x.cross(y).normalized()
	var b:=a+n*.004
	p.triangle(b-x*.66,b+y,b+x*.66,CHALK)
	p.quad(b-x*.68-y*.12,b+x*.68-y*.12,b+x*.43-y*.7,b-x*.43-y*.7,MAIN)
	p.triangle(b-x*.43-y*.7,b+x*.43-y*.7,b-y*.87,MAIN)

static func _case(p:Props,a:Vector3,w:float,d:float,h:float,c:Color):
	p.box(a+Y*h*.5,Vector3(2*w,h,2*d),c)
	var lid:=a+Y*(h+.012)
	_face(p,lid,X*w*1.04,-Z*d*1.04,c.lightened(.107))
	_face(p,lid+Z*d*1.045-Y*.016,X*w*1.05,Y*.016,IRON)
	for side:float in [-1.,1.]:
		_face(p,lid+X*w*.67*side+Z*d*1.071-Y*.031,X*.013,Y*.032,EDGE)
	_face(p,lid+Y*.004-X*w*.61,X*w*.092,-Z*d,PAINT)

static func _sack(p:Props,a:Vector3,x:Vector3,z:Vector3,h:float,c:Color):
	var rim:=PackedVector3Array()
	var foot:=PackedVector3Array()
	var center:=a+Y*h
	for corner in [Vector2(-.89,-.72),Vector2(.89,-.76),Vector2(1,.5),Vector2(.69,.91),Vector2(-.72,.9),Vector2(-1,.53)]:
		var span:Vector3=x*corner.x+z*corner.y
		foot.append(a+span*.9)
		rim.append(a+span+Y*h*(.66-.09*corner.x))
	var start:=p.verts.size()
	p.band(foot,rim,c.darkened(.106))
	for i in rim.size():
		p.triangle(center,rim[i],rim[(i+1)%rim.size()],c)
	for j in range(start,p.verts.size()):
		var v:=p.verts[j]-a
		var slope:=x*v.dot(x)/x.length_squared()+z*v.dot(z)/z.length_squared()
		p.normals[j]=(slope.normalized()+Y*(v.y/h-.38)*1.7).normalized()
	var notch:=center+x*.48+Y*.004
	p.triangle(notch,notch+x*.31+z*.28-Y*h*.22,notch+x*.38+z*.19-Y*h*.23,c.darkened(.25))

# 06 denotes the main, not a level or current reserve. These are small
# inspection plates read by the fitters at the plant. No unlit pass.
static func plant_plate(p:Props,a:Vector3,code:String,c:Color,w:=.228):
	var width:=clampf(w,.201,.299)
	var h:=.089
	_panel(p,a,X*width,Y*h,.034,SOOT)
	_panel(p,a+Z*.003,X*(width-.009),Y*(h-.009),.005,c)
	_seal(p,a-X*(width-.079)+Z*.006,X*.052,Y*.057)
	_stamp(p,a+Z*.012+X*.053,X*(width-.103),Y*.048,code)
	for side:float in [-1.,1.]:
		var hole:=a+X*side*(width-.026)-Y*.013
		_disk(p,hole+Z*.012,Z,.012,STEEL,7)
		p.triangle(hole+Z*.008, hole+Z*.008+X*.012,hole+Z*.008-Y*.04,RUST)

# Offset the flat plate from a round shell on a pair of short saddles.
# Set the back of each saddle into the local chord rather than the tangent.
static func tank_plate(p:Props,centre:Vector3,r:float,paint:Color):
	var front:=centre+Z*(r+.065)
	for side:float in [-1.,1.]:
		var clip:=front+X*.166*side
		var back:=centre+X*.166*side+Z*(sqrt(r*r-.166*.166)-.037)
		_strut(p,back,clip-Z*.021,.057,OXIDE)
	plant_plate(p,front,"06",paint)
