extends RefCounted
## Dispatch timing at the two narrow crossings. The first three columns
## are the health factor, seconds between vehicles and gap between groups.
## A fourth column replaces the formation. Leave all other convoys intact.
const SALT_RELIEF:={
	4:[1.13,.84,4.65,"bbkr rhrdb bbrb rbbhbr rbrb brbdrb rbrbrb"],
	8:[4.4,.71,4.88],
	9:[4.75,.73,4.95],
	10:[4.8,.71,4.85,"rrbbrdb bcchdrb kbbrkkbc brrcrcb bbhdcrdr rbhXrbc rdbrkbrc cccrkkbbcrr"]
}
const SALT_STANDARD:={
	6:[3.46,.74,4.48],
	8:[4.78,.68,4.75]
}
const SALT_DROUGHT:={9:[11.55,.56,3.8]}
const TIDE_RELIEF:={
	6:[3.25,.75,3.79,"hbbbrt bbrbbb htrrbzb rbbozt bbbrrbs bbrthrb bbbrhbt brbbrzr"],
	7:[3.65,.76,3.92,"hhtstrb cbctrb bkrtkbb rcrttb bbrhbtb cbbcrbr bhrsbtc rhtrbtr"],
	8:[3.85,.75,4.05,"bcchtrb trtbnrt kktrbk ccrtbct rbhtbbt hrtbccr ckbkrrb hrbrtnb"],
	9:[3.95,.73,4.15,"rthstbc brrttbk hbctrtt bkbkt cttrhbb hsrcbtb bcrchrr ccbrttk"],
	10:[4.1,.73,4.16,"brhbbtr bktkb tbbrnrt brrbbtr rrbhbt hXtrrt bkrtkb ttrknb ttrtbbr"]
}

const TIDE_STANDARD:={
	# Space out the first floating vans and split the last Tender pair.
	5:[2.05,.91,4.5,"crrtb hbscrb rcnhbr bcrrbt bbrbbct trbsct rrcbbn bhrbtr"],
	7:[4.55,.74,3.73],
	8:[4.8,.74,4.1],
	9:[7.65,.69,4.5,"rthstbc brrttbk hbbctrt bkkbkkt cttrhbb hsrcbtb bcrchrr ccbrttk"]
}

static func apply(g):
	var schedule:Dictionary
	if g.stop==2:
		# Leave one Glider to signal the new flight path on Relief.
		# On Drought the last recovery train uses the short block.
		schedule=[SALT_RELIEF,SALT_STANDARD,SALT_DROUGHT][g.mode]
	elif g.stop==3:
		# Smaller floating sections leave space to learn the pump.
		# Space the last Tender pair farther apart on Standard.
		schedule=[TIDE_RELIEF,TIDE_STANDARD,{}][g.mode]
		if g.mode==1:
			g.waves[9].formation=g.waves[9].formation.replace("ttrtbbrbrt","trbbrr")
			g.waves[9].scale*=.81
			g.waves[9].gap+=.57
		if g.mode==2:
			# Leave the ground crews room to strip the plate on the tug.
			g.waves[6].scale*=.91
			g.convoy.X.hp=roundi(g.convoy.X.hp*.87)
	else:return
	for n in schedule:
		var row:Dictionary=g.waves[n-1]
		var change:Array=schedule[n]
		row.scale=change[0]
		row.spacing=change[1]
		row.gap=change[2]
		if change.size()==4:row.formation=change[3]
