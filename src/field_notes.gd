extends RefCounted
const Words=preload("res://src/access/words.gd")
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
	s=Words.text(s)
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

static func order(g)->String:
	if g.map.equipment.has("free_ground"):return "Build on the marked ground"
	return "Choose a numbered pad" if numbered(g) else "Choose a chalk mark"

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

static func ticket(p: Vector2, south := false) -> Rect2:
	var x := p.x - 85. if south else p.x - 56.
	var y := p.y + 29. if south else p.y - 90.
	if not south and p.y > 91. and p.y < 152.:
		x = p.x + 33. if p.x < 1082. else p.x - 203.
		y = p.y - 18.
	elif south and y > 577.:
		x = p.x - 203. if p.x>640. else p.x+33.
		y = p.y - 18.
	return Rect2(roundf(clampf(x,9.,1101.)),roundf(clampf(y,102.,577.)),170.,35.)

const Stock=preload("res://src/reserve.gd")
static func loss(canvas:CanvasItem,g,tip:Vector2,south:bool,amount:int,age:float,travel:float):
	var body:=ticket(tip,south)
	var end:=tip.clamp(Vector2(4.,91.),Vector2(1276.,616.))
	var start:=end.clamp(body.position,body.end)
	leader(canvas,start.lerp(end,smoothstep(0.,.105,age)),body,Loss)
	frame(canvas,body,Loss)
	var at:=body.position
	text(canvas,Rect2(at+Vector2(3,1),Vector2(91,22)),Words.line("−{amount} {resource}",{"amount":amount,"resource":Words.text(Stock.short_name(g.reserve_id))}),Loss,17)
	canvas.draw_rect(Rect2(at+Vector2(96,6),Vector2(1,14)),Line)
	text(canvas,Rect2(at+Vector2(94,1),Vector2(73,22)),Words.line("{left} LEFT",{"left":"%02d"%g.water}))
	var size:int=g.starting_water()
	var previous:=minf(size,g.water+amount*(1.-travel))
	for i in size:
		var tint:=Stock.ink(g.reserve_id) if i<g.water else (Loss if i<previous else Line)
		var a:=roundi(148.*i/size)
		var b:=roundi(148.*(i+1)/size)
		canvas.draw_rect(Rect2(at+Vector2(13+a,25),Vector2(b-a-1,4)),tint)
	return body
