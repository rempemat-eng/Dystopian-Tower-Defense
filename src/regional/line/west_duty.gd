extends RefCounted
## Dispatch amendments for the first four stops on the linked route.
## Cards without a change keep their full original order. In particular
## waves one and two of the Pass share both openings with the lesson.
##
## b Runner, r Buggy, h Bowser, s Picker, k Glider, c Auger, z Breaker,
## t local tipper or Tender, d flatbed, o Road boss, n Pontoon van.
## Capitals on the Cut descend the upper grade. X is the local machine.

const PASS:={
	# The early watch has three crews, all for ground traffic. First
	# tighten a train on the crossing, then send the bikes round it.
	4:["Late brakes","rrbbsb bbbhrr rbbhsb rrbbbs hrbbsb rrbbhr bbsrrrbb"],
	5:["Double draw","bhrbrsb rrhbbbr bbrsbbb hrbrbss bbbbhrb rrrbbrr bbbsbbbr"],
	6:["Shoulder run","bbbbbb rbrhbbb hbbbsbb bbrbbbr hbbbrrb rrhbsrr bbrbbrr brbbrbbb"],
	# Back-to-back recovery cabs test a hand pickup and a reel. Paired
	# tankers on the next shift leave a much shorter collection window.
	7:["Second hook","hbssrrb bbhrbsb rrbbbhb hbrrssb rbbbrrr bhbssrb hrrbbbr rbbrrbs"],
	8:["Tanker yard","hhsrrrb rrrbhrsb brrbbrr rrbrsbr hbrrbrs bbsrhhr rbrhsrr rrrbrrsb"],
	9:["Blind return","bbbbhrr brrbrhb hrbsbbrr brsbhrb rrrbbbs brhbsrb rbbrbss rbrhhbrb"],
	10:["The toll road","hhsbrrb rrbbrss brrbhhb hrbrrrb hhrbrbbb rbsrXrrh bbrbrssr hhbbrshrrb"]
}
const CUT:={
	# The buffer follows the slowing pickups. Control which train
	# catches the other at the scales by choosing a fan bearing.
	3:["Buffer stop","HBrzsb thrzbb rTrBHB hrSzbb TBrbbz hrbsRZ"],
	5:["Runaway grade","bBBzbbr thBBbR hTbrbBR rbbbsZb TBrZBBb rHBbsrr bbtbHBb RbKkbZb"],
	7:["Scale queue","HhTrrbc CrzrbcB HcrRbTB ccrBtzb bbrrhZB rthbrCB CrbRRzb hRctbrs"],
	9:["Night freight","brTHBcbr KkRbrct TCHbrzzr cBrbrrb rbThBrbb rCBtcZrb brbrrbC cTrhbrzb"],
	10:["Last firing","TchrbrB rrhTBbc KkbRRTbb HRbrcBrc crHBhbrb bthXBrbr crTHrkbbb hTTrhhrc"]
}
const SALT:={
	# A black car leads a rail-buffer escort. The flatbed competes
	# for wrecks when the same pair returns after the siding.
	5:["Priority crossing","bbbbrz hrbbsrb rrbbhdb bbrozrr hbbdsrb bbrbrzb rbbrbbb bbrrboz"],
	7:["Short blocks","brhdrb bccrcb rbrrrdb bcrczb rbcozb brbhdr brrrhdb ccrozbr"],
	9:["Empty return","hbrdczb drbbrdb bcccbrbr rbhdrzb brozbrb ccbrrzb hbrbrdzb rbbozdb"],
	10:["No free track","rrbbrdb bcchdrb kbbrkkbc brrcrcb bbhdcrdr rbhXrbc rdbrkbrc cccckkkkkbbbbcrr"]
}
const COAST:={
	# Show the new float gear alongside a Tender before a long
	# queue. The next crossing puts them on opposite sides of a spill.
	2:["Side floats","hrtt nrbb hrtbb rbbrt hbbnr brrbt brrhbt"],
	5:["Silt trap","crrttb hbscrb rcnhbr bcrrbt bbrbbct trbsct rrcbbn bhrbtr"],
	6:["Shore leave","hbbbrt bbrbbb htrrbzb rbboztt bbbrrbs bbrthrb bbbrhbt brbbozr"],
	8:["No moorings","bcchtrb trtbnrt kkktrbk ccrtbct rbhtbbt hrtbccr ckbkrrb hrbrtnb"],
	10:["The last gate","brhbbtr bkktkkb tbbrnrt brrbbtr rrbhbbt hXtrrtt bkbrtkb ttrknbtb ttrtbbrbrt"]
}

