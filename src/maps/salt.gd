extends RefCounted
const PLAY_FOCUS := Vector2(-.82,-.18)
# Lease scale -> assay bend -> manifest siding -> Main 06. Each pass
# through the live freight line has its own tangent and stop distance.
const ROAD=[
	Vector2(-29.5,-5.25),Vector2(-24,-5.25),Vector2(-20,-5.32),Vector2(-16,-6.58),
	Vector2(-13,-7.0),Vector2(-8,-7),Vector2(-4,-7),Vector2(0,-7),
	Vector2(4,-7),Vector2(7,-7.04),Vector2(9.2,-6.82),Vector2(11.35,-6.14),
	Vector2(12.81,-4.94),Vector2(13.2,-3.49),Vector2(12.59,-2.06),Vector2(11.01,-1.04),
	Vector2(8.12,-0.29),Vector2(5,0),Vector2(2.5,0),Vector2(0,0),
	Vector2(-3,0),Vector2(-6,-0.22),Vector2(-8.61,-0.71),Vector2(-10.67,-0.39),
	Vector2(-12.33,0.81),Vector2(-12.99,2.84),Vector2(-12.21,4.77),Vector2(-10.12,6.18),
	Vector2(-7.24,6.9),Vector2(-3.5,7),Vector2(0,7),Vector2(4,7),
	Vector2(8,6.71),Vector2(13,5.64),Vector2(17,5.34),Vector2(21,5.3),
	Vector2(25.15,5.3)]
const MAX_REBUILDS:=1
const SITES=[
	Vector2(-3.7,-3.5),Vector2(4.4,-3.5),Vector2(-8,3.05),Vector2(-10.38,-3.98),
	Vector2(-2.85,3.55),Vector2(3.9,3.35),Vector2(10.6,2.68),Vector2(-18.8,-9.84),
	Vector2(-13.5,-3.38),Vector2(16.23,-6.69),Vector2(12.9,9.09)]
