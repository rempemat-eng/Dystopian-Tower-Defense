extends SceneTree
## Guard the physical cues at both camera limits, using the real effects canvas.
const Fx=preload("res://src/fx.gd")
const Wind=preload("res://src/wind.gd")
const Navigation=preload("res://src/navigation.gd")
const Map=preload("res://src/map.gd")
const Game=preload("res://src/game.gd")
var failed:=0
var checks:=0

class Meter extends Node2D:
	const SCRAP_POSITION:=Vector2(164,23)

class Board extends Node2D:
	var game:=Game.new()
	var modal:=""
	var cursor:=Vector2(-100,-100)
	var selected:=-1
	var clock:=0.
	var prefs:={"colorblind":true}
	var overlay:=Meter.new()
	var effects:Array[Dictionary]=[]
	var fx:=Fx.new()
	func _ready():
		add_child(overlay)
		add_child(fx)
	func paint(t: float) -> void:
		for shot in effects:shot.age=t*shot.duration
		fx.queue_redraw()
		await get_tree().process_frame
		await get_tree().process_frame

func _initialize():
	call_deferred("_run")

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(label)

static func contrast(a:Color,b:Color)->float:
	return (a.srgb_to_linear().get_luminance()+.05)/(b.srgb_to_linear().get_luminance()+.05)

func _edges():
	# Native coverage is independent of magnification. Vary the viewport
	# scale (including mixed-DPI windows), rotation and winding.
	for count in [4,6]:
		var edge:=Fx.Edge.new(count)
		var tint:=Color("ac7841cc")
		for density:float in [.75,1.,1.5,2.,3.]:
			edge.half_pixel=.5/density
			for turn in [-1,1]:
				var points:=PackedVector2Array()
				for i in count:
					points.append(Vector2.from_angle(.43+TAU*i*turn/count)*4.)
				var valid:=edge.cover(points,tint)
				for i in count:
					var outward:=(points[i]+points[(i+1)%count]).normalized()
					var strip:=edge.points[count+i]-edge.points[i]
					valid=valid and is_equal_approx(strip.dot(outward)*density,1.)
					valid=valid and edge.colors[i]==tint and edge.colors[count+i]==Color(tint,0.)
				check(valid,"One native pixel, %d-sided chip ×%.2f, winding %d"%[count,density,turn])
		var collapsed:=PackedVector2Array()
		collapsed.resize(count)
		check(not edge.cover(collapsed,tint),"A closed shutter emits no degenerate triangles")

func _run():
	_edges()
	for ink in [Navigation.PAPER,Navigation.GOLD,Navigation.WARNING]:
		check(contrast(ink,Navigation.STEEL)>4.5,"High contrast offscreen labels")
	for safe in [false,true]:
		for slowed in [false,true]:
			check(contrast(Fx._health_fill(safe,slowed),Fx.INK)>4.5,"Distinct health bar against its edge")
	for path in [0.,15.,97.,300.]:
		var start:=Fx._tail_fraction(path,0.)
		check(start>=.38 and path*(1.-start)<=30.01,"No tracer across an entire lane")
		check(Fx._tail_fraction(path,.65)>=start and Fx._tail_fraction(path,.68)==1.,"Hot tail burns out before falling brass")
	var wind:=Wind.new()
	wind._prepare_deposits(1)
	wind._centers[0]=Vector2(3.,7.)
	wind._cloud(0,Vector2(240,300),.4,1.)
	var original:=wind._points.duplicate()
	var offset:=Vector2(149,-208)
	wind._cloud(0,Vector2(240,300)+offset,.4,1.)
	var stable:=true
	for i in original.size():
		if not (original[i]+offset).is_equal_approx(wind._points[i]):stable=false
	check(stable,"Chalk edges travel with the road during a pan")
	wind.free()
	var b:=Board.new()
	root.add_child(b)
	var palette:=[]
	for index in 4:
		b.fx._surface(Map.new(index).palette)
		check(b.fx._road_dust not in palette,"Local impact dust at stop %d"%index)
		palette.append(b.fx._road_dust)
	for type in Game.TYPES:
		b.effects.append({"kind":"shot","type":type,"level":3,"x":-2.,"z":0.,"tx":1.,"tz":0.,
			"target_height":2.,"flying":false,"age":0.,"duration":.28})
	var source:=Vector2(64.,116.)
	var target:=Vector2(128.,136.)
	check(Fx._flight(source,target,0.)==source and Fx._flight(source,target,1.)==target,"Lob starts at the model and ends on the plotted surface")
	check(Fx._flight(source,target,.5).y<source.y,"Mid-flight arc clears the crew")
	for zoom in [1.,1.375,1.75,3.]:
		Map.magnification=zoom
		var cable:=Fx.Depots.origin("winch",3,-1,0.)*Map.tower_scale()
		var start:=Map.screen(Vector2(-2,0)+Vector2(cable.x,cable.z))-Map.lift(cable.y)
		var end:=Map.screen(Vector2(1,0))-Map.lift(2.)-Vector2(0,8.)*Map.model_scale()*Map.vehicle_height()
		for tier in 3:
			b.fx.tier=tier
			await b.paint(0.)
			check(b.fx._line[0].is_equal_approx(start) and b.fx._line[2].is_equal_approx(end),"Raised deck does not change the horizontal bearing")
			check(b.fx._line[1].y>start.lerp(end,.5).y,"Slack hangs below the attachment points")
			await b.paint(.58)
			check(b.fx._line[1].is_equal_approx(start.lerp(end,.5)),"Winch takes the strain")
			await b.paint(.9)
			check(b.fx._line[2].distance_to(start)<.3*end.distance_to(start),"Line recoils to its mounting")
			check(b.fx._particles<=Fx.DEBRIS[tier],"Shared effect budget")
	Map.magnification=1.
	var shot:=b.effects[0]
	shot.tower_id=b.game.towers[0].id
	shot.jump=false
	await b.paint(.1)
	check(b.fx._firing.get(shot.tower_id,0.)==1.,"A live stroke picks out its own firing base")
	shot.jump=true
	await b.paint(.1)
	check(b.fx._firing.is_empty(),"A jump between vehicles never lights the base a second time")
	b.effects.clear()
	b.selected=shot.tower_id
	await b.paint(0.)
	check(b.fx._firing.is_empty(),"Selecting a tower leaves it idle")
	b.free()
	print("Physical effects: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
