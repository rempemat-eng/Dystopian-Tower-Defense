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
	["Over the lock",2.17,1.04,6.1,"rkk tnr pkrr kt kr kpr prr",
		"Cover the east landing against Gliders flying over the table."],
	["Short tow",3.0,1.11,5.88,"rs hpns srkt rrp nkp pk zr",
		"Claim the Bowser wreck before the next Picker drops its hook."],
	["Empty return",3.85,1.14,5.94,"tpn nrk pkzr prn rsk tkr pr kpk",
		"Hold the second tractor on the table while the west crews reload."],
	["Above the ropes",4.35,1.13,5.8,"kkrp kr hnk oz nksnk kpk rkkn pps",
		"Watch where the new flight path turns above the east bank."],
	["Pinch point",4.28,1.09,5.68,"ptp krr ppr rpz pnn zhr prr pks bpk",
		"Stop block can brake a Pinch cab as it sprints out of the queue."],
	["The head rigger",5.61,.91,5.2,"rpk nnkt zrpk tpk krk tkkp znpr rks prk",
		"Cut the foreman’s carts and hold the tractor on the table."],
	["Towpath patrol",3.8,1.17,6.23,"brb nrs hk ppb zr rrs bro kk",
		"Runners slip past the heavy load. Pick them off near the bend."],
	["Snatch block",5.0,.91,5.63,"phkk rrs tnnk hksrt rp nk ozp kps",
		"Aim at the Picker before it takes the Bowser wreck."],
	["Pawl and ratchet",5.6,.91,5.53,"ozr zpn tkk zrp rkz hzp kkz npz",
		"Cover the east bank where Breakers shove the queue forward."],
	["Cradle watch",5.6,.9,5.63,"rtkp tpk nkkn nksnk kpk rnrk rrps",
		"Guard the flight path as two tractors queue for the deck."],
	["Lift the hawser",6.6,.9,5.45,"rkk knt npr pnrk zzr hkoz rpk ptr",
		"Clear the first wing before the Road boss reaches the bend."],
	["Sand ballast",6.4,1.02,5.73,"nrr bpn rbr rk rpr rrp bzr zrr",
		"Runners test the shoulder while the Skin carts fill the lock."],
	["Tight draw",7.15,.87,5.53,"krpp ntp rpp zpp prrkk nrkp rp ppr",
		"Pinch cabs crowd the tractor. Use the capstan to hold it."],
	["Full cradle",7.59,.83,5.35,"rkkp trr nnkk ozp nksnk kpk rkkp pps",
		"Gliders pass over the tractor as it crosses the lock."],
	["Brake shoes",8.36,.82,4.93,"ptpk hks ppnn ozr knkr ppr pkkr nrkk kzpr",
		"A Picker can get to the Bowser wreck while the wing draws fire."],
	["Slack tide",9.1,.84,4.97,"tnnp rkpk pnrkk nkr pkkp rzk zpnk kkoz rpk",
		"Save fire for the Road boss behind the last pair of Gliders."],
	["Dredge the cut",10.23,.95,6.02,"nrz pr rr htk pn rX sk krp prr bpk",
		"Claim the west load before the Lock dredger steals a fast crossing."]]

const MILL:=[
	["Rolls off the loom",.75,1.18,3.83,"hvdl DRb HLV hdvRs bDLB",
		"Stop a Patch balloon before it repairs its Bowser."],
	["Wet hides",1.04,1.19,3.73,"Dhvbr hdvRs HVdrD NLbrd NDbL",
		"Place a post between the long road’s two passes."],
	["Bone dry",.87,1.28,4.21,"nrrB bRbR DRbd bdzr lrrbd RbL Rdr",
		"Target the Skin cart before the riders start a queue."],
	["The porter’s cut",1.1,1.17,4.07,"drbB DHV brDrb hvrsdr rDrb rrdb bRdr",
		"Open the court when the drays return behind the balloon."],
	["Belt slip",1.21,1.22,4.13,"Rbrbd hdrs Dnrd DDbR brDLB brNd RbD",
		"Catch both drays before the Felt carrier enters the court."],
	["The back stair",1.26,1.09,4.28,"bDr bRB HVbr nddbr brBR BdDbr rhvd rrn",
		"Counter the second balloon with a Night porter on the long road."],
	["Offcuts",1.34,1.26,4.03,"zbnr lrrb nhvs DbrD bddD DbbR bRR nbs dDRd",
		"Switch to the court when the first drays follow the balloon."],
	["Unpaid toll",1.54,1.14,4.19,"brHVS ddlsd BDRbd rozDL Lrrb dDb DRbb Rbr",
		"Cover the Road boss on the return while two carriers take the court."],
	["The master fuller",1.88,1.04,3.97,"nrrD dDRb LDDr hvrbs nrs HVSb dRrDD Ldrrb rRD",
		"Open the court and strip the foreman’s Felt carrier."],
	["Paper ration",1.45,1.17,4.32,"Rbrb brB rBrb bRrb drBR bbrb rBRr brrb",
		"Watch the junction for Runners coming down both roads."],
	["Under felt",1.67,1.08,4.27,"rdnDR rDddr lDBrb nHVSd rdBr rbDdR brDB nrbr",
		"Strip the Felt carrier before it hides a cab on the return."],
	["Thin bleach",2.02,1.1,4.17,"rDbD rozn bddD NrRbN hvbR sDnrb RbrN brdr",
		"Stop the Skin carts before they can unfold spare bags."],
	["Switch the blinds",2.0,.98,4.27,"DrlbD hvdSD HVSbr nDrDb dLDrr LrbD bDD ndrb",
		"Open each blind as drays slip in behind the Felt carriers."],
	["Picker patrol",2.08,1.11,4.16,"dbrsR brDD DnrR brhbS rsDr rNrDB DDrrL brdb",
		"Bank the wreck before a Picker drops its hook."],
	["Calender rolls",2.21,1.04,4.29,"ldbdr hvbDn nDrB HDRrb Drrn DZrRB hrBd bdrDd",
		"Watch for the second Bowser on the long road."],
	["Covered escort",2.42,.97,4.26,"rzdDR HVdDb rDlsb RRrrr HOZLb BDrr nnbr brbr",
		"Open the court for the Road boss and guard the lower blind with the bell."],
	["Last drying",2.43,1.08,4.09,"rdBr rrbd nbDrr bBDb rdRb lrsr bbDrn bbz rbbr",
		"Open the court and let the Rag picker strip the lone carrier."],
	["Pulp and dye",2.67,.95,4.27,"LDbdr drsBn nrrlr hvrBS llrddb rndDd hvsr dbRdd",
		"Keep the Rag picker on the long road against the double roll."],
	["Turn the cloth",2.99,.93,4.2,"HVnrr bdrlr rDdrh nrLrr hozr LddrD hrbd Dbrdr",
		"Cut down the court escort before the return traffic arrives."],
	["Last impression",3.02,.93,4.29,"rLbD bbrr hdvsR DRdlr ldFRb NDrrs BHVdr bdnD",
		"Keep the court open to deny the Felt press four layers."]]

static func apply(g):
	var mill:bool=g.map.id=="mill"
	var book:Array=MILL if mill else LOCK

	if mill:
		g.waves[0].brief="Use F to open the blinds on the road with the most drays."
		g.waves[1].brief="Watch for the Patch balloon trailing a Bowser through the court."
	else:
		g.waves[0].brief="Cover the west queue with a Line gang to cut the loaded carts."
		g.waves[1].brief="Press F to bank a loose load or hold a tractor on the table."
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
