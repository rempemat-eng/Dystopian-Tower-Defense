extends RefCounted
## Riveted number boards on the pump circuits. Their
## positions stay put through a tide change and while choosing a bank.
const MapDef:=preload("res://src/map.gd")
const Signs:=preload("res://src/soft_ground.gd")
const INK:=Color("151d27")
const STEEL:=Color("617475")
const CREAM:=Color("fff2ce")
const DRY:=Color("b4c5b7")
const WET:=Color("6cebcf")
const WARN:=Color("ffc147")
const RUN:=Color("e2ef69")
const OFFSETS:=[Vector2(0,19),Vector2(69,-30),Vector2(-65,-26)]

static func _pivot(map:MapDef,i:int)->Vector2:
	var sample:int=map.SPILL_SITES[i]
	# P04 reads the first pump from the dry end of its gated service
	# walk. The old diagonal from the spill grate crossed two crew sites.
	# The walk stays closed to placement up to and including this elbow.
	if i==0:return MapDef.screen(map.equipment.tracks[1][1]).round()
	var n:=Signs.edge(sample,map.road)
	var p:Vector2=map.road[sample]-Vector2(n.x,n.z)*2.689*map.equipment.sides[i]
	return (MapDef.screen(p)-MapDef.lift(.61)).round()

static func plate(map:MapDef,i:int,aiming:bool)->Rect2:
	var half:=Vector2(53,16) if aiming else Vector2(44,13)
	return Rect2(_pivot(map,i)+OFFSETS[i]-half,half*2.)

# The painted number stays anchored when a pointer opens the detailed plate.
# Keep the full target even if the small sign is the only thing drawn.
static func visible_plate(map:MapDef,i:int,aiming:bool,focus:int)->Rect2:
	var box:=plate(map,i,aiming)
	if focus==i:return box
	var size:=Vector2(46,28) if aiming else Vector2(36,22)
	return Rect2(box.get_center()-size*.5,size)

static func focus_bank(app)->int:
	if app.lifting:
		var bank:=hit(app,app.cursor)
		if bank>=0:return bank
		return app.game.rules.nearest(app.game,MapDef.ground(app.cursor-app.layer.position))
	for i in 3:
		if visible_plate(app.game.map,i,false,-1).grow(3).has_point(app.cursor-app.layer.position):
			return i
	return -1

static func hit(app,screen_point:Vector2)->int:
	if app.game.map.id!="coast" or not app.lifting: return -1
	var p:Vector2=screen_point-app.layer.position
	for i in 3:
		if plate(app.game.map,i,true).grow(3).has_point(p): return i
	return -1

# A surge may run into the next opening. Count to the first dry tick
# rather than dropping to zero while the bank is still under water.
static func wet_left(rules,i:int)->int:
	var age:int=rules.ticks-rules.START-i*rules.INTERVAL
	var remaining:int=rules.surge
	if age>=0:
		remaining=maxi(remaining,rules.LENGTH-age%(3*rules.INTERVAL))
	var next:int=rules.wait(i)
	if next<=remaining: remaining=maxi(remaining,next+rules.LENGTH)
	return remaining

static func readout(rules,i:int,aiming:bool)->Array:
	if rules.pumped==i and rules.left>0:
		return ["PUMP %ds"%ceili(rules.left/60.), RUN]
	if rules.flooded(i):
		return ["WET %ds"%ceili(wet_left(rules,i)/60.), WET]
	var next:int=rules.wait(i)
	if next<=180 or aiming:
		return ["RISE %ds"%ceili(next/60.), WARN if next<=180 else DRY]
	return ["DRY", DRY]

static func signal_paint(rules,i:int)->Color:
	if rules.pumped==i and rules.left>0:return RUN
	if rules.flooded(i):return WET
	return WARN if rules.wait(i)<=180 else DRY

# One non-colour cue per gauge. A level dash means dry, two waterlines mean
# wet, a rising chevron means imminent tide and a down arrow marks the pump.
static func _marker(layer,box:Rect2,i:int,paint:Color,aiming:bool):
	var mid:=box.get_center()
	var p:=mid+Vector2(7,0)
	_panel(layer,box,WARN if aiming else STEEL)
	_panel(layer,box.grow(-2),INK)
	layer.draw_string(layer.FONT,mid+Vector2(-15,6),str(i+1),HORIZONTAL_ALIGNMENT_CENTER,13,18,CREAM)
	if paint==WARN or paint==RUN:
		var sign_y:=1. if paint==RUN else -1.
		var tip:=p+Vector2(0,5*sign_y)
		layer.draw_line(p-Vector2(0,5*sign_y),tip,paint,2,true)
		layer.draw_line(tip,tip+Vector2(-5,-5*sign_y),paint,2,true)
		layer.draw_line(tip,tip+Vector2(5,-5*sign_y),paint,2,true)
	elif paint==WET:
		layer.draw_rect(Rect2(p+Vector2(-5,-4),Vector2(10,2)),paint)
		layer.draw_rect(Rect2(p+Vector2(-5,2),Vector2(10,2)),paint)
	else:
		layer.draw_rect(Rect2(p+Vector2(-5,-1),Vector2(10,2)),paint)

