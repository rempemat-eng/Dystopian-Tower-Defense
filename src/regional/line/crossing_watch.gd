extends RefCounted
## The first four dispatches still teach the crane, the tide and the low
## Glider approach. From wave five each train earns fewer common parts.
## Columns are name, pressure, vehicle interval, gap, convoy groups and the decision.
const SALT:=[
	# Rebuilt cabs and rail buffers. A single heavy draws out the crane,
	# then the Breakers try to push the next queue across the short block.
	["Buffer crew",3.54,0.76,2.84,"bbbbrz hrbbsrd zbb rrbbzb brrds rbsrbr bbrrbz brbbr",
		"Stop a Breaker before its rail buffer shoves the queue."],
	["Drill shift",5.65,0.72,5.16,"crbrb bzr rbccbrrbccrbb rb hcbdsr rcrb bcrbr rccbbr",
		"Cover the next turn before the Augers come up."],
	["Salvage rights",5.31,0.68,4.85,"brhdrb bcs bccrcb rbr rdbbcrczb rbhdsb brbbr drbbrz",
		"Choose which of the two recovery trains gets the crane."],
	["Sun in the cab",5.72,0.76,4.99,"kkb bkbrkb bbrdcr rrbbrk cbr brbhrbdbk cbrkb krrbb",
		"Cover the new high flight path above the causeway."],
	# Midpoint. The first Road boss has a reinforced hull. A flatbed
	# runs directly behind the Bowser in the second escort.
	["Priority crossing",6.39,0.69,4.55,"rozrrbbrz rbb zr rbbrcr bzrozbr bhdsr bbrccz rozzbrb brrrbr",
		"Stop the lead Road boss before it waves a Breaker through."],
	["Salt sweep",5.01,1.13,2.05,"bbrr brrbr rbbbh drsbr rbrbr bbbbr rrrb",
		"Use the gap between light patrols to improve the far bend."],
	["Shunting limits",7.36,0.74,4.91,"rbb zrbrzzrcr zz cbrbb zrbrr brzrb brrcc rbrzzr crrbz",
		"Aim at the middle of each pair of Breakers."],
	["Pan reflections",8.1,0.75,4.59,"krrbbc rkk rbbkrkkcrr rbb rh bbdrr brckk rrrkb brbbkc",
		"Cover the pairs of Gliders cutting across the pans."],
	# A long pause invites an early lift. Two Bowser groups on opposite
	# ends of the watch compete for a single crane call.
	["Second drum",8.84,0.74,5.3,"rhrdbr rbcsrr dds dbrsb rrbrcb brrbbrhrb sd brccr",
		"Lift the first wreck by hand to keep the crane for the second Bowser."],
	["Broken crust",8.21,0.67,4.53,"ccbrbr ccz brrbbc crrcrc bzrbb bchdrs bccrzr ccbbrr rrrbrz",
		"Cover the far side of the queue where the drills break through."],
	["Empty wagons",8.00,0.98,4.20,"rbbr rbbzz zbbrb rrrrbr brbrbs rbrbbr rbbrb",
		"Let the first Breakers bunch up before the next rush."],
	["Rail priority",10.27,0.65,4.48,"krbrr rkk rbcozb hbrbdr rrdkkbrrzbrbcc kkb rbb rbs brozzr",
		"Keep air cover when both Road bosses flag their escorts ahead."],
	["Empty return",10.09,0.64,4.21,"hbrdcz drbbrb bccbrbrrbdrrz br ozbr ccbrrz hbrbdz rbbozb",
		"Choose a safe lift while the last two escorts close in."],
	["No free track",9.58,0.61,4.15,"rrbbrdb bccrdrb kbbrkkbc brrcrcb bbbdcrdr rbhXrbc rdbrkbrc cccckkkkkbbbbcrr",
		"Save a crane lift for the wreck marked by the Rail jack."]
]

