extends SceneTree
## Guard the physical cues at both camera limits, using the real effects canvas.
const Fx=preload("res://src/fx.gd")
const Wind=preload("res://src/wind.gd")
const Navigation=preload("res://src/navigation.gd")
const Map=preload("res://src/map.gd")
const Game=preload("res://src/game.gd")
var failed:=0
var checks:=0

# Collect the actual link endpoints before upload. The headless dummy
# renderer does not retain GPU MultiMesh transforms for inspection.
class Cable extends "res://src/haul_lines.gd":
	var links:Array[Vector3]=[]
	func _strand(a:Vector3,b:Vector3,r:float,c:Color):
		if is_equal_approx(r,.022): # Exclude the contact trace and end fittings.
			if links.is_empty():links.append(a)
			links.append(b)
		super._strand(a,b,r,c)

	func sample(eye:Vector3,joint:Vector3,f:float,contact:bool):
		links.clear()
		begin(1,contact)
		pull(eye,joint,f,2.)
		end()

class Meter extends Node2D:
	const SCRAP_POSITION:=Vector2(164,23)

class Board extends Node2D:
	var game:=Game.new()
	var modal:=""
	var cursor:=Vector2(-100,-100)
	var selected:=-1
	var chosen:=""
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
	var from:=Vector2(364,217)
	var to:=Vector2(91,193)
	for tick in 10:
		var age:=tick*.1
		check(Fx._jet_point(from,to,age,0.)==from,"Monitor stream leaves its lip")
		check(Fx._jet_point(from,to,age,1.)==to,"Spray meets the exact impact")
		check(Fx._jet_point(from,to,age,.5).y<from.lerp(to,.5).y,"Water follows an arc")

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

# Project an actual rig joint independently through the scene basis.
func _pixel(v:Vector3)->Vector2:
	var q:=Map.stage(v)
	var eye:=Map.eye()
	return Map.ORIGIN+Map.translation+Vector2(q.x,q.z*eye.y-q.y*eye.z)*Map.pixels().x

func _pivots():
	const Workshop=preload("res://src/exchange_rigs.gd")
	const Finals=preload("res://src/final_rigs.gd")
	var shop:=Workshop.new()
	var jack:=Finals.new(shop).make("jack") as Finals.Jack
	var bed:=shop.flatbed()
	var fan:=Wind.Kiln.new().fan()
	jack.advance({"warning":1.,"rush":0.},2.,1.)
	var frame:={"x":1.,"z":-.6,"angle":0.,"height":1.64,"axle_rise":.081}
	var floor_at:=Vector3(frame.x,frame.height+frame.axle_rise,frame.z)
	Map.translation=Vector2(27,-31)
	for angle:float in Map.TILTS:
		Map.pitch=angle
		for zoom in [1.,1.37,Map.PLAY_ZOOM,2.24,3.]:
			Map.magnification=zoom
			for heading in [0.,1.137,PI,-1.65]:
				frame.angle=heading
				var drive:=Basis(Vector3.UP,-heading).scaled(Vector3(1.,Map.vehicle_height(),1.))
				var coil:=jack.transform*(jack.hook.transform*jack.field.position)
				var world:=floor_at+Vector3.UP*.054+drive*coil
				check(_pixel(world).distance_to(Fx.BossSignals.magnet(frame))<.02,"Jack tether starts on the lowered magnet")
				var lamp:=bed.beacon.position+Vector3.UP*.086
				world=floor_at+Vector3.UP*.054+drive*lamp
				check(_pixel(world).distance_to(Fx.Exchange.work_light(frame))<.02,"Repair lead starts on the flatbed light")
				fan.advance(heading,false,.3)
				var axle:=fan.head.transform*fan.wheel.position
				check(_pixel(axle).distance_to(Wind.rotor(Map.screen(Vector2.ZERO),heading))<.02,"Blower click follows its spindle")
				var lorry:={"type":"hauler","angle":heading,"length":2.}
				check(Fx._gauge_lift(lorry)>Map.lift(.74*Map.vehicle_height()).y,"Health ticks clear the roof")
			for phase in [0.,.42,1.]:
				var flight:={"type":"kite","flying":true,"angle":0.,"flight":phase}
				var lift:=Fx._impact_lift(flight)
				check(lift==Map.glider_lift(phase) and Fx._gauge_lift(flight)>lift,"Wing, fragments and gauge follow takeoff")
	Map.pitch=Map.PITCH
	Map.magnification=1.
	Map.translation=Vector2.ZERO
	fan.free()
	jack.free()
	bed.free()

