extends RefCounted
## Valid samples are shown as short survey strokes. There is no invisible
## grid. A pointer between them uses the same full test as a direct click.
const Line=preload("res://src/map.gd")
const Survey=preload("res://src/survey.gd")
const Face=preload("res://art/fonts/barlow-500.ttf")
var spots:=PackedVector2Array()
var limited:={}
var _banks:={}
var _key:=[]
var _grounds:={}
var _session:=-1

func prepare(g,key:String):
	var label:=key if key in ["comb","standpipe"] else "dry"
	if g.get_instance_id()!=_session:
		_session=g.get_instance_id()
		_grounds.clear()
		_key.clear()
	var state:=[key,g.wave]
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
	limited.clear()
	_banks.clear()
	for q:Vector2 in _grounds[label]:
		if not g.legal_site(q,key):continue
		spots.append(q)
		if key=="comb":
			if g.rules.has_method("pocket"):
				var bank:int=g.rules.pocket(g,g.comb_site(q))
				if bank>=0:_banks[q]=bank
		elif not covers(g,key,q):limited[q]=true

func quiet(g,q:Vector2)->bool:
	return limited.has(q) or (_banks.has(q) and g.rules.flooded(_banks[q]))

# A legal purchase and useful coverage are different decisions. These
# measurements only grade chalk marks. They never reject a player order.
static func flight_wave(g)->int:
	for wave in range(g.wave,mini(g.map.high_from,g.waves.size()+1)):
		if "k" in g.waves[wave-1].formation:return wave
	return maxi(g.wave,g.map.high_from)

# A Ratchet can cover a good bend and still miss every Glider. Quote
# time within the firing envelope, not guaranteed shots or damage. Clip
# each route segment at the playable gate and at the post's range.
static func flight_seconds(g,point:Vector2,radius:float)->float:
	var q:Vector2=g.rules.snap(g.map,point)
	var path:Array=g.map.ridge if flight_wave(g)>=g.map.high_from else g.map.sky
	var metres:=0.
	for i in path.size()-1:
		var a:Vector2=path[i]
		var leg:Vector2=path[i+1]-a
		var length:=leg.length()
		if length==0.:continue
		var axis:=leg/length
		var cross:=(q-a).cross(axis)
		var delta:=radius*radius+.000001-cross*cross
		if delta<=0.:continue
		var reach:=sqrt(delta)
		var centre:=(q-a).dot(axis)
		var first:=maxf(0.,centre-reach)
		var last:=minf(length,centre+reach)
		if absf(axis.x)<.000001:
			if absf(a.x)>Line.ENTRY_LIMIT:continue
		else:
			var left:=(-Line.ENTRY_LIMIT-a.x)/axis.x
			var right:=(Line.ENTRY_LIMIT-a.x)/axis.x
			first=maxf(first,minf(left,right))
			last=minf(last,maxf(left,right))
		metres+=maxf(0.,last-first)
	return metres/g.convoy.k.speed

static func covers(g,key:String,q:Vector2)->bool:
	var radius:float=g.tower_spec(key).range
	var limit:=radius*radius+.000001
	if key in ["flak","repeater","watch"]:
		var path:Array=g.map.ridge if flight_wave(g)>=g.map.high_from else g.map.sky
		for i in path.size()-1:
			var at:=Geometry2D.get_closest_point_to_segment(q,path[i],path[i+1])
			if absf(at.x)<=Line.ENTRY_LIMIT and at.distance_squared_to(q)<=limit:return true
		if key=="flak":return false
	for span in g.map.spans:
		var at:=Geometry2D.get_closest_point_to_segment(q,span[0],span[1])
		if absf(at.x)>Line.ENTRY_LIMIT or at.distance_squared_to(q)>limit:continue
		if key=="mortar":
			if at.distance_squared_to(q)>g.BLIND*g.BLIND:return true
		elif g.map.line_clear(q,at):return true
	return false

