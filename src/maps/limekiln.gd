extends RefCounted
const PLAY_FOCUS := Vector2(-1.4,.25)
# The spur and rail approach end at the same station. The common road
# has a straight run onto the scale before the turn by the kiln.
const TOP := [
	Vector2(-31.3, -10.0), Vector2(-23.0, -9.36), Vector2(-19.0, -9.26), Vector2(-16.0, -9.23),
	Vector2(-11.0, -9.16), Vector2(-8.0, -9.101), Vector2(-5.5, -8.95), Vector2(-3.197, -8.297),
	Vector2(-1.426, -7.155), Vector2(-0.853, -5.871), Vector2(-1.072, -4.608), Vector2(-2.0, -3.25),
]
const LOW := [
	Vector2(32.1, -10.86), Vector2(22.3, -9.99), Vector2(18.74, -9.39), Vector2(16.24, -8.94),
	Vector2(14.09, -8.61), Vector2(12.0, -8.29), Vector2(9.94, -7.98), Vector2(8.11, -7.51),
	Vector2(6.615, -6.991), Vector2(3.727, -5.781), Vector2(0.855, -4.536), Vector2(-2.0, -3.25),
]
const SHARED := [
	Vector2(-2.0, -3.25), Vector2(-4.104, -2.302), Vector2(-6.17, -1.333), Vector2(-8.37, -0.599),
	Vector2(-10.438, 0.771), Vector2(-11.234, 2.903), Vector2(-10.548, 4.654), Vector2(-8.487, 5.706),
	Vector2(-5.981, 5.426), Vector2(-3.811, 4.884), Vector2(-1.527, 4.616), Vector2(0.764, 4.313),
	Vector2(3.048, 4.019), Vector2(5.336, 3.766), Vector2(7.55, 3.475), Vector2(10.061, 3.12),
	Vector2(12.458, 3.852), Vector2(13.706, 5.449), Vector2(13.811, 7.708), Vector2(12.727, 9.4),
	Vector2(10.479, 10.312), Vector2(7.885, 10.147), Vector2(5.686, 10.001), Vector2(3.386, 10.067),
	Vector2(1.084, 10.073), Vector2(-1.221, 10.085), Vector2(-3.525, 10.132), Vector2(-5.825, 10.243),
	Vector2(-8.121, 10.423), Vector2(-10.414, 10.661), Vector2(-12.704, 10.939), Vector2(-14.996, 11.177),
	Vector2(-17.295, 11.271), Vector2(-19.6, 11.24),
]
const DROUGHT_BONUS := 8
const FAN := Vector2(1.9,-.59)
const START := Vector2(-3.84,-5.69)
const SOFT_ZONES := [Vector2i(46,69),Vector2i(249,278),Vector2i(406,443)]
const SPILL_SITES := [119,202,546]
const Base=preload("res://src/maps/deadwater.gd")
# The enamel service number and its projected keep-clear area share
# exactly the same roof pitch and survey datum.
const SWITCH:=Vector2(-18.11,-4.09)
const HOUSE_SCALE:=Vector3(1.,.82,1.)
const PLATE_CENTER:=Vector3(-1.304,2.755,.635)*HOUSE_SCALE
const PLATE_X:=Vector3(.793,0.,0.)
const PLATE_Z:=Vector3(0.,-.087,.298)*1.072*HOUSE_SCALE
const SCENERY=[
	["kiln",Vector2(-19.35,.54),Vector2(2.06,1.37),0.],
	["conveyor",Vector2(-24,.42),Vector2(2.65,.72),0.],
	["crusher",Vector2(-11,-4.72),Vector2(1.6,1.05),0.],
	["cut",Vector2(13.27,-2.38),Vector2(2.86,1.86),0.],
	["gantry",Vector2(19,9.87),Vector2(1.98,1.83),0.],
	["face",Vector2(4.89,-10.4),Vector2(2.71,.87),0.],
	["depot",Vector2(-22.8,14.04),Vector2(2.06,1.24),0.],
	["slaker",Vector2(22.37,-3.67),Vector2(3.6,1.56),0.],
	["stack",Vector2(25.5,4.12),Vector2(3.12,1.57),0.],
	["duct",Vector2(-21.12,7.16),Vector2(3.41,1.16),0.],
	["head",SWITCH,Vector2(3.36,1.71),0.],
	["terrace",Vector2(6.73,-1.91),Vector2(3.69,1.38),0.],
	["tailings",Vector2(-23.68,-4.35),Vector2(2.54,1.29),0.],
	["office",Vector2(-7.26,-4.49),Vector2(1.32,.748),0.],
	["tow_bay",Vector2(-3.56,3.32),Vector2(2.91,.62),.151],
	["service",Vector2(-21.32,3.55),Vector2(5.9,1.93),0.],
	["apron",Vector2(21.92,4.34),Vector2(4.65,5.61),0.],
]
# Dispatch sheet. Upper case enters on the high grade, lower case on the
# rail grade. Gliders use the western rim. Spaces leave gaps between trains.
const TRAINS=[
	["Gate check",.69,1.22,4.0,"BBb rrb BBrr bbRBB rbRBb RbrBr"],
	["White load",.89,1.00,3.95,"TBRbb hrbr TBrbb Hrrtb BBbrh rbRrr"],
	["Sling shift",1.21,.93,3.9,"HBrbsb thrsbb rTrBHB hrSbbb TBrbbr hrbsRR"],
	["High wire",1.77,.82,4.0,"RTkbkB hRrbTB BbHrsbb rkkrTb hRbBrk BbrtRS bHkrbk"],
	["Runaway grade",2.49,.73,3.95,"bBBrbbr thBBbR hTbrbBR rbbbsRb TBrRBBb rHBbsrr bbtbHBb RbKkbRb"],
	["Under the belt",3.25,.70,3.6,"CrTBrb cBhsrB CTbcbrb Rccbrb HbbcrrT crHTcbr kkbcrBB cthbBrs"],
	["Scale queue",4.42,.65,3.6,"HhTrrbc CrsrbcB HcrRbTB ccrBtkb bbrrhSB rthbrCB CrbRRrb hRctbrs"],
	["Blind siding",5.78,.61,3.45,"TbrthSB rTHrrctb TBkrkbrb bbrtHbc TrbrrBt bctHbsb rTcBThbr BbcrTrrb"],
	["Night freight",7.69,.58,3.40,"brTHBcbr KkRbrct TCHbrssr cBrkkrb rbThBrbb rCBtcBrb brbrrbC cTrhbrsb"],
	["Last firing",8.84,.61,3.55,"TchrbrB rrhTBbc KkbRRTbb HRsscBrc crHBhbrb bthXBrbr crTHrkksb hTTshhrc"]
]

