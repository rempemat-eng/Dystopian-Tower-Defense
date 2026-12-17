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
	["Late brakes",2.65,0.8,4.76,"rrbbsb bbbhr rbbrr bbrsr hrbbsb rbbbr bbsrrr",
		"Set a mortar to cover the second train entering the crossing."],
	["Fence runners",4.36,0.72,4.65,"bbbbrbbbrrbbbr rr bbb hrbbrr bbbbr brbb rrbbr",
		"Use a fast gun to catch riders passing the Buggies."],
	["Second hook",4.13,0.76,5.18,"rrbsb hrrssb brbbrr rbbbs rrhss bbrbr rrrbbb",
		"Cover the back of each Bowser where two Pickers follow."],
	["Cold engines",5.21,0.72,5.17,"rrbrr rrbhbr rrrbb brrbr rrbrr rhrrb bbrsrr",
		"Aim into the slower knot of Buggies on the return road."],
	["Tanker yard",5.67,0.73,4.99,"rbbhr srrbbb rrrhhr rbbbr bsrrbs bbrrb brbrrs",
		"Bank a lead wreck before the next Bowser shoves through."],
	# A double train of shunting tankers with a recovery tail. The next
	# watch takes the shoulder past these queues without a single tow.
	["Twin bowsers",5.80,0.76,4.92,"rrrbb brrbrrb rbbrrr rrhhssr rrbbrb bbbrrrb rbrhbs",
		"Hold the lead Bowser at the crossing before its mate forces a way past."],
	["Empty saddle",5.70,0.96,5.26,"brbbb bbbrr rbbbr bbbbb hrbbb bbrbrb",
		"Watch the shoulder for riders while the tankers regroup."],
	["Cross traffic",8.85,0.77,5.20,"rbbbbr bhrrbb rrbrsb rbbrsr brbhrr rbbrr bbsrrr",
		"Use the return bend to catch riders that survive the first pass."],
	["Tow in tandem",8.00,0.73,3.71,"rbbhss rsrbbr bbrbrs bbrrhs srrbbbr brbrrb brsrbb",
		"Catch a second Picker circling behind the first."],
	["Tankers last",7.44,0.69,3.62,"bbbbrh rbbrrr rbbbrh rbbrb rrrbrh rrbbbs rbbrrr",
		"Aim at the back of the pack to keep the heavy cabs in reach."],
	# The charge of riders is a shorter test of tracking. The final four
	# trains pair it with queue breakers, tow crews and the toll ram.
	["Shoulder run",8.65,0.68,2.92,"bbbrbb bbbbrr bbbhrb bbrbbb rbbbbr bbrbrb bbbbbb",
		"Catch the lead bike with a Ratchet and leave the group to the mortar."],
	["Gate cutters",8.06,0.72,3.47,"rrrbsr rrrhbr brrrbs rrrrbr hrrsrr brrbrb rbrhrr",
		"Use a Tow hook to bunch the train behind a Bowser."],
	["Blind return",8.76,0.69,3.55,"rbbbhrr brrbsrb rrbsbrr brbbrr brrhrbr rsbbrr rbbrbss",
		"Protect the second crossing against two Bowsers buried in the escort."],
	["Last recovery",11.60,0.65,4.31,"bbhssbr rbbbrrr brbrrb rsbbrb rrbbrsb hrbsbrr bbrrrbs",
		"Watch both ends of the loop for Pickers returning to the wrecks."],
	["The toll road",10.80,0.65,4.10,"hhsbrrb rrbbrss brrbbrb rbsrXrrb bbrbrssr hbrshrrb rrbbrbb",
		"Put the Toll collector under fire before it can ram the depot."],
]

