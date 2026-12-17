extends RefCounted
## Lower case from the bore, capitals off the quarry, a slash sends the
## following cab down from camp. A space leaves the gate clear for a beat.
const DAYS:=[
	["First drawdown",.79,1.24,3.83,25,"bB/rbR /brrB/b b/rRrB BR/bb/r b/bBrR /brB/bR","Cover the camp bend and quarry ramp. Both meet the bore road."],
	["Forecourt",.88,1.19,3.78,22,"Br/bBr bR/rbrB /r/brRb B/rbR/b /bRbr/rR Brb/bR","Watch which gate the lamp turns to next."],
	["Red canvas",.95,1.15,3.74,20,"dB/rRb r/brB/dR /bRBd/b bBR/rbR /dRbBr D/bbRr","The lamp shows covered cabs. Build close to cover the dark road."],
	["Shift bus",1.07,1.13,3.68,21,"/d/rbBr RB/dbr/r /rBbrDr /dBbr/r RbBr/bR Br/rb/dR","The drays have moved to the camp road. Watch the side of the stores."],
	["Last shade",1.16,1.24,3.84,22,"/bBrbR rBR/bb B/rbrR /bRb/rb rR/bb/r bRrBR/b","Use the riders to pay for a heavier gun on the bend."],
	["Pressure hose",1.32,0.95,3.06,18,"hsrB/b /rDrBr /hbBrbR Brs/bDr R/hB/br/r rbB/bRR /rRbr","A Picker follows the heavy cabs. Take the wreck before it reaches them."],
	["Haul bell",1.54,0.9,3.11,16,"Hbr/bRr /rRb/brB rB/dRrb d/dBr/r rbBR/b/r B/bBRbr /hBrRb","A loaded truck leads the quarry descent. Hold it before the bend."],
	["Ticket check",1.45,0.98,3.15,18,"/dBRrb rR/bRr /bbR/dBr B/rbrRr /rbBdR rrB/bRb bR/bb","Mark drays near the turn. The middle gate stays busy."],
	["Ledge flight",1.82,0.84,3.04,15,"kbrR/bR BRb/rRb /hrBRbR bR/bkbr /rBR/dRb Bkrr/bd rB/bRr","Gliders cross above the bore. Keep a fast gun free for the sky."],
	["Scoured cloth",1.98,0.88,3.04,12,"ldbR/b /h/drbBr Bbr/bdr /rRbrBr LBrR/b rbkB/rR /brRbr","Use shells or mark the armoured Bowser. Fast guns struggle alone."],
	["Cross draught",2.16,0.86,3.02,13,"/dRbbrB hsbrB/r rBb/rRr BR/bdrR /r/l/brRB brkR/bB DbrRr","Hold the last turn. Camp traffic meets the quarry wagons here."],
	["Cut stone",1.79,0.97,3.07,22,"/bBRRr Rr/bdRr Brb/brR b/bRB/r /dBrbrD rbR/bRr BBrb","A light run gives time to extend the guns to the other bank."],
	["Before the wind",2.36,0.83,2.97,13,"oBr/bRr Rb/bBrd /h/b/brBR rBrr/dR /bBRbbr LD/bbrR hBr/rbR","Hit the Road boss before its escort reaches the pump."],
	["Flying spanner",2.62,0.81,2.99,12,"bR/rbBr hvbrD/b RR/brdB /l/bRbr/b bB/rbkR D/rbbrR /bBrb/rB","The reinforced Bowser brings a balloon. Catch it before the repair."],
	["Empty return",2.24,0.95,3.02,16,"dBR/bb /rBrbrR bRb/rRb rB/bRbB d/bRrb /rbrRBr rB/bbB","Use this gap to refit before the next heavy loads."],
	["Two hoists",2.77,0.81,2.91,12,"/h/vrBrB R/bBrrd bBdk/rR bR/bDrR /lR/brBb hvrBbr Rb/bRbr","A repair balloon follows each heavy. Cover the two long approaches."],
	["Dawn patrol",3.02,0.79,2.98,13,"ozBr/rb HbrB/rR /dbrDbR /rRbkbB bB/rzdr hsbr/bR /h/bRbrB","A Breaker drives a queue forward. Drop the lead cab on the bend."],
	["Free stone",2.65,0.87,3.04,18,"/rBbrrB Brr/bRb drB/brR /bBRrbB Br/bdrR /dBRrbb rbRkb","Check the middle road for a gap before the next flight."],
	["Weak seam",3.35,0.79,2.88,12,"LDB/rbr hvbrkR /l/drbRB rbB/dRbR BR/bRbR /h/sBrbr bRkRrB/b","Watch the covered truck behind the first roll. Aircraft take the middle."],
	["Both filters",3.57,0.77,2.83,11,"/h/vrbBR LD/rbBr bkbR/dr RbB/orbr brRhvs /bBrbRrB R/hBbRr","Two repair teams approach. Cover the return lane to stop the second."],
	["Wind shifts",3.08,0.85,2.88,16,"brOB/bR /rRbRbB bR/rbRB /dBbrrD B/rbBrb /bBr/rbB Rrbkb","Fast traffic buys time to fit a last branch."],
	["Haul rope",4.0,0.76,2.78,12,"/h/sr/bBR RBzbrBR ldBr/bR HVbrbB br/dkRrB /bRrbrB /hBbrRr /dBrb","Cover both tails. The Picker follows the camp road."],
	["Engine room",4.13,0.75,2.79,10,"DBR/h/bR /dRbBdr RzBb/rb bR/bHVR /rBRlbr /b/oRrbr bBkRbrR /hBrb","Cover the quarry exit before the second armoured queue."],
	["Lamp test",3.56,0.84,2.89,16,"dB/rbRr /dRBrrB Db/bRbr Bbr/brBb rbkB/rR /dRbBrb Rb/rRbr","Three covered loads arrive one after another. Watch the unlit gate."],
	["Against the light",4.68,0.75,2.78,9,"ozRb/bR HVSb/rB /h/vRBbr ldBRr/b /l/dRrbr BbrRb/r RrbkRb /hBr/bRr","Felt on the road and a balloon in the air. Cover the merging traffic."],
	["Stone train",4.95,0.71,2.76,10,"/h/sBrbR B/rHORbr /bDbrBzR Hbr/RbR /l/brBbr hvDrbR /bBrbRrB ldrBbr","Watch for a second Bowser behind the escorts. Save fire for the last gate."],
	["Bore crew",3.82,0.84,2.86,14,"bRr/bRb DBrbr/r /hbrRbr rB/bdbR bBrr/Rbb /rbRrbB LD/brbR","A last chance to cover the pump road. The press arrives next."],
	["At the spring",6.0,0.7,2.76,8,"/dBrrbR LDbr/bR Rrb/bRB hf/rBrb /h/vBrD/r oB/brrz lb/dRbB hsrB/rR /l/bRrbB","Strip four layers off the press. Stop the repair on the camp road."]]
static func rows()->Array:
	var out:=[]
	for d in DAYS:
		var grades:=""
		var stock:=""
		var camp:=false
		for c in d[5]:
			if c=="/":
				camp=true
				continue
			grades+="2" if camp else ("1" if c!=c.to_lower() else "0")
			stock+=c.to_lower()
			camp=false
		var wave:={"name":d[0],"scale":d[1],"spacing":d[2],"gap":d[3],"bounty_cut":4,"clear_bonus":d[4],
			"formation":stock,"grades":grades,"brief":d[6]}
		if out.size()==13:wave.foreman="h"
		if out.size()>=9:wave.tank_jacket=true
		if out.size()>=16:wave.outriders=true
		out.append(wave)
	return out
