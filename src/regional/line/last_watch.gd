extends RefCounted
## On the quay, one uppercase cab occupies the lift at a time. The articulated
## Last Draw (D) must stay on the dry approach. On the ice, B is the boiler.
## Orders after the three local lessons: name, strength, interval, rest,
## reduction in the price of spare parts, clear pay, entry order, field note.
const DOCK:=[
	["Double bottom",1.52,1.3,5.36,2,14,"Lhhrb Nbr hsbL rbR rbr Nrb",
		"Slow the Pontoon van while your guns deal with two Bowsers on the quay."],
	["Deckhands",1.73,1.34,5.26,3,12,"rLb Nrr rbLb Lrh zrr bLr rrz",
		"Keep a fast gun on the quay for the riders behind the first sling."],
	["Spare chain",1.94,1.17,4.76,3,9,"Lbrb rrbb hLs Nrrb brL RrLh",
		"Watch for the Picker right behind the first Bowser."],
	["Unladen",1.8,1.51,5.36,3,14,"rzzb bRb rbz Rbb brr zzLr rbN",
		"Brake the first sling to split it from the Breakers."],
	["Quay patrol",2.23,1.14,5.26,3,10,"hLsrb Nbbr Lrs hozLrr ozrb Lrbb Lrr",
		"Catch the Breaker that the Road boss waves past the queue."],
	["Heel and trim",2.59,1.13,5.36,3,13,"rLbr hsrR rNb LrLr brNz Lhrr rrs",
		"Watch the last Bowser while the lift is busy."],
	["White oil",3.16,0.98,5.16,3,8,"LhLrb hsrN bbhrrr rrLrs LLLbr rbrr",
		"Save the brake for the three slings after the tankers."],
	["The last draw",3.46,1.04,5.26,4,10,"rbLr rNs D LbrL hsr Lbrs rbs Lbbr",
		"Take both trailers off Last Draw on the long quay road."],
	["Empty hooks",2.94,1.38,5.46,3,18,"bLrb rbLrr bbr rbbr Lrrb rbbL rbbr",
		"Guard the shoulder against Runners while the heavy trucks reload."],
	["Tarpaulins",3.82,1.22,5.36,4,9,"NbrL rbrN Lhs rrLb zhrb bLrN rzb",
		"Use a Mooring post to fold down the Pontoon vans’ shields."],
	["Slipway race",4.18,1.04,5.11,3,10,"Rbrb Lrbrb bbrL ozrbL rbzbb Lhrrb Lbbr",
		"Catch the escorts where the roads meet."],
	["Deadweight",4.51,1.08,5.31,4,10,"hhLs rbhr rrLbNrr srbr bLr rrb hsrbL",
		"Take the first wreck before the next Bowser crushes it."],
	["Slipping the clutch",4.75,1.04,5.06,4,10,"Lbhrb rrbN ozrrs rbLrL zsrrb Nrb ozbr Lrbr",
		"Watch for Breakers pushing cabs past the turn."],
	["Night ferry",4.41,1.25,5.56,4,12,"NLr rbL brhr Lbbr Lrrz rbNr Lbrb",
		"Save your scrap for another gun before the next heavy convoy."],
	["Two captains",5.16,1.05,5.15,4,10,"ozrh rLr hbrL ozbz Lrrr bNrb rrLr rLbr",
		"Stop the two Road bosses before they signal their escorts."],
	["Low on the blocks",5.48,1.1,5.06,4,8,"Lrb hbsr rbLrh Lrrsb Lhbs bbrLL rzrs Nrrbb",
		"Hold one of the paired slings before the last Pontoon van."],
	["Shore leave",5.71,1.06,4.97,4,9,"Lrbr ozbsr Lhrbb Nrrsz rhsrL bbzozr LLrb rrbh",
		"Keep the last tanker apart from the two late slings."],
	["Oilskins",6.08,0.78,4.91,4,8,"Lrbr brhLr NrrLh hzbbz brLsr ozrLr rNrh brbrb",
		"Keep a Mooring post on the last bend for both Pontoon vans."],
	["Workshop afloat",6.29,0.97,5.03,4,10,"Lrb brrr Lhbrh Nrbs LWhhs bLrhr sLbr rbLhr",
		"Press F when the Floating workshop stops to fit armour."],
]

