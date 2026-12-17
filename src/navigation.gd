extends Node2D
const Words=preload("res://src/access/words.gd")
const Frame=preload("res://src/window_frame.gd")
## The viewfinder stays pinned to the cab. Edge calls are navigation targets,
## never a second way to buy, collect a wreck or discharge the Spillway.
const Map=preload("res://src/map.gd")
const GatePaint=preload("res://src/gate_paint.gd")
const Recovery=preload("res://src/rules/recovery.gd")
const TYPE=preload("res://art/fonts/barlow-900.ttf")
const STEEL:=Color("1a2224")
const RIM:=Color("697472")
const GOLD:=Color("eac05c")
const PAPER:=Color("ebe9df")
const WARNING:=Color("ef9a7f")
const RUST:=Color("814034")
@onready var app=get_parent()
var calls: Array[Dictionary]=[]
var _frame:=Rect2()
var _signs:Array[Rect2]=[]
var _last:=-1
var _hover:=false

func _enabled()->bool:
	return app.modal=="" and not app.tutor.practicing()

func reset():
	calls.clear()
	_last=-1
	_frame=Rect2()
	visible=false

func refresh():
	var show_controls:=_enabled()
	if visible!=show_controls:visible=show_controls
	if not visible:
		calls.clear()
		_last=-1
		return
	var z:float=app.overlay.ui_zoom()
	var y:=85. if app.game.mode==0 else 51.
	var frame:=Rect2(Vector2(1280-118*z,y*z-Frame.extra).round(),(Vector2(111,27)*z).round())
	if app.lesson and app.tutor.skip_rect().intersects(frame):
		frame.position.y=app.tutor.skip_rect().end.y+4.
	var percent:=roundi(Map.magnification*100)
	var hover:=frame.has_point(app.cursor)
	var redraw:=percent!=_last or frame!=_frame or _hover!=hover or hover or not calls.is_empty()
	_frame=frame
	_last=percent
	_hover=hover
	calls.clear()
	if Map.magnification>1.001:
		_watch(app.game,z)
	if redraw or calls:queue_redraw()

func _watch(g,z:float):
	# Keep the centre of the top rail clear for wave and tide announcements.
	var board:=Rect2(0,83*z-Frame.extra,1280,720+2.*Frame.extra-158*z)
	# Leave room for the full pump hit target, even while its small
	# number is showing. Hover and camera kick must not move the cue.
	_signs.clear()
	if g.map.equipment.has("pockets"):
		const Tide=preload("res://src/tide_signs.gd")
		for i in g.map.equipment.pockets.size():
			_signs.append(Tide.plate(g.map,i,true).grow(7.))
	for fx in app.effects:
		if fx.kind=="leak":_cue("LEAK",fx,board,WARNING)
	for wreck in g.wrecks:
		if wreck.owner<0:
			if g.contested(wreck):_cue("AT RISK",wreck,board,GOLD)
			continue
		var title:="REBUILD" if Recovery.reserved(g,wreck) else ("TOW" if wreck.hooked else "HOOK")
		_cue(title,wreck,board,GOLD)
	var end:float=g.map.distances.back()
	for e in g.enemies:
		if e.type=="boss":_cue("BOSS",e,board,WARNING)
		elif end-e.distance<e.speed*3.*(g.map.glide_ratio(g.wave) if e.type=="kite" else 1.):
			_cue("DEPOT",e,board,PAPER)
		elif e.type=="kite":_cue("GLIDER",e,board,PAPER)
		elif e==g.enemies.front():_cue("LEAD",e,board,PAPER)
	# The playing camera frames the first decision. Let the player follow
	# the actual road to its destination before the first convoy sets out.
	if g.wave==1 and g.phase=="build" and not app.chosen and not g.enemies:
		_cue("DEPOT",{"x":g.map.DEPOT.x,"z":g.map.DEPOT.y},board,preload("res://src/reserve.gd").ink(g.reserve_id))
		for grade in g.map.grade_count():
			var gate:=GatePaint.at(g.map,grade,GatePaint.entry(g.map,grade))
			_cue("ENTRY",{"x":gate.x,"z":gate.y},board,GatePaint.TEETH)

