extends RefCounted
## Valid samples are shown as short survey strokes. There is no invisible
## grid. A pointer between them uses the same full test as a direct click.
const Line=preload("res://src/map.gd")
const Survey=preload("res://src/survey.gd")
const Face=preload("res://art/fonts/barlow-500.ttf")
var spots:=PackedVector2Array()
var _key:=[]
var _grounds:={}
var _session:=-1

func prepare(g,key:String):
	var label:=key if key in ["comb","standpipe"] else "dry"
	if g.get_instance_id()!=_session:
		_session=g.get_instance_id()
		_grounds.clear()
		_key.clear()
	var state:=[label]
	for t in g.towers:state.append(Vector2(t.x,t.z))
	if state==_key:return
	_key=state
	if not _grounds.has(label):
		var samples:=PackedVector2Array()
		# The gate has a post at launch, but it can later be sold.
		for foot:Vector2 in g.map.sites:samples.append(foot)
		if not g.map.equipment.has("piled"):
			# Survey from the lane outwards. Include the lower grade,
			# stopping at its real merge rather than marking the road twice.
			for grade in (1 if g.map.merge<0. else 2):
				var points:Array=g.map.route(grade)
				var chain:Array=g.map.lengths(grade)
				var next:=1.4
				for i in range(1,points.size()-1):
					if grade and chain[i]>=g.map.merge:break
					if chain[i]<next:continue
					next=chain[i]+2.87
					var side:Vector2=points[i-1].direction_to(points[i+1]).orthogonal()
					for sign_z:float in [1.,-1.]:
						var q:Vector2=points[i]+side*sign_z*(g.map.clearance+.35)
						if samples.has(q) or not g.map.buildable(q):continue
						if label=="comb" and g.comb_site(q).is_empty():continue
						if label=="standpipe" and g.map.equipment.has("pressure") and g.map.feed_at(q)==Vector2.INF:continue
						var nearby:=false
						for previous in samples:
							if q.distance_squared_to(previous)<2.1:
								nearby=true
								break
						if not nearby:samples.append(q)
		_grounds[label]=samples
	spots.clear()
	for q in _grounds[label]:
		if g.legal_site(q,key):spots.append(q)

func paint(canvas:CanvasItem,g,key:String,point:Vector2,safe:bool,caption:=true):
	prepare(g,key)
	var lines:=PackedVector2Array()
	var padded:bool=g.map.equipment.has("piled")
	var supply:bool=key=="standpipe" and g.map.equipment.has("pressure")
	for q in spots:
		var screen:=Line.screen(q)
		if not Rect2(-12,30,1304,649).has_point(screen):continue
		var t:=Vector2(5.5 if padded else 3.5,0.)
		var n:=Vector2(0.,4. if safe else 2.5)
		if padded:
			for d:float in [-1.,1.]:
				var edge:=screen+t*d*2.
				lines.append(edge-n)
				lines.append(edge+n)
		else:
			lines.append(screen-t)
			lines.append(screen+t)
			lines.append(screen-n)
			lines.append(screen+n)
	var mark:=Color("f8f4db") if safe else Color("c8deda") if supply else Survey.PAPER
	if lines.size():
		canvas.draw_multiline(lines,Color(Survey.TAR,.73),3.2,true)
		canvas.draw_multiline(lines,Color(mark,.98 if safe else .8),1.65 if safe else 1.1,true)
	var reason:String=g.site_reason(point,key)
	if not reason:
		if supply:
			var end:=Line.screen(g.map.feed_at(point))
			Survey.boundary(canvas,PackedVector2Array([Line.screen(point),end]),mark,safe)
			canvas.draw_line(end-Vector2(5,0),end+Vector2(5,0),mark,2.,true)
		return
	# Attach the refusal to the pointer. A diagonal strike also works
	# without colour and keeps both the candidate and the road visible.
	var center:=Line.screen(point)
	var warning:=Color("fac669") if safe else Color("eb9d78")
	var wing:=Vector2(8.,-6.)
	canvas.draw_line(center-wing,center+wing,Survey.TAR,4.,true)
	canvas.draw_line(center-wing,center+wing,warning,2.,true)
	if not caption:return
	var width:=ceilf(Face.get_string_size(reason,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x)+16.
	var offset:=Vector2(clampf(center.x-width*.5,6.,1274.-width),clampf(center.y+21.,98.,567.))
	canvas.draw_rect(Rect2(offset,Vector2(width,22)),Color("191c1de8"))
	canvas.draw_rect(Rect2(offset,Vector2(2,22)),warning)
	canvas.draw_string(Face,offset+Vector2(8,16),reason,HORIZONTAL_ALIGNMENT_LEFT,-1,15,Survey.PAPER)
