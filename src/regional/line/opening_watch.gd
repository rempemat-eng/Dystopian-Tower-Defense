extends RefCounted

## Regional Line only. Keep the first two teaching dispatches intact on
## both roads. Names, armour, cab interval, extra gap and convoy order.
## b Runner, r Buggy, h Bowser, s Picker. On the Cut add t Lime tipper,
## z Breaker, k Glider, c Auger. X is the local machine. Capitals take
## the upper grade. Every Glider flies from the quarry ridge.
const OPENINGS:=[
	[
		"Cover the bend and both passes through the crossing.",
		"Bank the wreck before the next Bowser crushes it.",
		"Protect the first wreck from the Picker coming up behind it.",
	],[
		"Cover the weighbridge where both grades meet.",
		"Watch the fan clear chalk behind the first Lime tipper.",
		"Separate the first Breaker from the queue before it shoves.",
	]
]

const PASS:=[
	# The first return from the loop meets the second Bowser. Leave the
	# shoulder to the bikes, then bury a pair of Pickers in the pack.
	["Late brakes",2.65,0.8,5.4,"rrbbsb bbbhr rbbrr bbrsr hrbbsb rbbbr bbsrrr",
		"Set a mortar to cover the second train entering the crossing."],
	["Fence runners",4.36,0.72,5.29,"bbbbrbbbrrbbbr rr bbb hrbbrr bbbbr brbb rrbbr",
		"Use a fast gun to catch riders passing the Buggies."],
	["Second hook",4.13,0.76,5.82,"rrbsb hrrssb brbbrr rbbbs rrhss bbrbr rrrbbb",
		"Cover the back of each Bowser where two Pickers follow."],
	["Cold engines",5.21,0.72,5.81,"rrbrr rrbhbr rrrbb brrbr rrbrr rhrrb bbrsrr",
		"Aim into the slower knot of Buggies on the return road."],
	["Tanker yard",5.67,0.73,5.63,"rbbhr srrbbb rrrhhr rbbbr bsrrbs bbrrb brbrrs",
		"Bank a lead wreck before the next Bowser shoves through."],
	# A double train of shunting tankers with a recovery tail. The next
	# watch takes the shoulder past these queues without a single tow.
	["Twin bowsers",5.8,0.76,5.56,"rrrbb brrbrrb rbbrrr rrhhssr rrbbrb bbbrrrb rbrhbs",
		"Hold the lead Bowser at the crossing before its mate forces a way past."],
	["Empty saddle",5.7,0.96,5.9,"brbbb bbbrr rbbbr bbbbb hrbbb bbrbrb",
		"Watch the shoulder for riders while the tankers regroup."],
	["Cross traffic",9.3,0.77,5.84,"rbbbbr bhrrbb rrbrsb rbbrsr brbhrr rbbrr bbsrrr",
		"Use the return bend to catch riders that survive the first pass."],
	["Tow in tandem",11.8,0.73,6.01,"rbbhss rsrbbr bbrbrs bbrrhs srrbbbr brbrrb brsrbb",
		"Catch a second Picker circling behind the first."],
	["Tankers last",12.5,0.69,5.67,"bbbbrh rbbrrr rbbbrh rbbrb rrrbrh rrbbbs rbbrrr",
		"Aim at the back of the pack to keep the heavy cabs in reach."],
	# The charge of riders is a shorter test of tracking. The final four
	# trains pair it with queue breakers, tow crews and the toll ram.
	["Shoulder run",11.1,0.68,4.92,"bbbrbb bbbbrr bbbhrb bbrbbb rbbbbr bbrbrb bbbbbb",
		"Catch the lead bike with a Ratchet and leave the group to the mortar."],
	["Gate cutters",13.9,0.7,5.84,"rrrbbr rrrhbb brrrbs rrbrbr hrrsrr brrbrb rbrhrr",
		"Use a Tow hook to bunch the train behind a Bowser."],
	["Blind return",14.8,0.65,5.62,"rbbbhrr brrbsrb rrbsbrr brbbrr brrhhbr rsbbrr rbbrbss",
		"Protect the second crossing against two Bowsers buried in the escort."],
	["Last recovery",15.6,0.65,5.56,"bbhssbr rbbbrrr brbrrb rsbbrb rrbbrsb hrbsbrr bbrrrbs",
		"Watch both ends of the loop for Pickers returning to the wrecks."],
	["The toll road",10.8,0.65,5.41,"hhsbrrb rrbbrss brrbbrb rbsrXrrb bbrbrssr hbrshrrb rrbbrbb",
		"Put the Toll collector under fire before it can ram the depot."],
]

