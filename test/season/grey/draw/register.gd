extends RefCounted
const Game=preload("res://src/game.gd")
const Schedule=preload("res://src/regional/draw/dispatch.gd")
const Dry=preload("res://src/dry_freight.gd")
## The market ramp climbs around the broken arcade and turns to the west
## loading bay. Freight from the railhead must circle the ambulance court.
const MARKET:=[
	Vector2(-30.,6.4),Vector2(-24.,6.3),Vector2(-22.,6.18),Vector2(-20.44,5.4),
	Vector2(-17.82,2.1),Vector2(-16.5,1.09),Vector2(-14.12,.92),Vector2(-12.53,.73),
	Vector2(-11.22,-.36),Vector2(-10.86,-2.),Vector2(-10.92,-5.05),Vector2(-10.3,-6.94),
	Vector2(-8.8,-7.62),Vector2(-6.12,-7.66),Vector2(-4.1,-7.29),Vector2(-2.43,-5.77),
	Vector2(-1.64,-3.95),Vector2(-1.4,-2.21),Vector2(-.61,-1.25),Vector2(.78,-1.14)]
const FREIGHT:=[
	Vector2(21.91,-17.),Vector2(21.77,-10.),Vector2(21.65,-6.15),
	Vector2(20.73,-4.26),Vector2(18.95,-3.7),Vector2(14.91,-3.66),Vector2(12.97,-3.17),
	Vector2(11.34,-1.38),Vector2(10.96,.44),Vector2(10.9,3.42),Vector2(10.58,5.57),
	Vector2(9.57,7.02),Vector2(7.97,7.89),Vector2(5.69,7.94),Vector2(4.19,7.26),
	Vector2(3.48,5.53),Vector2(3.35,2.53)]
# The numbers index legal reference placements. All clear ground is open.
const SITES:=[
	Vector2(-7.4,-4.71),Vector2(7.1,4.74),Vector2(-8.55,-1.58),
	Vector2(14.,-.18),Vector2(-4.28,-4.08),Vector2(6.13,1.68),Vector2(-13.82,-1.5),
	Vector2(9.53,-4.07),Vector2(-12.61,3.52),Vector2(8.81,3.05),
	Vector2(-3.53,-1.48),Vector2(13.98,4.8),Vector2(-6.45,-10.17),
	Vector2(19.43,-7.01),Vector2(-14.,-5.22),Vector2(6.61,10.32)]
const BLOCKS:=[
	["clinic",Vector2(2.90,-.78),Vector2(1.87,2.58),0.],
	["arcade",Vector2(-6.22,.27),Vector2(1.24,2.09),0.],
	["court",Vector2(-20.1,-7.43),Vector2(2.61,2.44),0.],
	["freight",Vector2(12.49,-9.38),Vector2(2.01,1.87),0.],
	["shed",Vector2(17.,-10.03),Vector2(1.17,1.51),0.],
	["store",Vector2(-17.54,10.12),Vector2(5.42,1.44),0.],
	["ward",Vector2(19.52,8.79),Vector2(3.26,2.14),0.],
	["garage",Vector2(20.86,1.37),Vector2(3.38,1.52),0.],
	["stalls",Vector2(-24.83,-7.12),Vector2(1.1,3.18),0.],
	["stalls",Vector2(-18.11,-2.73),Vector2(1.97,.85),0.],
	["arches",Vector2(-2.58,9.1),Vector2(3.7,1.44),0.],
	["rail",Vector2(8.15,-9.8),Vector2(1.74,2.58),0.]]
class Clinic extends Game:
	# The handbrake arrests the wheels only. Being parked must not make
	# the truck an immovable piece of equipment when the ball strikes.
	func _drive(e:Dictionary)->float:
		if e.get("parking",false):
			e.erase("brake_owner")
			return 0.
		return super._drive(e)
	func _valid_side(t:Dictionary,e:Dictionary)->bool:
		return super._valid_side(t,e) and rules.can_target(self,t,e)
	func _hit(t:Dictionary,e:Dictionary,power:int,show:=true,source:={},extra:="",radius:=-1.,fired:={})->void:
		if e.get("nets",0)>0 and power>0 and e.hp>0:
			if show:_trace(t,e,source,extra,t.radius if radius<0. else radius)
			e.nets-=1
			e["net_%d"%e.nets]=e.age
			events.append({"kind":"plate","height":e.height,"x":e.x,"z":e.z})
			return
		super._hit(t,e,power,show,source,extra,radius,fired)

static func make(difficulty:=1)->Game:
	var g:=Clinic.new(0,difficulty,0,definition())
	g.scrap=198
	g.reserve_id="medicine"
	g.dry_orders=true
	return g

static func definition()->Dictionary:
	var roster:=Game.CONVOY.duplicate(true)
	roster.erase("X")
	roster.z=Dry.BREAKER.duplicate()
	roster.o=Dry.CHIEF.duplicate()
	roster.q={"type":"shutter","name":"Shutter lorry","hp":154,"speed":2.82,"length":2.25,
		"reward":4,"damage":3,"screen":0.,"parked":false,"parking":false,
		"hint":"Screens one ramp for 4.5 seconds. Move the lorry or shoot over it."}
	roster.w={"type":"boss","machine":"ward","name":"Ward breaker","hp":395,"speed":2.12,"length":3.65,
		"reward":15,"damage":6,"nets":2,"hint":"Two catch nets stop a hit each. Open with a fast gun."}
	var air:=[MARKET.front(),Vector2(-19.,1.),Vector2(-10.,-4.81),Vector2(-2.99,-3.84),MARKET.back()]
	return {"id":"draw","title":"First draw","rules":preload("res://src/regional/draw/screen.gd"),
		"traffic":preload("res://src/regional/draw/lanes.gd"),"backdrop":"res://src/regional/draw/scenery.gd",
		"start":SITES.front(),"sites":SITES,"depot":MARKET.back(),"road":MARKET,"lower":FREIGHT,
		"shoulder":1.03,"shoulder_run":3,"sky":air,"ridge":air,"high_from":1,"scenery":BLOCKS,
		"blocks":[0,1,2,3,4,5,6,7,8,9,10],"rocks":[],"reservoir":Vector2.ZERO,"basin":Vector2.ZERO,
		"bounds":Rect2(-25.,-11.35,50.,22.64),"clearance":1.98,"waves":Schedule.rows(),"convoy":roster,
		"equipment":{"relief":90,"relief_end":95},"palette":{},"star_water":12,"goal":2,"objective":"GUARD BOTH DOORS"}