static func definition() -> Dictionary:
	var roster:=Base.CONVOY.duplicate(true)
	roster.X.merge({"hp":424,"machine":"rake","name":"Kiln rake","hint":"Scours both grades. Aim the fan at the merge."},true)
	roster.t={"type":"tipper","hp":136,"speed":2.7,"length":2.15,"reward":2,"damage":3}
	var waves:=[]
	for row in TRAINS:
		var formation:=""
		var grades:=""
		for ch in row[4]:
			formation+="X" if ch=="X" else ch.to_lower()
			grades+=" " if ch==" " else ("0" if ch==ch.to_upper() or ch=="k" else "1")
		waves.append({"name":row[0],"scale":row[1],"spacing":row[2],"gap":row[3],"formation":formation,"grades":grades})
	return {
		"rules": preload("res://src/rules/limekiln.gd"),
		"traffic": preload("res://src/rules/junction.gd"),
		"outside": "Outside the quarry",
		"id":"limekiln","title":"Limekiln Cut","backdrop":"res://src/quarry.gd","start":START,
		"sites":[START, Vector2(-6.23, 2.10), Vector2(-1.04, 0.64), Vector2(2.22, 7.23),
			Vector2(-9.0, 8.19), Vector2(-5.55, 7.82), Vector2(8.34, 6.83),
			Vector2(-13.97, 1.22), Vector2(-13.0, 8.23), Vector2(11.43, 6.68),
			Vector2(1.24, -7.34), Vector2(-4.77, 0.48), Vector2(-14.42, -1.32),
			Vector2(5.24, 1.49), Vector2(-2.08, 7.45), Vector2(5.02, 7.0)],
		"depot":SHARED.back(),"road":TOP,"lower":LOW,"out":SHARED,"shoulder":.98,"shoulder_run":5,
		"airfield":{"high":.717,"piano_keys":true},
		"sky":[Vector2(-22.48,-11.961),Vector2(-18,-10.58),Vector2(-8,-7.15),Vector2(-2,-3),Vector2(-4,4),Vector2(-11,8.25),Vector2(-16.759,8.616)],
		"ridge":[Vector2(-22.48,-11.961),Vector2(-17,-10.31),Vector2(-6,-8),Vector2(1,-3),Vector2(0,4),Vector2(-7,7),Vector2(-13,8.25),Vector2(-16.759,8.616)],
		"high_from":8,"soft":SOFT_ZONES,"grates":SPILL_SITES,
		"scenery":SCENERY,"blocks":[0,2,4,5,6,7,8,10,11,12,13],"rocks":[],"reservoir":Vector2.ZERO,"basin":Vector2.ZERO,
		"bounds":Rect2(-25.50,-12.78,51.,25.65),"clearance":1.94,
		"waves":waves,"convoy":roster,"equipment":{"restriction":"fixed","sides":[1,-1,-1],"relief":92,"relief_end":100,
			"former_centres":{"head":Vector2(-18.11,-4.9)},"north_warning":46,"warning_station":{406:13}, # East of the pit on the same soft run.
			"late_from":7,"late_hp":1.0+DROUGHT_BONUS*.01,
			"hard_rule":"15 water  •  Escorts  •  +%d%% HP W7+  •  Spill on boss"%DROUGHT_BONUS,
			"fan":{"x":FAN.x,"z":FAN.y,"angle":2.7}},
		"palette":{"chalk":Color("a4aba3"),"slate":Color("5c6c71"),"amber":Color("e4aa54"),"blue":Color("335c6e"),"sky":Color("7fc8b7")},
		"star_water":11,"goal":0,"objective":"NO LEAKS IN WAVES 9–10"
	}
