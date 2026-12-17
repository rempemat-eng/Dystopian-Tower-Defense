extends RefCounted

## Regional Line only. Keep the first three teaching dispatches intact on
## both roads. Names, armour, cab interval, extra gap and convoy order.
## b Runner, r Buggy, h Bowser, s Picker. On the Cut add t Lime tipper,
## z Breaker, k Glider, c Auger. X is the local machine. Capitals take
## the upper grade. Every Glider flies from the quarry ridge.
const OPENINGS:=[
	[
		"Cover the bend and both passes through the crossing.",
		"Bank the wreck before the next Bowser crushes it.",
		"Keep a gun on the Picker while it hooks the first wreck.",
	],[
		"Cover the weighbridge where both grades meet.",
		"Aim the fan across the first Lime tipper to clear its dust.",
		"Separate the first Breaker from the queue before it shoves.",
	]
]

const PASS:=[
	# The first return from the loop meets the second Bowser. Give the
	# riders a clear shoulder, then bury a pair of Pickers in the pack.
	["Late brakes",1.65,0.82,6.0,"rrbbsb bbbhr rbbrr bbrsr hrbbsb rbbbr bbsrrr",
		"Time a mortar hit for the second train entering the crossing."],
	["Fence runners",1.85,0.79,5.85,"bbbbr rrbbbr bbbbb hrbbrr bbbbbr rbbbr rrbbbb",
		"Use a fast gun to catch riders passing the Buggies."],
	["Second hook",2.14,0.85,5.9,"rrbsb hrrssb brbbrr rbbbs rrhss bbrbr rrrbbb",
		"Cover the back of each Bowser where two Pickers follow."],
	["Cold engines",2.62,0.8,6.07,"rrbrr rrbhbr rrrbb brrbr rrbrr rhrrb bbrsrr",
		"Aim into the slower knot of Buggies on the return road."],
	["Tanker yard",3.21,0.81,5.82,"rbbhr srrbbb rrrhhr rbbbr bsrrbs bbrrb brbrrs",
		"Bank a lead wreck before the next Bowser shoves through."],
	# A double train of shunting tankers with a recovery tail. The next
	# watch takes the shoulder past these queues without a single tow.
	["Twin bowsers",4.27,0.76,5.56,"rrrbb brrbrrb rbbrrr rrhhssr rrbbrb bbbrrrb rbrhbs",
		"Hold the lead Bowser at the crossing before its mate forces a way past."],
	["Empty saddle",3.68,0.96,5.9,"brbbb bbbrr rbbbr bbbbb hrbbb bbrbrb",
		"Switch a gun to the shoulder while the tankers regroup."],
	["Cross traffic",5.12,0.77,5.84,"rbbbbr bhrrbb rrbrsb rbbrsr brbhrr rbbrr bbsrrr",
		"Use the return bend to catch riders that survive the first pass."],
	["Tow in tandem",5.53,0.73,6.01,"rbbhss rsrbbr bbrbrs bbrrhs srrbbbr brbrrb brsrbb",
		"Catch a second Picker circling behind the first."],
	["Tankers last",6.21,0.69,5.67,"bbbbrh rbbrrr rbbbrh rbbrb rrrbrh rrbbbs rbbrrr",
		"Aim at the back of the pack to keep the heavy cabs in reach."],
	# The charge of riders is a shorter test of tracking. The final three
	# trains pair it with queue breakers, tow crews and the toll ram.
	["Shoulder run",6.38,0.68,4.92,"bbbrbb bbbbrr bbbhrb bbrbbb rbbbbr bbrbrb bbbbbb",
		"Catch the lead bike with a Ratchet and leave the group to the mortar."],
	["Gate cutters",7.65,0.7,5.84,"rrrbbr rrrhbb brrrbs rrbrbr hrrsrr brrbrb rbrhrr",
		"Keep a Tow hook on the last Bowser to bunch the train."],
	["Blind return",8.78,0.65,5.62,"rbbbhrr brrbsrb rrbsbrr brbbrr brrhhbr rsbbrr rbbrbss",
		"Protect the second crossing against two Bowsers buried in the escort."],
	["Last recovery",10.0,0.65,5.56,"bbhssbr rbbbrrr brbrrb rsbbrb rrbbrsb hrbsbrr bbrrrbs",
		"Watch both ends of the loop for Pickers returning to the wrecks."],
	["The toll road",9.25,0.65,5.41,"hhsbrrb rrbbrss brrbbrb rbsrXrrb bbrbrssr hbrshrrb rrbbrbb",
		"Put the Toll collector under fire before it can ram the depot."],
]

