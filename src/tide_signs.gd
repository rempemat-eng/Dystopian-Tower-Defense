extends RefCounted
## Bank calls are temporary dispatch notes attached to a surveyed point.
const Notes=preload("res://src/field_notes.gd")
const MapDef:=preload("res://src/map.gd")
const Signs:=preload("res://src/soft_ground.gd")
const INK:=Color("151d27")
const STEEL:=Color("617475")
const CREAM:=Color("fff2ce")
const DRY:=Color("b4c5b7")
const WET:=Notes.Available
const WARN:=Notes.Amber
const RUN:=Color("c6e5d6")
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

# An idle bank can be inspected by hovering at the survey point.
# A passive hover never steals clicks from a crew or wreck.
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
		return ["PUMP %d s"%ceili(rules.left/60.), RUN]
	if rules.flooded(i):
		return ["WET %d s"%ceili(wet_left(rules,i)/60.), WET]
	var next:int=rules.wait(i)
	if next<=180 or aiming:
		return ["RISE %d s"%ceili(next/60.), WARN if next<=180 else DRY]
	return ["DRY", DRY]

static func signal_paint(rules,i:int)->Color:
	if rules.pumped==i and rules.left>0:return RUN
	if rules.flooded(i):return WET
	return WARN if rules.wait(i)<=180 else DRY

static func shown(paint:Color,aiming:bool,hover:bool,placing:bool)->bool:
	return not placing and (aiming or hover or paint!=DRY)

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
		var ink:=signal_paint(game.rules,i)
		if not shown(ink,aiming,hover==i,placing):continue
		var state:=readout(game.rules,i,aiming)
		var box:=plate(game.map,i,aiming)
		if not Rect2(2,50,1276,579).encloses(box):continue
		var anchor:=_pivot(game.map,i)
		Notes.leader(layer,anchor,box,ink)
		Notes.frame(layer,box,ink,aiming and hover==i)
		var first:=41. if aiming else 37.
		var slot:=Rect2(box.position,Vector2(first,box.size.y))
		Notes.text(layer,slot,"BANK %d"%(i+1),Notes.Paper,14)
		Notes.text(layer,Rect2(box.position+Vector2(first-3,0),Vector2(box.size.x-first+3,box.size.y)),state[0],ink,15)
		layer.occupied.append(box.grow(3))
