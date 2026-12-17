extends RefCounted
## Typeset the bathhouse and market manifests together. Capitals file in
## from the east. The train never leaves the west road.
const DAYS:=[
	["The queue",.92,1.12,2.51,16,"bBrRbR rBrBbR BRbhrB rBRrrB BRrbrB bRbrR","Both roads lead to the last tank in town. Cover both turns."],
	["Meter bypass",.94,1.14,2.52,16,"RbrbRB bbrrBB rRBbrR mBRbBB BBbBrR rRbrRR","Tow a Manifold truck as it parks. A link adds 1 to the next raid."],
	["Bath night",1.15,1.07,2.52,16,"hrBrRb rHbBrB BRrrRB bHbrBr hbRrBR BRbrrB","Break the Bowsers on each road before their escorts arrive."],
	["Empty barrels",1.62,1.05,2.52,16,"rBHRrb RBbhsR bRRrBb rBrMbr hbSrRB BRbRrR","Bank the first loads before the Pickers can get their hooks on them."],
	["Back steps",1.95,1.13,2.52,16,"BRBrrb rbkBBr RrRbbB RkbBrB BRbrRB rbkBrB","A roof patrol crosses the west bend while market traffic thins."],
	["Pavement cut",1.68,1.03,2.52,16,"RbcbrR CbrRBb hSrBBr RrCRrb bmBrRB RhbsBR","A brake or a different weapon opens the new Bowser jackets."],
	["Broken pumps",1.81,.99,2.52,16,"rBzBrB bRhrBS rBZbRr hBrmBR RrBrbM RcRBrB bRrrB","Stop a Breaker before it can shove a Bowser through the bathhouse turn."],
	["Laundry line",1.79,1.05,2.52,16,"bkRBrR BRrbRB rRBrkr BrRBbk RrbBrk bRrrRB BrRbk","Light traffic gives the crews a moment to cover the rooftops."],
	["Gatehouse",2.01,.95,2.52,16,"HbrRBr rMBbrR bRhrSs rZbBRr CbrBBr bRzRRb BRrrBB","Cover the short market sightline from the far side of the sheds."],
	["Red permit",2.24,.94,2.52,16,"ozRbrB BrBRrb bRRbmR OZRbrB CbrRhS rrRBbR RHsbRb","Break the Road boss escort before it clears the queue."],
	["Curfew",2.22,1.01,2.52,16,"RbrkbB rBRbrB kRbrrB rRbkBB rBzRrb RBrBbR rRbBkr","This is the last light convoy before the store trucks leave the ridge."],
	["Divided shift",2.28,.87,2.52,16,"hbSrRB bZMbrR HBRrbB ChBrRb kRrRbb rBbHRS oZrBRb","Close the bypass on the market road. Its next customer can use either tap."],
	["Soot on glass",2.22,.88,2.52,16,"rCrBRb hbRsRB OzbrMR hrRBbR MbkBrb rbBrZR HrrBSb","Catch the lead drill before market shutters block the shot."],
	["Towel carts",2.16,.98,2.52,16,"BrbBRr RrkbBB rBBrRB rbRBrr BbrrRB rRkBrb RBrBkr","Refit on the inside of the bathhouse turn before the first trailer train."],
	["Last Draw",1.91,.92,2.52,16,"brBHRb RbBrSr cbrMBB ozbrRB d RBrBrr RBHHsB bRRbrB","Cut the last trailer first. A Manifold truck parks across town."],
	["The blanket run",2.52,.96,2.52,16,"BbrkRB rbrRBB RRbrrB BRbrBb kRrrBB rBbrRR RrbBrB","Keep a fast gun free as the riders return."],
	["Broken standpipe",2.68,0.84,2.01,13,"RrbMrB rBHRbs hSkRBr ozRBrB hbRrBs CzRBrB chrMBr RBbrrb","Hold either hose truck. Extra water cannot be taken twice on one link."],
	["Public steps",2.96,0.82,2.01,13,"RzRbrB rCbRrb hBRrBs bMZrRb hRBrsB OzRbrB BRrcRb RBrbBh","The heavy queue hides a Picker at the east bend."],
	["White sheets",2.96,0.88,2.01,13,"rbRBBb BRrbkR bRBrRb RBkkbr rRBrRB rBbrkB rkRBbr rBBbr","Watch the roofs above the baths. The ground convoys are light."],
	["One night's draw",3.37,0.81,2.01,13,"cBRzrb bRrbMR ozBrRB HSbRrb RhrBSr RzbBrR kBrbHR mbBrrB","Bring down the captain and the link crew behind it."],
	["Closed market",3.32,0.79,2.01,13,"CHrBbr rBzRRb OZBrrb hsrRBr rbHRbs RbCBrR bHRSrr mRBbrB","Cover the market beyond the sheds. Two tanker groups approach separately."],
	["Flash lamps",3.82,0.84,2.01,13,"brRBrB BRbrrB kRBrkr rBBbrR bRBrbr bBRkrR BRrbrB BrRbkr","Take the pause to reach the sky before the freight runs."],
	["Cistern keys",3.76,0.77,2.01,13,"hcRBrb RbHRSr rZbrMb bOzRrR hrBrsR RBhRsB RBrbCr rBbRHM","Keep a gun at the bathhouse while the market Road boss diverts the line."],
	["Falling head",3.89,0.75,2.01,13,"MzrBRb hBSrRb oZbrRB RCbRrb hRrbBS OZbrRb CbrBRr HRrrBs rBbrRB","Two captain groups split up. Pin their escorts on the exposed corners."],
	["Lamp check",4.11,0.86,2.01,13,"bbrBRR bbrrRB BBBrrr rRbbBR bbRBrr rbrBRB BrRbrB rbbRBR","Scout columns try each avenue in turn. Check both defences."],
	["Bypass open",4.22,0.77,2.01,13,"MrrbRB ozRBbr HrRsbR hBrRsB rrrMBB bZRBbr cHbrSR mbRBrR oZrBbr","Tow the first bypass truck before a Bowser reaches either tap."],
	["Mending shift",4.36,0.75,2.01,13,"hvbRBr HSBbrr hRvsBB RBbrrR ozRBrB hvbRBr RBzRbr MbrRBb hvrBRb","The Patch balloons follow west Bowsers. Break a repair before the next pair."],
	["First light",4.35,0.91,2.01,13,"BrrbBR bBrRbB rbkBRb RbbRrB rbBrkB BRbRrr rRbBrB","Spend the last scrap while a few light carts test the taps."],
	["Rolling reserve",4.41,0.77,2.01,13,"rBRrBb RHbrSB CbrMRr hRbsRB d RBBRrB OzRrBb RbRBBR rBRhSb","Strip the last load first. The pump train will expose one coupling at a time."],
	["Head of line",5.00,0.76,2.01,13,"brRBrB HBRrsB rBzRBb MBrRrB ozbRRb rhRbsB w RZBBHR CBRHRB","Break the reservoir, the pump and the intake. The east sends two escort groups."]]

static func rows()->Array:
	var shifts:=[]
	for d:Array in DAYS:
		var grades:=""
		for c in d[5]:grades+="1" if c!=c.to_lower() else "0"
		var row:={"name":d[0],"scale":d[1],"spacing":d[2],"gap":d[3],"bounty_cut":3,"clear_bonus":d[4],"grades":grades,"formation":d[5].to_lower(),"brief":d[6]}
		if shifts.size()+1 in [6,7,9,10,12,13,15,18,20,21,23,26,29,30]:
			row.tank_jacket=true
		if shifts.size()==14:row.foreman="d"
		if row.formation.contains("w"):
			var at:int=row.formation.find("w")+2
			row.escorts=[at,row.formation.find(" ",at)+1]
			row.release=[5.,10.]
		shifts.append(row)
	return shifts
