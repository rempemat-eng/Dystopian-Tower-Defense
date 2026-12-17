extends RefCounted
## Snow gallery. The upper traverses were opened for the first oil lorries.
## The turnouts are wide enough to meet, except during a clearing pass.
const Game=preload("res://src/game.gd")
const ROAD:=[
	Vector2(-28.7,-8.61),Vector2(-23.2,-8.76),Vector2(-16.7,-9.28),
	Vector2(-10.3,-8.61),Vector2(-3.8,-8.75),Vector2(5.65,-9.35),
	Vector2(11.76,-9.17),Vector2(14.92,-8.45),Vector2(16.58,-6.95),
	Vector2(16.91,-5.27),Vector2(15.69,-3.62),Vector2(13.41,-2.62),
	Vector2(9.6,-2.054),Vector2(6.,-1.46),Vector2(0.,-.47),
	Vector2(-6.,.52),Vector2(-9.9,1.164),Vector2(-14.44,1.972),
	Vector2(-17.68,3.26),Vector2(-18.93,5.48),Vector2(-18.21,7.41),
	Vector2(-15.56,8.94),Vector2(-11.32,9.17),Vector2(-2.9,8.41),
	Vector2(4.7,7.45),Vector2(10.25,7.26),Vector2(15.19,7.93),Vector2(18.23,8.53)]
const SITES:=[
	Vector2(-21.18,-6.25),Vector2(12.55,-6.03),Vector2(-11.65,4.43),
	Vector2(-12.73,-1.18),Vector2(-15.26,5.49),Vector2(8.3,-5.56),
	Vector2(-3.82,5.96),Vector2(-7.44,6.16),Vector2(-9.79,-2.17),
	Vector2(19.54,-5.92),Vector2(-21.42,4.71),Vector2(13.22,10.56),
	Vector2(-13.8,-6.22),Vector2(19.43,-2.14),Vector2(-5.95,-6.19),
	Vector2(1.34,-6.15),Vector2(-13.13,11.28),Vector2(16.47,5.29),
	Vector2(1.66,10.65),Vector2(9.,9.88),Vector2(5.96,4.67)]
const SHOPS:=[
	["gallery",Vector2(-2.,-.14),Vector2(8.48,1.64),.163526],
	["upper",Vector2(21.73,-9.08),Vector2(2.034,1.063),0.],
	["lower",Vector2(-22.92,8.15),Vector2(1.61,1.18),0.],
	["boiler",Vector2(20.26,4.68),Vector2(1.85,1.44),0.],
	["oil",Vector2(21.44,8.94),Vector2(1.86,1.76),0.],
	["ice",Vector2(-17.37,-3.65),Vector2(6.65,1.06),.046],
	["ice",Vector2(10.42,2.56),Vector2(5.56,.95),-.015],
	["ice",Vector2(21.9,.22),Vector2(2.11,1.22),.062]]
static func make(difficulty:=1)->Game:
	var g:=Game.new(0,difficulty,0,definition())
	g.scrap=277
	g.reserve_id="oil"
	return g

static func definition()->Dictionary:
	var roster:=Game.CONVOY.duplicate(true)
	roster.n=preload("res://src/regional/relief/duty.gd").NEW.grit.duplicate()
	roster.v={"type":"flush","name":"Service van","hp":101,"speed":3.47,"length":1.8,"reward":4,"damage":2}
	roster.B={"type":"boiler","name":"Travelling boiler","hp":297,"speed":2.45,"length":2.6,"reward":15,"damage":6}
	roster.q={"type":"clearing","name":"Clearing train","hp":202,"speed":2.82,"length":4.21,
		"reward":7,"damage":4,"banking":0.,"armor":2}
	roster.w={"type":"boss","machine":"cornice","name":"Cornice","hp":696,"speed":2.35,
		"length":3.24,"reward":35,"damage":6,"fences":3}
	var sky:=[ROAD.front(),Vector2(-17.5,-9.37),Vector2(-5.4,-6.23),Vector2(1.3,-3.2),
		Vector2(8.15,1.48),Vector2(15.94,6.26),ROAD.back()]
	return {"id":"gallery","title":"Snow gallery","start":SITES.front(),"sites":SITES,
		"rules":preload("res://src/regional/gallery/snow.gd"),
		"backdrop":"res://src/regional/gallery/scenery.gd",
		"depot":ROAD.back(),"road":ROAD,"shoulder":1.03,"shoulder_run":2,
		"sky":sky,"ridge":sky,"high_from":9,
		"scenery":SHOPS,"blocks":[0,1,2,3,4,5,6,7],"rocks":[],"reservoir":Vector2.ZERO,"basin":Vector2.ZERO,
		"bounds":Rect2(-25.1,-11.45,50.2,22.9),"clearance":2.06,
		"waves":preload("res://src/regional/gallery/schedule.gd").manifest(),"convoy":roster,
		"equipment":{"relief":98,"relief_end":112},"palette":{},
		"star_water":12,"goal":4,"objective":"GUARD THE BOILER HOUSE"}