func _cue(title:String,item:Dictionary,board:Rect2,tint:Color):
	var target:=Vector2(item.x,item.z)
	var pos:=Map.actor(item)+Vector2(app.layer.position)
	if item.get("type","")=="kite":pos.y-=Map.glider_lift(item.get("flight",1.))
	if board.has_point(pos) and not _frame.has_point(pos):return
	for cue in calls:
		if cue.title==title and cue.dir.dot(board.get_center().direction_to(pos))>.7:
			cue.count+=1
			return
	var dir:=board.get_center().direction_to(pos)
	var size:=Vector2(82,24)
	var limit:=(board.size-size)*.5-Vector2(10,10)
	var distance:=minf(limit.x/maxf(.001,absf(dir.x)),limit.y/maxf(.001,absf(dir.y)))
	var point:=(board.get_center()+dir*distance-size*.5).round()
	# Nearby claims get separate handles, even when all point to the exit.
	for n in 15:
		var shift:=float(ceili(n*.5))*28.*(1 if n%2 else -1)
		var rect:=Rect2(point+Vector2(0,shift),size)
		if not board.encloses(rect) or rect.intersects(_frame.grow(4)):continue
		if app.lesson and rect.intersects(app.tutor.skip_rect()):continue
		var taken:=false
		for sign_rect in _signs:
			if rect.intersects(sign_rect):
				taken=true
				break
		if taken:continue
		for cue in calls:
			if rect.intersects(cue.rect):
				taken=true
				break
		if taken:continue
		calls.append({"title":title,"target":target,"dir":dir,"count":1,"rect":rect,"tint":tint})
		return

func blocks(p:Vector2) -> bool:
	if not _enabled():return false
	if _frame.has_point(p):return true
	for callout in calls:
		if callout.rect.has_point(p):return true
	return false

func activate(p:Vector2):
	if not _enabled():return
	for cue in calls:
		if cue.rect.has_point(p):
			app.surveyor.goto(cue.target,Map.magnification)
			return
	if _frame.has_point(p):
		var u:float=(p.x-_frame.position.x)/_frame.size.x
		if u>=.27 and u<=.73 and Map.magnification<=1.001:
			app.surveyor.play_view(app.game.stop)
		else:
			app.surveyor.magnify(.8 if u<.27 else (1.25 if u>.73 else 0.))

func _plate(rect:Rect2,tint:Color):
	draw_rect(rect,STEEL)
	draw_rect(rect,tint,false,1.)
	draw_line(rect.position+Vector2(1,1),rect.position+Vector2(rect.size.x-1,1),Color(PAPER,.16))

func _draw():
	if not _enabled():return
	var center:=_frame.get_center().round()
	_plate(_frame,RIM)
	for side in [-1.,1.]:
		var p:=(center+Vector2(side*_frame.size.x*.365,0)).round()
		var edge:=p-Vector2(side*_frame.size.x*.135,0)
		draw_line(edge-Vector2(0,10),edge+Vector2(0,10),RIM,1,true)
		var ink:=PAPER if _hover and absf(app.cursor.x-p.x)<15 else GOLD
		draw_line(p-Vector2(6,0),p+Vector2(6,0),ink,2,true)
		if side>0:draw_line(p-Vector2(0,6),p+Vector2(0,6),ink,2,true)
	var label:=("PLAY" if _last==100 else "FIT") if _hover and absf(app.cursor.x-center.x)<_frame.size.x*.23 else "%d%%"%_last
	draw_string(TYPE,center+Vector2(-25,6),Words.text(label),HORIZONTAL_ALIGNMENT_CENTER,50,16,PAPER)
	var contrast:bool=app.prefs.colorblind
	for cue in calls:
		# Labels and arrows remain informative without colour. A filled flag
		# distinguishes a boss or actual leak from a pending claim in mono.
		var urgent:bool=cue.tint==WARNING
		var ink:Color=Color.WHITE if contrast else (PAPER if cue.rect.has_point(app.cursor) else cue.tint)
		# Keep the full tap rectangle. At rest just a stencil and direction.
		if cue.rect.has_point(app.cursor):
			_plate(cue.rect,ink)
		if urgent:draw_rect(Rect2(cue.rect.position+Vector2(2,2),Vector2(19,20)),PAPER if contrast else RUST)
		var p:Vector2=cue.rect.position+Vector2(12,12)
		var d:Vector2=cue.dir
		var arrow:=PackedVector2Array([p-d*3+d.orthogonal()*5,p+d*5,p-d*3-d.orthogonal()*5])
		draw_polyline(arrow,STEEL,4.,true)
		draw_polyline(arrow,STEEL if urgent and contrast else ink,1.8,true)
		var nameplate:String=Words.text(cue.title)+(" "+Words.text(str(cue.count)) if cue.count>1 else "")
		draw_string_outline(TYPE,p+Vector2(9,5),nameplate,HORIZONTAL_ALIGNMENT_CENTER,58,14,3,STEEL)
		draw_string(TYPE,p+Vector2(9,5),nameplate,HORIZONTAL_ALIGNMENT_CENTER,58,14,ink)
