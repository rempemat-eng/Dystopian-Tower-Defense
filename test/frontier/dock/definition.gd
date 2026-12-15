extends RefCounted
const Game:=preload("res://src/game.gd")
# High wharf at left carries the ferry road. The check platform at -5
# lowers one cab at a time onto the sunken floor of the old basin.
const TRESTLE:=[
	Vector2(-31.,2.15),Vector2(-24.,2.15),Vector2(-17.,2.15),Vector2(-11.,2.15),
	Vector2(-7.5,2.15),Vector2(-5.,2.15),Vector2(-2.5,2.15),Vector2(1.7,2.15),Vector2(6.,2.15)]
const QUAY:=[
	Vector2(-31.,-7.03),Vector2(-24.,-7.11),Vector2(-20.1,-7.2),Vector2(-17.4,-6.79),
	Vector2(-15.1,-5.24),Vector2(-12.4,-4.32),Vector2(-9.33,-4.28),Vector2(-5.43,-4.77),
	Vector2(-1.77,-4.38),Vector2(1.32,-3.29),Vector2(2.49,-1.23),Vector2(3.84,.93),Vector2(6.,2.15)]
const OUT:=[
	Vector2(6.,2.15),Vector2(9.8,2.35),Vector2(12.,1.61),Vector2(13.45,-.03),
	Vector2(13.63,-3.),Vector2(14.86,-5.19),Vector2(17.16,-6.18),Vector2(20.24,-6.4),Vector2(23.94,-6.21)]
const PLOTS:=[
	Vector2(7.32,-.4),Vector2(-5.,-1.08),Vector2(-8.6,-1.98),Vector2(-1.72,-.61),
	Vector2(1.66,4.91),Vector2(7.05,5.08),Vector2(10.98,-1.62),Vector2(16.74,-3.1),
	Vector2(18.47,-9.41),Vector2(-14.,-2.36),Vector2(-15.36,-8.13),Vector2(-2.3,-7.84)]
# Capital letters reserve the ferry deck. Ground traffic remains on
# the dry quay, including every Bowser that can leave a rolling load.
const BOOK:=[
	["Amber glass",.81,1.49,3.8,"Lbr rbL br"],
	["Sling ticket",.96,1.27,3.4,"Lbr LrbL hbr"],
	["Salt on the rollers",1.23,1.16,3.6,"hbrL rbL hsrR"],
	["Double bottom",1.58,1.05,3.4,"Lhrb Lbr hsbL rbR"],
	["Return valve",1.98,.95,3.3,"hLsrb Rbbr Lhr bhsLrr"],
	["White oil",2.42,.89,3.38,"LhLrb hsrL bbhrrr rrLhs"],
	["Deadweight",2.78,.94,3.28,"hhLs rbhr rrLbLhr shhR bLr"],
	["Slipping the clutch",3.32,.79,3.1,"Lbhrb rrbL hhhrrs rbLrL hbsrb"],
	["Six short blasts",3.73,.78,3.08,"Lhbhr hLrsb LbrbL hsbr hLrrhbr Rbrs"],
	["Workshop afloat",4.13,.84,3.13,"Lhbrh Lrbs LWhhs bLrhr sLbr hbLhr"]]
const SHOPS=preload("res://test/frontier/dock/shops.gd").SHOPS
const SITE=preload("res://test/frontier/dock/rules.gd")

class Dock extends Game:
	func _advance_vehicle(e:Dictionary,next:float):
		# A shunt can reach the deck lip but cannot cross an empty pit.
		super._advance_vehicle(e,rules.admit(self,e,next) if e.grade==0 else next)
	func _position(e:Dictionary):
		super._position(e)
		if e.grade==0:
			e.height=rules.rise(e)
	func on_trestle(point:Vector2)->bool:
		return point.x< -6.25 and absf(point.y-2.15)<1.5
	func use_spill(point:Vector2)->bool:
		# Deck steel is dry. Wash only the road under the transfer.
		return not on_trestle(point) and super.use_spill(point)

static func make(mode:=1)->Game:
	var roster:Dictionary=Game.CONVOY.duplicate(true)
	roster.l={"type":"sling","name":"Sling carrier","hp":102,"speed":3.03,"length":1.99,"reward":2,"damage":4,"secured":true}
	roster.w={"type":"shop","name":"Floating workshop","hp":570,"speed":2.21,"length":3.42,"reward":16,"damage":15,"halves":2}
	var shifts:=[]
	for row in BOOK:
		var letters:String=row[4]
		var grades:=""
		for ch in letters:grades+="0" if ch!=ch.to_lower() else "1"
		shifts.append({"name":row[0],"scale":row[1],"spacing":row[2],"gap":row[3],"formation":letters.to_lower(),"grades":grades})
	var sky:=[QUAY[0],Vector2(3.,-4.),OUT.back()]
	var spec:={
		"rules":SITE,"traffic":preload("res://src/rules/junction.gd"),
		"backdrop":"res://test/frontier/dock/scenery.gd",
		"id":"dock","title":"Dry Dock 12","start":PLOTS.front(),"sites":PLOTS,
		"depot":OUT.back(),"road":TRESTLE,"lower":QUAY,"out":OUT,"shoulder":.99,"shoulder_run":3,
		"sky":sky,"ridge":sky,"high_from":9,"soft":[],"grates":[7*18,10*18,14*18],
		"scenery":SHOPS,"blocks":range(SHOPS.size()),"rocks":[],"reservoir":Vector2.ZERO,"basin":Vector2.ZERO,
		"bounds":Rect2(-25.5,-11.3,51.,22.9),"clearance":1.99,"waves":shifts,"convoy":roster,
		"equipment":{"numbered":true,"relief":81,"relief_end":84,"late_from":8,"late_hp":1.045},"palette":{},"star_water":10,"goal":14,"objective":"STRIP 14 SLINGS"}
	var g:=Dock.new(0,mode,0,spec)
	g.reserve_id="fuel"
	g.scrap=213
	g.loadout=["repeater","sight","mortar","watch","pitch"]
	return g
