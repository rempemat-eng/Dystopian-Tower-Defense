extends RefCounted
const PLAY_FOCUS := Vector2(-3.,-1.11)
# The board compresses long stretches between work fronts. The straight
# return carries a civil chainage for the approach transitions and deck.
const ROAD=[
 Vector2(-33,-7),Vector2(-25.1,-7),Vector2(-18.2,-7.2),Vector2(-12.2,-9.45),
 Vector2(-2.5,-10.3),Vector2(5.25,-7.45),Vector2(7.25,-4),Vector2(7.25,2.5),
 Vector2(7.25,7),Vector2(2.7,10.55),Vector2(-6.2,10.8), Vector2(-12.45,9.1),
 Vector2(-17.7,8.9),Vector2(-20.2,5.39),Vector2(-19.1,1.9),Vector2(-14.6,.4),
 Vector2(-5.38,.4),Vector2(2.4,.4),Vector2(10.4,.4),Vector2(18.4,.4),
 Vector2(23.3,.4),Vector2(25.6,.4)
]
const POCKETS=[Vector2i(25,59),Vector2i(98,150),Vector2i(208,246)]
const SIDES=[1.,1.,1.]
const SOFT_ZONES=[Vector2i(64,84),Vector2i(164,189),Vector2i(249,267)]
const SPILL_SITES=[44,108,229]
const SCENERY=[
 ["intake",Vector2(-1.34,-4.3),Vector2(1.6,1.91),0.],
 ["hall",Vector2(-7.9,-6.3),Vector2(2.12,1.78),0.],
 ["beacon",Vector2(-24.78,1.52),Vector2(1.5,1.4),0.],
 ["gate",Vector2(15.5,-4),Vector2(1.7,1.28),0.],
 ["depot",Vector2(24.25,-2.72),Vector2(1.7,1.55),0.],
 ["outfall",Vector2(-24.54,10.25),Vector2(2.03,1.86),0.],
 ["manifold",Vector2(-23.39,-2.99),Vector2(2.82,2.48),0.],
 ["screens",Vector2(-13.4,4.58),Vector2(2.77,2.28),0.],
 ["basin",Vector2(-4.95,5.54),Vector2(2.56,2.5),0.],
 ["penstock",Vector2(18.02,-9.43),Vector2(4.11,2.85),0.],
 ["wash",Vector2(23.74,3.4),Vector2(2.06,1.24),0.],
 ["tanks",Vector2(1.81,5.51),Vector2(1.82,2.54),0.],
 ["cradles",Vector2(-22.6,-10.3),Vector2(1.94,.82),0.],
 ["stores",Vector2(22.68,-6.63),Vector2(1.94,.82),0.],
 ["intake_feed",Vector2(-1.34,-7.22),Vector2(1.51,1.01),0.],
 ["screen_main",Vector2(-8.99,5.0),Vector2(1.73,.61),0.],
 ["return_main",Vector2(-1.1,5.53),Vector2(1.52,.178),0.]
]
# Small service tracks are cut into the same concrete as the apron.
# Every track has a convoy access, a gate and a destination. Transport
# clearance is derived directly from these centre lines in tidal.gd.
const TRACKS = [
 [Vector2(-19.55,-7.1),Vector2(-19.55,-3.04),Vector2(-20.73,-3.04)],
 [Vector2(-10.47,-9.87),Vector2(-10.47,-4.18),Vector2(-9.68,-4.18)],
 [Vector2(-4.06,-10.42),Vector2(-4.06,-5.92),Vector2(-2.79,-5.92)],
 [Vector2(4.72,-7.93),Vector2(7.58,-8.79),Vector2(11.48,-8.85),Vector2(13.89,-8.85)],
 [Vector2(-10.32,9.65),Vector2(-10.32,7.28),Vector2(-11.69,7.28),Vector2(-11.69,6.87)],
 [Vector2(-.16,10.82),Vector2(-.16,8.66),Vector2(1.73,8.66),Vector2(1.73,8.01)],
 [Vector2(-18.67,1.44),Vector2(-23.18,1.44)],
 [Vector2(23.43,.4),Vector2(21.11,-1.31),Vector2(21.03,-5.55),Vector2(26.35,-5.55),Vector2(26.35,5.42),Vector2(20.74,5.42),Vector2(21.11,2.11),Vector2(23.43,.4)]
]
# The tidal inlet opens through the southeast breakwater. This same line
# excludes cropped slab tiles, tower pads and shore-side service markers.
const INLET=[Vector2(18.4,14.1),Vector2(18.3,9.72),Vector2(15.04,6.81),
 Vector2(13.25,3.31),Vector2(14.05,2.83),Vector2(17.07,2.83),Vector2(18.7,5.73),
 Vector2(22.7,9.67),Vector2(27.32,9.26)]
