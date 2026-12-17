extends RefCounted
## Wind registry · the abandoned anemometer marks the last firm ground.
## Light traffic takes the short cut. Loads use the surveyed clay bank.
const Game=preload("res://src/game.gd")
const SURVEY:=[
	Vector2(-29,-2.0375),Vector2(-23,-2.0375),Vector2(-19,-2.0375),Vector2(-16.1,-2.0375),
	Vector2(-14.87,-0.3275),Vector2(-14.82,2.7025),Vector2(-13.45,7.2325),Vector2(-10.96,9.8725),
	Vector2(-7.08,10.6925),Vector2(-2.68,9.3225),Vector2(1.99,6.5125),Vector2(4.02,6.9125),
	Vector2(8.27,10.4225),Vector2(11.29,10.2025),Vector2(16,6.4625)]
const CUT:=[
	Vector2(-29,-2.0375),Vector2(-23,-2.0375),Vector2(-19,-2.0375),Vector2(-16.1,-2.0375),
	Vector2(-14.4,-2.5875),Vector2(-11.1,-3.8475),Vector2(-7.35,-5.0575),Vector2(2.43,-6.4675),
	Vector2(6.26,-6.0375),Vector2(8.8,-4.7375),Vector2(11.61,-1.6175),Vector2(13.02,2.2225),
	Vector2(14.36,4.8325),Vector2(16,6.4625)]
const BORE:=[
	Vector2(16,6.4625),Vector2(17.63,6.8025),Vector2(21.09,6.5525)]
const SITES:=[
	Vector2(-17.8,0.5625),Vector2(-3.15,5.68),Vector2(9.32,0.4625),Vector2(-1.83,2.7125),
	Vector2(5.32,3.8),Vector2(6.7,-3.6075),Vector2(10.77,4.5325),Vector2(16.7,2.2425),
	Vector2(16.8,9.6825),Vector2(-3.62,-9.4975),Vector2(5.37,11.3625),Vector2(8.63,-11.3375),
	Vector2(-10.8,-1.2175),Vector2(1.01,2.4625),Vector2(3.12,-9.2575),Vector2(13.77,-7.3175),
	Vector2(20.89,9.8625)]

const SHOPS:=[
	["rods",Vector2(-19.2,-6.2375),Vector2(1.83,1.8),0.],
	["registry",Vector2(-23.,-6.0475),Vector2(2.12,1.35),0.],
	["pump",Vector2(22.97,2.2725),Vector2(2.08,1.36),0.],
	["water",Vector2(23.61,6.5925),Vector2(1.69,1.76),0.],
	["supply",Vector2(23.61,4.55),Vector2(.2,1.12),0.],
	["spine",Vector2(-3.91,7.6),Vector2(1.72,.27),.5],
	["spine",Vector2(5.98,5.88),Vector2(1.69,.29),-.5]]

