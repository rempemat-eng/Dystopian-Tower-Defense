extends RefCounted
## Cinder road from the north railhead below the heating plant. The
## corners turn along the two return ponds to keep the spurs on dry land.
const Game=preload("res://src/game.gd")
const NORTH:=Vector2(5.,-4.9)
const SOUTH:=Vector2(-6.,4.7)
const RADII:=Vector2(4.,1.9)
const ROAD:=[
	Vector2(-31.,-8.6),Vector2(-23.,-8.7),Vector2(-17.8,-9.6),Vector2(-9.4,-9.3),
	Vector2(.1,-9.6),Vector2(9.4,-9.24),Vector2(14.7,-8.51),Vector2(17.88,-6.43),
	Vector2(18.14,-3.76),Vector2(16.26,-1.44),Vector2(12.,-.98),
	Vector2(4.,-.72),Vector2(-4.,.37),Vector2(-11.3,.49),Vector2(-14.76,.95),
	Vector2(-16.88,2.77),Vector2(-16.87,5.48),Vector2(-14.98,7.99),
	Vector2(-11.14,9.12),Vector2(-5.4,9.03),Vector2(1.71,8.52),Vector2(9.3,8.3),
	Vector2(14.75,7.53),Vector2(17.72,5.28),Vector2(20.37,4.53),Vector2(24.2,4.45)]
const SITES:=[Vector2(12.88,-5.0),Vector2(-13.1,-3.04),Vector2(-6.3,-6.14),Vector2(-1.88,-3.58),
	Vector2(15.23,-4.76),Vector2(8.67,2.1),Vector2(4.72,2.41),Vector2(.44,5.61),
	Vector2(-12.57,3.58),Vector2(14.43,3.31),Vector2(19.49,1.51)]
const GRATES:=[95,218,341]
const SHOPS:=[
	["heat",Vector2(-21.7,-3.6),Vector2(4.34,2.52),0.],
	["barn",Vector2(-23.3,4.35),Vector2(3.21,2.06),0.],
	["fuel",Vector2(23.71,-4.8),Vector2(3.09,4.67),0.],
	["annex",Vector2(22.9,9.42),Vector2(2.94,1.71),0.],
	["ridge",Vector2(-9.65,-4.18),Vector2(1.47,1.31),0.],
	["return",Vector2(11.45,3.8),Vector2(.94,1.13),0.],
	["copse",Vector2(-22.8,9.95),Vector2(4.5,2.25),0.],
	["main",Vector2(-20.35,1.28),Vector2(1.12,.47),0.]]
const BOOK:=[
	["Cinder run",1.01,1.34,3.8,"brb bbr rbb"],
	["Loose return",1.29,1.27,3.7,"vrb hbr vbrb"],
	["West sump",1.61,1.19,3.7,"hsvb rhrb vsbb"],
	["Drain key",1.92,1.15,3.4,"rvbr bhsr vhbb hsr"],
	["Frost pocket",2.34,1.04,3.5,"vhh brbr hsvbb rhv"],
	["Beyond the bend",2.69,.99,3.2,"bhsv rbbv hrbr vhs rrbb"],
	["Second watch",3.17,.92,3.2,"hrvb bvrsb vhhr bbrv hsr"],
	["Night spill",3.72,.88,3.1,"vhsv hbrbb hvh rbrv hsbb"],
	["Ice on the sill",4.29,.87,3.02,"bbvrb hvhsb hsbvr vhrb bbhsv"],
	["Last boiler charge",4.45,.85,3.12,"vbhr vhhbs vhBbr bbbvr hvhsb rrbb"]]
class Shift extends Game:
	# Leave the east side of the frost foot open for a return barrel.
	# Reserve it before hiring so a later fitting always has clearance.
	const BARREL:=Vector2(.27,0.)

	func site_reason(at:Vector2,key:String,installed:=false)->String:
		var result:=super.site_reason(at,key,installed)
		if result:return result
		if key=="condenser" and map.reason(at+BARREL):return "Leave room for the barrel"
		for post in towers:
			var gap:=at-Vector2(post.x,post.z)
			if post.type=="condenser" and (gap-BARREL).length()<TOWER_SPACING:return "Keep the barrel clear"
			if key=="condenser" and (gap+BARREL).length()<TOWER_SPACING:return "Leave room for the barrel"
		return ""

	func _collect(id:int,reel:Dictionary)->bool:
		# Only a direct pickup that interrupts a working recovery cable
		# buys a drip ticket. The Relief sweep skips all claimed loads.
		var w:=_wreck(id)
		var contested_pull:bool=reel.is_empty() and w.get("owner",-1)>=0
		if not super._collect(id,reel):return false
		if contested_pull:rules.drip(self,w)
		return true

static func make(mode:=1)->Game:
	var roster:=Game.CONVOY.duplicate(true)
	roster.v={"type":"flush","name":"Service van","hp":101,"speed":3.47,"length":1.8,"reward":4,"damage":2}
	roster.B={"type":"boiler","name":"Travelling boiler","hp":524,"speed":2.35,"length":2.45,"reward":15,"damage":16}
	var shifts:=[]
	for row in BOOK:
		shifts.append({"name":row[0],"scale":row[1],"spacing":row[2],"gap":row[3],"formation":row[4]})
	# No flyable conditions at the return ponds. Preserve a legal flight
	# path for shared survey calculations without dispatching a Glider.
	var spec:={
		"id":"thaw","title":"The thaw line","start":SITES.front(),"sites":SITES,
		"rules":preload("res://test/frontier/thaw/returns.gd"),
		"backdrop":"res://test/frontier/thaw/scenery.gd",
		"depot":ROAD.back(),"road":ROAD,"shoulder":1.03,"shoulder_run":4,
		"sky":ROAD,"ridge":ROAD,"high_from":9,"soft":[],"grates":GRATES,
		"scenery":SHOPS,"blocks":[0,1,2,3],"rocks":[],"reservoir":Vector2.ZERO,"basin":Vector2.ZERO,
		"bounds":Rect2(-25.2,-11.2,50.4,22.64),"clearance":2.12,"waves":shifts,"convoy":roster,
		"equipment":{"relief":75,"relief_end":82,"late_from":6,"late_hp":1.04},"palette":{},
		"star_water":10,"goal":3,"objective":"STOP THREE PURGES"}
	var g:=Shift.new(0,mode,0,spec)
	g.reserve_id="oil"
	g.scrap=318
	g.loadout=["repeater","winch","sight","mortar","comb"]
	return g
