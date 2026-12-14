extends Node2D
## Projection guides, drawn over the diorama.
const Map = preload("res://src/map.gd")
const Game = preload("res://src/game.gd")
@onready var app = get_parent()
const ICE = Color("79fff0")
const GOLD = Color("ffbe50")
const FONT = preload("res://art/fonts/barlow-condensed.ttf")

func _draw():
	var game = app.game
	if app.modal!="": return
	if game.phase=="build" and "k" in Game.WAVES[game.wave-1].formation:
		_flight_path(game.wave)
	if app.spilling:
		if app.on_board(app.cursor):
			var point:=Map.ground(app.cursor-position)
			var valve:=Map.valve(point)
			if valve>=0:
				var center:=Map.screen(Map.road[valve])
				_range(center,Game.VALVE_RADIUS,ICE,false)
				var pos:=center+Vector2(-76,24)
				draw_rect(Rect2(pos,Vector2(152,23)),Color("33232a"))
				draw_string(FONT,pos+Vector2(0,17),"VALVE   /   5.5 m    •    10 s",HORIZONTAL_ALIGNMENT_CENTER,152,16,ICE)
			else:
				_range(app.cursor-position,Game.SPILL_RADIUS,ICE if Map.spill_site(point) else Color("ff4b48"),false)
		return
	if not app.dragging and app.wreck_at(app.cursor): return
	var tower:Dictionary = game.tower_at(app.selected)
	if app.chosen!="" and app.on_board(app.cursor):
		var valid:bool = game.can_build(Map.ground(app.cursor-position))
		_range(app.cursor-position,Game.TYPES[app.chosen].range,ICE if valid else Color("ff4b48"),app.chosen!="mortar")
	elif tower:
		var radius:float = tower.range
		var hover:String = app.overlay.hit(app.cursor)
		if hover in ["upgrade","alternate"] and tower.level<3:
			var branch:int = tower.branch if tower.level==2 else int(hover=="alternate")
			radius = Game.stats(tower.type,tower.level+1,branch).range
		_range(Map.screen(Vector2(tower.x,tower.z)),radius,ICE,tower.type!="mortar")

func _range(p:Vector2,radius:float,c:Color,clip:bool):
	var origin:=Map.ground(p)
	var points:=PackedVector2Array()
	var blocked:=false
	for i in 121:
		var dir:=Vector2.from_angle(TAU*i/120.)
		var reach:=Map.sight_limit(origin,dir,radius) if clip else radius
		if reach<radius: blocked=true
		points.append(p+dir*reach*Map.SCALE)
	if not Geometry2D.triangulate_polygon(points).is_empty():
		draw_colored_polygon(points,Color(c,.12))
	draw_polyline(points,c,2)
	draw_set_transform(p,0,Vector2(1,.75))
	if blocked: draw_arc(Vector2.ZERO,radius*32,0,TAU,100,Color(c,.45),1.)
	draw_arc(Vector2.ZERO,30,0,TAU,36,c,2)
	draw_set_transform(Vector2.ZERO)

func _flight_path(wave:int):
	var path:=Map.ridge if wave>=8 else Map.sky
	for i in range(1,path.size()-2,3):
		var a:=Map.screen(path[i])
		var dir:=a.direction_to(Map.screen(path[i+1]))
		var b:=a+dir*9.
		draw_line(a,b,Color("3d283a90"),4)
		draw_line(a,b,Color("fff2ada0"),2)
		if i%18==1:
			for side in [-1,1]:
				draw_line(b,b-10*dir+dir.orthogonal()*6*side,Color("ffe475"),2)
	var pos:=Map.screen(path[28])+Vector2(-42,-33)
	draw_rect(Rect2(pos,Vector2(87,21)),Color("382435"))
	draw_string(FONT,pos+Vector2(0,16),"GLIDERS   »",HORIZONTAL_ALIGNMENT_CENTER,87,15,GOLD)
