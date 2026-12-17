extends RefCounted
const Game=preload("res://src/game.gd")
const Mill=preload("res://src/regional/mill/register.gd")
const Duty=preload("res://src/regional/return/duty.gd")
const Schedule=preload("res://src/regional/zero/dispatch.gd")
const FORK:=Vector2(7.26,.0)
# The old bore road passes between the rock shelves. The shorter ramp
# follows the engine house wall. Camp traffic skirts the tool stores.
const BORE:=[
	Vector2(-28.7,-3.84),Vector2(-20.71,-3.6),Vector2(-16.3,-3.36),
	Vector2(-12.95,-2.78),Vector2(-7.68,-1.44),Vector2(-5.8,-1.18),
	Vector2(-1.35,-1.13),Vector2(1.19,-1.0),Vector2(4.19,-.43),FORK]
const QUARRY:=[
	Vector2(-2.09,-15.6),Vector2(-1.64,-11.6),Vector2(-1.28,-8.87),Vector2(-.74,-7.76),
	Vector2(.71,-6.63),Vector2(3.58,-4.85),Vector2(4.85,-3.56),FORK]
const CAMP:=[
	Vector2(-28.27,7.96),Vector2(-22.45,7.26),Vector2(-20.63,7.42),
	Vector2(-17.86,8.96),Vector2(-15.95,9.34),Vector2(-12.32,9.16),
	Vector2(-9.81,8.55),Vector2(-6.93,6.68),Vector2(-4.93,5.92),
	Vector2(.82,5.21),Vector2(3.36,4.37),Vector2(4.93,3.12),FORK]
const DELIVERY:=[FORK,Vector2(9.98,-.33),Vector2(13.22,-1.21),Vector2(15.06,-1.48),Vector2(18.96,-1.36)]
const SITES:=[
	Vector2(2.20,-3.10),Vector2(3.11,1.55),Vector2(8.52,2.52),
	Vector2(-7.85,1.11),Vector2(7.94,-3.24),Vector2(11.67,1.85),
	Vector2(-2.82,2.89),Vector2(-3.8,-3.64),Vector2(-5.46,8.58),
	Vector2(11.29,-3.71),Vector2(15.05,1.02),Vector2(-1.35,7.91),
	Vector2(-3.67,-8.41),Vector2(14.87,-4.11),Vector2(17.51,1.12),Vector2(-10.39,-5.38)]
const BLOCKS:=[
	["spring",Vector2(21.79,-1.35),Vector2(2.77,2.35),0.],
	["engine",Vector2(6.26,-8.14),Vector2(1.97,1.93),0.],
	["boiler",Vector2(10.36,-8.71),Vector2(1.27,1.17),0.],
	["workshop",Vector2(-6.81,-7.44),Vector2(1.84,1.21),0.],
	["stores",Vector2(-12.91,2.83),Vector2(2.24,1.07),0.],
	["tools",Vector2(-9.18,4.17),Vector2(1.13,.73),0.],
	["tower",Vector2(9.38,-3.14),Vector2(.24,.24),0.],
	["head",Vector2(19.52,-6.08),Vector2(.69,.81),0.],
	["wash",Vector2(9.22,8.82),Vector2(4.31,1.41),0.]]
class Spring extends Game:
	func concealed(e:Dictionary)->bool:
		# Seeing the tarpaulin never confers the Night watch damage bonus.
		return not e.get("lit",false) and super.concealed(e)

static func make(difficulty:=1)->Game:
	var g:=Spring.new(0,difficulty,0,definition())
	g.scrap=376
	g.reserve_id="water"
	return g

static func definition()->Dictionary:
	var roster:=Game.CONVOY.duplicate(true)
	roster.erase("X")
	var returning:Dictionary=Mill.definition().convoy
	for key in ["d","f","v"]:roster[key]=returning[key]
	roster.f.damage=6
	roster.v.erase("lee")
	roster.l=Duty.CARRIER.duplicate()
	var sky:=[BORE.front(),Vector2(-14.,-3.64),Vector2(4.,.98),DELIVERY.back()]
	return {"id":"zero","title":"Kilometre zero","rules":preload("res://src/regional/zero/lamp.gd"),
		"traffic":preload("res://src/regional/zero/lanes.gd"),"backdrop":"res://src/regional/zero/scenery.gd",
		"start":SITES.front(),"sites":SITES,"depot":DELIVERY.back(),"road":BORE,"lower":QUARRY,"camp":CAMP,"out":DELIVERY,
		"shoulder":1.0,"shoulder_run":3,"sky":sky,"ridge":sky,"high_from":1,"scenery":BLOCKS,
		"blocks":[0,1,2,3,4,5],"rocks":[],"reservoir":Vector2(20.76,-11.),"basin":Vector2(5.65,2.72),
		"bounds":Rect2(-25.,-11.54,50.,23.08),"clearance":1.98,"waves":Schedule.rows(),"convoy":roster,
		"equipment":{"relief":90},"palette":{},"star_water":12,"goal":1,"objective":"GUARD THE SPRING"}
