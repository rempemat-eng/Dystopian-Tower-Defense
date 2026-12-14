extends RefCounted
# Branches end at a weighbridge. The first common spline sample is at 0 m.
const TOP=[Vector2(-30,-11),Vector2(-23,-9),Vector2(-19,-5),Vector2(-15,-5),Vector2(-10,-10),Vector2(-5,-9),Vector2(0,-3)]
const LOW=[Vector2(30,-8),Vector2(23,-9),Vector2(19,-4),Vector2(14,-10),Vector2(10,-11),Vector2(5,-6),Vector2(0,-3)]
# A spiral cut would hide the scale behind the rock face. Two level
# benches let a single tower cover a fast descent and a slow return.
const SHARED=[Vector2(0,-3),Vector2(0,-1.1),Vector2(-2,0),Vector2(-6,0),Vector2(-10,0),
	Vector2(-12.4,.8),Vector2(-13.5,2.6),Vector2(-12.5,4.45),Vector2(-10,5),
	Vector2(-5,5),Vector2(0,5),Vector2(5,5),Vector2(9,5),Vector2(11.8,5.85),
	Vector2(13,8),Vector2(11.6,10.25),Vector2(9,11),Vector2(4,11),Vector2(-2,11),
	Vector2(-8,11),Vector2(-14,11),Vector2(-20,11)]
const FAN=Vector2(3,0)
const START=Vector2(-2.75,-2.25)
const SOFT_ZONES=[Vector2i(39,67),Vector2i(151,185),Vector2i(310,349)]
const SPILL_SITES=[76,119,357]
const Base=preload("res://src/maps/deadwater.gd")
const SCENERY=[
	["kiln",Vector2(-19.35,2.15),Vector2(2.05,1.37),0.],
	["conveyor",Vector2(-24,1.90),Vector2(2.65,.61),0.],
	["crusher",Vector2(-9,-4.55),Vector2(1.54,1.05),0.],
	["cut",Vector2(14,-2),Vector2(2.86,1.86),0.],
	["gantry",Vector2(20.82,5.35),Vector2(1.97,1.83),0.],
	["face",Vector2(-16.5,-10.5),Vector2(2.71,.87),0.],
	["depot",Vector2(-20.25,11),Vector2(1.85,1.81),0.],
	["slaker",Vector2(21.75,.5),Vector2(3.6,1.56),0.],
	["stack",Vector2(17.95,9.7),Vector2(3.12,1.57),0.],
	["duct",Vector2(-21.12,6.5),Vector2(3.41,1.16),0.],
	["head",Vector2(.6,-10.7),Vector2(3.2,1.51),0.],
	["terrace",Vector2(10.96,2),Vector2(3.73,1.33),0.],
	["tailings",Vector2(-23.24,-3.23),Vector2(2.54,1.29),0.]
]
# Dispatch sheet. Upper case enters on the high grade, lower case on the
# rail grade. Each space leaves a working gap between the pair of trains.
const TRAINS=[
	["Gate check",.69,1.22,4.0,"BBb rrb BBrr bbRBB rbRBb RbrBr"],
	["White load",.89,1.00,3.95,"TBRbb hrbr TBrbb Hrrtb BBbrh rbRrr"],
	["Sling shift",1.21,.93,3.9,"HBrbsb thrsbb rTrBHB hrSbbb TBrbbr hrbsRR"],
	["High wire",1.77,.82,4.0,"RTkbkB hRrbTB BbHrsbb rkkrTb hRbBrk BbrtRS bHkrbk"],
	["Runaway grade",2.49,.73,3.95,"bBBrbbr thBBbR hTbrbBR rbbbsRb TBrRBBb rHBbsrr bbtbHBb RbKkbRb"],
	["Under the belt",3.25,.70,3.6,"CrTBrb cBhsrB CTbcbrb Rccbrb HbbcrrT crHTcbr kkbcrBB cthbBrs"],
	["Scale queue",5.64,.65,3.6,"HhTrrbc CrsrbcB HcrRbTB ccrBtkb bbrrhSB rthbrCB CrbRRrb hRctbrs"],
	["Blind siding",6.63,.61,3.45,"TbrthSB rTHrrctb TBkrkbrb bbrtHbc TrbrrBt bctHbsb rTcBThbr BbcrTrrb"],
	["Night freight",8.47,.58,3.40,"brTHBcbr KkRbrct TCHbrssr cBrkkrb rbThBrbb rCBtcBrb kkbrrbC cTrhbrsb"],
	["Last firing",8.13,.61,3.55,"TchrbrB rrhTBbc KkbRRTbb HRsscBrc crHBhbrb bthXBrbr crTHrcsb hTTshhrc"]
]

static func definition() -> Dictionary:
	var roster:=Base.CONVOY.duplicate(true)
	roster.X.merge({"hp":424,"machine":"rake","name":"Kiln rake","hint":"Scours both grades. Aim the fan at the merge."},true)
	roster.t={"type":"tipper","hp":136,"speed":2.7,"length":2.15,"reward":3,"damage":3}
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
		"sites":[START,Vector2(-2,2.32),Vector2(-6.8,2.58),Vector2(2,7.73),Vector2(-9,8),
			Vector2(-5.5,7.88),Vector2(8,8),Vector2(-10,2.4),Vector2(-13,8),Vector2(1,2.8),
			Vector2(-.25,-6.91),Vector2(-4.3,2.45),Vector2(-14.6,-2.36),Vector2(4.8,2.61),
			Vector2(-2,8),Vector2(5,8)],
		"depot":SHARED.back(),"road":TOP,"lower":LOW,"out":SHARED,"shoulder":.98,"shoulder_run":5,
		"sky":[TOP[0],Vector2(-18,-8),Vector2(-10,-5),Vector2(-3,0),Vector2(-4,4),Vector2(-11,8),SHARED.back()],
		"ridge":[TOP[0],Vector2(-17,-9),Vector2(-6,-8),Vector2(1,-3),Vector2(0,4),Vector2(-7,7),Vector2(-13,8),SHARED.back()],
		"high_from":8,"soft":SOFT_ZONES,"grates":SPILL_SITES,
		"scenery":SCENERY,"blocks":[0,2,4,5,6,7,8,10,11,12],"rocks":[],"reservoir":Vector2.ZERO,"basin":Vector2.ZERO,
		"bounds":Rect2(-24.75,-10.85,49.5,21.6),"clearance":1.94,
		"waves":waves,"convoy":roster,"equipment":{"restriction":"fixed","relief":61,"relief_end":97,"fan":{"x":FAN.x,"z":FAN.y,"angle":2.7}},
		"palette":{"chalk":Color("b9bdae"),"slate":Color("637579"),"amber":Color("ffac3e"),"blue":Color("156088"),"sky":Color("62eacd")},
		"star_water":11,"goal":0,"objective":"NO LEAKS IN WAVE 10"
	}