const CUT:=[
	# Fan timing. First show two ridge patrols over the same tipper.
	# Switch the quarry trucks to the other bench before the first dig.
	["High wire",1.58,.89,4.42,"RTkbkb hrrbtb bBhrSbb rkkrTB hRbbRk BbrTRs bRrk",
		"Keep a gun on the ridge flight while Tippers mask the road."],
	["Crosswind",1.80,.86,4.55,"tbrbB rthBBb Rbbrb TBrbbz bbrBB rTBrb tHbbsr",
		"Turn the fan toward the bench carrying the next Tipper."],
	["Under the belt",2.14,.83,4.41,"CrtBr cbhsrB CtBcb rccbrb bBCrrT CrHTCb kkbCrb CtbBrs",
		"Cover the place where each Auger surfaces near the belt."],
	["Upper bench",2.38,.79,4.67,"TTbrZ RTrBb rTBbsB tbrhBz RTbBrb TrBzbr cRhrbB",
		"Turn the fan up the grade before the paired Tippers arrive."],
	["Scale queue",2.57,.78,4.56,"HhTrrb CrzrbB crRbTB cBrBtz bBrrZB rthbrC CrbRRz Rctbrs",
		"Time a blast for the two Bowsers meeting at the scales."],
	# Both tips arrive together. Breakers drive the pair into a jam on
	# the weighbridge. The quarry releases a lighter ridge watch after it.
	["Twin tips",3.07,.74,4.30,"brRBrb RrZzbr bhBrRb TtZzbrR TtZzbbr HtrBBz cRrTbr rzbRrB",
		"Split the lead Tipper from the Breakers before both cuts join."],
	["Dust settles",2.48,.91,4.54,"kbRbb bbRrrb RbKkbr hBbRr brBBb krbRrb",
		"Use a fast gun to catch loose Gliders between the ridge patrols."],
	["Blind siding",2.98,.79,4.63,"tBrtbs rTrrCt tbkrkb bBRThb ctrbrb bcthbs rtCbRb TbrTbr",
		"Keep air cover free while the lower Tippers hide their escort."],
	["Split shifts",3.34,.77,4.48,"TBRbbr TBRcCr TBRbsb thbrbB tbbrZb tbcrCc TbrHBz rRbbZb",
		"Choose which grade gets clear sight when the convoy changes sides."],
	["Cutter teeth",3.73,.74,4.50,"brCcrb CcrBrb hhRCbr czBrTr TbbCcr rbCcbB crBbCZ rbRbrB",
		"Cover both sides of the merge as Augers dive beneath the queue."],
	["Breakbulk",3.31,.80,4.38,"bRrrZb bBrzRb bbrZBB RbRHbR rbbrzb rBbrzb bbbRbr",
		"Catch the Breakers at the bend before a line of Buggies forms."],
	["Night freight",4.11,.72,4.31,"brTHBc kkrbrC TCHbrz cBrbrr rbThBr rCBtcZ brbrrb cTrbrz",
		"Cover the ridge flight while dust settles over the lower lane."],
	["Red brake",4.49,.72,4.28,"BbztcBr ZTbRbc brZrbs rCrRzbh tTzBbr crBzRB HhRbTr ZbcrRzr",
		"Catch each Breaker before the two Tippers reach the scales."],
	["Borrowed light",4.93,.69,4.32,"TkbRbrr bRckrrb rRthBbz CrcTrbr rRbchBb bTrBzbb rrRkTbr HBrbcBr",
		"Aim down the longer grade to keep the Auger exits covered."],
	["Last firing",5.69,.67,4.34,"TchrbrB rrhTBbc kkBRRTb RbrcBrc crBrbrb bthXBrbr crTrkbb hTTrbrc",
		"Clear one grade for a long shot at the Kiln rake before the final rush."],
]

static func apply(g):
	var next:Array=g.waves.slice(0,3)
	for i in 3:next[i].brief=OPENINGS[g.stop][i]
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