const CUT:=[
	# Fan timing. First show a lone ridge pilot above the tipper.
	# Switch the quarry trucks to the other bench before the first dig.
	["High wire",1.16,0.82,3.67,"RTbrbk hrrbtb bBhrSbb rrbrTB hRbbRb BbrTRs bRrb",
		"Keep a gun on the ridge flight while Tippers slow ground fire."],
	["Crosswind",1.92,0.79,3.80,"tbrbB rthBBb Rbbrb TBrbbz bbrBB rTBrb tHbbsr",
		"Guard the bench outside the fan’s sweep."],
	["Under the belt",2.49,0.76,3.61,"CrtBr cbhsrB CtBcb rccbrb bBCrrT CrHTCb kkkCrb CtbBrs",
		"Cover the place where each Auger surfaces near the belt."],
	["Upper bench",2.64,0.72,3.92,"TTbrZ RTrBb rTBbsB tbrhBz RTbBrb TrBzbr cRhrbB",
		"Watch the far grade while the fan clears the first tipper."],
	["Scale queue",2.88,0.71,3.81,"HhTrrb CrzrbB crRbTB cBrBtz bBrrZB rthbrC CrbRRz Rctbrs",
		"Aim a mortar at the two Bowsers meeting at the scales."],
	# Both tips arrive together. Breakers drive the pair into a jam on
	# the weighbridge. The quarry releases a lighter ridge watch after it.
	["Twin tips",3.30,0.67,3.40,"brRBrb RrZzbr bhBrRb TtZzkkR TtZzbbr HtrBBz cRrTbr rzbRrB",
		"Split the lead Tipper from the Breakers before both cuts join."],
	["Dust settles",2.91,0.84,3.31,"kbRbb bbRrrb RbKkbr hBbRr brBBb krbRrb",
		"Use a fast gun to catch loose Gliders between the ridge patrols."],
	["Blind siding",3.64,0.72,3.73,"tBrtbs rTrrCt tbkkrb bBRThb ctrbrb bcthbs rtCbRb TbrTbr",
		"Keep air cover free while Tippers slow fire on the lower grade."],
	["Split shifts",3.77,0.70,3.73,"TBRbbr TBRcCr TBRbsb thbrbB tbbrZb tbcrCc TbrHBz rRbbZb",
		"Choose which grade gets clear sight when the convoy changes sides."],
	["Cutter teeth",4.10,0.67,3.35,"brCcrb CcrBrb hhRCbr czBrTr TbbCcr rbCcbB crBbCZ rbRbrB",
		"Cover both sides of the merge as Augers dive beneath the queue."],
	["Breakbulk",4.25,0.73,3.00,"bRrrZb bBrzRb bbrZBB RbRHbR rbbrzb rBbrzb bbbRbr",
		"Catch the Breakers at the bend before a line of Buggies forms."],
	["Night freight",4.04,0.68,3.00,"brTHBc rkrbrC TCHbrz cBrbrr rbThBr rCBtcZ brbrrb cTrbrz",
		"Cover the ridge flight while dust settles over the lower lane."],
	["Red brake",4.35,0.67,3.00,"BbztcBr ZTbRbc brZrbs rCrRzbh tTzBbr crBzRB HhRbTr ZbcrRzr",
		"Catch each Breaker before the two Tippers reach the scales."],
	["Borrowed light",4.70,0.65,3.10,"TkbRbrr bRckrrb rRthBbz CrcTrbr rRbchBb bTrBzbb rrRkTbr HBrbcBr",
		"Aim down the longer grade to keep the Auger exits covered."],
	["Last firing",4.94,0.60,3.10,"TchrbrB rrhTBbc kkBRRTb RbrcBrc crBrbrb bthXBrbr crTrkbb hTTrbrc",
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
		next[2].scale=1.44
		next[2].spacing-=.07
		next[2].gap=2.95
	for order:Array in (PASS if g.stop==0 else CUT):
		var wave:Dictionary={"name":order[0],"scale":order[1],"spacing":order[2],"gap":order[3],"bounty_cut":2,"clear_bonus":13,
			"formation":order[4],"brief":order[5]}
		if g.stop==1:
			wave.formation=""
			wave.grades=""
			for c in order[4]:
				wave.formation+=c if c=="X" else c.to_lower()
				wave.grades+=" " if c==" " else ("0" if c==c.to_upper() or c=="k" else "1")
		if next.size()==8:
			wave.foreman="h" if g.stop==0 else "t"
			if g.stop==1:
				wave.foreman_plates=1
				wave.brief="Break the lead Tipper’s plate with Ratchet or a mortar."
		next.append(wave)
	g.waves=next
