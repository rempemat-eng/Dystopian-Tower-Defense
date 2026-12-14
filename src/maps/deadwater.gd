extends RefCounted
## Authored map data. Lengths are in metres on the X/Z plane.
const start_site := Vector2(-11, 0)
const STAR_WATER := 10
const STAR_WRECKS := 20
const DEPOT := Vector2(18, 4.5)
const CACTI := [Vector2(-18.9,-2.55),Vector2(-18.7,5.64),Vector2(-7.4,-8.9),
			Vector2(3.63,-9.04),Vector2(7.25,9.9),Vector2(16.9,8.6),Vector2(-4.6,9.7),
			Vector2(-8.0,-5.2),Vector2(16.72,-8.25),Vector2(-3.83,3.26)]
const SCENERY := [
	# Model, position, footprint radii, yaw in radians.
	["yard",Vector2(.0,8.66),Vector2(1.9,.95),.09],
	["derrick",Vector2(6.24,-7.62),Vector2(1.24,.86),.14],
	["flag",Vector2(-17.7,-7.25),Vector2(.8,.7),.15],
	["pump",Vector2(-10.5,-5.2),Vector2(2.05,1),-.23],
	["boiler",Vector2(0,-8.23),Vector2(1.7,1.1),-.1],
	["wreck",Vector2(-15.8,7.5),Vector2(1.7,.9),.23],
	["mill",Vector2(17.4,-6.6),Vector2(.9,.8),-.19],
	["pole",Vector2(18.5,-3.6),Vector2(.35,.35),0],
	["pole",Vector2(18.9,.2),Vector2(.35,.35),.05],
	["valve",Vector2(2.11,2.05),Vector2(1.2,.9),-.35],
	["buoy",Vector2(-1.35,1.12),Vector2(.6,.6),.4],
	["depot",DEPOT,Vector2(1.9,1.85),0],
]
const LAKE := Vector2(-.65, 1.45)
const BASIN := Vector2(3.55, 2.32)
# Example locations for automated playtests only. Play uses continuous coordinates.
const sites = [
	start_site, Vector2(-16,0), Vector2(-10.35,2.65), Vector2(-8.7,-1.35),
	Vector2(-3,-2),Vector2(.1,-2.25),Vector2(7.05,-.3),
	Vector2(8.2,2.35),Vector2(12.97,-2.5),Vector2(13.45,1.45),Vector2(17.95,-1.76),
	Vector2(-6.21,-6.25),Vector2(5.55,-5.36),Vector2(12.7,6.3),
	Vector2(-4,6.2),Vector2(-9,8.1),Vector2(3.24,8.43),Vector2(8.8,8.2)
]
const SOFT_ZONES := [Vector2i(57,80),Vector2i(150,186),Vector2i(331,365)]
const SPILL_SITES := [103,212,393]
const BLOCKERS := [0,1,3,4,6,11]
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
	{"name":"First shift", "scale":0.75, "spacing":1.15, "gap":5.3,
		"formation":"bbb rbb rbbb brbrb rrbbb rbbbr"},
	{"name":"Water carriers", "scale":0.91, "spacing":1.0, "gap":5.5,
		"formation":"hrbb hsbbr rbrbbb brbrb rrbbr hrbbrr"},
	{"name":"Hook and haul", "scale":1.23, "spacing":0.9, "gap":5.4,
		"formation":"hrbsb rrbbhs rrbrsb hbsbbrr brrrsb rsbbrrb"},
	{"name":"Crosswinds", "scale":1.58, "spacing":0.83, "gap":5.5,
		"formation":"rkkbb hrkrbb rkkkbb rrsbbr hrkkrr kkbbrs hrbbkkb"},
	{"name":"Loose ground", "scale":2.16, "spacing":0.81, "gap":5.2,
		"formation":"crrbb hsrckk hbbbrc ccrbbbr rrscbbr kkrccbb hcrbbrs"},
	{"name":"Shoulder run", "scale":2.97, "spacing":0.76, "gap":5.2,
		"formation":"hbbbbbb rkkbbbb rrrbsbc hrcbbbb kkbbbbb brbrbsc ccrbbbb hrbbhbb"},
	{"name":"Tailback", "scale":5.12, "spacing":0.71, "gap":5.2,
		"formation":"hrrhbb crrrhrb brrbssb rrccrkk hrrbrbb crrhssr rkkcrrb hrbbrrc"},
	{"name":"Breaker yard", "scale":7.78, "spacing":0.67, "gap":5.0,
		"formation":"hhsrrbb ccrkkkkbr rrrcrrhs bbrrc rrsrrcc hrrssbr ckrhbbk rrccrrsb"},
	{"name":"Dust ceiling", "scale":9.6, "spacing":0.65, "gap":5.0,
		"formation":"bbbbhrr kkkkkbb rsccrrrc hhrsbbr kkkkkbb crrbrbb kkrbbb hsrrrhbrc"},
	{"name":"The toll road", "scale":7.72, "spacing":0.64, "gap":4.7,
		"formation":"hhscrrb kkkbbbr rrrrscc rrhkkkbb crrbrsb brrhXrrh ccckksr rhrrbbkkrrkh"}
]