static func caution(g,key:String,q:Vector2,strip:Dictionary)->String:
	if key=="comb":
		if strip and g.rules.has_method("pocket"):
			var bank:int=g.rules.pocket(g,strip)
			if bank>=0:
				return "Flooded · strip retracted" if g.rules.flooded(bank) else "Strip lifts at high tide"
		return ""
	if covers(g,key,q):return ""
	return "Gliders fly out of range" if key=="flak" else "Can’t reach the lane centre"

func paint(canvas:CanvasItem,app,point:=Vector2.INF,strip:Dictionary={}):
	var g=app.game
	var key:String=app.chosen
	var safe:bool=app.prefs.colorblind
	prepare(g,key)
	var lines:=PackedVector2Array()
	var short:=PackedVector2Array()
	var padded:bool=g.map.equipment.has("piled")
	var supply:bool=key=="standpipe" and g.map.equipment.has("pressure")
	var footprint:=Rect2()
	if point.is_finite():
		var size:=Line.pixels()*Line.tower_scale()
		footprint=Rect2(Line.screen(point)-size*Vector2(.95,2.1),size*Vector2(1.9,3.))
	for q in spots:
		var screen:=Line.screen(q)
		if footprint.has_point(screen):continue
		if not app.on_board(screen+app.layer.position):continue
		var t:=Vector2(5.5 if padded else 3.5,0.)
		var n:=Vector2(0.,4. if safe else 2.5)
		if quiet(g,q):
			short.append(screen-t)
			short.append(screen+t)
		elif padded:
			for d:float in [-1.,1.]:
				var edge:=screen+t*d*2.
				lines.append(edge-n)
				lines.append(edge+n)
		elif supply:
			for d:float in [-1.,1.]:
				lines.append(screen-t+n*d)
				lines.append(screen+t+n*d)
		else:
			lines.append(screen-t)
			lines.append(screen+t)
			lines.append(screen-n)
			lines.append(screen+n)
	var mark:=Color("f8f4db") if safe else Color("c8deda") if supply else Survey.PAPER
	if lines.size():
		canvas.draw_multiline(lines,Color(Survey.TAR,.73),3.2,true)
		canvas.draw_multiline(lines,Color(mark,.98 if safe else .8),1.65 if safe else 1.1,true)
	if short:
		canvas.draw_multiline(short,Color(Survey.TAR,.64),2.8,true)
		canvas.draw_multiline(short,Color(mark,.72 if safe else .48),1.4 if safe else 1.,true)
	if not point.is_finite():return
	var reason:String=g.site_reason(point,key)
	var refused:=not reason.is_empty()
	if not refused:
		if supply:
			var end:=Line.screen(g.map.feed_at(point))
			Survey.boundary(canvas,PackedVector2Array([Line.screen(point),end]),mark,safe)
			canvas.draw_line(end-Vector2(5,0),end+Vector2(5,0),mark,2.,true)
		reason=caution(g,key,point,strip)
		if app.rigs.masked_site(point) or (strip and app.rigs.masked_site(Vector2(strip.x,strip.z))):
			reason="Low road · "+reason if reason else "Low road behind bridge"
		if not reason:return
	# Attach the refusal to the pointer. A diagonal strike also works
	# without colour and keeps both the candidate and the road visible.
	var center:=Line.screen(point)
	var warning:=Color("fac669") if safe else Color("eb9d78")
	if refused:
		var wing:=Vector2(8.,-6.)
		canvas.draw_line(center-wing,center+wing,Survey.TAR,4.,true)
		canvas.draw_line(center-wing,center+wing,warning,2.,true)
	if app.tutor.showing_ring():return
	var width:=ceilf(Face.get_string_size(reason,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x)+16.
	var offset:=Vector2(clampf(center.x-width*.5,6.,1274.-width),clampf(center.y+21.,98.,567.))
	canvas.draw_rect(Rect2(offset,Vector2(width,22)),Color("191c1de8"))
	canvas.draw_rect(Rect2(offset,Vector2(2,22)),warning)
	canvas.draw_string(Face,offset+Vector2(8,16),reason,HORIZONTAL_ALIGNMENT_LEFT,-1,15,Survey.PAPER)
