extends Node2D
const Frame=preload("res://src/window_frame.gd")
## Projection guides, drawn over the diorama.
const Notes=preload("res://src/field_notes.gd")
const Survey = preload("res://src/survey.gd")
const Map = preload("res://src/map.gd")
const Game = preload("res://src/game.gd")
@onready var app = get_parent()
const REFUSED := Color("ea8058")
const ICE = Color("90abbc")
const GOLD = Color("eac05c")
const FONT = preload("res://art/fonts/barlow-condensed.ttf")

# Retain the CanvasItem between changes. Idle pointers otherwise force
# 121 line-of-sight queries and polygon triangulation every frame.
var _previous: Array
var sites:=preload("res://src/site_survey.gd").new()
func refresh():
	var g=app.game
	var t:Dictionary=g.tower_at(app.selected)
	var preview:bool=app.chosen!="" or app.aimed_spell!=""
	var state:=[g.get_instance_id(),g.phase,g.wave,app.modal,app.lesson,app.prefs.colorblind,
		app.selected,t.get("level",0),t.get("branch",-1),app.chosen,app.aimed_spell,
		app.cursor-position if preview else Vector2.ZERO,
		app.overlay.hit(app.cursor) if t else "",
		not app.wreck_at(app.cursor).is_empty() if (t or preview) and not app.dragging else false,
		Map.magnification,Map.translation,Map.pitch,app.dragging,g.towers.size(),g.scrap if preview else 0]
	if app.chosen:
		state.append(app.overlay.ui_zoom())
		state.append(app.on_board(app.cursor))
		if app.chosen=="comb" and g.rules.has_method("pocket"):
			for i in g.map.equipment.pockets.size():state.append(g.rules.flooded(i))
	if state!=_previous:
		_previous=state
		queue_redraw()

func _draw():
	var game = app.game
	if app.modal!="": return
	if app.chosen=="flak":
		_flight_path(sites.flight_wave(game))
	elif game.phase=="build" and "k" in game.dispatch().formation:
		_flight_path(game.wave)
	if app.aimed_spell:
		if app.on_board(app.cursor):
			var point:Vector2=game.spill_aim(Map.ground(app.cursor-position))
			var center:Vector2=app.cursor-position
			var radius:float=game.spell_radius(app.aimed_spell)
			var valid:bool=game.map.spill_site(point)
			var ink:=GOLD if app.aimed_spell=="charge" else Survey.SEAL
			if valid and not app.spilling:
				var lane:=Game.Spells.site(game,point,game.spill_height(point))
				valid=not lane.is_empty()
				# Blasts land at the cursor. Barriers cross the whole lane,
				# centred on its axis even when aimed along the edge.
				if valid and app.aimed_spell=="blockade":
					center=Map.actor(lane)
					var across:=Vector2.from_angle(lane.angle).orthogonal()*Map.pixels()*radius
					Survey.boundary(self,[center-across,center+across],Survey.PAPER,app.prefs.colorblind)
			_range(center,radius,ink if valid else REFUSED,false,false,false)
		return
	# Show legal ground as soon as a card is picked up. Hovering a
	# salvage receipt suppresses just the ghost, keeping the survey.
	if app.chosen and (not app.on_board(app.cursor) or (not app.dragging and app.wreck_at(app.cursor))):
		sites.paint(self,app)
		return
	var tower:Dictionary = game.tower_at(app.selected)
	if app.chosen!="":
		var pos:Vector2 = game.rules.snap(game.map,Notes.foot(game,app.cursor-position))
		var spec:Dictionary=game.tower_spec(app.chosen)
		var valid:bool = game.legal_site(pos,app.chosen)
		_range(Map.screen(pos),spec.range,Survey.PAPER if valid else REFUSED,not spec.get("through",app.chosen=="mortar"),app.chosen=="mortar")
		var strip:Dictionary=game.comb_site(pos,spec.range) if valid and app.chosen=="comb" else {}
		if strip:_strip(pos,strip)
		sites.paint(self,app,pos,strip)
	elif tower:
		var radius:float = tower.range
		var hover:String = app.overlay.hit(app.cursor)
		if hover in ["upgrade","alternate"] and tower.level<3:
			var branch:int = tower.branch if tower.level==2 else int(hover=="alternate")
			radius = game.tower_stats(tower.type,tower.level+1,branch).range
		var center:=Map.screen(Vector2(tower.x,tower.z))
		_range(center,radius,Survey.PAPER,tower.type not in ["mortar","flak"],tower.type=="mortar",false)

		if tower.type=="comb" and tower.strip:
			_strip(Vector2(tower.x,tower.z),tower.strip)

