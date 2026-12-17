extends RefCounted
## After the three local lessons. Columns: name, strength, spawn interval,
## gap between groups, bounty cut per cab, wave pay, convoy and field note.
## Capitals use the lift except Last Draw (D), which needs the long quay.
## On ice all traffic shares one road and B is the Travelling boiler.
const DOCK:=[
	["Double bottom",1.52,1.27,4.31,2,9,"Lhhrb NBrr hsbL rbRr bRbr Nrb",
		"Hold the lift while your guns hit the two Bowsers below."],
	["Deckhands",1.73,1.32,4.09,3,7,"rLbr NrRr rbLb Lrhr zRrr bLr Rrrz",
		"Post a fast gun for the riders behind the first sling."],
	["Spare chain",1.94,1.16,3.96,3,6,"Lbrb rrNbb hLs Nrrb bRrL RrLh",
		"Watch for the Picker right behind the first Bowser."],
	["Light draught",1.8,1.44,4.04,3,8,"rzzb bRbr rNbz RbRb brNr zzLr rbNR",
		"Brake the lone sling to split it from the Breakers."],
	# A flag on the quay competes with loaded slings on the lift.
	["Quay patrol",2.23,1.12,4.71,3,7,"hLsrb Nbbr LrsR hozLrr ozRrb Lrbb LrRr",
		"Catch the Breaker that the Road boss waves past the queue."],
	["Heel and trim",2.59,1.13,5.36,3,13,"rLbr hsrR rNb LrLr brNz Lhrr rrs",
		"Watch the last Bowser while the lift is busy."],
	["White oil",3.16,0.98,5.16,3,8,"LhLrb hsrN bbhrrr rrLrs LLLbr rbrr",
		"Save the brake for the three slings after the tankers."],
	# Last Draw on the long road, then a lighter watch to refit.
	["Last Draw",3.94,.98,5.26,4,10,"rbLr rNs D LbrL hsr Lbrs rbs Lbbr",
		"Take both trailers off Last Draw on the long quay road."],
	["Empty hooks",2.94,1.39,4.61,3,14,"bLrb rbLrr bRbr rbbrR Lrrb RrbbL rbbRr",
		"Cover the shoulder against Runners on the empty quay."],
	["Tarpaulins",3.82,1.22,5.36,4,9,"NbrL rbrN Lhs rrLb zhrb bLrN rzb",
		"Use a Mooring post to fold down the Pontoon vans’ shields."],
	["Slipway race",4.18,1.04,5.11,3,10,"Rbrb Lrbrb bbrL ozrbL rbzbb Lhrrb Lbbr",
		"Stop the escorts where the lift meets the quay."],
	["Deadweight",4.51,1.08,5.31,4,10,"hhLs rbhr rrLbNrr srbr bLr rrb hsrbL",
		"Collect the first wreck before the next Bowser crushes it."],
	["Slipping the clutch",4.75,1.04,5.06,4,10,"Lbhrb rrbN ozrrs rbLrL zsrrb Nrb ozbr Lrbr",
		"Watch for Breakers pushing cabs past the turn."],
	["Night ferry",4.41,1.25,5.56,4,12,"NLr rbL brhr Lbbr Lrrz rbNr Lbrb",
		"Save your scrap for another gun before the next heavy convoy."],
	# Two escorts, paired lift loads, then the workshop under guard.
	["Two captains",5.51,1.05,5.15,4,10,"ozrh rLr hbrL ozbz Lrrr bNrb rrLr zbLr rLbr",
		"Stop the two Road bosses before they signal their escorts."],
	["Low on the blocks",5.83,1.1,5.06,4,8,"Lrb hbsr rbLrh Lrrsb Lhbs bbrLL rzrs Nrrbb",
		"Hold one of the paired slings before the Pontoon van."],
	["Shore leave",6.25,1.06,4.97,4,9,"Lrbr ozbsr Lhrbb Nrrsz rhsrL bbzozr LLrb rrbh",
		"Keep the last tanker apart from the two late slings."],
	["Oilskins",6.7,0.84,4.91,4,8,"Lrbr brhLr NrrLh hzbbz brLsr ozrLr rNrh rLbr brbrb",
		"Bring down both vans’ shields before the last bend."],
	["Workshop afloat",7.46,1.02,5.03,5,10,"Lrb brrr Lhbrh Nrbs rrRr LWhhs bLrhr sLbr rbLhr",
		"Brake the lift when the Floating workshop stops to fit armour."],
]

