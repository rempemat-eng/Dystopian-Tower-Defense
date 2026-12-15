extends RefCounted
## Salt Exchange signals share the main canvas, its projection and label slots.
const Map = preload("res://src/map.gd")
const Recovery = preload("res://src/rules/recovery.gd")
static func rebuilding(driver: Dictionary) -> bool:
	return driver.get("type") == "flatbed" and driver.get("working",false)


static func progress(driver: Dictionary) -> float:
	return clampf(driver.repair/Recovery.SECONDS,0.,1.) if rebuilding(driver) else 0.


static func padlock(layer, at: Vector2) -> void:
	layer.draw_arc(at-Vector2(0,1),4,PI,TAU,10,layer.GOLD,2,true)
	layer.draw_rect(Rect2(at-Vector2(5,1),Vector2(10,8)),layer.GOLD)
	layer.draw_rect(Rect2(at+Vector2(-1,1),Vector2(2,4)),layer.INK)


# WorkLight is aft of the cab, at the same pivot as the beacon on the rig.
static func work_light(driver:Dictionary,live:=Vector2.INF)->Vector2:
	if live.is_finite():return live
	return Map.actor(driver)-Vector2.from_angle(driver.angle)*.242*Map.pixels()-Map.lift(.054+.683*Map.vehicle_height())

static func weld(layer, wreck: Dictionary, driver: Dictionary) -> void:
	# A short insulated lead from the work light to a moving bead of weld.
	var lamp:=work_light(driver,layer._vehicle_socket(driver,"flatbed"))
	var seam: Vector2 = layer._point(wreck)+Vector2(.28*Map.pixels().x*sin(driver.repair*6.),0.)-Map.lift(.42)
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
