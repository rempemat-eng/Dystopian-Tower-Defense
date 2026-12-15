extends RefCounted
## Dispatch annotations use canvas coordinates. Only the fine leader meets
## the road. Dimensions, glyphs and hit areas never inherit a mesh scale.
const Map=preload("res://src/map.gd")
const Face=preload("res://art/fonts/barlow-condensed.ttf")
const Ink:=Color("142225f4")
const Paper:=Color("f1ead8")
const Available:=Color("a3d3c7")
const Amber:=Color("edbd63")
const Loss:=Color("f19a78")
const Line:=Color("617879")
const AREA:=Rect2(5,99,1270,509)

static func frame(canvas:CanvasItem,r:Rect2,paint:Color,hot:=false):
	canvas.draw_rect(r,Paper if hot else Line)
	canvas.draw_rect(r.grow(-1.),Ink)
	canvas.draw_rect(Rect2(r.position+Vector2(3,3),Vector2(2,r.size.y-6)),paint)

static func leader(canvas:CanvasItem,anchor:Vector2,box:Rect2,tone:Color):
	var start:=anchor.clamp(box.position,box.end)
	if start.distance_squared_to(anchor)<9.:return
	canvas.draw_line(start,anchor,Ink,3.,true)
	canvas.draw_line(start,anchor,tone,1.,true)
	canvas.draw_rect(Rect2(anchor-Vector2(2,2),Vector2(4,4)),tone)

static func text(canvas:CanvasItem,box:Rect2,s:String,tone:=Paper,size:=16):
	while size>13 and Face.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>box.size.x-8.:size-=1
	var base:=(box.position+Vector2(5.,(box.size.y+size*.73)*.5)).round()
	canvas.draw_string(Face,base,s,HORIZONTAL_ALIGNMENT_CENTER,box.size.x-7.,size,tone)

static func tag(canvas:CanvasItem,box:Rect2,s:String,paint:=Available,hot:=false):
	frame(canvas,box,paint,hot)
	text(canvas,box,s,paint if hot else Paper)

static func pad_box(at:Vector2)->Rect2:
	var point:=Map.screen(at).round()
	if not AREA.has_point(point):return Rect2()
	var x:=clampf(point.x-17.,AREA.position.x,AREA.end.x-34.)
	var y:=point.y-32. if point.y>=AREA.position.y+32. else point.y+10.
	return Rect2(x,y,34,22)

static func numbered(g)->bool:
	return g.map.equipment.has("piled") or g.map.equipment.has("numbered")

static func occupied(g,at:Vector2)->bool:
	for post in g.towers:
		if at.is_equal_approx(Vector2(post.x,post.z)):return true
	return false

static func foot(g,pixel:Vector2)->Vector2:
	var point:=Map.ground(pixel)
	if not numbered(g):return point
	# A site centre is an unambiguous click even on tightly stacked piles.
	for at:Vector2 in g.map.sites:
		if pixel.distance_squared_to(Map.screen(at))<36.:return at
	for at:Vector2 in g.map.sites:
		if pad_box(at).has_point(pixel) and not occupied(g,at):return at
	return point

static func pads(canvas:CanvasItem,g,job:String,pixel:Vector2):
	if job=="" or not numbered(g):return
	var point:Vector2=g.rules.snap(g.map,foot(g,pixel))
	for i in g.map.sites.size():
		var at:Vector2=g.map.sites[i]
		var r:=pad_box(at)
		if not r.has_area() or occupied(g,at):continue
		var open:bool=g.legal_site(at,job)
		var focus:=point.is_equal_approx(at)
		var colour:=Available if open else Loss
		leader(canvas,Map.screen(at).round(),r,colour)
		tag(canvas,r,"%02d"%(i+1) if open else "×",colour,focus)
