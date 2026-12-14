extends RefCounted
const PLAY_FOCUS := Vector2(-.82,-.18)
# Three embankments across the freight line. Keep a control point at each
# crossing so the train, signals and stop lines use the same chainage.
const ROAD=[
	Vector2(-29,-7),Vector2(-21,-7),Vector2(-14,-7),Vector2(-8,-7),Vector2(-3,-7),Vector2(0,-7),
	Vector2(3,-7),Vector2(5,-7),Vector2(7,-6),Vector2(8,-4),Vector2(7.5,-1.5),Vector2(5,0),
	Vector2(2.5,0),Vector2(0,0),Vector2(-3,0),Vector2(-6,0),Vector2(-8,1),Vector2(-9,3),
	Vector2(-8.5,5.5),Vector2(-6,7),Vector2(-3,7),Vector2(0,7),Vector2(4,7),
	Vector2(10,7),Vector2(17,7),Vector2(24,7)]
const MAX_REBUILDS:=2
const SITES=[
	Vector2(-3.7,-3.5),Vector2(4.4,-3.5),Vector2(-6.1,3.45),Vector2(-9,-3.5),
	Vector2(-2.85,3.55),Vector2(3.9,3.35),Vector2(12.4,4.1),
	Vector2(-18.8,-10.),Vector2(-13.5,-4.),Vector2(10.9,-3.2),Vector2(20.,10.)]
const SOFT_ZONES=[Vector2i(23,45),Vector2i(153,179),Vector2i(409,435)]
const SPILL_SITES=[59,202,353]
const SCENERY=[
	["gantry",Vector2(-17,2),Vector2(1.45,1.85),0.],
	["stack",Vector2(-11,-11.2),Vector2(2.45,1.15),0.],
	["crane",Vector2(15,-2.7),Vector2(1.75,1.5),0.],
	["stack",Vector2(17.,3.4),Vector2(2.1,1.15),0.],
	["depot",Vector2(24,7),Vector2(1.44,1.56),0.]
]
const Base=preload("res://src/maps/deadwater.gd")
# The first six trains introduce the axle count, salvage race, tow line,
# air lane, outside shoulder and buried section separately.
const TRAINS=[
	["Third axle",.47,1.13,6.4,"bbb rbb brrb bbb rrb rbr bbr"],
	["Backhaul",.75,1.08,5.8,"hrd brrb hbbd rbrb bhdr bbbrr rbbrd"],
	["Cable rights",1.04,.97,5.6,"hbsrb rbdrb hbrsbb brhdr rbhsr crdsb brrhr"],
	["Mirror light",1.51,.84,5.5,"bbkkr rhrdb kbbrk rbbhbr rkrbrb bhbdrb rbkbrb"],
	["Outside rail",2.4,.72,5.6,"bbbbrr hrbbsrb rrbbhdb bbrbbrr hbbdsrb bbrbrkb rbbhbbk bbrrbbh"],
	["Crust break",3.36,.72,5.2,"crbrbb bhrdbb ccbbrb hcbdsr rcrhdb bcrbrr rchbbr chdbrk"],
	["Short blocks",4.74,.66,5.1,"brhdsb kccrcb rbrhrdb bhrcsb rbckrb brbhdr brrrhds ccrbbbr"],
	["Sun in the cab",8.14,.63,5.0,"bkbrkhb bhrdcbr rrbbrrk cbrbrcb hrbdbbk cbrkhbr bbkrrbh chrbdbr"],
	["Empty return",9.55,.59,4.95,"hbrdcsb drbbhdb bcccbrbr rbhdrkb hrdcbsb ccbrrkb hbrsrdkb rbbhrdb"],
	["No free track",7.91,.61,5.0,"rrhbrdb bcchdsb kbbrkkbc brrhrcb bbhdcrds rbhXrbc hdskkbrc cccckkkkkbbbbcrr"]
]

static func definition() -> Dictionary:
	var roster:=Base.CONVOY.duplicate(true)
	roster.X.merge({"hp":452,"machine":"jack","name":"Rail jack","hint":"Lifts wrecks for armor. Bank the marked load."},true)
	roster.b.speed=4.71
	roster.k.hint="Skims the pans. Takes the upper line from wave 8."
	roster.d={"type":"flatbed","name":"Recovery flatbed","claims_load":true,"hint":"Rebuilds in 2.5 s. Wet it to free the wreck.","hp":107,"speed":3.15,"length":2.18,"reward":2,"damage":2,"working":false,"repair":0.}
	var waves:=[]
	for row in TRAINS:
		waves.append({"name":row[0],"scale":row[1],"spacing":row[2],"gap":row[3]-.85,"formation":row[4]})
	return {
		"traffic":preload("res://src/rules/rail.gd"),
		"rules":preload("res://src/rules/exchange.gd"),
		"id":"salt","title":"Salt Exchange","start":SITES[0],"sites":SITES,"backdrop":"res://src/salt.gd",
		"depot":ROAD.back(),"road":ROAD,"shoulder":.98,"shoulder_run":5,
		"sky":[ROAD[0],Vector2(-19,-5.5),Vector2(-9,-2.9),Vector2(-3,2.7),Vector2(4,4.1),Vector2(11,5.7),ROAD.back()],
		"ridge":[ROAD[0],Vector2(-16,-7.5),Vector2(-8,-5.8),Vector2(-2,-3.5),Vector2(4,-1.2),Vector2(12,2.6),ROAD.back()],
		"high_from":8,"soft":SOFT_ZONES,"grates":SPILL_SITES,"outside":"Beyond the salt beds",
		"scenery":SCENERY,"blocks":[0,1,2,3,4],"rocks":[],"reservoir":Vector2.ZERO,"basin":Vector2.ZERO,
		"bounds":Rect2(-25.7,-11.7,51.4,23.4),"clearance":1.94,
		"waves":waves,"convoy":roster,"equipment":{"restriction":"pad","relief":75,"piled":true,"rebuild_limit":MAX_REBUILDS,"drought_line":31.,"sides":[1,-1,1],"crossings":[378,234,90],"late_hp":1.075,"hard_rule":"15 water  •  Escorts  •  +7.5% HP W6+  •  Spill on boss","tool":{"key":"C","label":"CRANE",
			"guide":"One loose wreck at full value each wave.","hint":"Lift a free wreck for 42 scrap"}},
		"palette":{"halite":Color("e0ccb0"),"brine":Color("bc7377"),"iron":Color("433636")},
		"star_water":12,"goal":0,"objective":"%d REBUILDS MAX"%MAX_REBUILDS
	}
