extends RefCounted
## Unit discs for the survey, title and ending. Interpolate the actual alpha
## stops in the canvas, even when a light spans the full width of a 4K frame.
const SEGMENTS:=192
static var _rims:={}
static var _light:ArrayMesh

static func _disc(radii:Array,opacity:Array)->ArrayMesh:
	var points:=PackedVector2Array([Vector2.ZERO])
	var tint:=PackedColorArray([Color.WHITE])
	var indices:=PackedInt32Array()
	for row in radii.size():
		var first:=points.size()
		var paint:=Color(1.,1.,1.,opacity[row])
		for i in SEGMENTS:
			points.append(Vector2.from_angle(i*TAU/SEGMENTS)*radii[row])
			tint.append(paint)
			var a:=first+i
			var b:=first+(i+1)%SEGMENTS
			if row==0:
				indices.append_array([0,a,b])
			else:
				indices.append_array([a-SEGMENTS,a,b,b,b-SEGMENTS,a-SEGMENTS])
	var arrays:=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=points
	arrays[Mesh.ARRAY_COLOR]=tint
	arrays[Mesh.ARRAY_INDEX]=indices
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return mesh

static func disc(canvas:CanvasItem,center:Vector2,r:float,paint:Color):
	if r<20.:
		canvas.draw_circle(center,r,paint,true,-1.,true)
		return
	# Bucket the physical radius so animated circles share the same AA mesh.
	var px:=r*canvas.get_screen_transform().get_scale().x
	var bucket:=clampi(roundi(8.*log(maxf(1.,px))/log(2.)),16,96)
	if not _rims.has(bucket):
		var half:=.5/pow(2.,bucket/8.)
		_rims[bucket]=_disc([1.-half,1.+half],[1.,0.])
	canvas.draw_mesh(_rims[bucket],null,Transform2D(Vector2(r,0),Vector2(0,r),center),paint)

static func light(canvas:CanvasItem,center:Vector2,rx:float,ry:float,paint:Color):
	if not _light: _light=_disc([.18,.45,.74,1.],[199./255.,85./255.,18./255.,0.])
	canvas.draw_mesh(_light,null,Transform2D(Vector2(rx,0),Vector2(0,ry),center),paint)

# Blend across a single physical pixel on broad cutouts. The inset fill and
# coverage strip share vertices, so even translucent shapes draw only once.
static func silhouette(canvas:CanvasItem,points:PackedVector2Array,paint:Color):
	var n:=points.size()
	var broad:=false
	for i in n:
		var edge:=points[i]-points[i-1]
		if edge.length_squared()>3600. and absf(edge.x)>1. and absf(edge.y)>1.:
			broad=true
			break
	if not broad:
		canvas.draw_colored_polygon(points,paint)
		return
	var half:=.5/maxf(.5,canvas.get_screen_transform().get_scale().x)
	if Geometry2D.is_polygon_clockwise(points): half=-half
	var inner:=points.duplicate()
	var outer:=points.duplicate()
	for i in n:
		var a:=points[i-1].direction_to(points[i]).orthogonal()
		var b:=points[i].direction_to(points[(i+1)%n]).orthogonal()
		var offset:=(a+b)*(half/maxf(.6,1.+a.dot(b)))
		inner[i]-=offset
		outer[i]+=offset
	var indices:=Geometry2D.triangulate_polygon(inner)
	if indices.is_empty():
		canvas.draw_colored_polygon(points,paint)
		return
	var tint:=PackedColorArray()
	tint.resize(n*2)
	tint.fill(paint)
	for i in n:
		var j:=(i+1)%n
		tint[n+i]=Color(paint,0.)
		indices.append_array([i,j,j+n,i,j+n,i+n])
	inner.append_array(outer)
	RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(),indices,inner,tint)
