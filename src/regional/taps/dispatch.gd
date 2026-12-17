extends RefCounted
## Typeset the bathhouse and market manifests together. Capitals file in
## from the east. The train never leaves the west road.
const DAYS:=[
	["The queue",.92,1.12,3.55,16,"bBrRbR rBrBbR BRbrrB rBRrrB BRrbrB bRbrR","Both roads lead to the last tank in town. Cover both turns."],
	["Meter bypass",.94,1.14,3.21,16,"RbrbRB bbrrBB rRBbrR mBRbBB BBbBrR rRbrRR","Tow a Manifold truck as it parks. A link adds 1 to the next raid."],
	["Bath night",1.15,1.07,3.38,11,"hrBrRb rHbBrB BRrrRB bHbrBr hbRrBR BRbrrB","Break the Bowsers on each road before their escorts arrive."],
	["Empty barrels",1.16,1.05,3.4,10,"rBHRrb RBbhsR bRRrBb rBrMbr hbSrRB BRbRrR","Bank the first loads before the Pickers can get their hooks on them."],
	["Back steps",1.05,1.13,3.14,8,"BRBrrb rbkBBr RrRbbB RkbBrB BRbrRB rbkBrB","A roof patrol crosses the west bend while market traffic thins."],
	["Pavement cut",1.31,1.03,3.47,10,"RbcbrR CbrRBb hsrBBr RrCRrb bmBrRB RhbsBR","Cover both sides of an Auger run. The hose truck follows it."],
	["Broken pumps",1.51,.99,3.39,10,"rBzBrB bRhrBS rBZbRr hBrmBR RrBrbM RcRBrB bRrrB","Stop a Breaker before it can shove a Bowser through the bathhouse turn."],
	["Laundry line",1.32,1.05,3.24,9,"bkRBrR BRrbRB rRBrkr BrRBbk RrbBrk bRrrRB BrRbk","Light traffic gives the crews a moment to cover the rooftops."],
	["Gatehouse",1.61,.95,3.28,10,"HbrRBr rMBbrR bRhrSs rZbBRr CbrBBr bRzRRb BRrrBB","Cover the short market sightline from the far side of the sheds."],
	["Red permit",1.9,.94,3.29,10,"ozRbrB BrBRrb bRRbmR OZRbrB CbrRhS rrRBbR RHsbRb","Break the Road boss escort before it clears the queue."],
	["Curfew",1.75,1.01,3.04,9,"RbrkbB rBRbrB kRbrrB rRbkBB rBzRrb RBrBbR rRbBkr","This is the last light convoy before the store trucks leave the ridge."],
	["Divided shift",2.14,.87,3.41,9,"hbSrRB bZMbrR HBRrbB ChBrRb kRrRbb rBbHRS oZrBRb","Close the bypass on the market road. Its next customer can use either tap."],
	["Soot on glass",2.47,.88,3.32,9,"rCrBRb hbRsRB OzbrMR hrRBbR MbkBrb rbBrZR HrrBSb","Catch the lead drill before market shutters block the shot."],
	["Towel carts",1.99,.98,3.11,8,"BrbBRr RrkbBB rBBrRB rbRBrr BbrrRB rRkBrb RBrBkr","Refit on the inside of the bathhouse turn before the first trailer train."],
	["Last Draw",2.43,.92,3.27,9,"brBHRb RbBrSr cbrMBB ozbrRB d RBrBrr RBHHsB bRRbrB","Cut the last trailer first. A Manifold truck parks across town."],
	["The blanket run",2.15,.96,3.28,7,"BbrkRB rbrRBB RRbrrB BRbrBb kRrrBB rBbrRR RrbBrB","Keep a fast gun free as the riders return."],
	["Broken standpipe",2.79,.87,3.47,10,"RrbMrB rBHRbs hSkRBr ozRBrB hbRrBs CzRBrB chrMBr RBbrrb","Hold either hose truck. Extra water cannot be taken twice on one link."],
	["Public steps",3.16,.85,3.22,9,"RzRbrB rCbRrb hBRrBs bMZrRb hRBrsB OzRbrB BRrcRb RBrbBh","The heavy queue hides a Picker at the east bend."],
	["White sheets",2.78,.91,3.12,8,"rbRBBb BRrbkR bRBrRb RBkkbr rRBrRB rBbrkB rkRBbr rBBbr","Watch the roofs above the baths. The ground convoys are light."],
	["One night's draw",3.53,.84,3.06,9,"cBRzrb bRrbMR ozBrRB HSbRrb RhrBSr RzbBrR kBrbHR mbBrrB","Bring down the captain and the link crew behind it."],
	["Closed market",3.98,.81,3.13,8,"CHrBbr rBzRRb OZBrrb hsrRBr rbHRbs RbCBrR bHRSrr mRBbrB","Cover the market beyond the sheds. Two tanker groups approach separately."],
	["Flash lamps",3.3,.87,3.23,7,"brRBrB BRbrrB kRBrkr rBBbrR bRBrbr bBRkrR BRrbrB BrRbkr","Take the pause to reach the sky before the freight runs."],
	["Cistern keys",4.35,.79,3.21,8,"hcRBrb RbHRSr rZbrMb bOzRrR hrBrsR RBhRsB RBrbCr rBbRHM","Keep a gun at the bathhouse while the market Road boss diverts the line."],
	["Falling head",4.92,.77,3.09,8,"MzrBRb hBSrRb oZbrRB RCbRrb hRrbBS OZbrRb CbrBRr HRrrBs rBbrRB","Two captain groups split up. Pin their escorts on the exposed corners."],
	["Lamp check",4.09,.89,3.02,7,"bbrBRR bbrrRB BBBrrr rRbbBR bbRBrr rbrBRB BrRbrB rbbRBR","Scout columns try each avenue in turn. Check both defences."],
	["Bypass open",5.17,.79,3.12,8,"MrrbRB ozRBbr HrRsbR hBrRsB rrrMBB bZRBbr cHbrSR mbRBrR oZrBbr","Tow the first bypass truck before a Bowser reaches either tap."],
	["Mending shift",5.69,.77,3.07,8,"hvbRBr HSBbrr hRvsBB RBbrrR ozRBrB hvbRBr RBzRbr MbrRBb hvrBRb","The Patch balloons follow west Bowsers. Break a repair before the next pair."],
	["First light",4.53,.94,3.11,6,"BrrbBR bBrRbB rbkBRb RbbRrB rbBrkB BRbRrr rRbBrB","Spend the last scrap while a few light carts test the taps."],
	["Rolling reserve",5.58,.79,3.24,7,"rBRrBb RHbrSB CbrMRr hRbsRB d RBBRrB OzRrBb RbRBBR rBRhSb","Strip the last load first. The pump train will expose one coupling at a time."],
	["Head of line",6.11,.78,3.19,8,"brRBrB HBRrsB rBzRBb MBrRrB ozbRRb rhRbsB w RZBBHR CBRHRB","Break the reservoir, the pump and the intake. The east sends two escort groups."]]

static func rows()->Array:
	var shifts:=[]
	for d:Array in DAYS:
		var grades:=""
		for c in d[5]:grades+="1" if c!=c.to_lower() else "0"
		var row:={"name":d[0],"scale":d[1],"spacing":d[2],"gap":d[3],"bounty_cut":3,"clear_bonus":d[4],"grades":grades,"formation":d[5].to_lower(),"brief":d[6]}
		if shifts.size()==14:row.foreman="d"
		if row.formation.contains("w"):
			var at:int=row.formation.find("w")+2
			row.escorts=[at,row.formation.find(" ",at)+1]
			row.release=[5.,10.]
		shifts.append(row)
	return shifts
