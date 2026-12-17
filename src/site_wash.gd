extends RefCounted
## Parallel survey strokes on clear ground. The cursor is tested exactly,
## never quantised to a sample. Static coverage survives camera and crew
## changes. Fitting or selling a crew only punches its footprint out.
const Map=preload("res://src/map.gd")
const SHEET:=preload("res://src/regional/line/ground_survey.res")
const STEP:=Vector2(.25,.32)
var _id:=[]
var _ground:={}
var _last:=[]
var lines:=PackedVector2Array()

static func _label(g,job:String)->String:
	if job in ["blade","comb"]:return job
	if job=="standpipe" and g.map.equipment.has("pressure"):return job
	return "open"

func _sample(g,label:String)->PackedVector2Array:
	var survey:=PackedVector2Array()
	var box:Rect2=g.map.bounds
	var cells:=Vector2i((box.size/STEP).ceil())
	var start:Vector2=box.position+STEP*.5
	var reach:float=g.tower_stats("blade",1).range if label=="blade" else 3.6
	for row in cells.y:
		var y:=start.y+row*STEP.y
		for column in cells.x:
			var p:=Vector2(start.x+column*STEP.x,y)
			if not g.map.buildable(p):continue
			if label in ["blade","comb"]:
				if g.comb_site(p,reach).is_empty():continue
				# A wall edge can block the line briefly as the nearest
				# stretch of road changes. Leave a real gap in the ink.
				if not survey.is_empty() and is_equal_approx(survey[-1].x+STEP.x,p.x) and survey[-1].y==p.y:
					var middle:=survey[-1].lerp(p,.5)
					if g.comb_site(middle,reach).is_empty() or not g.map.buildable(middle):continue
			if label=="standpipe" and g.map.feed_at(p)==Vector2.INF:continue
			survey.append(p)
	return survey

func prepare(g,job:String):
	var identity:=[g.get_instance_id(),g.challenge]
	if _id!=identity:
		_id=identity
		_ground=SHEET.get_meta(g.map.id,{})
		_last.clear()
	var label:=_label(g,job)
	var posts:=PackedVector2Array()
	for t:Dictionary in g.towers:posts.append(Vector2(t.x,t.z))
	var signature:=[label,posts]
	if _last==signature:return
	_last=signature
	if not _ground.has(label):_ground[label]=_sample(g,label)
	var exclude:float=g.TOWER_SPACING*g.TOWER_SPACING+STEP.x*STEP.x*.25
	lines.clear()
	var closure:Rect2=g.map.equipment.get("ultra_closed",Rect2())
	for p:Vector2 in _ground[label]:
		if closure.has_point(p):continue
		if g.challenge and g.map.id=="salt" and preload("res://src/hardstanding.gd").CLOSED.has_point(p):continue
		var open:=true
		for foot in posts:
			if p.distance_squared_to(foot)<exclude:
				open=false
				break
		if not open:continue
		if not lines.is_empty() and lines[-1].y==p.y and p.x-lines[-1].x<STEP.x*1.01:
			lines[-1]=p
		else:
			lines.append(p)
			lines.append(p)

func paint(canvas:CanvasItem,g,job:String,accessible:bool):
	prepare(g,job)
	var marks:=PackedVector2Array()
	var ticks:=PackedVector2Array()
	var view:=Rect2(-25,-126,1330,972)
	for i in range(0,lines.size(),2):
		var a:=Map.screen(lines[i])
		var b:=Map.screen(lines[i+1])
		if a.x>view.end.x or b.x<view.position.x or a.y<view.position.y or a.y>view.end.y:continue
		a.x-=1.
		b.x+=1.
		marks.append(a)
		marks.append(b)
		var tip:=Vector2(minf(3.,(b.x-a.x)*.46),0)
		ticks.append(a)
		ticks.append(a+tip)
		ticks.append(b)
		ticks.append(b-tip)
	if marks.is_empty():return
	var paint:=Color("f8f4db") if accessible else Color("a8f5d7")
	canvas.draw_multiline(marks,Color("13292f42"),3.6,true)
	canvas.draw_multiline(marks,Color(paint,.57 if accessible else .42),1.65,true)
	canvas.draw_multiline(ticks,Color(paint,.95),1.9,true)
