extends RefCounted
# Branches end at a weighbridge. The first common spline sample is at 0 m.
const TOP=[Vector2(-22,-4.7),Vector2(-17,-4.0),Vector2(-13,-6.0),Vector2(-10,-5.7),Vector2(-8,-3.6),Vector2(-6.5,-1.9),Vector2(-3,-.3)]
const LOW=[Vector2(-22,4.7),Vector2(-17,3.0),Vector2(-14,3.6),Vector2(-11.5,6.0),Vector2(-8,5.9),Vector2(-5.6,3.9),Vector2(-3,-.3)]
const SHARED=[Vector2(-3,-.3),Vector2(-.6,-.65),Vector2(1.7,-2.8),Vector2(2.1,-5.25),Vector2(4.3,-6.85),Vector2(6.9,-6.6),Vector2(8.1,-4.4),Vector2(7.4,-2),Vector2(4.4,1.2),Vector2(3.7,4.0),Vector2(5.6,6.1),Vector2(8.6,6.35),Vector2(11.45,4.8),Vector2(12.4,1.7),Vector2(12.25,-2.9),Vector2(14.6,-4.5),Vector2(17.6,-3.7)]
const FAN=Vector2(-3.7,-3.5)
const START=Vector2(-.45,1.8)
const SOFT_ZONES=[Vector2i(39,67),Vector2i(180,218),Vector2i(320,350)]
const SPILL_SITES=[76,153,300]
const Base=preload("res://src/maps/deadwater.gd")
const SCENERY=[
	["kiln",Vector2(-11.65,.15),Vector2(2.05,1.37),0.],
	["conveyor",Vector2(-16.3,-.1),Vector2(2.65,.61),0.],
	["crusher",Vector2(-3,-7.53),Vector2(1.54,1.05),0.],
	["cut",Vector2(-1,7.4),Vector2(2.86,1.86),0.],
	["gantry",Vector2(16.82,5.35),Vector2(1.97,1.83),0.],
	["face",Vector2(13.82,-8.32),Vector2(2.71,.87),0.],
	["depot",Vector2(17.85,-3.7),Vector2(1.85,1.81),0.]
]
# Dispatch sheet. Upper case enters on the high grade, lower case on the
# rail grade. Each space leaves a working gap between the pair of trains.
const TRAINS=[
	["Gate check",.69,1.22,5.5,"BBb rrb BBrr bbRBB rbRBb RbrBr"],
	["White load",.89,1.00,5.4,"TBRbb hrbr TBrbb Hrrtb BBbrh rbRrr"],
	["Sling shift",1.21,.93,5.3,"HBrbsb thrsbb rTrBHB hrSbbb TBrbbr hrbsRR"],
	["High wire",1.77,.82,5.5,"RTkbkB hRrbTB BbHrsbb rkkrTb hRbBrk BbrtRS bHkrbk"],
	["Runaway grade",2.49,.73,5.4,"bBBrbbr thBBbR hTbrbBR rbbbsRb TBrRBBb rHBbsrr bbtbHBb RbKkbRb"],
	["Under the belt",3.25,.70,5.1,"CrTBrb cBhsrB CTbcbrb Rccbrb HbbcrrT crHTcbr kkbcrBB cthbBrs"],
	["Scale queue",5.64,.65,5.1,"HhTrrbc CrsrbcB HcrRbTB ccrBtkb bbrrhSB rthbrCB CrbRRrb hRctbrs"],
	["Blind siding",6.63,.61,4.95,"TbrthSB rTHrrctb TBkrkbrb bbrtHbc TrbrrBt bctHbsb rTcBThbr BbcrTrrb"],
	["Night freight",8.47,.58,4.90,"brTHBcbr KkRbrct TCHbrssr cBrkkrb rbThBrbb rCBtcBrb kkbrrbC cTrhbrsb"],
	["Last firing",8.13,.61,5.0,"TchrbrB rrhTBbc KkbRRTbb HRsscBrc crHBhbrb bthXBrbr crTHrcsb hTTshhrc"]
]

static func definition() -> Dictionary:
	var roster:=Base.CONVOY.duplicate(true)
	roster.X.merge({"hp":590,"machine":"rake","name":"Kiln rake","hint":"Scours both grades. Aim the fan at the merge."},true)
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
		"sites":[START,Vector2(-6.57,.50),Vector2(4.64,-3.5),Vector2(7.3,2.38),
			Vector2(-.42,-4.61),Vector2(10.05,-1.25),Vector2(9.2,3.28),Vector2(-7.45,1.69),
			Vector2(-.24,4.41),Vector2(14.95,-1.4),Vector2(4.33,-1.8),Vector2(-8.5,-.37),
			Vector2(-10.18,3.27),Vector2(1.68,1.1),Vector2(-1.38,-2.89),Vector2(14.62,2.00)],
		"depot":SHARED.back(),"road":TOP,"lower":LOW,"out":SHARED,"shoulder":.98,"shoulder_run":5,
		"sky":[TOP[0],Vector2(-16,-3.8),Vector2(-11,-2),Vector2(-4,.22),Vector2(1,.8),Vector2(9,-1),Vector2(13,-1),SHARED.back()],
		"ridge":[TOP[0],Vector2(-16,-5.9),Vector2(-10,-3),Vector2(-6,-3.8),Vector2(0,-2.2),Vector2(8,-5.5),Vector2(12,-6),SHARED.back()],
		"high_from":8,"soft":SOFT_ZONES,"grates":SPILL_SITES,
		"scenery":SCENERY,"blocks":[0,2,4,5,6],"rocks":[],"reservoir":Vector2.ZERO,"basin":Vector2.ZERO,
		"bounds":Rect2(-18.35,-8.35,36.7,16.78),"clearance":1.94,
		"waves":waves,"convoy":roster,"equipment":{"restriction":"fixed","relief":61,"relief_end":97,"fan":{"x":FAN.x,"z":FAN.y,"angle":2.7}},
		"palette":{"chalk":Color("b9bdae"),"slate":Color("556669"),"amber":Color("ffac3e"),"blue":Color("156088"),"sky":Color("62eacd")},
		"star_water":11,"goal":0,"objective":"NO LEAKS IN WAVE 10"
	}
