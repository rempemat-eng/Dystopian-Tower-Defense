extends Node2D
## Projection guides, drawn over the diorama.
const Survey = preload("res://src/survey.gd")
const Map = preload("res://src/map.gd")
const Game = preload("res://src/game.gd")
@onready var app = get_parent()
const ICE = Color("85d4c5")
const GOLD = Color("eac05c")
const FONT = preload("res://art/fonts/barlow-condensed.ttf")

# Retain the CanvasItem between changes. Idle pointers otherwise force
# 121 line-of-sight queries and polygon triangulation every frame.
var _previous: Array
func refresh():
	var g=app.game
	var t:Dictionary=g.tower_at(app.selected)
	var preview:bool=app.chosen!="" or app.spilling
	var state:=[g.get_instance_id(),g.phase,g.wave,app.modal,app.prefs.colorblind,
		app.selected,t.get("level",0),t.get("branch",-1),app.chosen,app.spilling,
		app.cursor-position if preview else Vector2.ZERO,
		app.overlay.hit(app.cursor) if t else "",
		not app.wreck_at(app.cursor).is_empty() if (t or preview) and not app.dragging else false,
		Map.magnification,Map.translation,app.dragging,g.towers.size(),g.scrap if preview else 0]
	if state!=_previous:
		_previous=state
		queue_redraw()

func _draw():
	var game = app.game
	if app.modal!="": return
	if game.restriction=="pad":
		var p:=Map.screen(game.map.sites[1])
		draw_circle(p,26,Color("171b1dd5"),true,-1.,true)
		for side in [-1,1]:
			draw_line(p+Vector2(-15,-14*side),p+Vector2(15,14*side),Color("e98051"),6,true)
		draw_string(FONT,p+Vector2(-37,42),"02  CLOSED",HORIZONTAL_ALIGNMENT_CENTER,74,16,GOLD)
	if game.phase=="build" and "k" in game.waves[game.wave-1].formation:
		_flight_path(game.wave)
	if app.spilling:
		if app.on_board(app.cursor):
			var point:=Map.ground(app.cursor-position)
			var valve:int=game.map.valve(point)
			if valve>=0:
				var center:=Map.screen(game.map.road[valve])
				_range(center,game.spill_radius(true),ICE,false)
				var pos:=center+Vector2(-76,59)
				draw_rect(Rect2(pos,Vector2(152,23)),Color("242d2d"))
				draw_string(FONT,pos+Vector2(0,17),"VALVE   /   %s m    •    %s s"%[game.spill_radius(true),game.spill_seconds(true)],HORIZONTAL_ALIGNMENT_CENTER,152,16,ICE)
			else:
				_range(app.cursor-position,game.spill_radius(false),ICE if game.map.spill_site(point) else Color("ff4b48"),false)
		return
	if not app.dragging and app.wreck_at(app.cursor): return
	var tower:Dictionary = game.tower_at(app.selected)
	if app.chosen!="" and app.on_board(app.cursor):
		var valid:bool = game.can_build(Map.ground(app.cursor-position))
		_range(Map.screen(game.rules.snap(game.map,Map.ground(app.cursor-position))),game.tower_spec(app.chosen).range,ICE if valid else Color("ff4b48"),not game.tower_spec(app.chosen).get("through",app.chosen=="mortar"),app.chosen=="mortar")
	elif tower:
		var radius:float = tower.range
		var hover:String = app.overlay.hit(app.cursor)
		if hover in ["upgrade","alternate"] and tower.level<3:
			var branch:int = tower.branch if tower.level==2 else int(hover=="alternate")
			radius = game.tower_stats(tower.type,tower.level+1,branch).range
		var center:=Map.screen(Vector2(tower.x,tower.z))
		_range(center,radius,ICE,tower.type!="mortar" and not tower.get("detector",false),tower.type=="mortar",false)
		if tower.type=="flare" and (tower.branch==1 or (tower.level==1 and hover=="alternate")):
			var fringe:=PackedVector2Array()
			for i in 121:fringe.append(center+Map.pixels()*(radius+Game.HIGH_BEAM)*Vector2.from_angle(TAU*i/120.))
			Survey.boundary(self,fringe,GOLD,app.prefs.colorblind)

func _range(p:Vector2,radius:float,c:Color,clip:bool,lob:=false,placement:=true):
	var safe:bool=app.prefs.colorblind
	var invalid:=c==Color("ff4b48")
	if safe: c=Color("ffb536") if invalid else Color("92f8ff")
	var origin:=Map.ground(p)
	var points:=PackedVector2Array()
	var blocked:=false
	var stripes:=PackedVector2Array()
	for i in 121:
		var dir:=Vector2.from_angle(TAU*i/120.)
		var reach:float=app.game.map.sight_limit(origin,dir,radius) if clip or lob else radius
		if lob and reach<radius:
			if not invalid and i%2==0:
				stripes.append(p+dir*reach*Map.pixels())
				stripes.append(p+dir*radius*Map.pixels())
			reach=radius
		if reach<radius: blocked=true
		points.append(p+dir*reach*Map.pixels())
	if stripes:
		draw_multiline(stripes,Color("171d20",.7),2.6)
		draw_multiline(stripes,Color("ffe256") if safe else GOLD,1.)
	if blocked:
		var nominal:=PackedVector2Array()
		for i in 121:nominal.append(p+Vector2.from_angle(TAU*i/120.)*radius*Map.pixels())
		draw_multiline(Survey.dash(nominal,2.),Color(c,.56),1.)
	Survey.boundary(self,points,c if invalid or safe else Survey.PAPER,safe)
	draw_set_transform(p,0,Vector2(1,.75))
	if placement:
		for side in [-1,1]:
			for end in [-1,1]:
				var q:=Vector2(side,end)*Map.pixels().x*Map.tower_scale()*.92
				draw_polyline([q-Vector2(side*6,0),q,q-Vector2(0,end*6)],c,1.6,true)
	if placement and safe:
		var glyph:=[Vector2(-12,1),Vector2(-3,9),Vector2(13,-10)]
		if invalid: glyph=[Vector2(-10,-10),Vector2(10,10)]
		for paint in [Color.BLACK,c]:
			var line:=7 if paint==Color.BLACK else 4
			draw_polyline(glyph,paint,line,true)
			if invalid:draw_line(Vector2(-10,10),Vector2(10,-10),paint,line,true)
	draw_set_transform(Vector2.ZERO)

func _flight_path(wave:int):
	var path:Array=app.game.map.ridge if wave>=app.game.map.high_from else app.game.map.sky
	for i in range(1,path.size()-2,3):
		var a:=Map.screen(path[i])
		var dir:=a.direction_to(Map.screen(path[i+1]))
		var b:=a+dir*9.
		draw_line(a,b,Color("192223bd"),4,true)
		draw_line(a,b,Color("f7eacec7"),2,true)
		if i%18==1:
			for side in [-1,1]:
				draw_line(b,b-10*dir+dir.orthogonal()*6*side,Color("ecc977"),2,true)
	var pos:=Map.screen(path[28])+Vector2(-42,-33)
	draw_rect(Rect2(pos,Vector2(87,21)),Color("202728"))
	draw_string(FONT,pos+Vector2(0,16),"GLIDERS   »",HORIZONTAL_ALIGNMENT_CENTER,87,15,GOLD)
