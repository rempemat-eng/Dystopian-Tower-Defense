extends RefCounted
const PLAY_FOCUS := Vector2(-8.85,.75)
## Authored map data. Lengths are in metres on the X/Z plane.
const start_site := Vector2(-21.5, 6.5)
const STAR_WATER := 10
const STAR_WRECKS := 33
const DEPOT := Vector2(-24, 10)
const CACTI := [Vector2(-23.7,-4),Vector2(-16.4,4.4),Vector2(-7.4,-11),
			Vector2(3.63,-10.84),Vector2(7.25,10.9),Vector2(22.4,10.1),Vector2(-.6,9.7),
			Vector2(-15.3,-5.2),Vector2(24,-7.6),Vector2(-6.85,2.15)]
const SCENERY := [
	# Model, position, footprint radii, yaw in radians.
	["yard",Vector2(1.4,11.24),Vector2(1.9,.95),.09],
	["derrick",Vector2(-23.85,-9.62),Vector2(1.24,.86),.14],
	["flag",Vector2(-25.6,1.15),Vector2(.8,.7),.15],
	["pump",Vector2(-11,-2),Vector2(2.05,1),-.23],
	["boiler",Vector2(-1.8,-9.23),Vector2(1.7,1.1),-.1],
	["wreck",Vector2(-7.8,10.5),Vector2(1.7,.9),.23],
	["mill",Vector2(24,7.8),Vector2(.9,.8),-.19],
	["pole",Vector2(25.3,-4.6),Vector2(.35,.35),0],
	["pole",Vector2(25.6,2.8),Vector2(.35,.35),.05],
	["valve",Vector2(17.8,1.05),Vector2(1.2,.9),-.35],
	["buoy",Vector2(12.35,-.88),Vector2(.6,.6),.4],
	["depot",DEPOT,Vector2(1.9,1.85),PI],
	["valve",Vector2(-11.5,1.65),Vector2(2.6,1.5),0],
	["pole",Vector2(-18.4,-11.3),Vector2(.35,.35),0],
	["pole",Vector2(-24.68,-7.25),Vector2(.35,.35),0],
	["boiler",Vector2(13.8,-5.64),Vector2(1.55,.92),.1],
	["valve",Vector2(1.4,-11.24),Vector2(1.7,.95),-.06],
]
const LAKE := Vector2(14, -1)
const BASIN := Vector2(4.65, 3.15)
# Example locations for automated playtests only. Play uses continuous coordinates.
const sites = [
	start_site, Vector2(-18.8,6.55), Vector2(0,3.46), Vector2(-3.6,0),
	Vector2(0,-3.65),Vector2(3.55,0),Vector2(9.65,4.06),
	Vector2(19.58,3.4),Vector2(20.4,-1.81),Vector2(16.57,-6.45),Vector2(8,-5.41),
	Vector2(-16.84,-2.1),Vector2(12,4.4),Vector2(-22.8,-.84),
	Vector2(-11.68,5.3),Vector2(-6.54,-2.58),Vector2(3.24,8.43),Vector2(-12.36,-6.6)
]
const SOFT_ZONES := [Vector2i(60,82),Vector2i(153,174),Vector2i(226,246)]
const SPILL_SITES := [44,122,198,302]
const BLOCKERS := [0,1,3,4,6,11,12,15,16]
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
		"formation":"hhsrrbb ccrkkkkbr rrrcrrhs bbrrc rrsrrcc hrrssbr ckrhbbk rrccrrsb"},
	{"name":"Dust ceiling", "scale":11.2, "spacing":0.59, "gap":3.7,
		"formation":"bbbbhrr kkkkkbb rsccrrrc hhrsbbr kkkkkbb crrbrbb kkrbbb hsrrrhbrc"},
	{"name":"The toll road", "scale":8.58, "spacing":0.58, "gap":3.48,
		"formation":"hhscrrb kkkbbbr rrrrscc rrhkkkbb crrbrsb brrhXrrh ccckksr rhrrbbkkrrkh"}
]

static func definition() -> Dictionary:
	var points := [
		Vector2(-31,4),Vector2(-24,4),Vector2(-20,2),Vector2(-20,-5),
		Vector2(-17,-9),Vector2(-11,-10),Vector2(-6,-7),Vector2(0,0),
		Vector2(7,6),Vector2(14,8),Vector2(21,6),Vector2(23,-2),
		Vector2(19,-9),Vector2(10,-10),Vector2(5,-6),Vector2(0,0),
		Vector2(-6,6),Vector2(-14,10),DEPOT
	]
	# Gliders cut past the west bank of the reservoir and return along the main.
	var path:=[points.front(),Vector2(-21,3.15),Vector2(-14,.12),Vector2(-6,-.4),
		Vector2(1,.64),Vector2(6,3.8),Vector2(0,6.36),Vector2(-14,8.5),DEPOT]
	var high:=[points.front(),Vector2(-22,-1.8),Vector2(-14,-7),Vector2(-3,-6.4),
		Vector2(5,-4.4),Vector2(.4,1.5),Vector2(-12,6.3),DEPOT]
	return {
		"rules": preload("res://src/rules/deadwater.gd"),
		"traffic": preload("res://src/rules/pass_traffic.gd"),
		"crossing":Vector2i(126,270),
		"outside": "Outside the pass",
		"id":"deadwater","title":"Deadwater Pass","start":start_site,"sites":sites,
		"depot":DEPOT,"road":points,"shoulder":.98,"shoulder_run":6,
		"sky":path,"ridge":high,"high_from":8,"soft":SOFT_ZONES,"grates":SPILL_SITES,
		"scenery":SCENERY,"blocks":BLOCKERS,"rocks":CACTI,"reservoir":LAKE,"basin":BASIN,
		"bounds":Rect2(-24.94,-10.6,49.88,21.2),"clearance":1.94,
		"waves":WAVES,"convoy":CONVOY,"equipment":{"restriction":"manual","relief":53,"quota":24},
		"palette":{"sand":Color("ce7450"),"salt":Color("ffe899"),"edge":Color("602542")},
		"star_water":STAR_WATER,"goal":STAR_WRECKS,"objective":"SAVE %d WRECKS"%STAR_WRECKS
	}
