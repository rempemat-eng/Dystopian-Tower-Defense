extends RefCounted
const ROAD=[Vector2(-22,4.6),Vector2(-17,4.6),Vector2(-14.4,2.6),Vector2(-14.1,-3.1),Vector2(-12,-5.5),Vector2(-9.6,-5.2),Vector2(-7.8,-3.1),Vector2(-8.1,3.3),Vector2(-6.2,5.6),Vector2(-3.3,5.8),Vector2(-1.3,3.4),Vector2(.4,-2.6),Vector2(3.1,-4.7),Vector2(8.4,-4.95),Vector2(10.4,-2.5),Vector2(9.9,-.1),Vector2(6.3,2.2),Vector2(6.15,4.85),Vector2(8.5,6),Vector2(13,5.6),Vector2(14.95,3.3),Vector2(14.7,-2.8),Vector2(17.65,-4.9)]
const POCKETS=[Vector2i(29,83),Vector2i(118,178),Vector2i(271,332)]
const SIDES=[1.,-1.,-1.]
const SOFT_ZONES=[Vector2i(87,113),Vector2i(209,243),Vector2i(350,378)]
const SPILL_SITES=[58,163,309]
const SCENERY=[
 ["intake",Vector2(-17.7,-6.7),Vector2(1.6,1.91),0.],
 ["hall",Vector2(-4.1,-5.8),Vector2(2.12,1.78),0.],
 ["beacon",Vector2(2.4,6.7),Vector2(1.5,1.4),0.],
 ["gate",Vector2(12.65,-7.25),Vector2(1.7,1.28),0.],
 ["depot",ROAD[-1],Vector2(1.7,1.55),0.]
]
const SITES=[Vector2(-11.,-.85),Vector2(-11.,-3.),Vector2(-10.99,1.84),Vector2(-5.7,2.),Vector2(-3.65,3.15),Vector2(1.95,-.1),Vector2(5.42,-1.93),Vector2(10.0,3.38),Vector2(12.56,1.50),Vector2(12.53,-3.85),Vector2(7.86,-2.4),Vector2(3.05,2.65),Vector2(-4.46,-.94),Vector2(17.4,2.76)]
const Base=preload("res://src/maps/deadwater.gd")
const TRAINS=[
 ["First sounding",.73,1.08,5.45,"rrt btrb rbbt bbbrt rbbrr brrbb bbrt"],
 ["Washed cargo",.94,.96,5.14,"hrtt trbb hrtbb rbbrt hbbtr brrbt brrhbt"],
 ["A line astern",1.30,.87,5.20,"hrstb rbhsrt hrbtss bbrtrb rthbsb brbrtr hrtbsr"],
 ["Storm petrels",1.76,.80,5.15,"bktkrh rkbtkr brrhkt brkbkr rhtkbk rbtbrh kbbtkkb"],
 ["Silt trap",2.61,.75,5.04,"crrttb hbscrb rcthbr bcrrbt bbrbbct hrbsct rrcbbt bhrbtr"],
 ["Dry shoulder",3.95,.69,4.9,"hbbbrt bbrbbb htrrbkb rbhrbtt bbbrrbs bbrthsb kbbrhbt brbbkbr"],
 ["The lock queue",5.86,.65,4.9,"hhtstrb cbcctrb bkrtkbb rcrhttb bbrhbtb cbbcrbr bhrsbtc rhtrbtr"],
 ["No moorings",7.92,.63,4.78,"bcchtrb trhbsrt kbktrbk ccrtbct rbhtbbt hrtbccr ckbkrrb hrbrtsb"],
 ["Green water",11.26,.61,4.7,"rthstbc brrttbk hbbhtrt bkbbkkt cttrhbb hsrcbtb bcrchrr ccbrrtk"],
 ["The last gate",9.48,.62,4.8,"crhbbtr bkktkbb hcbrsrt crrbbhr ccbhbbt hXtrrtt bkbrtkb htrksctb tthtbbcbrt"]
]
static func definition()->Dictionary:
	var roster:=Base.CONVOY.duplicate(true)
	roster.X.merge({"hp":612,"machine":"tug","name":"Gate tug","hint":"Opens all gates. Pump one bank or spill early."},true)
	roster.k.hint="Cuts across the inlet. Flies high from wave 8."
	roster.t={"type":"tender","name":"Amphibious tender","hint":"Slips past traffic on a flooded shoulder.","hp":120,"speed":3.62,"length":1.85,"reward":2,"damage":2,"afloat":false,"water_speed":5.25}
	var waves:=[]
	for row in TRAINS:
		waves.append({"name":row[0],"scale":row[1],"spacing":row[2],"gap":row[3],"formation":row[4]})
	return {
		"rules":preload("res://src/rules/tidal.gd"),
		"id":"coast","title":"Low Tide Works","start":SITES[0],"sites":SITES,"backdrop":"res://src/coast.gd",
		"depot":ROAD.back(),"road":ROAD,"shoulder":.98,"shoulder_run":6,
		"sky":[ROAD[0],Vector2(-14,1),Vector2(-9,-1.3),Vector2(-4,2.5),Vector2(4,-2.6),Vector2(10,1.3),Vector2(14,1),ROAD.back()],
		"ridge":[ROAD[0],Vector2(-14,2),Vector2(-9,-2.9),Vector2(-3,-.25),Vector2(5,-2),Vector2(10,-1),Vector2(14,2.8),ROAD.back()],
		"high_from":8,"soft":SOFT_ZONES,"grates":SPILL_SITES,"outside":"Beyond the sea wall",
		"scenery":SCENERY,"blocks":[0,1,2,3,4],"rocks":[],"reservoir":Vector2.ZERO,"basin":Vector2.ZERO,
		"bounds":Rect2(-18.35,-8.35,36.7,16.78),"clearance":2.1,
		"waves":waves,"convoy":roster,"equipment":{"outfall":true,"restriction":"dry","relief":90,"pockets":POCKETS,"sides":SIDES,
			"tool":{"key":"C","label":"PUMP","guide":"Dry one numbered pocket for 16 s each wave.","hint":"Choose a bank to keep dry"}},
		"palette":{"foam":Color("d9f8e1"),"estuary":Color("19877f"),"iron":Color("304549")},
		"star_water":13,"goal":0,"objective":"STOP EVERY TENDER"
	}
