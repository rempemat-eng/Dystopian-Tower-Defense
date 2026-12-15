extends RefCounted
const PLAY_FOCUS := Vector2(-8.85,.75)
## Authored map data. Lengths are in metres on the X/Z plane.
const start_site := Vector2(-21.5, .18)
const STAR_WATER := 10
const STAR_WRECKS := 33
# Crossing the scale spends the draw. The truck then clears the site to town.
const DEPOT := Vector2(-23.15, 8.48)
const CACTI := [Vector2(-18.8,2.26),Vector2(-17.84,-10.66),Vector2(-6.23,-5.12),
		Vector2(5.1,-10.84),Vector2(17.02,11.34),Vector2(24.85,8.89),
		Vector2(-2.63,8.34),Vector2(24,-8.46),Vector2(10.62,-2.98)]
const SCENERY := [
	# Model, position, footprint radii, yaw in radians.
	["yard",Vector2(-6.71,10.51),Vector2(2.25,1.2),.05],
	["derrick",Vector2(-23.85,-9.62),Vector2(1.24,.86),.14],
	["flag",Vector2(-25.45,-4.33),Vector2(.62,.51),.15],
	["pump",Vector2(-11.9,-2.45),Vector2(2.19,1),0.],
	["boiler",Vector2(-24,-6.65),Vector2(1.7,1.1),-.1],
	["wreck",Vector2(-6.23,7.18),Vector2(1.7,.9),.11],
	["mill",Vector2(20.34,-.94),Vector2(1.03,.89),-.19],
	["pole",Vector2(4.48,7.99),Vector2(.35,.35),0],
	["pole",Vector2(4.52,12.11),Vector2(.35,.35),-.77],
	["valve",Vector2(8.53,7.73),Vector2(1.43,.85),0.],
	["buoy",Vector2(13.5,3.88),Vector2(.6,.6),.4],
	["depot",Vector2(-22.68,4.63),Vector2(1.91,1.74),PI],
	["valve",Vector2(-11.9,.75),Vector2(2.62,1.5),0],
	["pole",Vector2(-6.51,12.16),Vector2(.35,.35),-PI/2],
	["pole",Vector2(-20.38,12.19),Vector2(.35,.35),-PI/2],
	["boiler",Vector2(17.46,-5.49),Vector2(1.55,.92),.1],
	["valve",Vector2(4.85,4.65),Vector2(1.97,1.12),0.],
]
const LAKE := Vector2(14, 3.67)
# Only the inner pool is always underwater. The rule tests the surveyed shoreline.
const BASIN := Vector2(4.23, 2.34)
const sites = [
	start_site, Vector2(-18.79,.28), Vector2(-2.59,2.64), Vector2(-2.63,-2.61),
	Vector2(2.63,-2.59),Vector2(2.68,2.54),Vector2(8.94,-.53),
	Vector2(21.35,8.67),Vector2(25.32,-5.14),Vector2(15.35,-7.51),Vector2(9.21,-6.89),
	Vector2(-17.83,4.82),Vector2(12,7.96),Vector2(-19.90,-9.19),
	Vector2(-12.19,4.48),Vector2(-6.15,-2.01),Vector2(2.75,-6.25),Vector2(-11.68,-7.31)
]
# Cut, east throat, uphill lane. Keep both approaches to the crossing at grade.
const SOFT_ZONES := [Vector2i(47,65),Vector2i(352,383),Vector2i(479,502)]
const SPILL_SITES := [105,190,406,601]
const BLOCKERS := [0,1,3,4,6,11,12,15,16]
const CROSSING := Vector2i(11*18,30*18)
const CONVOY := {
	"b": {"type": "bike", "hp": 48, "speed": 4.3, "length": 1.2, "reward": 1, "damage": 1},
	"r": {"type": "buggy", "hp": 84, "speed": 3.2, "length": 1.45, "reward": 2, "damage": 2},
	"h": {"type": "hauler", "hp": 160, "speed": 2.55, "length": 2.0, "reward": 0, "damage": 3},
	"s": {"type": "scrapper", "hp": 78, "speed": 3.8, "length": 1.4, "reward": 2, "damage": 2},
	"k": {"type": "kite", "hp": 39, "speed": 3.7, "length": 1.4, "reward": 2, "damage": 1},
	"c": {"type": "crawler", "hp": 122, "speed": 2.9, "length": 2.0, "reward": 3, "damage": 3},
	"X": {"type": "boss", "hp": 540, "speed": 2.2, "length": 2.6, "reward": 50, "damage": 20}
}