static func definition() -> Dictionary:
	var points := [
		Vector2(-22,-5.65),Vector2(-17.4,-5.45),Vector2(-15.2,-4.1),
		Vector2(-13.96,-1.3),Vector2(-13.6,3.55),Vector2(-12.15,5.68),
		Vector2(-9.47,5.74),Vector2(-6.6,4.36),Vector2(-5.68,2.23),
		Vector2(-5.94,-1.56),Vector2(-5.03,-3.95),Vector2(-2.3,-5.49),
		Vector2(1.1,-5.27),Vector2(3.45,-3.42),Vector2(4.36,-.91),
		Vector2(4.9,3.93),Vector2(6.45,6.13),Vector2(9.42,5.39),
		Vector2(11.04,3.65),Vector2(10.7,1.02),Vector2(8.97,-3.2),
		Vector2(10.14,-5.56),Vector2(14.0,-6.6),Vector2(15.9,-4.88),
		Vector2(15.7,-1.85),Vector2(15.52,1.64),Vector2(16.2,3.72),
		Vector2(17.5,4.5)
	]
	var path:=[points.front(),Vector2(-16,-4.85),Vector2(-11.1,-2.6),Vector2(-6.7,-2.1),
		Vector2(-.2,.12),Vector2(6.9,.4),Vector2(12.7,-1.5),Vector2(15.8,.5),points.back()]
	var high:=[points.front(),Vector2(-16,-6.1),Vector2(-11.4,-8.35),Vector2(-6,-7.7),
		Vector2(-.8,-3.7),Vector2(6.4,-3.6),Vector2(12.9,-4.5),Vector2(16.4,-1.4),points.back()]
	return {
		"rules": preload("res://src/rules/deadwater.gd"),
		"traffic": preload("res://src/rules/traffic.gd"),
		"outside": "Outside the pass",
		"id":"deadwater","title":"Deadwater Pass","start":start_site,"sites":sites,
		"depot":DEPOT,"road":points,"shoulder":.98,"shoulder_run":6,
		"sky":path,"ridge":high,"high_from":8,"soft":SOFT_ZONES,"grates":SPILL_SITES,
		"scenery":SCENERY,"blocks":BLOCKERS,"rocks":CACTI,"reservoir":LAKE,"basin":BASIN,
		"bounds":Rect2(-18.35,-8.35,36.7,17.45),"clearance":1.94,
		"waves":WAVES,"convoy":CONVOY,"equipment":{"restriction":"manual","relief":53,"quota":32},
		"palette":{"sand":Color("ce7450"),"salt":Color("ffe899"),"edge":Color("602542")},
		"star_water":STAR_WATER,"goal":STAR_WRECKS,"objective":"SAVE 20 WRECKS"
	}