const COAST:=[
	# One pump can deny the first crossing. The next queue tries the
	# other bank as the tide turns. Gliders take the upper line on eight.
	["Silt trap",2.28,0.87,4.27,"crrtb hbscrb rcnrbr bcrbt bbrbct trbsct rrcbbn bhrbtr",
		"Cover the return lane where Augers and Tenders rejoin."],
	["Tide gauge",2.81,0.88,3.80,"hrbsrr bbrttt bbr brrbb rcbtrr rrbbbr bbrrtb bbrhbt brrtb",
		"Save the pump for the three Tenders running together."],
	["Ferry escort",3.77,0.82,4.47,"bnrtb tbbrr nrt rtrbz hrrzbb brrbtt bbrhzr bttrrr rbb",
		"Stop the Breaker before a shielded van reaches the queue."],
	["Sea birds",4.19,0.8,4.45,"ktkb kbrbrt bkbtr brrhkt brkbkr rtkkb rbrbr kbbtkbt",
		"Check the new flight path before the tide turns."],
	# Road bosses send tenders past the traffic. The last escort reaches
	# the flooded pockets after the pump has drained one bank.
	["Harbour master",5.47,0.72,4.22,"rbbozt bbrhtb rttn rtbbrb btrrbz rroztb tbbrtr bzbrhr rbboztt",
		"Break up the lead escort before the Road boss flags a Breaker through."],
	["Low slack",4.14,0.99,4.38,"bbrrb rrbrb btbrbr rbbrh rbrbb bbrrbr rbrtr",
		"Use the light patrols to strengthen the far side of the bridge."],
	["Under the apron",4.94,0.79,4.24,"ccbrb hrbcrt trbcrc cbrrrb cbhrsr brrcbt ttrcbz rbbrcc",
		"Cover the far bank against the last pair of Augers."],
	["Flood doors",5.43,0.75,4.32,"trbrh btrnr ntr rtbrrr rbbsbz brntr rbbhbr trtnrr ntrbrt",
		"Drain a bank when Pontoon vans and Tenders arrive together."],
	["The lock queue",6.17,0.75,4.24,"hhtstrb cbcctrb srt bkrtkbb rcrtttb bbrbtr cbbcrbr brsbtc rtrbtr",
		"Collect the first Bowser before the second crushes its wreck."],
	["No moorings",6.72,0.76,4.48,"bcctb trtbnr rkk kkktbk ccrbtc rbhtbt rtbccr ckbkrr rrbrtnb",
		"Keep air cover while the drills draw fire at the waterline."],
	["By the wall",6.51,0.89,4.62,"brbrt brrzr bbrbzt rbrbr bzrrhb brbbrz rtbbrr",
		"Catch the Breakers along the sea wall between surges."],
	["Green water",7.65,0.7,4.18,"rthstc ckt brrttk bbbcrt bkkbkkt cttrbb hsrctb bcrbr ccbrttk",
		"Choose which of the two tow crews to stop at the flooded bend."],
	["Surge watch",8.31,0.7,4.44,"rrrbrn rbctkt nrt bzozrt bkbrkb trtbbr rrbhbt bozrtt ttbnrbz",
		"Hold the pump for the Tenders behind the second Road boss."],
	["The last gate",9.36,0.6,4.54,"brbbbtr bkktkkb tbbrnrt brrbbtr rrbhbbt hXtrrtt bkbrtkb ttrknbtb trbbrr",
		"Drain one bank after the Gate tug forces all three gates open."]
]

const INDUCTION:=[
	[
		[0.83,"Cover two stretches of the causeway from the same bank."],
		[1.21,"Lift a Bowser wreck before a flatbed can rebuild it."],
		[2.72,"Take the first wreck by hand if you need the crane for the Picker."],
		[1.91,"Cover the low flight path across the salt pans."]],
	[
		[0.85,"Cover the bank where the first Tender can pass."],
		[1.08,"Pump a bank dry to bring down the Pontoon van’s floats."],
		[1.4,"Take the wreck before a Picker tows it through the bend."],
		[1.97,"Cover the wings crossing above the flooded bank."]]
]

static func apply(g):
	var salt:bool=g.map.id=="salt"
	var finale:Dictionary=g.waves[-1]
	g.waves.resize(4)
	var induction:Array=INDUCTION[0 if salt else 1]
	for i in 4:
		g.waves[i].scale=induction[i][0]
		g.waves[i].brief=induction[i][1]
	for row:Array in (SALT if salt else COAST):
		var wave:={"name":row[0],"scale":row[1],"spacing":row[2],"gap":row[3],
			"formation":row[4],"brief":row[5],"bounty_cut":7,"clear_bonus":6 if salt else 12}
		if g.waves.size()==8:wave.foreman="o"
		g.waves.append(wave)
	if salt:
		# Small patrols follow closely on the empty first block.
		g.waves[0].gap=1.95
		# A scout pair crosses first. Save sustained air pressure for
		# Sun in the cab, after players can finish a Cloudburst.
		g.waves[3].formation="bbkkr rhrdb bbrb rbbhbr rrbrb brbdrb rbrbrb"
		# Hold the last buffer pair until the bikes pass. Leave a second
		# reload window between drills, then a salvage window before the
		# next two Augers. In the last lesson before the reinforced cab,
		# separate the low escorts from the high flight. Ultra keeps the
		# tight dispatches. Salt Infinite uses its own return book.
		if g.line_contract!=3:
			g.waves[4].formation=g.waves[4].formation.replace("bbrrbz","bbrr bz")
			g.waves[5].formation=g.waves[5].formation.replace("rbccbrrbccrbb","rbccbrr bccrbb")
			g.waves[6].formation=g.waves[6].formation.replace("rdbbcrczb","rdbb crczb")
			g.waves[7].formation=g.waves[7].formation.replace("bkbrkb bb","bkbrk bbb").replace("brbhrbdbk","brbhr bdbk")
			g.waves[7].spacing=.78
	else:
		# Close the gaps before the first air and freight surge. Traffic
		# caught on the lower quay no longer waits for a second full tide.
		for i in 4:g.waves[i].gap-=1.22
		# Keep the first pair of pump lessons at full spacing. From the
		# Ferry escort onward the high tide trains run closer together.
		for i in range(6,g.waves.size()):g.waves[i].gap-=1.63
	if finale.has("wake"):g.waves[-1].wake=finale.wake
