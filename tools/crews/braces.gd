extends RefCounted
## Shop stock shared by both mesh tiers. Fit the little bearers, risers
## and straps into the existing fixed mesh before measuring the atlas.
## Endpoints use the same X, Y, up convention as the Blender miniatures.

const PLANK:=Color("765941")
const EDGE:=Color("918672")
const ANGLE:=Color("48433e")
const LACQUER:=Color("40625c")
const WOOD:=1
const STEEL:=2
const ENAMEL:=3
const CONTACT:=4

var mesh_scale:float
var full:bool
var issued:=false
var tools:=SurfaceTool.new()

func _member(a:Vector3,b:Vector3,w:float,h:float,colour:Color,kind:int):
	issued=true
	var axis:=a.direction_to(b)
	var side:=axis.cross(Vector3(0,0,1) if absf(axis.z)<.925 else Vector3(0,1,0)).normalized()
	var up:=axis.cross(side)
	var edge:=.22 if full else .0
	var profile:=[Vector2(-1.,-1.+edge),Vector2(-1.+edge,-1.),Vector2(1.-edge,-1.),Vector2(1.,-1.+edge),
		Vector2(1.,1.-edge),Vector2(1.-edge,1.),Vector2(-1.+edge,1.),Vector2(-1.,1.-edge)]
	if not full:profile=[profile[1],profile[3],profile[5],profile[7]]
	var rim:Array[Vector3]=[]
	for p:Vector2 in profile:rim.append(side*p.x*(w*.5)+up*p.y*(h*.5))
	var paint:=colour.srgb_to_linear()
	for i in rim.size():
		var j:=(i+1)%rim.size()
		var n:=axis.cross(rim[i]-rim[j]).normalized()
		_quad([a+rim[i],b+rim[i],b+rim[j],a+rim[j]],n,paint,kind,axis)
	for i in range(1,rim.size()-1):
		_quad([a+rim[0],a+rim[i],a+rim[i+1]],-axis,paint,kind,side)
		_quad([b+rim[0],b+rim[i+1],b+rim[i]],axis,paint,kind,side)

func _quad(points:Array,n:Vector3,paint:Color,kind:int,axis:Vector3):
	tools.set_normal(Vector3(n.x,n.z,-n.y))
	tools.set_uv2(Vector2(kind,float(absf(axis.y)>absf(axis.x))))
	for i in ([0,1,2,2,3,0] if points.size()==4 else [0,1,2]):
		var p:Vector3=points[i]
		# The bottom of a buried shoe receives little sky. The top edge
		# stays lighter, including where Low omits the chamfer.
		paint.a=.57+.2*smoothstep(.01,.36,p.z)+.14*maxf(0.,n.z)
		tools.set_color(paint)
		tools.add_vertex(Vector3(p.x,p.z,-p.y)*mesh_scale)

func _stock(type:String,k:int):
	match type:
		"comb":
			for x in [-1.119,.066]:
				_member(Vector3(x,.089,.035),Vector3(x,1.092,.035),.143,.078,PLANK,WOOD)
				_member(Vector3(x,.95,.15),Vector3(x,.95,.57),.088,.096,ANGLE,CONTACT)
				_member(Vector3(x,.948,.528),Vector3(x,.531,.528),.072,.091,EDGE,STEEL)
				_member(Vector3(x,.95,.24),Vector3(x,.59,.531),.051,.064,ANGLE,CONTACT)
			if k!=2:
				for x in [1.098,1.454]:
					_member(Vector3(x,.045,.034),Vector3(x,.995,.034),.101,.077,PLANK,WOOD)
		"standpipe":
			var rise:=.773 if k==2 else (.513 if k==4 else .217)
			for x in [-1.219,-.533]:
				var foot:=Vector3(x,-1.263 if k==2 else -1.04,.032)
				_member(foot,Vector3(x,-.776,rise-.045),.082,.107,ANGLE,CONTACT)
				_member(foot+Vector3(0,-.054,0),foot+Vector3(0,.12,0),.149,.071,EDGE,STEEL)
				if k==2:_member(Vector3(x,-1.132,.112),Vector3(x,-1.132,.25),.079,.113,EDGE,STEEL)
		"watch":
			# Feet under the split control case. Secure both portable cases.
			for y in [-.174,.296]:_member(Vector3(-.11,y,.073),Vector3(.666,y,.073),.123,.152,ANGLE,CONTACT)
			for x in [1.104,1.316]:
				_member(Vector3(x,-.439,.717),Vector3(x,.316,.717),.041,.028,PLANK,WOOD)
				_member(Vector3(x,-.439,.717),Vector3(x,-.504,.023),.037,.035,PLANK,WOOD)
				_member(Vector3(x,.316,.717),Vector3(x,.294,.022),.037,.035,PLANK,WOOD)
		"winch":
			# Both corners of the blue service housing meet a deck runner.
			for x in [-1.309,-1.016]:_member(Vector3(x,-1.022,.461),Vector3(x,-.563,.461),.079,.127,ANGLE,CONTACT)
		"rack":
			# Seat the hanging docket on both diagonal stays.
			for x in [-.513,.513]:_member(Vector3(x,-.85,.85),Vector3(x,-.697,.85),.082,.081,ANGLE,CONTACT)
			if k==3:_member(Vector3(.473,-1.153,.485),Vector3(.773,-1.153,.485),.22,.072,LACQUER,ENAMEL)
		"flak":
			if k==1:
				for x in [-.528,.528]:
					_member(Vector3(x-.348,-1.047,.034),Vector3(x+.349,-1.047,.034),.413,.081,PLANK,WOOD)
			if k==4:
				_member(Vector3(1.21,-.082,.948),Vector3(1.21,-.082,1.43),.083,.064,ANGLE,CONTACT)
				_member(Vector3(1.21,-.183,.949),Vector3(1.21,.048,.949),.078,.081,EDGE,STEEL)
		"mortar":
			if k==4:
				# Carry the three loose boards across both pairs of table legs.
				for y in [-.306,.741]:
					_member(Vector3(-1.435,y,.795),Vector3(-.612,y,.795),.08,.069,PLANK,WOOD)
			else:
				# Stake the forward bay number into the bagged edge.
				for x in [-.231,.369]:
					_member(Vector3(x,-1.632,.022),Vector3(x,-1.642,.391),.052,.056,ANGLE,CONTACT)

func fit(mesh:ArrayMesh,type:String,k:int,scale:float,close:bool)->ArrayMesh:
	mesh_scale=scale
	full=close
	tools.begin(Mesh.PRIMITIVE_TRIANGLES)
	_stock(type,k)
	if not issued:return mesh
	tools.index()
	var stock:=tools.commit_to_arrays()
	var old:=mesh.surface_get_arrays(0)
	# Packed imports contain renderer-generated tangents. The combined mesh
	# regenerates them from the merged normal stream.
	old[Mesh.ARRAY_TANGENT]=null
	var base:int=old[Mesh.ARRAY_VERTEX].size()
	var ids:PackedInt32Array=stock[Mesh.ARRAY_INDEX]
	for i in ids.size():ids[i]+=base
	stock[Mesh.ARRAY_INDEX]=ids
	for field in [Mesh.ARRAY_VERTEX,Mesh.ARRAY_NORMAL,Mesh.ARRAY_COLOR,Mesh.ARRAY_TEX_UV2,Mesh.ARRAY_INDEX]:
		var batch=old[field]
		batch.append_array(stock[field])
		old[field]=batch
	var combined:=ArrayMesh.new()
	combined.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,old)
	return combined
