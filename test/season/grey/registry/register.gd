extends RefCounted
## Wind registry · the abandoned anemometer marks the last firm ground.
## Light traffic takes the short cut. Loads use the surveyed clay bank.
const Game=preload("res://src/game.gd")
const SURVEY:=[
	Vector2(-29,-1.1),Vector2(-23,-1.1),Vector2(-19,-1.1),Vector2(-16.1,-1.1),
	Vector2(-14.87,0.61),Vector2(-14.82,3.64),Vector2(-13.45,8.17),Vector2(-10.96,10.81),
	Vector2(-7.08,11.63),Vector2(-2.68,10.26),Vector2(1.99,7.45),Vector2(4.02,7.85),
	Vector2(8.27,11.36),Vector2(11.29,11.14),Vector2(16,7.4)]
const CUT:=[
	Vector2(-29,-1.1),Vector2(-23,-1.1),Vector2(-19,-1.1),Vector2(-16.1,-1.1),
	Vector2(-14.4,-1.65),Vector2(-11.1,-2.91),Vector2(-7.35,-4.12),Vector2(2.43,-5.53),
	Vector2(6.26,-5.1),Vector2(8.8,-3.8),Vector2(11.61,-0.68),Vector2(13.02,3.16),
	Vector2(14.36,5.77),Vector2(16,7.4)]
const BORE:=[
	Vector2(16,7.4),Vector2(17.63,7.74),Vector2(21.09,7.49)]
const SITES:=[
	Vector2(-17.8,1.5),Vector2(-2.52,7.47),Vector2(9.32,1.4),Vector2(-1.83,3.65),
	Vector2(4.86,5.5),Vector2(6.7,-2.67),Vector2(10.77,5.47),Vector2(16.7,3.18),
	Vector2(16.8,10.62),Vector2(-3.62,-8.56),Vector2(5.37,12.3),Vector2(8.63,-10.4),
	Vector2(-10.8,-0.28),Vector2(1.01,3.4),Vector2(3.12,-8.32),Vector2(13.77,-6.38),
	Vector2(20.89,10.8)]

const SHOPS:=[
	["rods",Vector2(-19.2,-5.3),Vector2(1.83,1.8),0.],
	["registry",Vector2(-23.,-5.11),Vector2(2.12,1.35),0.],
	["pump",Vector2(22.97,3.21),Vector2(2.08,1.36),0.],
	["water",Vector2(23.61,7.53),Vector2(1.69,1.76),0.]]

