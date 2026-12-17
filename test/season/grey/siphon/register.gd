extends RefCounted
## A freight road descends the western scar. The inspection shelf cannot
## carry anything heavier than a rider. Both roads feed the same cistern.
const Game=preload("res://src/game.gd")
const Header=preload("res://src/regional/siphon/header.gd")
const Duty=preload("res://src/regional/siphon/orders.gd")
const Tickets=preload("res://src/regional/siphon/tickets.gd")
const BRAKE:=[
	Vector2(-31.,-10.4),Vector2(-25.,-10.25),Vector2(-20.1,-10.06),
	Vector2(-15.,-9.65),Vector2(-10.1,-8.9),Vector2(-6.24,-8.29),
	Vector2(-3.56,-7.5),Vector2(-2.09,-6.21),Vector2(-1.92,-4.5),
	Vector2(-3.25,-3.01),Vector2(-5.62,-2.32),Vector2(-9.67,-1.71),
	Vector2(-14.29,-1.),Vector2(-17.28,-.47),Vector2(-18.61,.24),
	Vector2(-19.32,1.82),Vector2(-18.91,3.64),Vector2(-17.41,5.1),
	Vector2(-14.57,6.92),Vector2(-11.92,7.95),Vector2(-8.37,8.26),
	Vector2(-4.47,8.11),Vector2(.27,7.76),Vector2(4.57,7.44),
	Vector2(8.8,7.15)]
const FLUME:=[
	Vector2(30.5,-9.16),Vector2(25.,-9.24),Vector2(20.72,-9.15),
	Vector2(17.98,-8.93),Vector2(15.3,-8.14),Vector2(12.86,-6.45),
	Vector2(11.24,-4.48),Vector2(10.21,-2.12),Vector2(8.77,.08),
	Vector2(7.68,2.62),Vector2(7.35,4.94),Vector2(7.75,6.39),Vector2(8.8,7.15)]
const DELIVERY:=[Vector2(8.8,7.15),Vector2(11.7,7.08),Vector2(14.72,7.12),Vector2(17.1,6.94),Vector2(19.51,6.63)]
const WING:=[Vector2(-29.,-12.73),Vector2(-15.31,-9.36),Vector2(-5.87,-6.38),Vector2(2.25,1.16),Vector2(12.45,4.58),Vector2(20.9,3.54)]
const LATE:=[Vector2(-29.,-12.73),Vector2(-17.52,-9.1),Vector2(-11.61,-2.55),Vector2(-3.93,5.34),Vector2(11.28,6.36),Vector2(20.9,3.54)]
const SITES:=[
	Vector2(10.41,2.99), Vector2(-10.82,-5.24),Vector2(-15.33,-4.36),
	Vector2(3.21,4.41),Vector2(-5.91,4.64),Vector2(6.12,10.24),
	Vector2(13.29,9.85),Vector2(-16.35,2.18),Vector2(-7.46,-5.27),
	Vector2(10.87,.48),Vector2(15.91,4.02),Vector2(14.38,-3.68),
	Vector2(2.22,10.4),Vector2(-12.42,4.41),Vector2(-2.68,4.37)]
const WORKS:=[
	["header",Vector2(13.24,-12.09),Vector2(1.13,1.06),0.],
	["pressure",Vector2(10.43,-11.48),Vector2(1.08,.91),.03],
	["keeper",Vector2(-23.64,4.57),Vector2(1.48,.96),-.03],
	["cistern",Vector2(24.46,6.6),Vector2(1.94,1.86),0.],
	["pump",Vector2(21.44,10.47),Vector2(2.32,.92),-.04],
	["drain",Header.NOZZLE,Vector2(.47,.48),0.],
	["abutment",Vector2(2.52,-4.68),Vector2(1.44,4.39),.15],
	["cut",Vector2(-22.51,-4.17),Vector2(2.65,1.38),.17],
	["flume",Vector2(20.16,-1.77),Vector2(4.63,2.17),.21]]
class Shift extends Game:
	func _wet(vehicle:Dictionary)->bool:
		return super._wet(vehicle) or rules.in_wash(self,vehicle)

static func make(difficulty:=1)->Game:
	var g=Shift.new(0,difficulty,0,definition())
	g.scrap=247
	g.loadout=Duty.ROSTER.duplicate()
	g.dry_orders=true
	# The collector stops in the return guns' arc before the merge.
	g.convoy.X.toll_line=g.map.distances[21*g.map.STEP]
	return g

static func definition()->Dictionary:
	var roster:=Game.CONVOY.duplicate(true)
	roster.z=preload("res://src/dry_freight.gd").BREAKER.duplicate()
	roster.o=preload("res://src/dry_freight.gd").CHIEF.duplicate()
	roster.t={"type":"chain","name":"Chain tractor","hp":144,"speed":2.84,"length":Header.Cart.OPEN,
		"reward":7,"damage":5,"carts":2,"hint":"A Line gang cuts off the tractor’s water carts."}
	roster.X.merge({"hp":505,"name":"Toll collector","damage":6,"ram_seconds":3.4},true)
	return {"id":"siphon","title":"The long siphon","rules":Header,
		"traffic":preload("res://src/rules/junction.gd"),"backdrop":"res://src/regional/siphon/scenery.gd",
		"start":SITES[0],"sites":SITES,"road":BRAKE,"lower":FLUME,"out":DELIVERY,
		"depot":DELIVERY.back(),"shoulder":.98,"shoulder_run":4,"sky":WING,"ridge":LATE,
		"high_from":15,"scenery":WORKS,"blocks":[0,1,2,3,4,6,7,8],"rocks":[],
		"outside":"Outside the cut","bounds":Rect2(-25.,-11.1,50.,22.5),"clearance":1.96,
		"reservoir":Vector2.ZERO,"basin":Vector2.ZERO,"convoy":roster,"waves":Tickets.watch(),
		"equipment":{"relief":82,"relief_end":93,"free_ground":true},"palette":{},
		"star_water":12,"goal":1,"objective":"DEFEND THE CISTERN"}
