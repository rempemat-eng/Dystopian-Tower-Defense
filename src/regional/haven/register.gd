extends RefCounted
## Haven, the last green city. Raiders cross the ash flats to two gates in
## the west wall, pass either side of the Lantern park and meet at Fountain
## cross. The boulevard runs over the canal to the seed vault.
## Design stop: not yet part of the campaign.
const Game=preload("res://src/game.gd")
const Reserve=preload("res://src/reserve.gd")
const FORK:=Vector2(4.6,0.)
const NORTH:=[
	Vector2(-31.,-8.6),Vector2(-27.,-9.15),Vector2(-23.2,-8.2),Vector2(-20.6,-5.9),
	Vector2(-17.7,-4.85),Vector2(-15.4,-5.7),Vector2(-14.2,-6.32),Vector2(-12.5,-6.4),
	Vector2(-10.6,-6.4),Vector2(-7.5,-6.5),Vector2(-4.6,-6.4),Vector2(-2.6,-5.9),
	Vector2(-1.1,-4.7),Vector2(-.1,-3.1),Vector2(1.,-1.6),Vector2(2.6,-.6),FORK]
const SOUTH:=[
	Vector2(-31.,9.25),Vector2(-27.,9.6),Vector2(-23.5,8.35),Vector2(-20.6,6.15),
	Vector2(-17.7,5.15),Vector2(-15.4,6.1),Vector2(-14.2,6.72),Vector2(-12.5,6.8),
	Vector2(-10.6,6.8),Vector2(-7.5,6.9),Vector2(-4.6,6.9),Vector2(-2.6,6.3),
	Vector2(-1.1,5.),Vector2(-.1,3.3),Vector2(1.,1.7),Vector2(2.6,.6),FORK]
const BOULEVARD:=[FORK,Vector2(7.2,0.),Vector2(9.6,0.),Vector2(12.,0.),Vector2(15.,0.),Vector2(18.6,0.)]
const SITES:=[
	Vector2(-5.2,-3.4),Vector2(6.8,-2.6),Vector2(-9.2,3.6),Vector2(13.4,2.6),
	Vector2(-19.2,-.2),Vector2(-9.,-8.7),Vector2(-2.4,.2),Vector2(-4.8,9.1),
	Vector2(-16.4,-1.9),Vector2(6.8,2.6),Vector2(-9.2,-3.3),Vector2(-4.8,-8.8),
	Vector2(-16.6,2.4),Vector2(13.4,-2.6),Vector2(-9.,9.),Vector2(-5.,3.7),
	Vector2(-.6,-8.),Vector2(-.6,8.2)]