# The soft haul strips are outside the two reversals, gates and drains.
const SOFT_ZONES=[Vector2i(12,26),Vector2i(268,283),Vector2i(556,568)]
const SPILL_SITES=[36,299,579]
const SCENERY=[
	["gantry",Vector2(-19.3,1.44),Vector2(1.34,1.91),0.],
	["stack",Vector2(-11,-11.2),Vector2(2.45,1.31),0.],
	["crane",Vector2(18.61,-2.61),Vector2(1.93,1.56),0.],
	["stack",Vector2(18.62,2.),Vector2(2.1,1.31),0.],
	["depot",Vector2(24,9.54),Vector2(1.54,1.78),0.],
	["gantry",Vector2(23.,-7.87),Vector2(1.34,1.91),0.],
	["shed",Vector2(-25.,5.62),Vector2(2.,1.1),0.],
	["pump",Vector2(17.19,9.41),Vector2(2.,1.1),0.],
	["assay",Vector2(25.41,-3.18),Vector2(2.,1.1),0.],
	["shop",Vector2(23.11,-11.77),Vector2(2.,1.1),0.],
	["gate",Vector2(-5.14,-10.96),Vector2(2.,1.1),0.]
]
# Dry cells are left between these high-water footprints for docks,
# service routes and the two independent, buffer-ended sidings.
const PANS=[
	[-26.93,-11.8,4.3,3.79,.052,"c55877"],
	[-25.41,-1.997,5.32,1.02,.029,"e57a86"],
	[-17.891,-2.14,1.638,1.15,.201,"d26e7b"],
	[-20.24,13.198,9.11,2.43,-.009,"ce557d"],
	[-16.4,19.3,13.33,2.68,.009,"e6797c"],
	[-5.83,11.57,4.18,2.31,-.022,"e47c8c"],
	[-7.08,-3.85,1.362,1.345,.042,"c24a88"],
	[-5.501,3.134,1.003,1.442,-.087,"c75978"],
	[8.361,-3.697,1.721,1.19,.062,"da6477"],
	[7.26,3.255,1.65,1.419,-.072,"e67d80"],
	[14.41,2.29,1.25,1.249,.119,"cc6371"],
	[13.871,-12.19,3.471,2.736,-.049,"c75978"],
	[6.12,11.57,4.43,2.38,.043,"d46283"],
	[8.52,18.4,6.92,3.72,.023,"b44570"],
	[26.3,18.1,4.419,3.671,-.018,"c4577a"]
]
const Base=preload("res://src/maps/deadwater.gd")
# Introduce the crossing, crane race, tow, air lane, shoulder and inspection
# cut separately. Two or three Bowsers per train keep the crane contested.
# The last three trains shift the Gliders uphill, pack the return with empty
# escorts, then run a second column through while the Rail jack lifts.
const TRAINS=[
	["Third axle",.47,1.13,6.4,"bbb rbb brrb bbb rrb rbr bbr"],
	["Backhaul",.75,1.08,5.8,"hrd brrb hbbd rbrb bhdr bbbrr rbbrd"],
	["Cable rights",1.04,.97,5.6,"hbsrb rbdrb hbrsbb brhdr brdsr crdsb brbrr"],
	["Mirror light",1.51,.84,5.5,"bbkkr rhrdb kbbrb rbbhbr rkrbrb brbdrb rbrbrb"],
	["Outside rail",2.4,.72,5.6,"bbbbrr hrbbsrb rrbbhdb bbrbbrr hbbdsrb bbrbrkb rbbrbbk bbrrbbb"],
	["Crust break",3.36,.72,5.2,"crbrbb bhrdbb ccbbrb hcbdsr rcrhdb bcrbrr rccbbr ccdbrk"],
	["Short blocks",4.74,.66,5.1,"brhdsb kccrcb rbrrrdb bcrcsb rbckrb brbhdr brrrhds ccrbbbr"],
	["Sun in the cab",8.14,.63,5.0,"bkbrkhb bbrdcbr rrbbrrk cbrbrcb hrbdbbk cbrkhbr bbkrrbb cbrbdbr"],
	["Empty return",9.65,.59,4.95,"hbrdcsb drbbrdb bcccbrbr rbhdrkb brdcbsb ccbrrkb hbrsrdkb rbbbrdb"],
	["No free track",8.78,.61,5.0,"rrbbrdb bcchdsb kbbrkkbc brrcrcb bbhdcrds rbhXrbc rdskkbrc cccckkkkkbbbbcrr"]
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
		"airfield":{"high":.06,"tow":true,"ground":-.845},
		"sky":[Vector2(-20.38,-7.683),Vector2(-16.55,-7.891),Vector2(-9,-1.25),Vector2(-3,1.53),Vector2(4,2.06),Vector2(11,4.52),Vector2(21,2.371),Vector2(26.142,2.36)],
		"ridge":[Vector2(-20.38,-7.683),Vector2(-16.55,-7.891),Vector2(-8,-5.68),Vector2(-2,-3.08),Vector2(4,-1.39),Vector2(12,.45),Vector2(21,2.37),Vector2(26.142,2.36)],
		"high_from":8,"soft":SOFT_ZONES,"grates":SPILL_SITES,"outside":"Beyond the salt beds",
		"scenery":SCENERY,"blocks":[0,1,2,3,4,5,6,7,8,9,10],"rocks":[],"reservoir":Vector2.ZERO,"basin":Vector2.ZERO,
		"bounds":Rect2(-25.7,-11.7,51.4,23.4),"clearance":1.94,
		"waves":waves,"convoy":roster,"equipment":{"restriction":"pad","relief":75,"relief_end":90,"piled":true,"rebuild_limit":MAX_REBUILDS,"sides":[1,-1,1],"service_offset":1.755,"crossings":[540,342,126],"late_from":6,"late_hp":1.075,"hard_rule":"15 water  •  Escorts  •  +7.5% HP W6+  •  Spill on boss","tool":{"key":"C","label":"CRANE",
			"guide":"One lift per wave. Scorched loads pay less.","hint":"Lift a loose wreck. Scorched loads pay less."}},
		"palette":{"halite":Color("e0ccb0"),"brine":Color("bc7377"),"iron":Color("433636")},
		"star_water":11,"goal":0,"objective":"AT MOST ONE REBUILD"
	}