func _run():
	_edges()
	for hp in [100,73,72,44,43,19,18,1]:
		var phase:=Fx.damage_phase({"hp":hp,"max_hp":100})
		check(phase==[0,0,1,1,2,2,3,3][[100,73,72,44,43,19,18,1].find(hp)],"Damage threshold at "+str(hp))
	var sim:=Game.new()
	sim._bumper_contact({"x":5.,"z":2.,"angle":0.,"id":4,"length":2.},{"x":2.,"z":2.,"angle":0.,"id":3,"length":3.})
	var hit:Dictionary=sim.events.back()
	check(hit.front==4 and hit.rear==3 and hit.x==3.75 and hit.z==2.,"Contact between bumpers, not through a cab")
	var launch:=Fx._trace_span(200.,0.)
	var land:=Fx._trace_span(200.,.4)
	check(launch.y<land.x and land.y==1. and (launch.y-launch.x)*200.<31.,"Short bright trace moves from post to impact")
	_pivots()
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
	# Deadwater SE D4. The wake at the captured instant is a sequence of
	# previous flight points. At launch, all of them clamp to the crew.
	var t:=.15/.42
	var wake:=Fx._wake(source,target,t,1)
	var tail:=Fx._wake(source,target,t,4)
	var head:=Fx._flight(source,target,t)
	check(head.x>wake.x and wake.x>tail.x and absf((wake-head).cross(tail-head))>.5,"Curved flight wake at the box junction")
	check(Fx._wake(source,target,.03,4)==source,"Wake never extends behind the crew at launch")
	# Raised load. A world cable replaces the old screen line. Test
	# the sheave and hitch rather than a projected vehicle centre.
	var rope:=Cable.new()
	var post:={"x":-2.,"z":0.,"level":3,"branch":0,"angle":0.}
	var vehicle:={"x":1.,"z":0.,"angle":0.,"height":2.,"length":1.6}
	for zoom in [1.,1.375,1.75,3.]:
		Map.magnification=zoom
		var start:=Cable.exit_at(post,false,Map.tower_scale())
		var end:=Cable.hitch(vehicle,start,false)
		var low:=Cable.hitch(vehicle.merged({"height":0.},true),start,false)
		check((end-low).is_equal_approx(2.*Vector3.UP),"Raised deck changes height only")
		for tier in 3:
			b.fx.tier=tier
			await b.paint(0.)
			rope.sample(start,end,.13,tier<2)
			check(rope.links.size()==Cable.STEPS+1 and rope.links.front().is_equal_approx(start) and rope.links.back().is_equal_approx(end),"Full span from sheave to load")
			var slack:=rope.links[Cable.STEPS/2]
			check(_pixel(slack).y>_pixel(start.lerp(end,.5)).y,"Slack hangs below the attachment points")
			await b.paint(.58)
			rope.sample(start,end,.58,tier<2)
			var taut:=rope.links[Cable.STEPS/2]
			check(taut.y>slack.y and taut.y<start.lerp(end,.5).y,"A loaded line retains slight sag")
			for i in rope.links.size():
				check(rope.links[i].y>=2.*i/Cable.STEPS+.076,"Link above deck")
			await b.paint(.96)
			rope.sample(start,end,.96,tier<2)
			check(rope.links.back().distance_to(start)<.3*end.distance_to(start),"Returning line withdraws to its mounting")
			rope.sample(start,end,1.,tier<2)
			check(rope.count==0 and not rope.visible,"Released line disappears")
			check(b.fx._particles<=Fx.DEBRIS[tier],"Shared effect budget")
	rope.free()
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
