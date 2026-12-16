extends RefCounted
## Survey paint. Selection lives on the ground in the depth buffer. The
## range and readouts use the native canvas so line weights survive zoom.
const Props = preload("res://src/props.gd")
const PAPER := Color("e8debf")
const SEAL := Color("a3d6c7")
const TAR := Color("151c1d")

static func corners(span:float, line:float, safe:bool) -> MeshInstance3D:
	var paint:=Props.new()
	var reach:=minf(.36*span,7.*line)
	for side in [-1,1]:
		for end in [-1,1]:
			var corner:=Vector3(side*span,0,end*span)
			for d in [Vector3.LEFT*side,Vector3.FORWARD*end]:
				paint.line(corner-d*line,corner+d*(reach+line),line*2.14,TAR.srgb_to_linear())
				var a:=corner+Vector3.UP*.009
				paint.line(a-d*line*.5,a+d*reach,line*1.,Color.WHITE if safe else PAPER.srgb_to_linear())
	var mark:=paint.mesh()
	mark.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mark.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	return mark

# Carry the gap phase through every bend and at visibility boundaries.
static func dash(points:PackedVector2Array,step:=4.6) -> PackedVector2Array:
	var segments:=PackedVector2Array()
	var left:=step
	var ink:=true
	for i in range(1,points.size()):
		var a:=points[i-1]
		var b:=points[i]
		var n:=a.distance_to(b)
		if n<.001:continue
		var d:=(b-a)/n
		while n>.001:
			var take:=minf(left,n)
			var tip:=a+d*take
			if ink:
				segments.append(a)
				segments.append(tip)
			n-=take
			left-=take
			a=tip
			if left<.001:
				ink=not ink
				left=step
	return segments

static func boundary(canvas:CanvasItem, points:PackedVector2Array, ink:Color,safe:bool):
	var path:=dash(points)
	if path.is_empty():return
	canvas.draw_multiline(path,Color(TAR,.83),2.75 if safe else 2.,true)
	canvas.draw_multiline(path,ink,1.52 if safe else 1.,true)

static func health_visible(unit:Dictionary, inspected:int, focused:int) -> bool:
	return unit.hp<unit.max_hp or unit.id==inspected or unit.id==focused

static func stamp(priority:String) -> String:
	match priority:
		"SMART":return "AUTO"
		"FIRST":return "1ST"
		"LAST":return "LAST"
		"STRONGEST":return "MAX"
		"WEAKEST":return "MIN"
		_:return priority