const THAW:=[
	["Drain key",1.92,1.29,4.97,3,15,"rvbr bhsr vhnb hsr bv rrs",
		"Watch for Pickers while the vans open the steam pipes."],
	["Winter mail",2.13,1.2,5.22,3,13,"rbnn bnr brv rbr nrb hsbr",
		"Catch the Ice runners before their spray blinds your Ratchets."],
	["Frost pocket",2.19,1.25,5.43,3,12,"vhh brnr rsvbb rshv bnr br",
		"Keep the north pond clear for the two Bowsers behind the first van."],
	["Dry chimney",2.05,1.31,5.34,4,16,"bbr zbbr bbzb rbbz rrzb brr",
		"Watch the shoulder for Runners overtaking the Breakers."],
	["The salt truck",2.48,1.18,4.98,4,11,"bhsv rnbv hrbr vrs rrbb rvb nrb",
		"Switch the steam away from the two Ice runners."],
	["Escort on the sill",2.66,1.23,4.96,4,14,"hrvb bvrsb vhoz bbrv rsr nbb oz",
		"Stop the Road boss before it waves a Breaker past the van."],
	["South valves",2.91,1.21,4.8,4,10,"vbrv bbvn brhv bsr rnrv hbrb rvb",
		"Clear the south bend when the second Service van gets through."],
	["Head of steam",3.25,1.04,4.74,4,9,"vbr nrbv vvrnb hsvb bnnv hrrb voz",
		"Concentrate fire on the lead Service van before the next three arrive."],
	["Cold flue",2.71,1.32,5.1,4,14,"rbbr nrrb brrbb rnb rbbr bbz",
		"Use the break between vans to cover the last bend against Ice runners."],
	["Skating blind",2.91,1.15,4.62,4,10,"vhsv rbrnb rvr rbnv rsbb rbnv bn",
		"Divert steam to expose the Ice runners on each bend."],
	["Coal drag",3.16,1.12,4.88,4,10,"rnhv bhozz vbrn vhrb rsoz brrz brb",
		"Hit the Breakers before they can shove the stalled traffic."],
	["Frost burn",3.47,1.07,4.68,4,11,"bbvnb vnbb vhbrr vrhv bzvr nbbrv bbzz",
		"Cover the oil tanks against riders rushing past the vans."],
	["Fog in the cut",3.72,1.04,4.77,4,9,"bnvrb hvrsb rbvrr vhbr brozn bnrs vb",
		"Keep the return bend clear for the Road boss and its escort."],
	["Return pipes",3.57,1.23,4.84,5,14,"rnbr bbzrb vrb bzrb rrnr rhrb rrb",
		"Leave the lone Bowser wreck in place to slow the last riders."],
	["Pipe lagging",4.01,1.11,4.71,5,9,"hvnr bbsv rnrb ozbrs vbrbn rhrv rsnvr bbrb",
		"Aim past the first jam to catch the Road boss."],
	["Thin ice",4.25,1.09,4.67,5,11,"vbbnr hrvb nnbb rbhvs vvoz svnb bbrzn vrvs",
		"Keep a Gritter on the north road for two Ice runners in a row."],
	["Chimney sweep",4.6,1.01,4.78,5,9,"rrnbb vnrv vrhvr rsnb bbrv rrvbz rrbzr vbnr",
		"Cover the north valve against the string of Service vans."],
	["Frozen head",4.83,0.99,4.54,5,8,"bbvnz hvrr rrbvr rsozz vbnnv rbrb vhrzb ozrr",
		"Break up the two escort groups before they reach the steam."],
	["Last boiler charge",5.19,1.01,4.62,5,9,"rbnb rs vbhr vrobs vnBbr bbnvr rvrsb rrbb",
		"Stop the Travelling boiler on the middle road before it thaws the fast lane."],
]

const INDUCTION:=[
	["Hold the lift with F to keep the first sling away from the diesel tanks.",
	"Hire a Checkweigher beside the lift to strip loaded slings.",
	"Guard the quay while the brake holds the ferry."],
	["Press F to clear the north bend and guard the oil tanks.",
	"Stop the Service van by the north pond before both banks fill with steam.",
	"Collect a Bowser wreck before the Picker tows it away."]]

static func apply(g):
	var dock:bool=g.map.id=="dock"
	g.waves.resize(3)
	if not dock:g.waves[2].scale=1.86
	for i in 3:g.waves[i].brief=INDUCTION[0 if dock else 1][i]
	for row:Array in (DOCK if dock else THAW):
		var wave:={"name":row[0],"scale":row[1],"spacing":row[2],"gap":row[3],
			"bounty_cut":row[4],"clear_bonus":row[5],"formation":row[6],"brief":row[7]}
		if dock:
			wave.formation=""
			wave.grades=""
			for code in row[6]:
				wave.formation+=code if code=="D" else code.to_lower()
				wave.grades+="1" if code=="D" or code==code.to_lower() else "0"
		if g.waves.size()==10:wave.foreman="D" if dock else "v"
		g.waves.append(wave)