# A space separates road trains. Gaps are measured from the last departure,
# so a jam at the gate cannot compress the next train into an instant spawn.
const WAVES := [
	{"name":"First shift", "scale":0.75, "spacing":1.05, "gap":3.92,
		"formation":"bbb rbb rbbb brbrb rrbbb rbbbr"},
	{"name":"Water carriers", "scale":0.91, "spacing":0.91, "gap":4.07,
		"formation":"hrbb hsbbr rbrbbb brbrb rrbbr hrbbrr"},
	{"name":"Hook and haul", "scale":1.23, "spacing":0.82, "gap":4.0,
		"formation":"hrbsb rrbbhs rrbrsb hbsbbrr brrrsb rsbbrrb"},
	{"name":"Crosswinds", "scale":1.58, "spacing":0.76, "gap":4.07,
		"formation":"rkkbb hrkrbb rkkkbb rrsbbr hrkkrr kkbbrs hrbbkkb"},
	{"name":"Loose ground", "scale":2.16, "spacing":0.74, "gap":3.85,
		"formation":"crrbb hsrckk hbbbrc ccrbbbr rrscbbr kkrccbb hcrbbrs"},
	{"name":"Shoulder run", "scale":2.97, "spacing":0.69, "gap":3.85,
		"formation":"hbbbbbb rkkbbbb rrrbsbc hrcbbbb kkbbbbb brbrbsc ccrbbbb hrbbhbb"},
	{"name":"Tailback", "scale":5.66, "spacing":0.65, "gap":3.85,
		"formation":"hrrhbb crrrhrb brrbssb rrccrkk hrrbrbb crrhssr rkkcrrb hrbbrrc"},
	{"name":"Breaker yard", "scale":8.17, "spacing":0.61, "gap":3.7,
		"formation":"hhsrrbb ccrkbrkkb rrrcrrhs bbrrc rrsrrcc hrrssbr ckrhbbk rrccrrsb"},
	# Spread eight Gliders over five ground trains, with at most two
	# in one launch. Hold the tightest ridge flights for the last wave.
	{"name":"Dust ceiling", "scale":11.72, "spacing":0.59, "gap":3.7,
		"formation":"bbbbhkr bkkcbbr rsccrrrc hhksbbr rrkbkrb crrbrbb kkrbbb hsrrrhbrc"},
	# End with three pairs behind the collector. The Runner and Buggy
	# between launches draw the crossing crews back to the road.
	{"name":"The toll road", "scale":8.94, "spacing":0.58, "gap":3.48,
		"formation":"hhscrrb ckkcbcr crrcscc rrhckkcb crrbrsb brrhXrrh ccckksr bhbkkbkkrkkh"}
]

static func definition() -> Dictionary:
	# Twelve signed sections. Straight segments lead into and out of the box
	# on both visits. The bend by the meter is the only way to the headland.
	var points := [
		# Inbound scale, wash crossing, canyon bench and rock shelf.
		Vector2(-31,-2.2),Vector2(-25,-2.2),Vector2(-21,-2.2),Vector2(-18.95,-3.61),
		Vector2(-16.27,-8.05),Vector2(-13.86,-9.62),Vector2(-10.48,-9.69),
		Vector2(-6.91,-8.39),Vector2(-3.15,-8.14),Vector2(-.71,-6.71),
		Vector2(0,-3.86),Vector2.ZERO,
		# South turn, draw ticket and high bank.
		Vector2(0,4.18),Vector2(.63,7.19),Vector2(2.71,9.38),Vector2(6.16,10.04),
		Vector2(12.28,10.04),Vector2(14.58,9.67),Vector2(18.24,7.52),
		Vector2(21.78,6.14),Vector2(23.04,4.26),Vector2(23.49,.11),
		# East cut, kiln ridge, return grade and second visit.
		Vector2(23.12,-5.07),Vector2(21.82,-8.19),Vector2(19.1,-9.99),
		Vector2(15.03,-10.09),Vector2(12.68,-9.15),Vector2(10.96,-5.81),
		Vector2(6.19,-.99),Vector2(3.41,0),Vector2.ZERO,
		# Repair gate, west culvert, release scale.
		Vector2(-3.71,0),Vector2(-6.53,1.05),Vector2(-9.65,5.42),
		Vector2(-12.21,7.21),Vector2(-17.5,8.39),DEPOT
	]
	# Both wing routes launch from the western cut. Their landing strip runs
	# parallel to the approach to the depot, south of the receiving tower.
	var path := [Vector2(-28.24,.313),Vector2(-23.16,.408),Vector2(-16.35,3.49),
		Vector2(-8.45,3.22),Vector2(.79,.02),Vector2(4.2,.48),Vector2(1.14,2.48),
		Vector2(-7.51,3.89),Vector2(-12.66,6.38),Vector2(-18.34,10.328),Vector2(-23.18,10.54),Vector2(-28.42,10.54)]
	var high := [Vector2(-28.24,.313),Vector2(-23.16,.408),Vector2(-18.64,-4.18),Vector2(-13.39,-7.81),
		Vector2(-2.71,-7.04),Vector2(4.96,-4.56),Vector2(.68,-.72),
		Vector2(-9.15,4.95),Vector2(-18.34,10.328),Vector2(-23.18,10.54),Vector2(-28.42,10.54)]
	return {
		"rules": preload("res://src/rules/deadwater.gd"),
		"traffic": preload("res://src/rules/pass_traffic.gd"),
		"crossing":CROSSING,
		"outside": "Outside the pass",
		"id":"deadwater","title":"Deadwater Pass","start":start_site,"sites":sites,
		"depot":DEPOT,"road":points,"shoulder":.98,"shoulder_run":6,
		"airfield":{"high":.679},
		"sky":path,"ridge":high,"high_from":8,"soft":SOFT_ZONES,"grates":SPILL_SITES,
		"scenery":SCENERY,"blocks":BLOCKERS,"rocks":CACTI,"reservoir":LAKE,"basin":BASIN,
		"bounds":Rect2(-25.76,-11.51,51.52,23.02),"clearance":1.94,
		"waves":WAVES,"convoy":CONVOY,"equipment":{"restriction":"manual","relief":53,"quota":24,
			"late_hp":1.03,"late_from":9,
			"hard_rule":"15 water  •  Escorts  •  +3% HP W9+  •  Spill on boss"},
		"palette":{"sand":Color("ce7450"),"salt":Color("ffe899"),"edge":Color("602542")},
		"star_water":STAR_WATER,"goal":STAR_WRECKS,"objective":"SAVE %d WRECKS"%STAR_WRECKS
	}
