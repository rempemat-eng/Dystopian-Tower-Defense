extends RefCounted
## Longer Campaign patrols start after the two local teaching trains.
## Rows carry name, hull factor, interval, separation, manifest and road tip.
## Capitals at the mill go by the short court, lower case via the drying road.
const LOCK:=[
	["Skins on the bank",1.57,1.08,5.27,"rnr th rrt nrr pr rn ppz",
		"Drain the Skin carts before they reach the table."],
	["Room for the boss",1.72,.97,5.07,"hoz rpt nr pr oz nrr rr",
		"Break the Road boss’s escort before the queue crosses."],
	["West bollards",1.63,.99,5.46,"tpn rr rht nr rpn rr ppr",
		"Cut the first cart and collect it before the Bowser arrives."],
	["The east landing",2.53,1.01,6.1,"rkk tnr pkrr kt kr kpr prbr",
		"Cover the east landing against Gliders flying over the table."],
	["Short tow",3.0,1.11,5.88,"rs hpns srkt rrp nkp pk zr",
		"Claim the Bowser wreck before the next Picker drops its hook."],
	["Empty return",3.85,1.14,5.94,"tpn nrk pkzr prn rsk tkr pr kpk",
		"Target the second tractor as it queues on the west bank."],
	["Above the ropes",4.76,1.08,5.8,"kkrp kkr hnk oz nksnk kpk rkkn pps",
		"Watch where the new flight path turns above the east bank."],
	["Pinch point",4.28,1.09,5.68,"ptp krr ppr rpz pnn zhr prr pks bpk",
		"Stop block can brake a Pinch cab as it sprints out of the queue."],
	["The head rigger",5.61,.91,5.2,"rpk nnkt zrpk tpk krk tkkp znpr rks prk",
		"Cut the foreman’s carts before the tractor reaches the table."],
	["Towpath patrol",3.8,1.17,6.23,"brb nrs hk ppb zr rrs bro kk",
		"Catch Runners on the bend as they slip past the heavy load."],
	["Snatch block",5.0,.91,5.63,"phkk rrs tnnk hksrt rp nk ozp kps",
		"Aim at the Picker before it takes the Bowser wreck."],
	["Pawl and ratchet",5.6,.91,5.53,"ozr zpn tkk zrp rkz hzp kkz npz",
		"Cover the east bank where Breakers shove the queue forward."],
	["Cradle watch",5.6,.9,5.63,"rtkp tpk nkkn nksnk kpk rnrk rrps",
		"Guard the flight path as two tractors queue for the deck."],
	["Lift the hawser",6.6,.9,5.45,"rkk knt npr pnrk zzr hkoz rpk ptr",
		"Clear the first wing before the Road boss reaches the bend."],
	["Sand ballast",6.78,1.02,5.73,"nrr bpn rbr rk rpr rrp bzr zrk",
		"Runners test the shoulder while the Skin carts fill the lock."],
	["Tight draw",7.15,.87,5.53,"krpp ntp rpp zpp prrkk nrkp rp ppr",
		"Brake Pinch cabs before they sprint from behind the tractor."],
	["Full cradle",7.59,.83,5.35,"rkkp trr nnkk ozp nksnk kpk rkkp pps",
		"Gliders pass over the tractor as it crosses the lock."],
	["Brake shoes",8.36,.82,4.93,"ptpk hks ppnn ozr knkr ppr pkkr nrkk kzpr",
		"A Picker can get to the Bowser wreck while the wing draws fire."],
	["Slack tide",9.1,.84,4.97,"tnnp rkpk pnrkk nkr pkkp nzk zpnk kkoz npk",
		"Save fire for the Road boss behind the last pair of Gliders."],
	["Dredge the cut",10.23,.95,6.02,"nrz pr kk ktk pn rX sk krp pkk bnk",
		"Collect the loose cart to deny the Lock dredger a tow."]]

