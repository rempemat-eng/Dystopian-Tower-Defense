extends "res://src/props.gd"
## Surface builder for the quarry. Colors stay in the same sRGB palette
## throughout construction, including the painted light falloff.
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK

func pipe(a:Vector3,b:Vector3,r:float,c:Color,sides:=8,end_radius:=-1.0):
	var axis := a.direction_to(b)
	var u := axis.cross(Z if absf(axis.z)<.9 else X).normalized()
	var v := u.cross(axis)
	var low := PackedVector3Array()
	var high := PackedVector3Array()
	for i in sides:
		var angle := (i+.5)*TAU/sides
		var ray := u*cos(angle)+v*sin(angle)
		low.append(a+ray*r)
		high.append(b+ray*(r if end_radius<0.0 else end_radius))
	band(low,high,c)
	low.reverse()
	cap(low,c)
	cap(high,c)

func rim(p:Vector3,rx:float,rz:float,cut:float,yaw:float) -> PackedVector3Array:
	var result := PackedVector3Array()
	cut = minf(cut,minf(rx,rz)*.8)
	for q in [Vector2(-rx+cut,-rz),Vector2(rx-cut,-rz),Vector2(rx,-rz+cut),
			Vector2(rx,rz-cut),Vector2(rx-cut,rz),Vector2(-rx+cut,rz),
			Vector2(-rx,rz-cut),Vector2(-rx,-rz+cut)]:
		result.append(p+Vector3(q.x,0,q.y).rotated(Y,yaw))
	return result

func block(p:Vector3,size:Vector3,cut:float,paint:Color,yaw:=0.0):
	var r := size*.5
	var high := rim(p+Y*r.y,r.x,r.z,cut,yaw)
	band(rim(p-Y*r.y,r.x,r.z,cut,yaw),high,paint)
	cap(high,paint)

func beam(a:Vector3,b:Vector3,w:float,d:float,c:Color):
	var axis := a.direction_to(b)
	var u := axis.cross(Y if absf(axis.y)<.9 else Z).normalized()*w*.5
	var v := u.normalized().cross(axis)*d*.5
	var low := PackedVector3Array([a-u-v,a+u-v,a+u+v,a-u+v])
	var high := PackedVector3Array([b-u-v,b+u-v,b+u+v,b-u+v])
	band(low,high,c)
	low.reverse()
	cap(low,c)
	cap(high,c)

# Traffic and floodwater run over the buried pipe. A flush strip of
# inspection plates ties the two risers together below the ballast.
func sleeve(a:Vector3,end:Vector3,iron:Color,paint:Color,level:=.002):
	a.y=level
	end.y=level
	var axis:=a.direction_to(end)
	var n:=axis.cross(Y)
	var panels:=ceili(a.distance_to(end)/.48)
	line(a,end,.517,iron.darkened(.33))
	for i in panels:
		var left:=a.lerp(end,i/float(panels))+axis*.012+Y*.002
		var right:=a.lerp(end,(i+1.)/panels)-axis*.012+Y*.002
		line(left,right,.49,iron.lightened(.034*(i%3)))
		line(left+Y*.002,right+Y*.002,.12,paint)
		for side:float in [-1.,1.]:
			var lug:=left+n*.171*side+Y*.002
			line(lug+axis*.034,lug+axis*.11,.042,iron.darkened(.46))

func pool(p:Vector3,r:Vector2,c:Color):
	var rays := ring(p.x,p.y,p.z,r.x,r.y,16)
	for i in rays.size():
		triangle(p,rays[i],rays[(i+1)%rays.size()],c)
		colors[-2] = Color(c,0)
		colors[-1] = Color(c,0)

func finish(title:String,glow:=false) -> MeshInstance3D:
	for i in colors.size():
		colors[i] = colors[i].srgb_to_linear()
	var body := mesh()
	body.name = title
	if glow:
		var mat := body.material_override as StandardMaterial3D
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return body
