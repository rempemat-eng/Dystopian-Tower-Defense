extends RefCounted
const PLAY_FOCUS := Vector2(0.,-.25)
# The outer wall runs clockwise. The inner arm climbs over the second
# tidal channel on its way back to the service depot.
const ROAD=[
 Vector2(-30,-7),Vector2(-20,-7),Vector2(-11,-8),Vector2(-3,-10),
 Vector2(9,-10),Vector2(15,-8),Vector2(17,-3),Vector2(17,2),
 Vector2(15,7),Vector2(9,10),Vector2(-8,10),Vector2(-15,8),
 Vector2(-17,3),Vector2(-15,-.5),Vector2(-7,-1),Vector2(0,2),
 Vector2(9,2),Vector2(14,1),Vector2(19,0),Vector2(25,-1)
]
const POCKETS=[Vector2i(18,57),Vector2i(92,151),Vector2i(184,236)]
const SIDES=[1.,1.,1.]
const SOFT_ZONES=[Vector2i(64,84),Vector2i(154,174),Vector2i(251,276)]
const SPILL_SITES=[44,139,224]
const SCENERY=[
 ["intake",Vector2(5,-4.3),Vector2(1.6,1.91),0.],
 ["hall",Vector2(-5,-5.8),Vector2(2.12,1.78),0.],
 ["beacon",Vector2(-23,3),Vector2(1.5,1.4),0.],
 ["gate",Vector2(22,7),Vector2(1.7,1.28),0.],
 ["depot",ROAD[-1],Vector2(1.7,1.55),0.],
 ["outfall",Vector2(-22.8,8.55),Vector2(3.1,3.1),0.],
 ["manifold",Vector2(-22.9,-2.36),Vector2(2.82,2.48),0.],
 ["screens",Vector2(-7.46,4.25),Vector2(2.91,2.28),0.],
 ["basin",Vector2(.1,-5.4),Vector2(2.71,2.68),0.],
 ["penstock",Vector2(21.66,-8.5),Vector2(4.11,2.95),0.],
 ["discharge",Vector2(3.96,-7.51),Vector2(2.27,.79),0.],
 ["tanks",Vector2(10.1,-3.69),Vector2(1.82,2.54),0.]
]
const SITES=[
 Vector2(-14,-4.),Vector2(-16.55,-3.65),Vector2(-11.5,-4.45),
 Vector2(-2,5.15),Vector2(2.3,5.8),Vector2(9.5,5.52),
 Vector2(14.2,-2.3),Vector2(13.7,4.14),Vector2(-12.84,6.16),
 Vector2(20.24,3.45),Vector2(20.74,-3.7),Vector2(-3.18,3.52),
 Vector2(-14.3,3.),Vector2(13.4,-4.95)
]
const Base=preload("res://src/maps/deadwater.gd")
const TRAINS=[
 ["First sounding",.73,1.08,4.60,"rrt btrb rbbt bbbrt rbbrr brrbb bbrt"],
 ["Washed cargo",.90,.94,3.82,"hrtt trbb hrtbb rbbrt hbbtr brrbt brrhbt"],
 ["A line astern",1.27,.84,3.17,"hrstb rbhsrt hrbtss bbrtrb rthbsb brbrtr hrtbsr"],
 ["Storm petrels",1.72,.76,3.54,"bktkrh rkbtkr brrhkt brkbkr rhtkbk rbtbrh kbbtkkb"],
 ["Silt trap",2.45,.71,3.13,"crrttb hbscrb rcthbr bcrrbt bbrbbct hrbsct rrcbbt bhrbtr"],
 ["Dry shoulder",3.77,.67,3.23,"hbbbrt bbrbbb htrrbkb rbhrbtt bbbrrbs bbrthsb kbbrhbt brbbkbr"],
 ["The lock queue",5.38,.63,3.49,"hhtstrb cbcctrb bkrtkbb rcrhttb bbrhbtb cbbcrbr bhrsbtc rhtrbtr"],
 ["No moorings",7.34,.62,3.48,"bcchtrb trhbsrt kkktrbk ccrtbct rbhtbbt hrtbccr ckbkrrb hrbrtsb"],
 ["Green water",9.85,.59,3.43,"rthstbc brrttbk hbbhtrt bkkbkkt cttrhbb hsrcbtb bcrchrr ccbrrtk"],
 ["The last gate",9.02,.60,3.26,"crhbbtr bkktkkb tcbrsrt crrbbtr ccbhbbt hXtrrtt bkbrtkb ttrksctb ttctbbcbrt"]
]
static func definition()->Dictionary:
	var roster:=Base.CONVOY.duplicate(true)
	roster.X.merge({"hp":588,"machine":"tug","name":"Gate tug","hint":"Opens all gates. Pump one bank or spill early."},true)
	roster.k.hint="Cuts across the inlet. Flies high from wave 8."
	roster.t={"type":"tender","name":"Amphibious tender","hint":"Slips past traffic on a flooded shoulder.","hp":120,"speed":3.62,"length":1.85,"reward":2,"damage":2,"afloat":false,"water_speed":5.25}
	var waves:=[]
	for row in TRAINS:
		waves.append({"name":row[0],"scale":row[1],"spacing":row[2],"gap":row[3],"formation":row[4]})
	return {
		"rules":preload("res://src/rules/tidal.gd"),
		"id":"coast","title":"Low Tide Works","start":SITES[0],"sites":SITES,"backdrop":"res://src/coast.gd",
		"depot":ROAD.back(),"road":ROAD,"shoulder":.98,"shoulder_run":6,
		"sky":[ROAD[0],Vector2(-16,-4),Vector2(-9,-2),Vector2(-3,4),Vector2(5,4.5),Vector2(14,1),ROAD.back()],
		"ridge":[ROAD[0],Vector2(-16,-5),Vector2(-8,-4),Vector2(1,1),Vector2(8,1.8),Vector2(16,2.7),ROAD.back()],
		"high_from":8,"soft":SOFT_ZONES,"grates":SPILL_SITES,"outside":"Beyond the sea wall",
		"scenery":SCENERY,"blocks":[0,1,2,3,4,6,11],"rocks":[],"reservoir":Vector2.ZERO,"basin":Vector2.ZERO,
		"bounds":Rect2(-25.7,-11.7,51.4,23.4),"clearance":2.1,
		"waves":waves,"convoy":roster,"equipment":{"outfall":true,"restriction":"dry","relief":90,"pockets":POCKETS,"sides":SIDES,
			"tool":{"key":"C","label":"PUMP","guide":"Dry one numbered bank for 16 s each wave.","hint":"Choose a bank to keep dry"}},
		"palette":{"foam":Color("b2ccbb"),"estuary":Color("2d695c"),"iron":Color("33494b")},
		"star_water":13,"goal":0,"objective":"NO TENDER LEAKS"
	}