# Load book. Spaces are longer gaps between sections, including the
# gaps that let the riders get ahead while a heavy turns south.
const BOOK:=[
	["Pegs in the lake",0.92,1.22,3.4,"rrbrb rrbbr rbrrb rrbbr brrbb rrrb","Cover the north cut where the first Runners turn."],
	["Southern limits",1.05,1.22,3.4,"brrbr rbrrb hrbrb rbrbr brrbr rbbrc","Fire over the south ridge or guard the gap between the rocks."],
	["Drift warning",1.11,1.15,3.5,"zbrbbb rbbbrb cbrbb zrbbbb rbbrbr brbbr","Catch riders behind the Breaker when sand closes the shoulder."],
	["Black stakes",1.18,1.13,3.5,"hbsbr crbbcr hrbbrs rbbrr crbbhr brrrb","Choose when to bank each wreck on the survey road."],
	["Gust front",1.17,1.09,3.45,"zbbrbk rrbrbb rkbbbr hbsrbb bbrbbz cbrrbb","Give the cut a clear shot at the Gliders above it."],
	["Fence riders",1.46,1.08,3.3,"crbrbr brrbbz rssbhb rrbbrb zrrrrb rorbbb","Watch for the Road boss letting a rider slip ahead."],
	["Dune face",1.5,1.07,3.5,"chbsbrb brbcb rrsbrch cchccs rccrrb brbbcs","Time your salvage before the following Bowser can crush it."],
	["Two blue flags",1.6,1.03,3.53,"robbbr zbrbbb rzbrrb kbbrrzb hrbsbb robrbkb","Split fire between the escorts and the Gliders."],
	["Clay lenses",1.73,1.01,3.5,"chcrbb ccchccs rbrbccr rbcrchs cbbrrcz bcrrrbs","Leave a second firing lane for resurfacing Augers."],
	["Off the clock",1.59,1.05,3.42,"rrbrbb rbrbbk rrbbrbb bbrbbrb rrbbbr rrbbrbr","Use the break in heavy traffic to extend coverage across the cut."],
	["Lost pegs",1.91,0.985,3.4,"zccrbbr rbzccb bbrzkrr hcccccs bbrzkcb rrcbcrr","Stop the Breakers before they can shove the convoy through the gap."],
	["White sky",2.06,0.965,3.53,"krrbkbb rrbrrzb ckbrbbr hssbbbr brzkbrr krbcrbr","Keep a quick crew close to the Gliders’ path."],
	["The survey chief",2.05,0.945,3.49,"zrbbrrb hbsrbbz corzzbb zbrbbbb chrbrbs bborkrr","Catch the reinforced Road boss before the following Breakers reach the cut."],
	["Lost convoy",1.89,1.005,3.53,"brbbrbr brbrrb cbrcrr rbbrrrb rbcbrr rrbbrbb","Finish a refit while the isolated cabs arrive."],
	["Turn the load",2.31,0.945,3.49,"chbscrr zcccchc hsbrrcz rbcchbs bbrrkcb zzbrrbc","Mix mortar and gun fire to break the new armour on Bowsers."],
	["Blowing east",2.45,0.905,3.6,"zobbrbbk rbbbzbr kbrorbbr hrrbsbb zbrrrbz rkbbbrr","Keep the fast lane covered when the gust passes."],
	["Rods and chains",2.5,0.895,3.46,"czhrbscc rcrrbcc zzbrrcr chcccccs ccorrrb kzbbrrb","Hit the outside road where the drills come back out."],
	["The lee side",2.6,0.885,3.43,"rkbbrrzk hcrbskrr bbzorbbb crrkbbbr bbborrk rrrbkbb","A crosswind brings flights behind the two escort packs."],
	["Sounding party",2.47,0.915,3.48,"csbrbrr crrbrbb bbbrcrr rcrbrcb chrbbrs bbrrbbrb","Check the entrance to the merge before the last heavy shifts."],
	["Scour marks",2.76,0.865,3.55,"zhrbcscc krbzrbzz cbsorbbb hccccccs bbbzhccs rkrbbbcc","Cover each approach before the vehicles join the tank road."],
	["Dead calm",2.92,0.855,3.49,"brobzbrb zrbzkbbb zrrorbbb hcsrbzkb brbrzkbr robrbbbz","Keep the Road bosses away from riders in the short lane."],
	["Deep sounding",3.09,0.845,3.57,"cbrchscb kcrrbbrc hscbbrrc orzzbcbr ccchcccs rbkbrhbs","Get the loads off the clay bank before the last Picker arrives."],
	["Empty drums",2.85,0.875,3.61,"rbbrrrbk rbrbbrrb bbzorbbr bbrrrbrb rbrbbzzr kbbbrrbb","Bank scrap for the final two shifts of heavy traffic."],
	["Bore guards",3.21,0.825,3.52,"zrbborkrb cbrhbcsc krbobzbrb chcccccs orzbrkbb ccckrbbb","Hold the inside bend against the escort and catch the drills on the outside."],
	["Last reading",3.3,0.805,3.48,"hrcbbscr zrbborbk crbXhcsb zbborzbbb krrbzbbr brrbkzhbs","The Kiln rake clears the drifting sand for the last rush of riders."]]

static func make(difficulty:=1)->Game:
	var g:=Game.new(0,difficulty,0,definition())
	g.scrap=258
	return g

static func definition()->Dictionary:
	var roster:=Game.CONVOY.duplicate(true)
	roster.X.merge({"name":"Kiln rake","machine":"rake","hp":560,"damage":6,"hint":"Clears the shoulder for the final escorts."},true)
	var shifts:=[]
	for i in BOOK.size():
		var row:Array=BOOK[i]
		var w:={"name":row[0],"scale":row[1],"spacing":row[2],"gap":row[3],"formation":row[4],"brief":row[5],"bounty_cut":2,"clear_bonus":13}
		if i==12:w.foreman="o"
		if i>=14:w.tank_jacket=true
		shifts.append(w)
	var sky:=[CUT.front(),Vector2(.74,-4.0175),Vector2(9.75,-2.8575),BORE.back()]
	return {
		"rules":preload("res://src/regional/registry/wind.gd"),
		"traffic":preload("res://src/regional/registry/fork.gd"),
		"backdrop":"res://src/regional/registry/scenery.gd",
		"id":"registry","title":"Wind registry","start":SITES.front(),"sites":SITES,
		"depot":BORE.back(),"road":SURVEY,"lower":CUT,"out":BORE,"shoulder":1.01,"shoulder_run":1,
		"sky":sky,"ridge":sky,"high_from":9,
		"scenery":SHOPS,"blocks":[0,1,2,3,5,6],"rocks":[],"reservoir":Vector2.ZERO,"basin":Vector2.ZERO,
		"bounds":Rect2(-25.,-11.4,50.,22.77),"clearance":1.97,"waves":shifts,"convoy":roster,
		"equipment":{"relief":81,"relief_end":91},"palette":{},"star_water":12,"goal":2,"objective":"GUARD THE BORE TANK"}