const GATES:=[-6.4,6.8]
const POND:=Vector2(-6.6,.2)
# Gravel walks from the park corners to the fountain plaza.
const WALKS:=[Vector2(-11.,-2.6),Vector2(-11.,3.),Vector2(-1.2,-1.6),Vector2(-1.2,2.),Vector2(-6.4,-4.4),Vector2(-6.6,4.8)]
const WALL_X:=-12.5
# Footprints crews cannot stand on. Names drive both the scenery and the
# reason a crew reads when a placement is refused.
const WORKS:=[
	["wall",Vector2(WALL_X,-13.675),Vector2(.5,5.825),0.],
	["wall",Vector2(WALL_X,1.175),Vector2(.5,4.175),0.],
	["wall",Vector2(WALL_X,14.85),Vector2(.5,4.65),0.],
	# The camera leans north: each metre of height lands about 1.2 m up the
	# screen. The tower south of each gate stands back so its top meets the
	# road edge on screen and the opening reads square.
	["gatehouse",Vector2(WALL_X,-8.85),Vector2(.85,.85),0.],
	["gatehouse",Vector2(WALL_X,-2.),Vector2(.85,.85),0.],
	["gatehouse",Vector2(WALL_X,4.35),Vector2(.85,.85),0.],
	["gatehouse",Vector2(WALL_X,11.2),Vector2(.85,.85),0.],
	["vault",Vector2(21.8,0.),Vector2(2.6,2.6),0.],
	["clinic",Vector2(5.6,8.6),Vector2(1.9,1.4),0.],
	["tower",Vector2(5.6,-7.9),Vector2(.9,.9),0.],
	["glasshouse",Vector2(16.,-8.7),Vector2(4.2,.9),0.],
	["glasshouse",Vector2(16.,-5.7),Vector2(4.2,.9),0.],
	["canal",Vector2(-1.,-10.85),Vector2(10.6,.7),0.],
	["canal",Vector2(9.6,-6.45),Vector2(.8,5.1),0.],
	["canal",Vector2(9.6,6.9),Vector2(.8,5.6),0.],
	["pond",Vector2(-6.6,.2),Vector2(1.5,1.1),0.],
	["stalls",Vector2(-6.,11.8),Vector2(4.6,.7),0.],
	["homes",Vector2(15.8,7.4),Vector2(4.2,3.),0.],
	["turbine",Vector2(22.6,-8.8),Vector2(.5,.5),0.],
	["turbine",Vector2(23.4,-4.9),Vector2(.5,.5),0.],
	["wreck",Vector2(-24.,2.6),Vector2(.9,.5),.5],
	["wreck",Vector2(-27.,-2.2),Vector2(.9,.5),-.3],
	["wreck",Vector2(-21.6,-10.6),Vector2(.9,.5),1.2],
	["barricade",Vector2(-15.6,.2),Vector2(.4,1.6),0.],
	["traps",Vector2(-14.3,-14.),Vector2(.35,4.6),0.],
	["traps",Vector2(-14.3,.2),Vector2(.35,3.2),0.],
	["traps",Vector2(-14.3,14.2),Vector2(.35,4.8),0.]]
# Sight is cut by the wall, its gates and the tall buildings.
const BLOCKERS:=[0,1,2,3,4,5,6,7,8,9,10,11,17]
const LABELS:={"wall":"City wall","gatehouse":"City wall","vault":"Seed vault","clinic":"Blocked by buildings",
	"tower":"Blocked by buildings","glasshouse":"Glasshouses","canal":"Canal","pond":"Pond","stalls":"Market stalls",
	"homes":"Blocked by buildings","traps":"Tank traps","turbine":"Wind turbine","wreck":"Blocked by wrecks","barricade":"Blocked by wrecks",
	"tree":"Too close to the trees"}
# Formation keys and the gate each one takes: 0 north, 1 south.
const BOOK:=[
	["Smoke on the ridge",.92,1.42,3.3,"bbrb rbbr brrb","0000 1111 0000"],
	["Scouts at both gates",1.,1.36,3.3,"bbsr rbsb kbr rrb","0000 1111 000 111"],
	["Haulers in the dust",1.1,1.3,3.3,"rhbr hrbs bhrr srbh","1111 0000 1111 0000"],
	["Kites over the wall",1.22,1.24,3.2,"kkbr hkrb kbsk rhkb","0000 1111 0101 1010"],
	["Crawlers",1.36,1.2,3.3,"crbb hcrs kcbr bcrh","1111 0000 0000 1111"],
	["The first rig",1.5,1.16,3.4,"bbrs hcrk rbrh X","0000 1111 0000 1"],
	["Both gates at once",1.66,1.1,3.2,"hrcb sbkr crhb kbsc hrbr","0101 1010 0101 1010 0110"],
	["Ash storm",1.84,1.04,3.,"bbbb rrrr kkkk ssss hhcc","0101 1010 0110 1001 0011"],
	["Siege train",2.02,1.,3.3,"hchc rbsk chch bksr hcrc","0000 1111 1111 0000 0101"],
	["The warlord's column",2.2,.97,3.3,"kbrc hsXb crhk bsrh chrk","0000 1101 1111 0000 1010"],
	["Nightfall",2.4,.94,3.4,"hcrkb crhsb kXcrh bhcsr","00000 11111 01010 10101"],
	["Last light",2.62,.92,3.8,"chrkX bsrch kXhcr bchsX","00000 11111 10101 01010"]]

class Rules extends "res://src/rules/road.gd":
	func build_reason(map,point:Vector2)->String:
		for item in map.SCENERY:
			var d:Vector2=(point-item[1]).rotated(item[3]).abs()-item[2]
			if d.max(Vector2.ZERO).length()<.92:return LABELS.get(item[0],"Blocked by buildings")
		return super.build_reason(map,point)