const MILL:=[
	["Rolls off the loom",.75,1.08,3.58,"hvdl DRb HLV hdrRs DbLB rRD",
		"Stop a Patch balloon before it repairs its Bowser."],
	["Wet hides",1.07,1.18,3.73,"Dhvbr hdbRs HRdrD NLbrd NDbL rBrB",
		"Place a post between the long road’s two passes."],
	["Bone dry",1.38,1.10,3.85,"nrrB NrLR DRbd bdzr ldrDd RbL RDr bdBR",
		"Target the Skin cart before the riders start a queue."],
	["The porter’s cut",1.49,1.08,3.92,"drbB DHV brDrb hvrsdr rDrb rrdb bRrb",
		"Catch the drays returning behind the balloon."],
	["Belt slip",1.81,1.22,4.13,"Rbrbd hdrs Dnrd DDbR brDLB brNd RbD",
		"Catch both drays before the Felt carrier enters the court."],
	["The back stair",2.10,1.04,3.99,"bDr bRB HVbr nddbr brBR BdDbr rhbd rrn DRR",
		"Aim at the balloon before the second Bowser arrives."],
	["Offcuts",2.24,1.17,3.85,"zbnr lrrb nhbs DbrD nddbr brBR BdDbr nbs DbD rDbr",
		"Cover the court when the first drays pass the Bowser."],
	["Unpaid toll",2.49,1.14,3.96,"brHVS ddlsd BDRbd rozDL Lrrb dDb DRbb Rbr ddR",
		"Target the Road boss as two carriers take the court."],
	["The master fuller",2.32,1.04,3.72,"nrrD dDRb LDDr hvrbs nrs HVSb dRrDD Ldrrb rRD",
		"Strip the foreman’s Felt carrier before the first blind."],
	["Paper ration",2.24,1.08,3.87,"RbrD brB rBrb bRrb drBR bbrb rBRr brrD",
		"Cover both roads as Runners slip into the junction."],
	["Under felt",2.96,1.08,3.9,"rdnDR rDddr lDBrb nHVSd rdBr rbDdR brDB nrbr dbrR",
		"Strip the Felt carrier before it shields the next cab."],
	["Thin bleach",3.24,1.1,3.81,"rDbD rozn bddD NrRbN hvbR sDnrb ddRDb brdr RbrD",
		"Stop the Skin carts before they can unfold spare bags."],
	["Changing light",3.32,.98,3.94,"DrlbD hrdSD HVSbr nDrDb dLDrr LrbD bDD ndrb",
		"Cover the junction so drays from both roads come close."],
	["Picker patrol",3.54,1.11,3.79,"dbrsR brDD DnrR brhbS rsDr rNrDB DDrrL brdb Dbrd",
		"Bank the wreck before a Picker drops its hook."],
	["Calender rolls",3.77,1.04,3.89,"ldbdr hrbDn nDrB HDRrb Drrn DZrRB hrBd bdrDd brrD",
		"Watch for the second Bowser on the long road."],
	["Covered escort",3.8,.97,3.88,"rzdDR HVdDb rDlsb RRrrr HOZLb BDrr nnbr brbr",
		"Guard the lower blind as the Road boss takes the court."],
	["Last drying",3.64,1.08,3.79,"rdBr rrbd nbDrr bBDb rdRb lrsr bbDrn bbz rbbr",
		"Cover the court and let the Rag picker strip the lone carrier."],
	["Pulp and dye",4.24,.95,3.91,"LDbdr drsBn nrrlr hbrBS llrddb rndDd hbsr dbRdd rDBr",
		"Keep the Rag picker on the long road against the double roll."],
	["Turn the cloth",4.37,.93,3.81,"HVnrr bdrlr rDdrh nrLrr hozr LddrD hrbd Dbrdr",
		"Cut down the court escort before the return traffic arrives."],
	["Last impression",3.72,.93,3.99,"rLbD bbrr hdvsR DRdlr ldFRb NDrrs BHVdr bdnD",
		"Use quick shots if the Felt press gains four layers."]]

static func apply(g):
	var mill:bool=g.map.id=="mill"
	var book:Array=MILL if mill else LOCK

	if mill:
		g.waves[0].brief="Use Night watch or a close post to reveal Covered drays."
		g.waves[1].brief="Watch for the Patch balloon trailing a Bowser through the court."
	else:
		g.waves[0].brief="Cover the west queue with a Line gang to cut the loaded carts."
		g.waves[1].brief="Collect a loose cart or leave it to stall the next crossing."
	g.waves.resize(2)
	for row:Array in book:
		var manifest:String=row[4]
		var wave:={"name":row[0],"scale":row[1],"spacing":row[2],"gap":row[3],
			"formation":manifest.to_lower() if mill else manifest,"brief":row[5],
			"clear_bonus":6,"bounty_cut":5 if g.waves.size()<19 else 6}
		if mill:
			if g.waves.size()<4:
				wave.bounty_cut=1
				wave.clear_bonus=27
			wave.grades=""
			for letter in manifest:wave.grades+="1" if letter!=letter.to_lower() else "0"
		if g.waves.size()==10:wave.foreman="l" if mill else "t"
		g.waves.append(wave)
	if not mill:
		# A courier rides the tail of each working group while the
		# table empties. Pull the next group up so the late waves keep
		# their pace and the last six flights keep their original shape.
		for i in 16:
			var dispatch:Dictionary=g.waves[i]
			# After the first two runs the courier patrols the opening
			# between loads. The lock cycle and total spacing are unchanged.
			var patrol:=i>=2 and i<14
			dispatch.formation=dispatch.formation.replace(" "," b " if patrol else "b ")
			dispatch.spacing*=1.08
			dispatch.gap=(dispatch.gap-1.39)*(.5 if patrol else 1.)
