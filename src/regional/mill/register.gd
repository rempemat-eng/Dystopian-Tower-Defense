extends RefCounted
## Waste paper comes in by the west sorting yard. Loaded drays take
## two returns to dry both faces. Empty tubs use the north freight road.
const Game=preload("res://src/game.gd")
const RETURN:=[
	Vector2(-31,-3.35),Vector2(-24,-3.63),Vector2(-20,-3.25),Vector2(-16,-3.14),
	Vector2(2.5,-3.1),Vector2(6.,-2.88),Vector2(8.2,-1.36),Vector2(8.37,.72),
	Vector2(6.5,2.24),Vector2(3.7,2.46),Vector2(-10.3,2.46),
	Vector2(-13.7,2.66),Vector2(-15.97,4.19),Vector2(-16.37,6.24),Vector2(-15.15,8.11),
	Vector2(-12.55,9.01),Vector2(-6.2,8.76),Vector2(5.16,9.26),Vector2(10.11,8.47),
	Vector2(14.58,5.21),Vector2(17.42,2.74),Vector2(19.3,1.34)]
const FREIGHT:=[
	Vector2(-31,-10.34),Vector2(-24.4,-10.12),Vector2(-19.24,-9.19),Vector2(-15,-9.08),
	Vector2(1.57,-9.22),Vector2(7.24,-8.93),Vector2(10.41,-8.12),
	Vector2(13.06,-6.25),Vector2(14.84,-3.57),Vector2(16.29,-1.21),Vector2(19.3,1.34)]
const CISTERN:=[Vector2(19.3,1.34),Vector2(21.64,1.28),Vector2(24.4,.92)]
const SITES:=[Vector2(-8.9,-6.08),Vector2(-10.,-.28),Vector2(-5.96,-6.),Vector2(-3.,-6.15),
	Vector2(.5,-5.96),Vector2(-6.26,-.11),Vector2(11.34,-.47),Vector2(17.34,-4.69),
	Vector2(20.83,-1.34),Vector2(4.,5.84),Vector2(-14.,-6.05)]
const SHOPS:=[
	["pulp",Vector2(-22.3,3.34),Vector2(3.5,3.75),0.],
	["press",Vector2(-11.96,5.63),Vector2(1.75,1.2),0.],
	["service",Vector2(-7.68,5.69),Vector2(2.02,1.14),0.],
	["stacks",Vector2(8.51,-5.74),Vector2(1.91,.86),0.],
	["service",Vector2(-21.26,-6.49),Vector2(2.1,1.12),0.],
	["mill",Vector2(23.37,-7.92),Vector2(3.57,2.5),0.],
	["water",Vector2(23.02,5.82),Vector2(2.76,2.03),0.],
	["paper",Vector2(-18.27,10.62),Vector2(3.03,.82),0.],
	["press",Vector2(-3.34,5.67),Vector2(1.78,1.19),0.],
	["stacks",Vector2(.42,5.83),Vector2(1.47,.85),0.],
	["wash",Vector2(-24.99,9.38),Vector2(1.43,1.47),0.],
	["feed",Vector2(13.86,10.27),Vector2(1.31,1.31),0.],
	["intake",Vector2(24.7,1.),Vector2(1.17,1.87),0.],
	["supply",Vector2(20.14,5.71),Vector2(.76,.46),0.]]
# Capitals carry a north-court docket. Lower case enters sorting.
const BOOK:=[
	["Dry stock",.69,1.46,3.2,"dBr dDrr bRdr"],
	["Under canvas",.78,1.31,3.2,"Dddr Hrbr BdDrB dhs"],
	["Spare axles",.91,1.18,3.4,"hvDr DRb HDV hdvRs"],
	["Second face",1.04,1.19,3.3,"Dhvbr hdvRs HVdr BdbrD"],
	["Ream by ream",1.19,1.13,3.3,"brHVS ddrsd BDRbd hvsdD"],
	["Outside shift",1.42,1.04,3.5,"DDrRD HVdvs dDddr HVRbd"],
	["Double feed",1.64,1.02,3.4,"hdvDR HVdRs dDBrb bHVSd hvdR"],
	["Break in the web",1.9,.97,3.1,"DrrbD hvdSD HVSbr hHvdVs dDDrr"],
	["Night haul",2.14,.94,3.25,"hvdDR HVdDb rDdsb HVSrr HDVSb BDhv"],
	["Last impression",2.28,.92,3.8,"hdvsR HVddr ddFRb HDVSr BHVdr hdvD"]]

static func make(difficulty:=1)->Game:
	var g:=Game.new(0,difficulty,0,definition())
	g.scrap=224
	g.loadout=["repeater","comb","sight","winch","mortar"]
	return g

static func definition()->Dictionary:
	var roster:=Game.CONVOY.duplicate(true)
	roster.d={"type":"dray","name":"Covered dray","hp":92,"speed":3.75,"length":1.72,"reward":3,"damage":2}
	roster.v={"type":"service","name":"Patch balloon","windborne":true,"lee":-4.49,"hp":57,"speed":2.96,"length":1.84,"reward":3,"damage":2}
	roster.f={"type":"press","name":"Felt press","hp":545,"speed":2.47,"length":2.54,"reward":12,"damage":10}
	var shifts:=[]
	for row in BOOK:
		var letters:String=row[4]
		var grades:=""
		for ch in letters:grades+="1" if ch!=ch.to_lower() else "0"
		shifts.append({"name":row[0],"scale":row[1],"spacing":row[2],"gap":row[3],"formation":letters.to_lower(),"grades":grades})
	var sky:=[FREIGHT[0],Vector2(5.,-6.),CISTERN.back()]
	return {
		"rules":preload("res://src/regional/mill/shutters.gd"),
		"traffic":preload("res://src/rules/junction.gd"),
		"backdrop":"res://src/regional/mill/scenery.gd",
		"id":"mill","title":"Rag mill","start":SITES.front(),"sites":SITES,
		"depot":CISTERN.back(),"road":RETURN,"lower":FREIGHT,"out":CISTERN,"shoulder":.98,"shoulder_run":3,
		"sky":sky,"ridge":sky,"high_from":9,"soft":[],"grates":[144,224,311],
		"scenery":SHOPS,"blocks":[0,1,2,3,4,5,6,7,8,9,10,11],"rocks":[],"reservoir":Vector2.ZERO,"basin":Vector2.ZERO,
		"bounds":Rect2(-25.,-11.37,50.,22.94),"clearance":1.97,"waves":shifts,"convoy":roster,
		"equipment":{"relief":81,"relief_end":91},"palette":{},"star_water":10,"goal":2,"objective":"STOP TWO REPAIRS"}
