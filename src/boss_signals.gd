extends RefCounted
## Read the same claims, bearing and warning clock as the road simulation.
## Signals are drawn before the health plates and never add a second label.
const Map = preload("res://src/map.gd")
const Game = preload("res://src/game.gd")
const NAMES := {"rake":"KILN RAKE", "jack":"RAIL JACK", "tug":"GATE TUG"}
const WARNINGS := {"spill":"ARMOUR IN", "ram":"RAM IN", "rake":"CHALK IN", "jack":"LIFT NOW", "tug":"FLOOD IN"}
const Rig = preload("res://src/final_rigs.gd")


static func claim(game, e: Dictionary) -> Dictionary:
	var id: int = e.get("claim",-1)
	if id < 0 or e.warning <= 0 or e.has("drought_line") or e.get("machine")!="jack": return {}
	var w: Dictionary = game._wreck(id)
	if not game.rules.liftable(game,e,w):return {}
	return w


static func warning(game, e: Dictionary) -> String:
	if e.warning <= 0: return ""
	if e.has("drought_line"): return "spill"
	var machine: String = e.get("machine","")
	if machine == "jack" and not claim(game,e): return "miss"
	return machine if NAMES.has(machine) else "ram"


static func caption(e: Dictionary, cue: String) -> String:
	if cue == "miss": return "LOAD GONE"
	if cue: return "%s   %.1f" % [WARNINGS[cue],ceilf(10*e.warning)/10.]
	if e.rush > 0: return "RAM   •   %d PLATES"%e.armor if e.armor>4 else "RAMMING"
	if e.armor>4: return "%d PLATES"%e.armor
	return NAMES.get(e.get("machine",""),"TOLL COLLECTOR")


static func clearance(e: Dictionary) -> float:
	# Compare the cab with the highest attachment in the live projection.
	# Fore and aft offsets have opposite signs when the machine turns.
	var axis:=Vector2.from_angle(e.angle)
	var depth:=Map.pixels().y
	var height:=Map.lift(Map.vehicle_height()).y
	var cab:=1.15*height+depth*maxf(.37*absf(axis.x),.38*e.length*absf(axis.y))
	match e.get("machine",""):
		"jack": cab=maxf(cab,1.68*height-axis.y*.78*depth)
		"rake": cab=maxf(cab,1.52*height+depth*(.91*axis.y+.38*absf(axis.x)))
		"tug": cab=maxf(cab,1.52*height)
	return cab+7.


static func paint(layer, e: Dictionary, time: float) -> void:
	match warning(layer.app.game,e):
		"rake": _rake(layer,time)
		"jack": _jack(layer,e,claim(layer.app.game,e),time)
		"tug": _tug(layer,e,time)
		"miss": pass
		_: layer._outrun(e,time)


static func rake_sites(map) -> Array[Vector2]:
	return map.rules.rake_sites(map)


static func _rake(layer, time: float) -> void:
	var game: Game = layer.app.game
	var sites := rake_sites(game.map)
	for i in sites.size():
		var p := Map.screen(sites[i])
		var covered := game.fan_covers(sites[i],game.fan.angle)
		var pulse := fmod(time*1.5 + .18*floori(i*.5),1.)
		# Stay along the outer banks, clear of vehicles and the merge.
		var along := p.direction_to(Map.screen(sites[mini(i+2,4)] if i<4 else game.map.road[game.map.distances.bsearch(game.map.merge + 1.)]))
		var bank := along.orthogonal()*(1. if i%2==0 else -1.)
		var at := (p+bank*(27.-5.*pulse)).round()
		if covered:
			# The fan bearing is fixed at dispatch. Air streaks show which
			# deposits it will clear without suggesting a mid-wave control.
			var jet := (Vector2.from_angle(game.fan.angle)*Map.pixels()).normalized()
			for k in [-1,0,1]:
				var tip: Vector2 = at+jet.orthogonal()*k*5.+jet*(pulse*9.-3.)
				var tail: Vector2 = tip-jet*(14. if k==0 else 8.)
				layer.draw_line(tail,tip,layer.INK,4,true)
				layer.draw_line(tail,tip,layer.ICE,2,true)
		else:
			# Three inward teeth match the rake. Actual chalk and crossed
			# eyes only appear after the countdown resolves.
			for width in [5,2]:
				var ink: Color = layer.INK if width==5 else layer.GOLD
				layer.draw_line(at-along*7,at+along*7,ink,width,true)
				for k in [-1,0,1]:
					var tip: Vector2 = at+along*k*6.
					layer.draw_line(tip,tip-bank*8,ink,width,true)


static func magnet(e: Dictionary, live:=Vector2.INF) -> Vector2:
	if live.is_finite():return live
	# Nominal lowered coil centre on the Rail Jack. Use its axle height,
	# boom pose and housing scale, including when the deck is raised.
	var hook:=(Vector3(-.73,1.09,0)+Rig.Jack.TIP.rotated(Vector3.BACK,-.088)-Vector3.UP*.749)*Rig.Works.BOSS_SIZE
	return Map.actor(e)+Vector2.from_angle(e.angle)*hook.x*Map.pixels()-Map.lift(.054+hook.y*Map.vehicle_height())


static func _jack(layer, e: Dictionary, w: Dictionary, time: float) -> void:
	var start := magnet(e,layer._vehicle_socket(e,"jack"))
	var target: Vector2 = layer._point(w)
	var end := target-Map.lift(.42)
	var slack := smoothstep(0.,2.5,e.warning)
	var cable := PackedVector2Array()
	for i in 17:
		var u := i/16.
		cable.append(start.lerp(end,u)+Vector2(0,32.*slack*u*(1.-u)))
	layer.draw_polyline(cable,layer.INK,3,true)
	layer.draw_polyline(cable,layer.EMBER,1.5,true)
	for i in range(floori(time*12.)%4,16,4):
		layer.draw_line(cable[i],cable[i+1],layer.LIGHT,2,true)
	# Jaws close around the exact value plate, leaving the click target open.
	for side in [-1,1]:
		var corner := target+Vector2(side*(23.+6.*slack),5)
		var lip := Vector2(6*side,0)
		var top := corner-Vector2(0,14)
		var bottom := corner+Vector2(0,14)
		var jaw := PackedVector2Array([top-lip,top,bottom,bottom-lip])
		layer.draw_polyline(jaw,layer.INK,3,true)
		layer.draw_polyline(jaw,layer.GOLD,1.35,true)


static func wake(e: Dictionary, u: float) -> PackedVector2Array:
	var bow := Map.actor(e)
	var axis := Vector2.from_angle(e.angle)
	var edge := PackedVector2Array()
	for j in range(-5,6):
		var f := j/5.
		var tip: Vector2 = axis*(e.length*15.+u*23.-18.*f*f)
		var spray := axis.orthogonal()*(19.+17.*u)*f
		edge.append((bow+(tip+spray)*Map.plane()).round())
	return edge


static func _tug(layer, e: Dictionary, time: float) -> void:
	for i in 2:
		var u := fmod(time*1.35+.5*i,1.)
		var edge := wake(e,u)
		var light := sin(PI*u)
		layer.draw_polyline(edge,Color(layer.INK,.88*light),6,true)
		layer.draw_polyline(edge,Color(layer.FOAM,light),3,true)
		layer.draw_polyline(edge,Color(Color.WHITE,light),1,true)
