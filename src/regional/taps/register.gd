extends RefCounted
const Game=preload("res://src/game.gd")
const Schedule=preload("res://src/regional/taps/dispatch.gd")
const Dry=preload("res://src/dry_freight.gd")
# The west freight cut feeds the public baths. Traffic from the east
# follows the market sheds and then drops south along the tap square.
const BATH:=[
	Vector2(-20.65,-16.4),Vector2(-20.51,-10.63),Vector2(-20.34,-7.31),
	Vector2(-19.46,-4.62),Vector2(-17.37,-2.42),Vector2(-14.71,-1.24),
	Vector2(-11.86,-.33),Vector2(-9.87,1.32),Vector2(-8.89,3.85),
	Vector2(-8.23,6.38),Vector2(-7.07,7.91),Vector2(-5.23,8.61),Vector2(-3.1,8.72)]
const MARKET:=[
	Vector2(29.54,-8.02),Vector2(24.48,-8.14),Vector2(21.41,-7.64),Vector2(17.28,-5.82),
	Vector2(14.97,-5.45),Vector2(12.92,-5.28),Vector2(11.34,-4.36),Vector2(9.45,-1.72),
	Vector2(8.43,.77),Vector2(8.07,3.64),Vector2(7.59,5.79),Vector2(6.27,7.6),
	Vector2(4.74,8.42),Vector2(3.1,8.67)]
const SITES:=[
	Vector2(-16.33,-5.33),Vector2(16.50,-2.31),
	Vector2(-11.98,2.76),Vector2(11.66,.83),
	Vector2(-7.21,-1.22),Vector2(6.17,-3.65),
	Vector2(-5.89,4.04),Vector2(5.05,2.99),
	Vector2(-17.23,1.32),Vector2(11.77,-8.431),
	Vector2(-11.89,5.57),Vector2(11.53,5.82),
	Vector2(-14.17,-4.57),Vector2(19.15,-3.21),
	Vector2(-18.05,-8.68),Vector2(21.35,-4.4),
	Vector2(-4.13,5.27),Vector2(3.69,5.2)]
const BLOCKS:=[
	["gravity",Vector2(.04,1.78),Vector2(2.41,2.43),0.],
	["bath",Vector2(-22.45,5.69),Vector2(3.52,1.87),0.],
	["market",Vector2(18.79,4.61),Vector2(4.66,2.7),0.],
	["dwellings",Vector2(-11.34,-8.64),Vector2(2.82,1.79),0.],
	["dwellings",Vector2(-16.77,10.05),Vector2(3.64,1.11),0.],
	["cistern",Vector2(6.55,-8.92),Vector2(2.47,1.47),0.],
	["dwellings",Vector2(16.75,9.85),Vector2(2.72,1.21),0.],
	["dwellings",Vector2(-23.99,-6.21),Vector2(.91,2.18),0.],
	["dwellings",Vector2(22.93,-1.49),Vector2(1.36,1.51),0.],
	["conduit",Vector2(.04,-6.),Vector2(.73,5.81),0.],
	["wash",Vector2(-4.207,-9.39),Vector2(2.074,1.825),0.],
	["loft",Vector2(15.73,-9.851),Vector2(2.832,1.562),0.],
	["ovens",Vector2(-23.639,1.329),Vector2(1.1,2.26),0.],
	["tap",Vector2(-1.62,6.839),Vector2(.654,.547),0.],
	["tap",Vector2(1.62,6.839),Vector2(.654,.547),0.],
	["valve",Vector2(.04,5.64),Vector2(.49,1.54),0.],
	["forecourt",Vector2(0.,8.713),Vector2(3.18,1.24),0.],
	["queue",Vector2(0.,10.923),Vector2(3.242,.775),0.]]
class Town extends Game:
	# Both marked groups are in the visible manifest from dispatch.
	# A broken coupling may advance a release, never create extra cabs.
	# Seat hoses at the stop line, not a frame's travel past it. Release
	# only after the coupling has folded back in for the turn.
	func _advance_vehicle(e:Dictionary,next:float):
		if e.type=="manifold" and (e.get("working",false) or not e.get("spend",false)):
			next=minf(next,map.distances.back()-rules.BERTH)
		super._advance_vehicle(e,next)

	func _spawn()->void:
		var d:=dispatch()
		if d.has("escorts") and rules.waiting(self,d):return
		super._spawn()

static func make(difficulty:=1)->Game:
	var g:=Town.new(0,difficulty,0,definition())
	g.scrap=335
	g.reserve_id="water"
	g.dry_orders=true
	return g

static func definition()->Dictionary:
	var fleet:=Game.CONVOY.duplicate(true)
	fleet.erase("X")
	fleet.z=Dry.BREAKER.duplicate()
	fleet.o=Dry.CHIEF.duplicate()
	fleet.d=Dry.DRAW.duplicate()
	fleet.v={"type":"service","name":"Patch balloon","windborne":true,"lee":-16.4,"hp":57,"speed":2.96,"length":1.84,"reward":3,"damage":2}
	fleet.m={"type":"manifold","name":"Manifold truck","hp":141,"speed":2.81,"length":2.95,"link":0.,"reward":5,"damage":3,
		"hint":"Close its hose with a Tow hook or the next raid takes one extra water."}
	fleet.w={"type":"boss","machine":"mainhead","name":"Head of line","stage":0,"hp":461,"speed":1.82,"length":8.66,"armor":3,"reward":21,"damage":6,
		"hint":"Cut the tank and pump loose, then break the exposed intake."}
	var sky:=[BATH.front(),Vector2(-16.41,-5.37),Vector2(-11.37,1.13),Vector2(-6.19,6.32),BATH.back()]
	return {"id":"taps","title":"Tap street","rules":preload("res://src/regional/taps/taps.gd"),
		"traffic":preload("res://src/regional/taps/lanes.gd"),"backdrop":"res://src/regional/taps/scenery.gd",
		"start":SITES.front(),"sites":SITES,"depot":BATH.back(),"road":BATH,"lower":MARKET,
		"shoulder":1.04,"shoulder_run":3,"sky":sky,"ridge":sky,"high_from":1,
		"scenery":BLOCKS,"blocks":range(BLOCKS.size()-3),"rocks":[],"reservoir":Vector2.ZERO,"basin":Vector2.ZERO,
		"bounds":Rect2(-25.,-11.78,50.,23.7),"clearance":1.98,"waves":Schedule.rows(),"convoy":fleet,
		"equipment":{"relief":90,"entry_scan":9.},"palette":{},"star_water":12,"goal":2,"objective":"GUARD BOTH TAPS"}
