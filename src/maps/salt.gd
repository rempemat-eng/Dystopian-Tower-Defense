extends RefCounted
const ROAD=[Vector2(-22,-4.7),Vector2(-17,-4.45),Vector2(-13.5,-5.3),Vector2(-10.1,-3.4),Vector2(-9.9,-.55),Vector2(-12.3,2.85),Vector2(-11.1,5.12),Vector2(-8.4,5.55),Vector2(-5.35,4.1),Vector2(0,1.2),Vector2(6.95,-2.6),Vector2(9.6,-4.0),Vector2(12.75,-3.8),Vector2(14.3,-1.6),Vector2(14.55,1.6),Vector2(17.8,2.65)]
const SITES=[Vector2(-10.4,-6.37),Vector2(-13.33,-1.38),Vector2(-8.02,2.35),Vector2(-2.45,-.52),Vector2(2.45,2.97),Vector2(9.55,-.97),Vector2(11.95,2.35)]
const SOFT_ZONES=[Vector2i(48,78),Vector2i(184,213)]
const SPILL_SITES=[91,161,228]
const SCENERY=[
	["gantry",Vector2(-16,5.2),Vector2(1.45,1.85),0.],
	["stack",Vector2(-6.65,-6.8),Vector2(2.45,1.15),0.],
	["crane",Vector2(2.4,-6.55),Vector2(1.75,1.5),0.],
	["stack",Vector2(7.6,6.94),Vector2(2.1,1.15),0.],
	["depot",Vector2(17.8,2.65),Vector2(1.44,1.56),0.]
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
	["Sun in the cab",6.22,.63,5.0,"bkbrkhb bhrdcbr rrbbrrk cbrbrcb hrbdbbk cbrkhbr bbkrrbh chrbdbr"],
	["Empty return",8.84,.59,4.95,"hbrdcsb drbbhdb bcccbrbr rbhdrkb hrdcbsb ccbrrkb hbrsrdkb rbbhrdb"],
	["No free track",7.32,.61,5.0,"rrhbrdb bcchdsb kbbrkkbc brrhrcb bbhdcrds rbhXrbc hdskkbrc cccckkkkkbbbbcrr"]
]

static func definition() -> Dictionary:
	var roster:=Base.CONVOY.duplicate(true)
	roster.X.merge({"hp":452,"machine":"jack","name":"Rail jack","hint":"Lifts wrecks for armor. Bank the marked load."},true)
	roster.b.speed=4.71
	roster.k.hint="Skims the pans. Takes the upper line from wave 8."
	roster.d={"type":"flatbed","name":"Recovery flatbed","claims_load":true,"hint":"Rebuilds in 2.5 s. Wet it to free the wreck.","hp":107,"speed":3.15,"length":2.18,"reward":2,"damage":2,"working":false,"repair":0.}
	var waves:=[]
	for row in TRAINS:
		waves.append({"name":row[0],"scale":row[1],"spacing":row[2],"gap":row[3],"formation":row[4]})
	return {
		"rules":preload("res://src/rules/exchange.gd"),
		"id":"salt","title":"Salt Exchange","start":SITES[0],"sites":SITES,"backdrop":"res://src/salt.gd",
		"depot":ROAD.back(),"road":ROAD,"shoulder":.98,"shoulder_run":5,
		"sky":[ROAD[0],Vector2(-15,-4.5),Vector2(-9,-.6),Vector2(-3,2.5),Vector2(5,0),Vector2(11,-1),ROAD.back()],
		"ridge":[ROAD[0],Vector2(-14,-5.2),Vector2(-8,-3.7),Vector2(-1,-.82),Vector2(5,-1.7),Vector2(11,-3.2),ROAD.back()],
		"high_from":8,"soft":SOFT_ZONES,"grates":SPILL_SITES,"outside":"Beyond the salt beds",
		"scenery":SCENERY,"blocks":[0,1,2,3,4],"rocks":[],"reservoir":Vector2.ZERO,"basin":Vector2.ZERO,
		"bounds":Rect2(-18.35,-8.35,36.7,16.78),"clearance":1.94,
		"waves":waves,"convoy":roster,"equipment":{"restriction":"pad","relief":75,"piled":true,"late_hp":1.075,"hard_rule":"15 water  •  Escorts  •  +7.5% HP W6+  •  Spill on boss","tool":{"key":"C","label":"CRANE",
			"guide":"One loose wreck at full value each wave.","hint":"Lift a free wreck for 42 scrap"}},
		"palette":{"halite":Color("fff1d5"),"brine":Color("de7183"),"iron":Color("402e44")},
		"star_water":12,"goal":0,"objective":"DENY ALL REBUILDS"
	}