# Load book. Spaces are longer gaps between sections, including the
# gaps that let the riders get ahead while a heavy turns south.
const BOOK:=[
	["Pegs in the lake",0.92,1.22,3.4,"rrbrb rrbbr rbrrb rrbbr brrbb rrrb","Cover the north cut where the first Runners turn."],
	["Southern limits",1.05,1.22,3.4,"brrbr rbrrb hrbrb rbrbr brrbr rbbrc","Set a crew on the south bank before the Bowser reaches the far bend."],
	["Drift warning",1.11,1.15,3.5,"zbrbbb rbbbrb cbrbb zrbbbb rbbrbr brbbr","Catch riders behind the Breaker when sand closes the shoulder."],
	["Black stakes",1.18,1.13,3.5,"hbsbr crbbcr hrbbrs rbbrr crbbhr brrrb","Choose when to bank each wreck on the survey road."],
	["Gust front",1.17,1.09,3.45,"zbbrbk rrbrbb rkbbbr hbsrbb bbrbbz cbrrbb","Give the cut a clear shot at the Gliders above it."],
	["Fence riders",1.46,1.08,3.3,"crbrbr brrbbz rssbhb rrbbrb zrrrrb rorbbb","Watch for the Road boss letting a rider slip ahead."],
	["Dune face",1.5,1.07,3.5,"chbsbrb brbcb rrsbrch cbrhbs rccrrb brbbcs","Time your salvage before the following Bowser can crush it."],
	["Two blue flags",1.6,1.03,3.53,"robbbr zbrbbb rzbrrb kbbrrzb hrbsbb robrbkb","Split fire between the escorts and the Gliders."],
	["Clay lenses",1.73,1.01,3.5,"chcrbb crbchbs rbrbccr rbcrchs cbbrrcz bcrrrbs","Leave a second firing lane for resurfacing Augers."],
	["Off the clock",1.59,1.05,3.42,"rrbrbb rbrbbk rrbbrbb bbrbbrb rrbbbr rrbbrbr","Use the break in heavy traffic to extend coverage across the cut."],
	["Lost pegs",1.91,0.985,3.4,"zccrbbr rbzccb bbrzkrr hbsccrb bbrzkcb rrcbcrr","Stop the Breakers before they can shove the convoy through the gap."],
	["White sky",2.06,0.965,3.53,"krrbkbb rrbrrzb ckbrbbr hssbbbr brzkbrr krbcrbr","Keep a quick crew close to the Gliders’ path."],
	["The survey chief",2.24,0.945,3.49,"zrbbrrb hbsrbbz corzzbb zbrbbbb chrbrbs bborkrr","Catch the reinforced Road boss before the following Breakers reach the cut."],
	["Lost convoy",1.89,1.005,3.53,"brbbrbr brbrrb cbrcrr rbbrrrb rbcbrr rrbbrbb","Finish a refit while the isolated cabs arrive."],
	["Turn the load",2.31,0.945,3.49,"chbscrr zcrbrcc hsbrrcz rbcchbs bbrrkcb zzbrrbc","Break up the south queue before a Picker hooks a load."],
	["Blowing east",2.45,0.905,3.6,"zobbrbbk rbbbzbr kbrorbbr hrrbsbb zbrrrbz rkbbbrr","Keep the fast lane covered when the gust passes."],
	["Rods and chains",2.5,0.895,3.46,"czhrbscc rcrrbcc zzbrrcr chbrszcb ccorrrb kzbbrrb","Hit the outside road where the drills come back out."],
	["The lee side",2.6,0.885,3.43,"rkbbrrzk hcrbskrr bbzorbbb crrkbbbr bbborrk rrrbkbb","A crosswind brings flights behind the two escort packs."],
	["Sounding party",2.47,0.915,3.48,"csbrbrr crrbrbb bbbrcrr rcrbrcb chrbbrs bbrrbbrb","Check the entrance to the merge before the last heavy shifts."],
	["Scour marks",2.76,0.865,3.55,"zhrbcscc krbzrbzz cbsorbbb hbrzcbsc bbbzhccs rkrbbbcc","Cover each approach before the vehicles join the tank road."],
	["Dead calm",2.92,0.855,3.49,"brobzbrb zrbzkbbb zrrorbbb hcsrbzkb brbrzkbr robrbbbz","Keep the Road bosses away from riders in the short lane."],
	["Deep sounding",3.09,0.845,3.57,"cbrchscb kcrrbbrc hscbbrrc orzzbcbr chbscrcc rbkbrhbs","Get the loads off the clay bank before the last Picker arrives."],
	["Empty drums",2.85,0.875,3.61,"rbbrrrbk rbrbbrrb bbzorbbr bbrrrbrb rbrbbzzr kbbbrrbb","Bank scrap for the final two shifts of heavy traffic."],
	["Bore guards",3.21,0.825,3.52,"zrbborkrb cbrhbcsc krbobzbrb cbhsrcbc orzbrkbb ccckrbbb","Hold the inside bend against the escort and catch the drills on the outside."],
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
		shifts.append(w)
	var sky:=[CUT.front(),Vector2(.74,-3.08),Vector2(9.75,-1.92),BORE.back()]
	return {
		"rules":preload("res://src/regional/registry/wind.gd"),
		"traffic":preload("res://src/regional/registry/fork.gd"),
		"backdrop":"res://src/regional/registry/scenery.gd",
		"id":"registry","title":"Wind registry","start":SITES.front(),"sites":SITES,
		"depot":BORE.back(),"road":SURVEY,"lower":CUT,"out":BORE,"shoulder":1.01,"shoulder_run":1,
		"sky":sky,"ridge":sky,"high_from":9,
		"scenery":SHOPS,"blocks":[0,1,2,3],"rocks":[],"reservoir":Vector2.ZERO,"basin":Vector2.ZERO,
		"bounds":Rect2(-25.,-12.55,50.,25.1),"clearance":1.97,"waves":shifts,"convoy":roster,
		"equipment":{"relief":81,"relief_end":91},"palette":{},"star_water":12,"goal":2,"objective":"GUARD THE BORE TANK"}
