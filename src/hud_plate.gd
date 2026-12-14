extends RefCounted
## Each stamped plate was over 35 separate draw commands, even with retained
## canvas items. Keep the paint, scratches and rolled edges in one 2D surface.
## The seed for wear is its actual HUD position, so adjacent cards still vary.
const DARK:=Color("0d1315")
const NICK:=Color("3b201986")
const CHIP:=Color("d4e3db68")
var points:=PackedVector2Array()
var colors:=PackedColorArray()
var indices:=PackedInt32Array()

func _face(polygon:PackedVector2Array,paint:Color):
	var start:=points.size()
	points.append_array(polygon)
	for i in polygon.size():colors.append(paint)
	for i in range(2,polygon.size()):
		indices.append(start)
		indices.append(start+i-1)
		indices.append(start+i)

func _slab(p:Vector2,s:Vector2,r:int,paint:Color):
	var a:=Vector2(r,0)
	var b:=Vector2(0,r)
	var w:=Vector2(s.x,0)
	var h:=Vector2(0,s.y)
	_face([p+a,p+w-a,p+w+b,p+s-b,p+s-a,p+h+a,p+h-b,p+b],paint)

func _scratch(x:float,y:float,w:float,h:float,paint:Color):
	_face([Vector2(x,y),Vector2(x+w,y),Vector2(x+w,y+h),Vector2(x,y+h)],paint)

func make(r:Rect2,paint:Color,notch:int)->ArrayMesh:
	var x:=r.position.x
	var y:=r.position.y
	var w:=r.size.x
	var h:=r.size.y
	_slab(r.position+Vector2(0,3),r.size,notch,DARK)
	_slab(r.position,r.size,notch,paint.darkened(.49))
	_slab(r.position,r.size-Vector2(0,2),notch,paint.lightened(.31))
	_slab(r.position+Vector2.ONE,r.size-Vector2(2,3),notch-1,paint)
	_scratch(x+notch,y+h-5,w-2*notch,2,Color("29161032"))
	# Rust sits under flaking enamel along the pressed lower lip.
	# Keep the chips out of the stencil area, even on the smaller key caps.
	var chip:=int(x+notch+2+fposmod(7*x+5*y,w-2*notch-16))
	_face([Vector2(chip,y+h-3),Vector2(chip+1,y+h-5),Vector2(chip+6,y+h-6),
		Vector2(chip+11,y+h-3)],Color("a85c3b94"))
	_scratch(chip+1,y+h-5,4,1,CHIP)
	_scratch(chip+6,y+h-4,6,1,NICK)
	for i in 6:
		var left:=int(x+6+fmod(i*19.0+x*1.7+y*.63,w-21))
		var width:=2+i%4
		_scratch(left,y+i%3,width,1,NICK)
		_scratch(left-1,y+h-4+i%3,width+1,1,CHIP)
		if i%2==0:
			_scratch(left+3,y+h-3,i+1,1,NICK)
			_scratch(left+1,y+2,i+2,1,CHIP)
	for i in 3:
		var p:=Vector2(x+9+fmod(i*26.+y*.77+x*.69,w-28),y+5+fmod(6+i*7.55+x*1.8,h-12)).round()
		_face([p,p+Vector2(5-i,-2),p+Vector2(5-i,-1),p+Vector2.DOWN],Color("11171a37"))
		_scratch(p.x-2,p.y+1,1,1,NICK)
	var data:=[]
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX]=points
	data[Mesh.ARRAY_COLOR]=colors
	data[Mesh.ARRAY_INDEX]=indices
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	return mesh
