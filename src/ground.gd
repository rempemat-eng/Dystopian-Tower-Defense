extends Node2D
## Projection guides, drawn over the diorama.
const Map = preload("res://src/map.gd")
const Game = preload("res://src/game.gd")
@onready var app = get_parent()
const ICE = Color("79fff0")
const GOLD = Color("ffbe50")

func _draw():
	var game = app.game
	if app.modal!="": return
	if app.spilling:
		if app.on_board(app.cursor):
			_range(app.cursor-position,Game.SPILL_RADIUS,ICE if Map.spill_site(Map.ground(app.cursor-position)) else Color("ff4b48"))
		return
	if not app.dragging and app.wreck_at(app.cursor): return
	var tower:Dictionary = game.tower_at(app.selected)
	if app.chosen!="" and app.on_board(app.cursor):
		var valid:bool = game.can_build(Map.ground(app.cursor-position))
		_range(app.cursor-position,Game.TYPES[app.chosen].range,ICE if valid else Color("ff4b48"))
	elif tower:
		var radius:float = tower.range
		var hover:String = app.overlay.hit(app.cursor)
		if hover in ["upgrade","alternate"] and tower.level<3:
			var branch:int = tower.branch if tower.level==2 else int(hover=="alternate")
			radius = Game.stats(tower.type,tower.level+1,branch).range
		_range(Map.screen(Vector2(tower.x,tower.z)),radius,ICE)

func _range(p:Vector2,radius:float,c:Color):
	draw_set_transform(p,0,Vector2(1,.75))
	draw_circle(Vector2.ZERO,radius*32,Color(c,.12))
	draw_arc(Vector2.ZERO,radius*32,0,TAU,100,c,2)
	draw_arc(Vector2.ZERO,30,0,TAU,36,c,2)
	draw_set_transform(Vector2.ZERO)
