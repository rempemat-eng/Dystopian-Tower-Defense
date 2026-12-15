extends RefCounted
## Reusable coverage strip for convex moving chips and streaks. Fade just
## one device pixel across an edge. The inset core shares vertices so
## translucent particles never draw their border twice.
var points:=PackedVector2Array()
var colors:=PackedColorArray()
var indices:=PackedInt32Array()
var half_pixel:=.5

func _init(count:int):
	points.resize(2*count)
	colors.resize(2*count)
	for i in range(1,count-1):
		indices.append_array([0,i,i+1])
	for i in count:
		var j:=(i+1)%count
		indices.append_array([i,j,j+count,i,j+count,i+count])

func cover(shape:PackedVector2Array,ink:Color)->bool:
	var count:=shape.size()
	var turn:=(shape[0]-shape[-1]).cross(shape[1]-shape[0])
	if is_zero_approx(turn):return false
	var width:=half_pixel*signf(turn)
	var before:=shape[-1].direction_to(shape[0]).orthogonal()
	var transparent:=Color(ink,0.)
	for i in count:
		var after:=shape[i].direction_to(shape[(i+1)%count]).orthogonal()
		# Clamp the mitre on pointed tracer tips to avoid long spikes.
		var offset:=(before+after)*(width/maxf(.6,1.+before.dot(after)))
		points[i]=shape[i]-offset
		points[count+i]=shape[i]+offset
		colors[i]=ink
		colors[count+i]=transparent
		before=after
	return true

func paint(target:CanvasItem,shape:PackedVector2Array,ink:Color):
	if cover(shape,ink):
		RenderingServer.canvas_item_add_triangle_array(target.get_canvas_item(),indices,points,colors)
