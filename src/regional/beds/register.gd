extends RefCounted
## Silt and sand wagons follow the two service walls before turning in
## to a common bridge. The wash house stands across the channel.
const Game=preload("res://src/game.gd")
const Wash=preload("res://src/regional/beds/wash.gd")
const Schedule=preload("res://src/regional/beds/dispatch.gd")
const SILT:=[
	Vector2(-26.7,-7.06),Vector2(-22.36,-7.14),Vector2(-18.4,-7.76),Vector2(-15.3,-8.85),
	Vector2(-11.23,-9.14),Vector2(-6.1,-8.78),Vector2(-2.44,-8.93),Vector2(1.33,-9.37),
	Vector2(4.55,-9.04),Vector2(6.65,-8.16),Vector2(8.41,-6.45),Vector2(9.66,-4.22),
	Vector2(10.9,-1.93),Vector2(12.43,.04)]
const SAND:=[
	Vector2(-26.7,9.57),Vector2(-23.79,8.64),Vector2(-20.52,8.05),Vector2(-17.47,8.41),
	Vector2(-13.75,9.02),Vector2(-8.18,9.33),Vector2(-3.11,9.44),Vector2(.44,9.04),
	Vector2(3.54,8.27),Vector2(6.34,6.73),Vector2(8.61,4.63),Vector2(10.38,2.2),
	Vector2(12.43,.04)]
const BRIDGE:=[Vector2(12.43,.04),Vector2(14.23,.04),Vector2(17.7,.04),Vector2(19.75,.04)]
const SITES:=[
	Vector2(-9.2,-6.18),Vector2(-4.1,6.02),Vector2(7.08,-.4),
	Vector2(3.03,5.27),Vector2(3.81,-6.31),Vector2(-1.22,6.07),Vector2(-2.73,-6.07),
	Vector2(7.19,1.83),Vector2(6.82,-3.3),Vector2(-6.91,6.07),Vector2(-11.52,-6.03),
	Vector2(-15.12,5.98),Vector2(-14.86,-6.08),Vector2(4.67,-2.8),
	Vector2(.64,-6.21),Vector2(4.88,1.12)]
const WORKS:=[
	["tank",Vector2(23.362,.04),Vector2(2.11,2.11),0.],
	["wash",Vector2(18.31,-9.08),Vector2(2.64,1.63),0.],
	["plant",Vector2(20.42,6.73),Vector2(2.21,1.45),0.],
	["inlet",Vector2(-22.68,1.05),Vector2(2.2,1.46),0.]]
static func make(difficulty:=1)->Game:
	var g:=Game.new(0,difficulty,0,definition())
	g.scrap=342
	g.reserve_id="water"
	return g

static func definition()->Dictionary:
	var roster:=Game.CONVOY.duplicate(true)
	roster.erase("X")
	roster.j={"type":"boss","machine":"jack","name":"Rail jack","hp":442,"speed":2.2,"length":2.6,
		"reward":14,"damage":6,"hint":"Lifts a loose wreck for armour. Take it before the lift."}
	roster.d={"type":"flatbed","name":"Recovery flatbed","claims_load":true,"hp":107,"speed":3.15,
		"length":2.18,"reward":2,"damage":2,"working":false,"repair":0.,
		"hint":"Claims a wreck for 2.5 seconds. Stop the flatbed to save it."}
	var wing:=[Vector2(-27.,-5.21),Vector2(-9.9,-5.52),Vector2(-2.15,-3.34),Vector2(5.22,-.18),BRIDGE.back()]
	return {"id":"beds","title":"Filter beds","rules":Wash,"traffic":preload("res://src/rules/junction.gd"),
		"backdrop":"res://src/regional/beds/scenery.gd","start":SITES[0],"sites":SITES,"depot":BRIDGE.back(),
		"road":SILT,"lower":SAND,"out":BRIDGE,"shoulder":.98,"shoulder_run":3,"sky":wing,"ridge":wing,
		"high_from":1,"scenery":WORKS,"blocks":range(WORKS.size()),"rocks":[],"reservoir":Vector2.ZERO,
		"basin":Vector2.ZERO,"bounds":Rect2(-25.,-11.91,50.,23.82),"clearance":2.14,"waves":Schedule.rows(),
		"convoy":roster,"equipment":{"relief":90,"free_ground":true},"palette":{},"star_water":12,
		"goal":2,"objective":"GUARD THE CLEAN TANK"}