static func _panel(layer,box:Rect2,fill:Color):
	var p:=box.position
	var q:=box.end
	layer.draw_colored_polygon([
		p+Vector2(4,0),Vector2(q.x-4,p.y),Vector2(q.x,p.y+4),q-Vector2(0,4),
		q-Vector2(4,0),Vector2(p.x+4,q.y),Vector2(p.x,q.y-4),p+Vector2(0,4)
	],fill)

static func _paint_plate(layer,box:Rect2,i:int,readout_data:Array,aiming:bool,hovered:bool):
	var label:String=readout_data[0]
	var paint:Color=readout_data[1]
	var h:=box.size.y
	var left:=box.position
	var top:=left.y
	var x:=left.x
	var index_width:=h-3.
	var mid:=box.get_center().y
	_panel(layer,Rect2(left+Vector2(1,2),box.size),Color(INK,.71))
	_panel(layer,box,CREAM if hovered else (WARN if aiming else STEEL))
	_panel(layer,box.grow(-2 if aiming else -1),INK)
	_panel(layer,Rect2(left+Vector2(3,3),Vector2(index_width-2,h-6)),paint)
	layer.draw_string(layer.FONT,Vector2(x+2,mid+(7 if aiming else 6)),str(i+1),
		HORIZONTAL_ALIGNMENT_CENTER,index_width,21 if aiming else 18,INK)
	layer.draw_string(layer.FONT,Vector2(x+index_width+2,mid+(6 if aiming else 5)),label,
		HORIZONTAL_ALIGNMENT_CENTER,box.size.x-index_width-7,18 if aiming else 16,CREAM if hovered else paint)
	layer.draw_line(Vector2(x+index_width+6,top+3),Vector2(box.end.x-7,top+3),STEEL,1,true)
	layer.draw_circle(Vector2(box.end.x-5,mid),1.35,STEEL,true,-1.,true)
	if hovered:
		for side in [-1.,1.]:
			var q:Vector2=box.get_center()+Vector2(side*(box.size.x*.5+4),0)
			layer.draw_polyline([q+Vector2(side*4,-6),q,q+Vector2(side*4,6)],INK,6,true)
			layer.draw_polyline([q+Vector2(side*4,-6),q,q+Vector2(side*4,6)],WARN,3,true)

# Keep a held crew readable all the way from the deck to the top of
# its mast. This is a draw decision only. No sign reserves buildable land.
static func clears_preview(box:Rect2,foot:Vector2,crew:String)->bool:
	var roof:=preload("res://src/depots.gd").height(crew,1,0)
	var half:=MapDef.pixels()*MapDef.tower_scale()
	var kit:=Rect2(foot-half,2.*half)
	kit=kit.grow_side(SIDE_TOP,MapDef.lift(roof).y*MapDef.tower_scale())
	return not box.intersects(kit)

static func paint(layer,app):
	var game=app.game
	if game.map.id!="coast":return
	var aiming:bool=app.lifting
	var placing:bool=not app.chosen.is_empty()
	var hover:=-1 if placing else focus_bank(app)
	for i in 3:
		var box:=visible_plate(game.map,i,aiming,hover)
		if placing and not clears_preview(box,app.cursor-app.layer.position,app.chosen):
			continue
		var anchor:=_pivot(game.map,i)
		var stem:=anchor.move_toward(box.get_center(),13.)
		var edge:=box.get_center()
		if i==0:
			# Trace the last stretch of the service walk, toward the bank.
			stem=anchor-Vector2(0.,minf(42.,MapDef.pixels().y*1.43))
		layer.draw_line(stem,edge,INK,5,true)
		layer.draw_line(stem,edge,WARN if hover==i else STEEL,2,true)
		if hover==i:
			_paint_plate(layer,box,i,readout(game.rules,i,true),aiming,aiming)
		else:
			_marker(layer,box,i,signal_paint(game.rules,i),aiming)
		layer.occupied.append(box.grow(3))
