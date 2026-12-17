extends RefCounted
## Chainage marks. Every point is on an actual lane, including the grade
## that does not start at zero and the crown of the tidal crossing.
const Map:=preload("res://src/map.gd")
const INK:=Color("151718")
const TEETH:=Color("ee935b")
const SLIP:=Color("f5dfb6")
const FIELD:=Rect2(0,54,1280,566)
const SPACING:=5.75

static func at(map:Map,grade:int,distance:float)->Vector2:
	var lengths:=map.lengths(grade)
	var line:=map.route(grade)
	var i:=clampi(lengths.bsearch(distance),1,lengths.size()-1)
	var a:=inverse_lerp(lengths[i-1],lengths[i],distance)
	return line[i-1].lerp(line[i],clampf(a,0.,1.))

static func project(map:Map,grade:int,distance:float)->Vector2:
	return Map.screen(at(map,grade,distance))-Map.lift(map.rules.elevation(map,distance))

# Keep the marker inside the gate even when the spawn queue extends off
# the drawing. The first 4.5 m are always clear for a tractor crossing.
static func entry(map:Map,grade:int)->float:
	var lengths:=map.lengths(grade)
	var line:=map.route(grade)
	# A side entry may already be inside the frame. For a north or south
	# road, clipping only X extrapolated metres beyond the actual lane.
	var frame:=map.bounds.grow(-1.)
	# The field gates align with the 48 m survey across the first roads.
	if map.id not in ["zero","taps"]:frame=Rect2(-24.,-64.,48.,128.)
	if frame.has_point(line[0]):return lengths[0]
	for i in range(1,line.size()):
		if not frame.has_point(line[i]):continue
		var a:=line[i-1]
		var d:=line[i]-a
		var border:=a.clamp(frame.position,frame.end)
		var t:=0.
		if not is_zero_approx(d.x):t=maxf(t,(border.x-a.x)/d.x)
		if not is_zero_approx(d.y):t=maxf(t,(border.y-a.y)/d.y)
		return lerpf(lengths[i-1],lengths[i],clampf(t,0.,1.))
	return lengths[0]

# At Play the physical gate can be off the left edge. Follow only the
# inbound stretch to the viewport. Never clamp a label onto a later bend.
static func approach(map:Map,grade:int)->float:
	var start:=entry(map,grade)
	var p:=project(map,grade,start)
	var inset:=FIELD.grow_individual(-57.,-36.,-57.,-16.)
	if inset.has_point(p):return start
	for i in 24:
		var d:=start+.5*(i+1)
		var q:=project(map,grade,d)
		if inset.has_point(q):
			var a:=d-.5
			for step in 5:
				var mid:=(a+d)*.5
				if inset.has_point(project(map,grade,mid)):d=mid
				else:a=mid
			return d
	return INF

static func _mark(canvas:CanvasItem,p:Vector2,d:Vector2,k:float,c:Color):
	var front:=p+d*k*.43
	var rear:=p-d*k*.38
	var side:=d.orthogonal()*k*.81
	var path:=PackedVector2Array([rear+side,front,rear-side])
	canvas.draw_polyline(path,Color(INK,.84*c.a),k*.48,true)
	canvas.draw_polyline(path,c,k*.26,true)

# The warning chevrons stay put. A travelling chalk mark traces the
# intended direction only at the planning table, out of combat.
static func show(canvas,game,time:float,trace:bool):
	var map:Map=game.map
	var k:=clampf(10.*sqrt(Map.magnification),10.,16.)
	for grade in map.grade_count():
		var start:=entry(map,grade)
		var center:=project(map,grade,start)
		var facing:=center.direction_to(project(map,grade,start+.45))
		if FIELD.has_point(center) and canvas._free(Rect2(center-Vector2(23,12),Vector2(46,24))):
			for j in 3:
				var phase:=fposmod(time*1.18-.14*j,1.)
				var ink:=TEETH.lerp(SLIP,.68*(1.-smoothstep(0.,.41,phase)))
				_mark(canvas,center+facing*(j-1)*k*.89,facing,k,ink)
		if not trace:continue
		var d:=start+2.
		var limit:float=map.merge-1. if grade else map.distances.back()-3.6
		while d<limit:
			var p:=project(map,grade,d)
			if FIELD.has_point(p) and canvas._free(Rect2(p-Vector2(11,11),Vector2(22,22))):
				var rate:=fposmod(time*.8-d/(SPACING*4.),1.)
				var alpha:=.27+.61*pow(1.-absf(rate*2.-1.),2.)
				var dir:=p.direction_to(project(map,grade,d+.4))
				_mark(canvas,p,dir,k*.69,Color(SLIP,alpha))
			d+=SPACING
