extends RefCounted
## Lower case runs on the silt bank. Capitals take the slower sand bend.
## Both roads stay open when the wash shuts off a recovery apron.
const ROUTES:=[
	["Two waters",.76,1.09,3.41,17,"brBRbR RBbrRb rbBrBR BrRRrb BRbrrB rbBRr","Guard both walls. Both roads lead to your clean water."],
	["First wash",.89,1.13,3.43,14,"bhRBbr RRBRr bRbRBr rBRbB RBhrBr bRbbR","Collect the Bowser wreck before the silt apron floods."],
	["Return load",.89,1.1,3.5,16,"RBhrBr hsrRbr rRBBr rbBrRB bHRRB RrbBrB","The Picker can still hook wrecks on a flooded bank."],
	["Needle valves",1.05,1.1,3.36,14,"BbrRbr RrBBbr bhrds BRrbr brrRBr HRDRbR","Stop the flatbed before it returns to traffic as a Buggy."],
	["Dry socks",1.02,1.17,3.35,16,"RbBRbR rbBrRb BbRRRR RrbRr BRbbRr rbRbRb","Spend the quiet stretch on a crew near the sand bend."],
	["Clear stream",1.3,1.,3.4,14,"krrBrB RBbbrr BhrbRB rbRbrR BrkRrb bHRbrB krrBb","The next Bowsers wear jackets. Mix gunfire with a shell or a lamp."],
	["Top skim",1.44,1.06,3.33,11,"hdsRBb RrbrBR BzbrR BRRbrB rbBBrR HDZrr sRrBb","Hit the Breaker before it shoves the load ahead."],
	["Stepping stones",1.56,1.05,3.42,12,"RrbBBr brrsR RBBhrB rRrBRb HRRRrb sRbrBR brRbB","Leave a wreck to slow the escort on the sand bank."],
	["Waste pond",1.55,.96,3.47,12,"rRbBBr RBrrBR ZHrRs hdsBRR bBRrb hbrBRD RbrBb","Keep the bridge clear for the final convoy."],
	["Rush basket",1.52,1.03,3.35,16,"BRkrRb bRBRrb bRZRR brRbRB BkrRrb RBBrr rbRkBr","The service path is clear. Watch for Gliders above the walls."],
	["Pitch seal",1.86,.99,3.38,10,"zrbRBR hrBRSb rBRDrb HBrrBs brhRrb RBbbrh rRbBBr","Collect from one apron while the other floods."],
	["Split samples",2.07,.94,3.38,10,"brhDSb rbBbRB bRRrhB sBRrr hbBsR RHRDbr RrBrRB","Send a heavy shot into the longer queue."],
	["Recovery foreman",2.39,.91,3.49,13,"hdbBRr RrHbrB rbRRB hbsRBR ZHRDrb obBrBr RrbHrb","The reinforced flatbed follows the first Bowser. Break its grip before the wash."],
	["Resting bed",2.23,.99,3.49,14,"rbBRrb kkRBr rrbBrR BRbrRb bkRZrb bBRrBr rrBRk","Use the break in tanker traffic to refit the bridge crew."],
	["Second draw",2.52,.91,3.39,10,"brRrBB BHRbzr rBrRDr ohsRb rbBRrs DRRbrB rrHRbB","Catch the Road boss at the head of its escort."],
	["Green water",2.95,.91,3.37,9,"zbBrHR brHRDr hrrsBr rbBrsB RRhrRb HBZrRb bbrrRB","One branch has a Breaker. The other has a Picker."],
	["Slack rope",3.18,.83,3.23,10,"RbhrBR rbkkRr bRBrHS ozbRbR BbrRbR HrdBrB brBkRB rRbbR","Keep one gun on Gliders as ground crews work the queues."],
	["Fresh screens",2.69,.97,3.29,12,"BRbrRb bsRrBb RrRBBr krrBrb RbrRBb rbrBRB brRBkr","Watch for the last Glider above the bridge."],
	["Fast drain",3.46,.84,3.31,9,"RBzbrR Brhrds rBrBHR BRhrr DSbRbr rbBRrR bHRsrB BRhrBr","Cut off the flatbed before the second bank closes."],
	["Open penstock",3.88,.8,3.34,10,"rBrRhr RbrbRB OBHrrb RRrhrb srHDrb BbhdsR brrBRB rrzRBr","The Road boss clears a path down the sand bank."],
	["Head loss",4.02,.81,3.35,8,"hRBRbR rRbBrZ HSRrbr RBhrdr hbBRrR BRrrBB ozBrrR brHRrb","One Bowser wreck on the bridge can stop both approaches."],
	["Filter cloth",3.39,.94,3.27,12,"RBbrRb bBrkBR RRBbrr bRrBrB brkRrb BBbrRr rbRBRb","The roads thin out. Check the reach of your last gun."],
	["Soot filter",4.52,.82,3.32,9,"BrRhrB hrRsBr ozrBRB bHRDbr rbBrRB HRrBSr hBrzRB BbrRBr","Stop the first Picker and leave the wreck for the second queue."],
	["Drain keeper",4.9,.79,3.26,8,"obRrBR ZrBHrD srBRbh bbzkRR HRdRrb BrRBhr rrBRrh rBRbRb BkrRBr","Save fast fire for the escort trailing the last Bowser."],
	["Short rinse",4.13,.91,3.34,11,"brBRbr RBbrBb hRrrBr BBRbrr BRbrRB rbBkRr rRBBbr","Spend your scrap now. A Rail jack is headed for the bridge."],
	["Clean side",5.47,.78,3.3,7,"brHRRb BrbrhR ozRBbr hbjRBr HRsbrR bBRrbR bHRDbr RrkkBB HRbrRb","Take the marked wreck before the Rail jack can lift it for armour."]]

static func rows()->Array:
	var shifts:=[]
	for d:Array in ROUTES:
		var grades:=""
		for c in d[5]:grades+="1" if c!=c.to_lower() else "0"
		var w:={"name":d[0],"scale":d[1],"spacing":d[2],"gap":d[3],"bounty_cut":3,
			"clear_bonus":d[4],"grades":grades,"formation":d[5].to_lower(),"brief":d[6]}
		if shifts.size()>=5:w.tank_jacket=true
		if shifts.size()==12:w.foreman="d"
		shifts.append(w)
	return shifts