# Choose the reel end in world metres. Projection compresses north/south,
# so choosing an endpoint by screen distance can switch sides on a tilt.
static func strip_end(site:Vector2,mark:Dictionary)->Vector2:
	var center:=Vector2(mark.x,mark.z)
	var normal:=Vector2.from_angle(mark.angle).orthogonal()
	return center+normal*mark.width*(-1. if normal.dot(site-center)<0. else 1.)

# The circle is cable reach. Survey the single crossing that will be hit.
func _strip(site:Vector2,mark:Dictionary):
	var p:=Map.actor(mark)
	var across:Vector2=Vector2.from_angle(mark.angle).orthogonal()*Map.pixels()*mark.width
	var cap:=(Vector2.from_angle(mark.angle)*Map.plane()).normalized()*4.
	var ink:=Color.WHITE if app.prefs.colorblind else Survey.PAPER
	if app.chosen=="comb":
		var near:=Map.screen(strip_end(site,mark))-Map.lift(mark.get("height",0.))
		Survey.boundary(self,PackedVector2Array([Map.screen(site),near]),ink,app.prefs.colorblind)
		Survey.boundary(self,PackedVector2Array([p+across,p-across]),ink,app.prefs.colorblind)
	for d in [-1,1]:
		var tip:Vector2=p+d*across
		draw_line(tip-cap,tip+cap,Survey.TAR,3.8,true)
		draw_line(tip-cap,tip+cap,ink,1.75,true)

func _range(p:Vector2,radius:float,c:Color,clip:bool,lob:=false,placement:=true):
	var safe:bool=app.prefs.colorblind
	var invalid:=c==REFUSED
	if safe: c=Color("ffb536") if invalid else Color.WHITE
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
	Survey.boundary(self,points,c if invalid or safe or not placement else Survey.PAPER,safe)
	if lob:
		var blind:=PackedVector2Array()
		for i in 65: blind.append(p+Vector2.from_angle(TAU*i/64.)*Game.BLIND*Map.pixels())
		Survey.boundary(self,blind,Color("ffe256") if safe else GOLD,safe)
	draw_set_transform(p,0,Map.plane())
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
	var placing:bool=app.chosen=="flak"
	if placing:
		var path_ink:=PackedVector2Array()
		for q in path:path_ink.append(Map.screen(q))
		Survey.boundary(self,path_ink,Survey.PAPER,app.prefs.colorblind)
	for i in range(1,path.size()-2,3):
		var a:=Map.screen(path[i])
		var dir:=a.direction_to(Map.screen(path[i+1]))
		var b:=a+dir*9.
		draw_line(a,b,Color("192223bd"),4,true)
		draw_line(a,b,Color("f7eacec7"),2,true)
		if i%18==1:
			for side in [-1,1]:
				draw_line(b,b-10*dir+dir.orthogonal()*6*side,Color("ecc977"),2,true)
	var peg:=Map.screen(path[28])
	var room:=Rect2(55,116,1170,461)
	if placing and not room.has_point(peg):
		for q in path:
			peg=Map.screen(q)
			if room.has_point(peg):break
	if not Rect2(0,96-Frame.extra,1280,518+2.*Frame.extra).has_point(peg):return
	var pos:=peg+Vector2(-42,9 if peg.y<132. else -33)
	pos.x=clampf(pos.x,4.,1189.)
	draw_rect(Rect2(pos,Vector2(87,21)),Color("202728"))
	draw_string(FONT,pos+Vector2(0,16),"GLIDERS   »",HORIZONTAL_ALIGNMENT_CENTER,87,15,GOLD)