const CUT:=[
	# Fan timing. First show a lone ridge pilot above the tipper.
	# Switch the quarry trucks to the other bench before the first dig.
	["High wire",1.42,.89,4.42,"RTbrbk hrrbtb bBhrSbb rrbrTB hRbbRb BbrTRs bRrb",
		"Keep a gun on the ridge flight while Tippers slow ground fire."],
	["Crosswind",1.9,.86,4.55,"tbrbB rthBBb Rbbrb TBrbbz bbrBB rTBrb tHbbsr",
		"Guard the bench outside the fan’s sweep."],
	["Under the belt",4.35,.83,4.36,"CrtBr cbhsrB CtBcb rccbrb bBCrrT CrHTCb kkkCrb CtbBrs",
		"Cover the place where each Auger surfaces near the belt."],
	["Upper bench",2.49,.79,4.67,"TTbrZ RTrBb rTBbsB tbrhBz RTbBrb TrBzbr cRhrbB",
		"Watch the far grade while the fan clears the first tipper."],
	["Scale queue",2.57,.78,4.56,"HhTrrb CrzrbB crRbTB cBrBtz bBrrZB rthbrC CrbRRz Rctbrs",
		"Aim a mortar at the two Bowsers meeting at the scales."],
	# Both tips arrive together. Breakers drive the pair into a jam on
	# the weighbridge. The quarry releases a lighter ridge watch after it.
	["Twin tips",6.55,.74,4.15,"brRBrb RrZzbr bhBrRb TtZzkkR TtZzbbr HtrBBz cRrTbr rzbRrB",
		"Split the lead Tipper from the Breakers before both cuts join."],
	["Dust settles",2.48,.91,4.54,"kbRbb bbRrrb RbKkbr hBbRr brBBb krbRrb",
		"Use a fast gun to catch loose Gliders between the ridge patrols."],
	["Blind siding",5.4,.79,4.48,"tBrtbs rTrrCt tbkkkb bBRThb ctrbrb bcthbs rtCbRb TbrTbr",
		"Keep air cover free while Tippers slow fire on the lower grade."],
	["Split shifts",4.74,.77,4.48,"TBRbbr TBRcCr TBRbsb thbrbB tbbrZb tbcrCc TbrHBz rRbbZb",
		"Choose which grade gets clear sight when the convoy changes sides."],
	["Cutter teeth",8.22,0.74,4.1,"brCcrb CcrBrb hhRCbr czBrTr TbbCcr rbCcbB crBbCZ rbRbrB",
		"Cover both sides of the merge as Augers dive beneath the queue."],
	["Breakbulk",5.5,.80,4.38,"bRrrZb bBrzRb bbrZBB RbRHbR rbbrzb rBbrzb bbbRbr",
		"Catch the Breakers at the bend before a line of Buggies forms."],
	["Night freight",6.15,0.72,4.0,"brTHBc rkrbrC TCHbrz cBrbrr rbThBr rCBtcZ brbrrb cTrbrz",
		"Cover the ridge flight while dust settles over the lower lane."],
	["Red brake",10.4,0.72,4.0,"BbztcBr ZTbRbc brZrbs rCrRzbh tTzBbr crBzRB HhRbTr ZbcrRzr",
		"Catch each Breaker before the two Tippers reach the scales."],
	["Borrowed light",7.35,0.69,4.17,"TkbRbrr bRckrrb rRthBbz CrcTrbr rRbchBb bTrBzbb rrRkTbr HBrbcBr",
		"Aim down the longer grade to keep the Auger exits covered."],
	["Last firing",6.12,0.67,4.15,"TchrbrB rrhTBbc kkBRRTb RbrcBrc crBrbrb bthXBrbr crTrkbb hTTrbrc",
		"Clear one grade for a long shot at the Kiln rake before the final rush."],
]

static func apply(g):
	var next:Array=g.waves.slice(0,3)
	for i in 3:next[i].brief=OPENINGS[g.stop][i]
	if g.stop==0:
		next[2].scale=1.91
		next[2].formation="hrbsb rrbbhsbrbbrs rhrbsb brbsb rrbsb rsbbrrb"
		next[2].gap=4.18
	else:
		# Bring the first Breaker up behind a loaded Bowser while there
		# are still only two crews standing over the scales.
		next[2].scale=1.8
		next[2].gap=3.7
	for order:Array in (PASS if g.stop==0 else CUT):
		var wave:Dictionary={"name":order[0],"scale":order[1],"spacing":order[2],"gap":order[3],"bounty_cut":2,"clear_bonus":13,
			"formation":order[4],"brief":order[5]}
		if g.stop==1:
			wave.formation=""
			wave.grades=""
			for c in order[4]:
				wave.formation+=c if c=="X" else c.to_lower()
				wave.grades+=" " if c==" " else ("0" if c==c.to_upper() or c=="k" else "1")
		if next.size()==8:wave.foreman="h" if g.stop==0 else "t"
		next.append(wave)
	g.waves=next
