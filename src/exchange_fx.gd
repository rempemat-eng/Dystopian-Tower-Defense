extends RefCounted
## Salt Exchange signals share the main canvas, its projection and label slots.
const Map = preload("res://src/map.gd")
const Recovery = preload("res://src/rules/recovery.gd")
const CONTACT := Color("eac068")
const CORE := Color("ede2c7")
const COIL := Color("4d5050")


static func count_text(tower: Dictionary) -> String:
	return "COUNT   %d / 3" % tower.get("ticks",0)


static func count(layer, tower: Dictionary) -> void:
	var pos: Vector2 = layer._label_slot(layer._point(tower)+Vector2(0,37),80)
	layer.draw_string_outline(layer.FONT,pos-Vector2(0,2),count_text(tower),HORIZONTAL_ALIGNMENT_CENTER,80,15,3,layer.INK)
	layer.draw_string(layer.FONT,pos-Vector2(0,2),count_text(tower),HORIZONTAL_ALIGNMENT_CENTER,80,15,CORE)
	for i in 3:
		var paint := CONTACT if i < tower.get("ticks",0) else COIL
		layer.draw_rect(Rect2(pos+Vector2(3+i*25,0),Vector2(24,3)),paint)


static func sweep(t: float, returning: bool) -> float:
	var outward := 1.-pow(1.-minf(1.,t/.59),2.)
	return outward * (1.-smoothstep(.59,1.,t)) if returning else outward


static func pulse(layer, event: Dictionary, p: Vector2, t: float) -> void:
	# Three breaks in the wave echo the semaphore lamps. Only actual hits
	# receive a pair of conductive rails. No area fill over the traffic.
	var level: int = event.value
	var returning: bool = level >= 2 and event.branch == 1
	var front := sweep(t,returning)
	var pressure: float = layer._pressure(p)
	var alpha := (1.-t*t)*(1.-.42*pressure)
	var foot := p+Vector2(0,2)
	var radius := 16.+(16.+6.*level)*front
	layer.draw_set_transform(foot,0,layer.PERSPECTIVE)
	for sector in 3:
		var angle := TAU*sector/3.+.1
		layer.draw_arc(Vector2.ZERO,radius,angle,angle+.69,9,Color(COIL,.72*alpha),3,true)
		layer.draw_arc(Vector2.ZERO,radius,angle,angle+.69,9,Color(CONTACT,alpha),1.2,true)
	layer.draw_set_transform(Vector2.ZERO)
	for link in event.links:
		var hit := Map.screen(link)
		var along := foot.direction_to(hit)
		var side := along.orthogonal()
		var tip := foot.lerp(hit,front)
		if foot.distance_squared_to(hit) > 24*24:
			# Avoid a solid spoke across the cabs. A short pair of slugs
			# races out along the ground and returns on Return line.
			for sign_x in [-1,1]:
				var rail: Vector2 = tip+side*sign_x*3.
				var tail := rail-along*13.*(-1. if returning and t>.59 else 1.)
				layer.draw_line(tail,rail,Color(COIL,alpha),4,true)
				layer.draw_line(tail,rail,Color(CORE,alpha),2,true)
		# Damage happens on discharge, so the wheels light up immediately.
		var lit := (1.-t)*(1.-.3*pressure)
		for sign_x in [-1,1]:
			var mark := hit+Vector2((13.+6.*t)*sign_x,-4)
			var edge := PackedVector2Array([mark-Vector2(0,8),mark,mark-Vector2(7*sign_x,-3)])
			layer.draw_polyline(edge,Color(COIL,lit),5,true)
			layer.draw_polyline(edge,Color(CONTACT,lit),2,true)
		if t<.42: layer._glint(hit-Vector2(0,4),9.,CORE,lit*(1.-t/.42))


static func rebuilding(driver: Dictionary) -> bool:
	return driver.get("type") == "flatbed" and driver.get("working",false)


static func progress(driver: Dictionary) -> float:
	return clampf(driver.repair/Recovery.SECONDS,0.,1.) if rebuilding(driver) else 0.


static func padlock(layer, at: Vector2) -> void:
	layer.draw_arc(at-Vector2(0,1),4,PI,TAU,10,layer.GOLD,2,true)
	layer.draw_rect(Rect2(at-Vector2(5,1),Vector2(10,8)),layer.GOLD)
	layer.draw_rect(Rect2(at+Vector2(-1,1),Vector2(2,4)),layer.INK)


static func weld(layer, wreck: Dictionary, driver: Dictionary) -> void:
	# A short insulated lead from the work light to a moving bead of weld.
	var lamp := Map.screen(Vector2(driver.x,driver.z)+Vector2.from_angle(driver.angle)*.14)-Vector2(0,23)*Map.model_scale()
	var seam: Vector2 = layer._point(wreck)+Vector2(9.*sin(driver.repair*6.),-12.)
	var path := PackedVector2Array([lamp,lamp.lerp(seam,.52)+Vector2(0,5),seam])
	layer.draw_polyline(path,layer.INK,4,true)
	layer.draw_polyline(path,layer.SAND,1,true)
	var strike := fmod(driver.repair*2.4,1.)
	layer._glint(seam,6.+6.*(1.-strike),layer.ICE,1.-strike*.7)
	layer._sparks(seam,Vector2.UP,strike,layer.GOLD,6,24.)


static func restart(layer, p: Vector2, t: float) -> void:
	if t >= .6: return
	var f := t/.6
	var ignition := p-Vector2(0,10)
	layer._glint(ignition,22.*(1.-f),layer.LIGHT,1.-f)
	for sign_x in [-1,1]:
		var wheel := p+Vector2(10*sign_x,-3)
		layer._sparks(wheel,Vector2(sign_x,-1).normalized(),f,layer.GOLD,5,30.)


static func hoist(layer, p: Vector2, t: float) -> void:
	# The normal salvage event handles the value and single scrap flight.
	# Two striped jaws snap together where the load left the road.
	var f := smoothstep(0.,.33,t)
	for sign_x in [-1,1]:
		var at := p+Vector2((33.-14.*f)*sign_x,9.-13.*t)
		var jaw := PackedVector2Array([at-Vector2(0,12),at,at-Vector2(9*sign_x,0)])
		layer.draw_polyline(jaw,Color(layer.INK,1.-t),7,true)
		layer.draw_polyline(jaw,Color(layer.GOLD,1.-t),3,true)
		layer.draw_line(at-Vector2(0,4),at-Vector2(0,7),Color(layer.INK,1.-t),3,true)
