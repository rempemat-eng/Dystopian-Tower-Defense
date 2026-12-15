extends RefCounted
## Main 06 / Canal duty. Both approaches end on a steel transfer table.
## All distances, route length and the moving stretch are compiled together.
const Game:=preload("res://src/game.gd")
const Route:=preload("res://test/frontier/canal/traffic.gd")
const APPROACH:=[
	Vector2(-30.,6.84),Vector2(-25.33,6.82),Vector2(-21.17,6.51),
	Vector2(-18.64,5.24),Vector2(-17.24,2.42),Vector2(-17.16,-.61),
	Vector2(-16.22,-3.13),Vector2(-13.43,-4.647),Vector2(-10.39,-4.96),
	Vector2(-7.88,-5.),Vector2(-5.36,-5.),Vector2(-3.09,-5.)]
const EXIT:=[
	Vector2(3.09,4.21),Vector2(5.72,4.21),Vector2(8.85,4.18),Vector2(12.51,4.591),
	Vector2(15.78,4.09),Vector2(18.,2.16),Vector2(18.6,-.412),
	Vector2(17.43,-3.66),Vector2(17.92,-6.19),Vector2(19.9,-7.941),Vector2(23.94,-8.05)]
const PLOTS:=[
	Vector2(-7.,-2.51),Vector2(-9.45,-7.68),Vector2(-5.18,-7.76),
	Vector2(-13.02,-2.21),Vector2(-14.37,.38),Vector2(-19.67,2.81),
	Vector2(5.79,1.63),Vector2(7.63,6.92),Vector2(11.01,1.85),
	Vector2(15.25,1.26),Vector2(14.72,-3.81),Vector2(21.3,-1.35)]
const SITES:=[
	["lock",Vector2(-7.91,4.58),Vector2(3.5,1.271),0.],
	["winding",Vector2(9.596,-4.677),Vector2(3.63,1.872),0.],
	["pans",Vector2(-23.46,-5.75),Vector2(2.6,2.2),0.],
	["reservoir",Vector2(23.077,-4.34),Vector2(2.087,1.56),0.],
	["capstan",Vector2(-4.625,-1.005),Vector2(.94,1.965),0.],
	["bales",Vector2(17.12,9.96),Vector2(3.16,1.),0.],
	["sheds",Vector2(-14.03,9.75),Vector2(3.36,1.2),0.]]
# Both routes leave the old towpath and return to the tank apron. The
# freight yard stacks and the winding-house tower lie outside both lines.
const SKY:=[APPROACH[0],Vector2(-19.,5.4),Vector2(-6.,-3.7),Vector2(5.4,2.81),Vector2(15.,1.1),Vector2(19.75,-7.9),EXIT[-1]]
const RIDGE:=[APPROACH[0],Vector2(-19.,3.9),Vector2(-12.,-.7),Vector2(.2,2.),Vector2(9.,2.9),Vector2(16.,-.1),Vector2(19.75,-7.9),EXIT[-1]]
const BOOK:=[
	["Towpath toll",.97,1.29,3.36,"rt rr t"],
	["Two brass seals",1.38,1.08,3.2,"tr ht rt"],
	["Empty drums",1.92,1.11,3.12,"rrr th rtt"],
	["Return stroke",2.72,.94,2.86,"htr rrt tth"],
	["The morning draw",3.60,.82,2.84,"trh tt rhrt ht"],
	["Under the wire",4.66,1.08,3.01,"hrk tht rkrr kt"],
	["Casks and cordage",6.03,.83,2.91,"thh rtt rrht"],
	["Swing shift",7.28,.98,3.28,"rhkk hr trkr hrt"],
	["Up the dry bed",8.91,.8,2.9,"rkr tth hrk hht rt"],
	["Lock keeper",8.05,.95,3.18,"htk rr tX ht kkrr"]]

const Tackle=preload("res://test/frontier/canal/rules.gd")
class Pilot extends Game:
	func _position(e:Dictionary)->void:
		super._position(e)
		if e.get("type","")!="kite":return
		# The actual launch and recovery decks clear the road on both
		# banks. The later route banks into the updraft over the dry cut.
		# Lift is carried to the wing, its shadow, tracer, hit and gauge by
		# the standard deck channel. It never advances the flight clock.
		# This route prescribes an absolute elevation. Convert it to a
		# visual offset from the same combat altitude used by every map.
		e.deck_rise=Tackle.DECK-e.height
		if wave>=map.high_from:
			var lift:=smoothstep(-25.,-10.2,e.x)*(1.-smoothstep(-10.2,6.1,e.x))
			e.deck_rise+=3.98*lift

	func site_reason(pos:Vector2,key:String,installed:=false)->String:
		var reason:=super.site_reason(pos,key,installed)
		if reason or key!="gang":return reason
		if rules.working_shore(map,pos,tower_spec(key).range):return ""
		return "Line gang needs the west approach"

static func make(mode:=1)->Game:
	var convoy:Dictionary=Game.CONVOY.duplicate(true)
	convoy.t={"type":"chain","name":"Chain tractor","hp":144,"speed":2.84,"length":preload("res://test/frontier/canal/rules.gd").OPEN,"reward":7,"damage":5,"carts":2}
	convoy.X={"type":"boss","name":"Lock dredger","machine":"dredger","hp":470,"speed":2.18,"length":3.93,"reward":9,"damage":20}
	var waves:=[]
	for row in BOOK:
		waves.append({"name":row[0],"scale":row[1],"spacing":row[2],"gap":row[3],"formation":row[4]})
	var spec:={
		"id":"canal","title":"Ropewalk","rules":preload("res://test/frontier/canal/rules.gd"),
		"traffic":Route,"backdrop":"res://test/frontier/canal/scenery.gd",
		"start":PLOTS[0],"sites":PLOTS,"road":APPROACH,"depot":EXIT.back(),"out":EXIT,
		"sky":SKY,"ridge":RIDGE,"soft":[],"grates":[7*18,11*18+4+3*18],
		"shoulder":.98,"shoulder_run":6,"high_from":9,"bounds":Rect2(-25.4,-10.66,50.8,21.32),
		"clearance":2.09,"scenery":SITES,"blocks":[0,1,2,3,5,6],"rocks":[],"reservoir":Vector2.ZERO,"basin":Vector2.ZERO,
		"waves":waves,"convoy":convoy,"equipment":{"relief":76,"relief_end":82,"drought_line":12.6},
		"star_water":12,"goal":23,"objective":"LIFT 23 CARTS",
		"palette":{"sand":Color("9f704d"),"salt":Color("e8c184"),"edge":Color("624036")}}
	var shift:=Pilot.new(0,mode,0,spec)
	# The ordinary road compresses each pair of short samples for hit
	# testing. Here the turn off the 9.21 m table must remain two spans.
	var i:int=shift.map.traffic.opening+2
	var road:=shift.map.road
	shift.map.spans[i/2]=[road[i],road[i+1]]
	shift.map.spans.append([road[i+1],road[i+2]])
	return shift