const SITES=[
 Vector2(-18,-3.6),Vector2(-15.34,-3.73),Vector2(-12.65,-5.3),
 Vector2(-8.91,6.93),Vector2(-1.175,3.26),Vector2(4.92,5.52),
 Vector2(4.96,-2.21),Vector2(4.9,2.9),Vector2(-17.65,4.9),
 Vector2(11.7,2.96),Vector2(11.88,-3.7),Vector2(-8.95,3.18),
 Vector2(-17.4,3.4),Vector2(2.97,-4.95)
]
const Base=preload("res://src/maps/deadwater.gd")
const DROUGHT_BONUS:=9
const TRAINS=[
 ["First sounding",.73,1.08,4.60,"rrt btrb rbbt bbbrt rbbrr brrbb bbrt"],
 ["Washed cargo",.90,.94,3.82,"hrtt trbb hrtbb rbbrt hbbtr brrbt brrhbt"],
 ["A line astern",1.28,.84,3.32,"hrstb rbtsrt hrbtss bbrtrb rthbsb brbrtr hrtbsr"],
 ["Storm petrels",1.72,.76,3.66,"bktkrt rkbtkr brrhkt brkbkr rhtkbk rbtbrh kbbtkkb"],
 ["Silt trap",2.54,.71,3.35,"crrttb hbscrb rcthbr bcrrbt bbrbbct trbsct rrcbbt bhrbtr"],
 ["Dry shoulder",3.95,.67,3.39,"hbbbrt bbrbbb htrrbkb rbbrbtt bbbrrbs bbrthsb kbbrhbt brbbkbr"],
 ["The lock queue",5.5,.63,3.63,"hhtstrb cbcctrb bkrtkbb rcrtttb bbrhbtb cbbcrbr bhrsbtc rhtrbtr"],
 ["No moorings",7.85,.62,3.76,"bcchtrb trtbsrt kkktrbk ccrtbct rbhtbbt hrtbccr ckbkrrb hrbrtsb"],
 ["Green water",10.1,.59,3.76,"rthstbc brrttbk hbbctrtt bkkbkkt cttrhbb hsrcbtb bcrchrr ccbrtttk"],
 ["The last gate",10.4,.60,3.55,"crhbbtr bkktkkb tcbrsrt crrbbtr ccbhbbt hXtrrtt bkbrtkb ttrksctb ttctbbcbrt"]
]
# Drought keeps the ordinary tanker escort. Two additional Tenders ride
# the Gate tug's wake instead of spreading out among the patrols. They
# still need a real queue and a flooded bank to get around the convoy.
class GateTraffic extends "res://src/rules/traffic.gd":
	func reinforce(train:Dictionary,at:int)->void:
		super.reinforce(train,at)
		if train.has("wake"):
			var station:int=train.formation.find("X")
			if station>=0:train.formation=train.formation.insert(station+1,train.wake)

static func definition()->Dictionary:
	var roster:=Base.CONVOY.duplicate(true)
	roster.X.merge({"hp":588,"machine":"tug","name":"Gate tug","hint":"Opens all gates. Pump one bank or spill early."},true)
	roster.k.hint="Cuts across the inlet. Flies high from wave 8."
	roster.t={"type":"tender","name":"Amphibious tender","hint":"Slips past traffic on a flooded shoulder.","hp":120,"speed":3.62,"length":1.85,"reward":2,"damage":2,"afloat":false,"water_speed":5.25}
	var waves:=[]
	for row in TRAINS:
		waves.append({"name":row[0],"scale":row[1],"spacing":row[2],"gap":row[3],"formation":row[4]})
	# The marked escort belongs to this dispatch, not later Overtime tugs.
	waves.back().wake="tt"
	return {
		"traffic":GateTraffic,"rules":preload("res://src/rules/tidal.gd"),
		"id":"coast","title":"Low Tide Works","start":SITES[0],"sites":SITES,"backdrop":"res://src/coast.gd",
		"depot":ROAD.back(),"road":ROAD,"shoulder":.98,"shoulder_run":6,
		"airfield":{"high":.06,"tow":true,"landing_rise":1.64},
		"sky":[Vector2(-23.07,-12.287),Vector2(-18,-11.29),Vector2(-16,-5),Vector2(-12,-2.6),Vector2(-4,2.66),Vector2(5.1,3.9),Vector2(11,1.7),Vector2(14.76,-1.379),Vector2(17.66,-1.436),Vector2(19.894,-1.738)],
		"ridge":[Vector2(-23.07,-12.287),Vector2(-18,-11.29),Vector2(-16,-5),Vector2(-8,-3),Vector2(1,-1.5),Vector2(8,-2.12),Vector2(14.76,-1.379),Vector2(17.66,-1.436),Vector2(19.894,-1.738)],
		"high_from":8,"soft":SOFT_ZONES,"grates":SPILL_SITES,"outside":"Beyond the sea wall",
		"scenery":SCENERY,"blocks":[0,1,2,3,4,6,11],"rocks":[],"reservoir":Vector2.ZERO,"basin":Vector2.ZERO,
		"bounds":Rect2(-26.2,-13.,52.4,26.),"clearance":2.04,
		"waves":waves,"convoy":roster,"equipment":{"pressure":{"reach":4.5,"plant":["intake","hall","screens","tanks","gate","manifold","outfall","penstock","wash"]},
			"tracks":TRACKS,"inlet":INLET,"outfall":true,"restriction":"dry","relief":90,"relief_end":99,"pockets":POCKETS,"sides":SIDES,
			"late_hp":1.0+DROUGHT_BONUS*.01,"late_from":6,
			"hard_rule":"15 water · Escort +2 Tenders · +%d%% HP W6+ · Spill tug"%DROUGHT_BONUS,
			"tool":{"key":"C","label":"PUMP","guide":"Dry one numbered bank for 16 s each wave.","hint":"Choose a bank to keep dry"}},
		"palette":{"foam":Color("b2ccbb"),"estuary":Color("2d695c"),"iron":Color("33494b")},
		"star_water":13,"goal":0,"objective":"NO TENDER LEAKS"
	}