static func apply(g):
	if g.map.id not in ["deadwater","limekiln","salt","coast"] or g.waves.size()!=10:return
	var amendments:Dictionary=[PASS,CUT,SALT,COAST][g.stop]
	var first:int=amendments.keys()[0]
	if g.waves[first-1].name==amendments[first][0]:return
	# Keep the original route data intact. Its own difficulty settings
	# (including Relief's taper) have already adjusted each wave scale.
	g.waves=g.waves.duplicate(true)
	g.convoy=g.convoy.duplicate(true)
	for number in amendments:
		var order:Array=amendments[number]
		var row:Dictionary=g.waves[number-1]
		row.name=order[0]
		row.formation=order[1]
		if g.stop==1:
			row.formation=""
			row.grades=""
			for code in order[1]:
				row.formation+="X" if code=="X" else code.to_lower()
				row.grades+=" " if code==" " else ("0" if code==code.to_upper() or code=="k" else "1")
		# Only the replaced formation loses the original Drought escort.
		# Restore that escort once with its own grade and convoy spacing.
		if g.mode==2 and "h" in row.formation:
			g.map.traffic.reinforce(row,row.formation.find("h"))
	if g.stop==0:
		# Road groups follow the crossing twice. Longer breathing room
		# between the late trains keeps their return trips distinct.
		for i in range(3,10):
			g.waves[i].gap+=.53
			g.waves[i].scale*=1.+.08*maxi(0,i-5)
		# Avoid a second health spike on the return road. Give a
		# sustained single-target order time to turn onto the collector.
		g.waves[8].scale*=.963
		g.waves[9].gap+=.25
		g.convoy.X.hp=roundi(g.convoy.X.hp*.86)
		if g.mode==2:g.convoy.X.hp=roundi(g.convoy.X.hp*1.08)
		g.convoy.X.damage=[4,6,5][g.mode]
		g.convoy.X.ram_seconds=[4.5,3.4,2.5][g.mode]
		# Brake in the player's first kill zone, not beyond the last bend.
		g.convoy.X.toll_line=g.map.distances[preload("res://src/maps/deadwater.gd").CROSSING.x]-.6
	elif g.stop==1:
		# Keep both grades live but separate the final flight from the
		# ground rush. The first airborne pair still teaches air cover.
		g.waves[6].scale*=.952
		for i in [7,8,9]:
			g.waves[i].gap+=.34
			g.waves[i].scale*=.91
		# Clear a window for the air watch on the second grade.
		g.waves[3].gap+=.19
	elif g.stop==2:
		# Separate the shoulder riders on the short pad run.
		g.waves[7].gap+=.49
		g.waves[7].scale*=.93
	elif g.stop==3:
		# Floating vans split fire at the flood gates. Give the local
		# watch a window to stop the tug after the last van emerges.
		g.convoy.X.hp=513
		# Do not let both tenders reach the flooded bypass in lockstep.
		for i in [7,8,9]:g.waves[i].gap+=.42

	# Front-load the contest for the first refit. A wider gap on the
	# Cut lets the upper convoy clear before the last lower escort.
	var pressure:Array=[
		[1.,1.,1.06,1.14,1.18,1.21,1.16,1.12,1.01,1.],
		[1.,1.,1.03,1.01,1.04,1.04,1.01,.98,.94,.94],
		[1.,1.,1.03,1.,1.05,1.06,1.05,1.02,1.,1.],
		[1.,1.,1.04,1.09,1.10,1.10,1.07,.96,.99,1.]
	][g.stop]
	for i in 10:g.waves[i].scale*=pressure[i]
	if g.stop==0 and g.mode==2:g.waves[8].scale*=.94
	if g.stop==0 and g.mode==1:
		# Put a pair of close trains through the unattended crossing
		# before the second refit. Separate the return before the ram.
		for i in range(2,9):
			g.waves[i].scale*=[1.65,2.12,1.83,1.58,1.19,1.10,.76][i-2]
		for i in [2,3,4]:g.waves[i].gap-=.74
		g.waves[8].gap+=.94
		# Separate the final escort from the ram to let single-target crews turn.
		g.waves[9].gap+=1.05
		# Four early returns raise pressure ahead of the ordinary escorts.
		for i in range(3,7):
			g.waves[i].scale*=[1.06,1.24,1.66,1.10][i-3]
			g.waves[i].gap-=[.60,.50,1.40,0.][i-3]
	if g.stop==1 and g.mode==2:
		for i in range(5,10):g.waves[i].gap+=.38
	# A shorter interval between middle trains on the two long routes.
	# Leave the teaching waves, the last pair and the Drought book alone.
	if g.mode==0 and g.stop in [0,2,3]:
		for i in range(4,7):
			g.waves[i].gap-=.36
			g.waves[i].scale*=[1.139,1.,1.043,1.143][g.stop]
	if g.mode==1 and g.stop==3:
		for i in range(4,8):
			g.waves[i].scale*=1.076
			g.waves[i].gap-=.23
	if g.stop<2:preload("res://src/regional/line/trims/pass.gd").apply(g)
	else:preload("res://src/regional/line/trims/coast.gd").apply(g)
	# The linked Pass replaces all classic drill trains. Check the actual
	# orders after escort and difficulty changes, including challenge runs.
	if g.stop==0 and not g.overtime and not g.waves.any(func(row):return "c" in row.formation):
		g.map.omit_galleries()
