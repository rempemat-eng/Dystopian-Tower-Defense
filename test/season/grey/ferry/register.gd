extends RefCounted
const Game=preload("res://src/game.gd")
const Schedule=preload("res://src/regional/ferry/dispatch.gd")
const Works=preload("res://src/regional/ferry/slips.gd")
const Rigs=preload("res://src/regional/relief/duty.gd")
## The outer jetty is a straighter crossing. The old quay takes a dogleg
## around the launch ways. The oil tanks share a feed line, never a lane.
const OUTER:=[
	Vector2(-16.5,-7.42),Vector2(-13.62,-7.42),Vector2(-9.19,-7.43),Vector2(-7.38,-7.17),
	Vector2(-4.74,-6.14),Vector2(-.78,-4.32),Vector2(1.46,-3.73),Vector2(3.48,-3.64),
	Vector2(10.61,-3.75),Vector2(16.43,-3.71)]
const INNER:=[
	Vector2(-20.89,8.3),Vector2(-16.22,8.31),Vector2(-14.55,8.19),Vector2(-11.36,7.34),
	Vector2(-6.16,6.34),Vector2(-4.24,6.13),Vector2(.67,6.3),Vector2(3.05,6.05),
	Vector2(6.63,5.08),Vector2(10.48,4.14),Vector2(13.64,3.8),Vector2(16.43,3.75)]
const SITES:=[
	Vector2(3.7,-1.48),Vector2(3.3,3.47),Vector2(8.52,.27),Vector2(-5.13,-8.56),
	Vector2(-5.62,3.76),Vector2(1.28,-6.24),Vector2(6.15,7.61),Vector2(10.69,-6.11),
	Vector2(10.92,6.71),Vector2(11.35,-.49),Vector2(13.8,1.45),Vector2(-.67,-6.98),
	Vector2(-3.19,3.58),Vector2(-2.11,8.75),Vector2(-2.35,-9.11)]
const BLOCKS:=[
	["tank",Vector2(20.63,-3.71),Vector2(2.02,2.02),0.],
	["tank",Vector2(20.63,3.79),Vector2(2.02,2.02),0.],
	["rack",Vector2(18.25,.12),Vector2(.94,5.04),0.],
	["box",Vector2(-7.43,-10.57),Vector2(1.91,.69),0.],
	["box",Vector2(2.88,9.91),Vector2(1.92,.71),0.],
	["shed",Vector2(14.87,-8.99),Vector2(2.04,1.26),0.],
	["shed",Vector2(14.75,8.87),Vector2(2.63,1.39),0.]]
static func make(difficulty:=1)->Game:
	var g:=Game.new(0,difficulty,0,definition())
	g.scrap=354
	g.reserve_id="fuel"
	return g

static func definition()->Dictionary:
	var roster:=Game.CONVOY.duplicate(true)
	roster.erase("X")
	roster.v=Rigs.NEW.capstan.duplicate()
	roster.l={"type":"chain","machine":"lineboat","name":"Line boat","hp":153,"speed":2.82,
		"length":3.81,"carts":1,"reward":4,"damage":4,"hint":"Stop the Line boat and its cart before they take 4 diesel."}
	roster.w={"type":"boss","machine":"ballast","name":"Ballast king","hp":604,"speed":2.05,
		"length":3.22,"reward":13,"damage":2,"hint":"Each landing gets a cart. Guard both delivery roads."}
	roster.d={"type":"ferry_cart","name":"Ballast cart","hp":179,"speed":2.64,"length":1.39,
		"reward":2,"damage":2,"hint":"One cart takes two diesel. Break it in the open."}
	var air:=[Vector2(-21.5,-9.56),Vector2(-7.8,-4.94),Vector2(-1.12,-3.51),Vector2(1.11,-3.32),OUTER.back()]
	return {"id":"ferry","title":"Chain ferry","rules":Works,"traffic":preload("res://src/regional/ferry/lanes.gd"),
		"backdrop":"res://src/regional/ferry/scenery.gd","start":SITES.front(),"sites":SITES,
		"depot":OUTER.back(),"road":OUTER,"lower":INNER,"shoulder":1.0,"shoulder_run":3,"sky":air,"ridge":air,
		"high_from":1,"scenery":BLOCKS,"blocks":range(BLOCKS.size()),"rocks":[],"reservoir":Vector2.ZERO,
		"basin":Vector2.ZERO,"bounds":Rect2(-25.,-11.94,50.,24.),"clearance":1.98,"waves":Schedule.rows(),
		"convoy":roster,"equipment":{"relief":90},"palette":{},"star_water":12,"goal":2,"objective":"GUARD BOTH HOSES"}