const THAW:=[
	["Drain key",2.24,1.29,4.97,3,15,"rvbr bhsr vhnb hsr bv rrs",
		"Watch for Pickers while the vans open the steam pipes."],
	["Winter mail",3.14,1.19,4.98,3,9,"vrbnn bnr vhrb rbr nrv nrz bsr",
		"Cover the bend where Ice runners pick up speed."],
	["Frost pocket",2.82,1.25,5.43,3,12,"vhh brnr rsvbb rshv bnr br",
		"Stop the first van to keep the Bowsers out of steam."],
	["Dry chimney",3.47,1.26,4.76,4,12,"bbr zbbrb hbzb rbbzr rrzb zbrb brr",
		"Watch the shoulder for Runners overtaking the Breakers."],
	# Ice runners can use a van’s steam to get past the first bend.
	["Spray off the pond",3.92,1.17,4.89,4,11,"bhsv rnbv hrbr vrs rrbb rvb nrb",
		"Slow the Ice runners before the next steam burst."],
	["Escort on the sill",4.26,1.19,4.92,4,14,"hrvb bvrsb vhozb brv rsr nbb oz",
		"Stop the Road boss before it waves a Breaker past the van."],
	["South valves",5.13,1.16,4.75,4,10,"vbrv bbvn brhv bsr rnrv hbrb rvb",
		"Clear the south bend when the second Service van gets through."],
	# A convoy built around one valve stop, followed by open ice.
	["Head of steam",5.32,.99,4.61,4,9,"vbr nrbv vvnb hrsvb bnnv hrrb voz",
		"Hit the lead Service van before the next three arrive."],
	["Cold flue",5.48,1.20,5.1,4,10,"rbbr nrrb brrhb rnb rbbr nnbr bbz",
		"Use this break between vans to stop Ice runners at the bend."],
	["Skating blind",6.55,1.14,4.53,4,10,"vhsv rbrnb rvr rbnv rsbb rbnv bn",
		"Set Gritters near the bends before the next steam burst."],
	["Coal drag",6.38,1.09,4.83,4,10,"rnhv bhozz vbrn vhrb rsoz brrz brb",
		"Hit the Breakers before they can shove the stalled traffic."],
	["Frost burn",7.12,1.04,4.54,4,11,"bbvnb vnbb vhbrr vrhv bzvr nbbrv bbzz",
		"Cover the oil tanks against riders rushing past the vans."],
	["Fog in the cut",7.67,1.04,4.74,4,9,"bnvrb vhvsb rbvrr vhbr brozn bnrs vb",
		"Guard the return bend against the Road boss and its escort."],
	["Return pipes",7.07,1.15,4.85,5,14,"rnbr bbzrb vrb bzrb vrnr rhvb rrb",
		"Hold the lone Bowser wreck to slow the last riders."],
	# Stagger the van stops before the boiler opens the fast lane.
	["Pipe lagging",7.68,1.07,4.71,5,9,"hvnr bbsv rnrb ozbrs vbrbn rhrv rsnvr bbrb",
		"Aim past the first jam to catch the Road boss."],
	["Thin ice",9.26,0.89,4.72,5,11,"vbbnr vhrb nnbb rbv vvoznsnnz rbbs brzn vrvs",
		"Keep a Gritter on the north road for two Ice runners in a row."],
	["Chimney sweep",9.22,0.97,4.75,5,9,"rrnbb vnrv vhvr rsnb bbrv rrvbz rrbzr nvnb vbnr",
		"Cover the north valve against the string of Service vans."],
	["Frozen head",10.18,0.82,4.42,5,8,"bbvnz hvrr rrbvr rszozz vnnbv rbrb vhrzb ozrr",
		"Break up the two escort groups before they reach the steam."],
	["Last boiler charge",15.81,0.71,4.32,5,9,"rbnb rs vvhr hvro nnvzBoznbr bbnvr rvrsb rrbb",
		"Stop the Travelling boiler before it thaws the fast lane."],
]

const INDUCTION:=[
	["Use the lift brake to hold the first sling away from the diesel tanks.",
	"Hire a Checkweigher beside the lift to strip loaded slings.",
	"Guard the quay while the brake holds the ferry."],
	["Vents alternate between bends, giving traffic a short sprint.",
	"Stop the Service van before it floods both bends with steam.",
	"Collect a Bowser wreck before the Picker tows it away."]]

static func apply(g):
	var dock:bool=g.map.id=="dock"
	g.waves.resize(3)
	if not dock:
		# Let the first van stall a Bowser one lesson before a Picker
		# can haul it away. The next crew follows a bank of ice runners.
		g.waves[1].formation="vhrb bbr vbrb rbr vbb"
		g.waves[1].scale=1.93
		g.waves[2].formation="vbrn bbnr vhbsrv rnbbv"
		g.waves[2].scale=2.46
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