static func make(difficulty:=1)->Game:
	var g:=Game.new(0,difficulty,0,definition())
	g.scrap=330
	g.reserve_id="seeds" if Reserve.STOCK.has("seeds") else "water"
	g.loadout=["repeater","comb","mortar","winch","sight"]
	return g

# Street and park trees, kept clear of every road, plot and footprint so a
# crew is never asked to stand in a canopy.
static func trees()->Array:
	var rng:=RandomNumberGenerator.new()
	rng.seed=4417
	var found:=[]
	var roads:=[NORTH,SOUTH,BOULEVARD]
	var candidates:=[]
	for x in range(-23,50):
		for z in range(-11,12):
			candidates.append(Vector2(x*.5+rng.randf_range(-.2,.2)-1.,z*1.05+rng.randf_range(-.25,.25)))
	for p:Vector2 in candidates:
		if p.x<WALL_X+1.5 or p.x>19.:continue
		if rng.randf()>.56:continue
		var near_road:=INF
		for line in roads:
			for i in line.size()-1:
				near_road=minf(near_road,Geometry2D.get_closest_point_to_segment(p,line[i],line[i+1]).distance_to(p))
		# Line the streets just outside the pavement, and plant the park.
		var park:bool=p.x>-11.2 and p.x<-.8 and absf(p.y)<4.6
		if near_road<2.55 or (near_road>3.25 and not park):continue
		# A canopy south of a street leans over it on screen. Set it back.
		var north_of:=false
		for line in roads:
			for i in line.size()-1:
				var q:=Geometry2D.get_closest_point_to_segment(p,line[i],line[i+1])
				if q.distance_to(p)<3.4 and q.y<p.y-.4:north_of=true
		if north_of and near_road<3.6:continue
		var clear:=true
		for s in SITES:
			if s.distance_to(p)<1.75:clear=false
		for item in WORKS:
			var d:Vector2=(p-item[1]).rotated(item[3]).abs()-item[2]
			if d.max(Vector2.ZERO).length()<.75:clear=false
		if Vector2((p.x-POND.x)/2.75,(p.y-POND.y)/2.3).length()<1.:clear=false
		for end:Vector2 in WALKS:
			var plaza:=POND+(end-POND).normalized()*1.75
			if Geometry2D.get_closest_point_to_segment(p,end,plaza).distance_to(p)<.8:clear=false
		for q in found:
			if q.distance_to(p)<(1.35 if park else 1.75):clear=false
		if clear:found.append(p)
	var out:=[]
	for p in found:out.append(["tree",p,Vector2(.38,.38),0.])
	return out

static func definition()->Dictionary:
	var roster:=Game.CONVOY.duplicate(true)
	var waves:=[]
	for row in BOOK:
		waves.append({"name":row[0],"scale":row[1],"spacing":row[2],"gap":row[3],"formation":row[4],"grades":row[5]})
	var works:Array=WORKS.duplicate(true)
	works.append_array(trees())
	var sky:=[Vector2(-31.,0.),Vector2(-12.5,0.),FORK,BOULEVARD.back()]
	return {
		"rules":Rules,
		"traffic":preload("res://src/rules/junction.gd"),
		"backdrop":"res://src/regional/haven/scenery.gd",
		"id":"haven","title":"Haven","start":SITES.front(),"sites":SITES,
		"depot":BOULEVARD.back(),"road":NORTH,"lower":SOUTH,"out":BOULEVARD,"shoulder":1.,"shoulder_run":3,
		"sky":sky,"ridge":sky,"high_from":4,
		"scenery":works,"blocks":BLOCKERS,"rocks":[],"reservoir":Vector2.ZERO,"basin":Vector2.ZERO,
		"bounds":Rect2(-25.,-11.54,50.,23.08),"clearance":1.98,"waves":waves,"convoy":roster,
		"equipment":{"relief":88,"relief_end":100},"palette":{},"star_water":14,"goal":1,"objective":"GUARD THE SEED VAULT"}
