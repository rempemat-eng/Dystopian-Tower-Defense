extends "res://src/rules/road.gd"
## The return wash shares the existing contact rules for wet asphalt.
## It never touches a player's Spillway timer, cost, preview or cooldown.
const NOZZLE:=Vector2(-11.67,.61)
const FLOW:=Vector2(-11.67,-1.41)
const PERIOD:=13.
const RELEASE:=3.8
const START:=4.5
const RADIUS:=2.59
var clock:=0.
var due:=START
var open:=0.

# Reuse the articulated cargo, hit, salvage and cable rules without the
# Ropewalk transfer table's west-bank bonus or its footing restriction.
class Cart extends "res://src/regional/canal/rules.gd":
	func _west_load(_g,_w:Dictionary):pass
	func can_target(_g,t:Dictionary,e:Dictionary)->bool:
		return t.type=="gang" and e.type=="chain" and e.carts>0 and not e.has("cut") and e.distance>3.

var cart:=Cart.new()
func can_target(g,t:Dictionary,e:Dictionary)->bool:
	return t.type!="gang" or e.type!="chain" or cart.can_target(g,t,e)
func fire(g,t:Dictionary,e:Dictionary):
	cart.fire(g,t,e)
func step(g):
	cart.step(g)
	if g.challenge:return
	clock+=g.TICK
	due-=g.TICK
	if due<=.000001:
		due+=PERIOD
		open=RELEASE
	else:open=maxf(0.,open-g.TICK)
func in_wash(g,e:Dictionary)->bool:
	return open>0. and not e.get("burrowed",false) and not (e.has("type") and g.airborne(e)) and FLOW.distance_squared_to(Vector2(e.x,e.z))<=RADIUS*RADIUS
func finish_wave(_g):
	clock=0.
	due=START
	open=0.
	cart.ropes.clear()
func tool_status(_g)->String:
	if _g.challenge:return "Header shut for repairs"
	return "West bend flooded · %.1f s"%open if open>0. else "West bend floods in %.1f s"%due

# The pipes and the free-ground survey use the same centre lines.
const SUPPLY:=[
	[Vector2(13.24,-12.12),Vector2(11.49,-12.12)],
	[Vector2(9.4,-11.71),Vector2(6.74,-11.37),Vector2(5.43,-7.61),
		Vector2(4.61,-3.23),Vector2(2.86,1.18),Vector2(-3.61,1.67),NOZZLE],
	[Vector2(14.18,-12.2),Vector2(23.48,-12.26),Vector2(24.94,-11.45)],
	[Vector2(24.94,-6.94),Vector2(25.37,-.32),Vector2(24.58,5.16)],
	[Vector2(24.32,8.16),Vector2(24.31,9.74),Vector2(23.37,9.92)]]
const SINKS:=[Vector2(24.94,-11.45),Vector2(24.94,-6.94)]
const ACCESS:=[
	[Vector2(-19.12,2.03),Vector2(-21.03,2.3),Vector2(-23.7,2.21),Vector2(-23.66,4.28)],
	[Vector2(17.08,6.96),Vector2(17.56,8.47),Vector2(18.01,10.92),Vector2(19.75,11.89),Vector2(21.4,11.34)],
	[Vector2(13.7,-7.06),Vector2(11.91,-8.42),Vector2(10.38,-10.15),Vector2(10.38,-11.48)]]
func build_reason(_map,p:Vector2)->String:
	for line in SUPPLY:
		for j in range(1,line.size()):
			if p.distance_squared_to(Geometry2D.get_closest_point_to_segment(p,line[j-1],line[j]))<1.21:return "Water main"
	for line in ACCESS:
		for j in range(1,line.size()):
			if p.distance_squared_to(Geometry2D.get_closest_point_to_segment(p,line[j-1],line[j]))<2.56:return "Service drive"
	if p.x>=20. and absf(p.y-6.58)<2.48:return "Cistern loading bay"
	if p.distance_squared_to(FLOW)<RADIUS*RADIUS:return "Wash outlet"
	return ""
