extends RefCounted
## Ferry arrivals. Capitals leave the inner ramp. A space means a fresh
## unloading window. Later boats dock side by side and alternate departures.
const DAYS:=[
	["Chain tight",.64,1.29,3.92,23,"bbrbr BRbrR rBbrB bBBrr Brrbb RbRrB","Put a gun on each landing. Both hoses take the same diesel."],
	["Walking deck",.78,1.24,3.89,23,"BrrbB bbrRB BrBbr RrrBB rrbrb RbBRbr","The cradle crosses only when its own lane clears."],
	["Loose bridle",.79,1.19,3.93,22,"bblRr BRbrB Lbrrb RbBRr rlBrB BrrbRB","Cut the cart from the launch or keep it in the firing lane."],
	["Half tide",.91,1.09,3.77,19,"brRbBV RRbrb LrrbB RbBRr rBrBr brbBRR","Inner Pontoon vans raise floats. Fold them or hold the cab longer."],
	["Bottle return",.98,1.2,3.63,20,"BRrrb bBrRb bRrRr RbbrBB rrrbBB RbbBr","Use the light arrivals to refit before the first tanker."],
	["Red hose",1.12,1.09,3.69,17,"bhBrB BbrHrr rrRbB RrlrB rBrBB HbbrR brRr","Hold the tanker where the rifle can keep it in view."],
	["Salvage rights",1.24,1.05,3.63,12,"hsbBR BrbBr hrrBR VrrbB HSRrB rrBrB BrLBb","Keep the first wreck only until the Picker closes."],
	["Tern island",1.17,1.07,3.72,16,"kbBkR BrbkB bRrRb bbBRBr kbBRr rBkkR BrbBr","Gliders come over the outer quay. Keep one gun free."],
	["Lifeboat drill",1.36,.99,3.58,18,"Lbbrr rLlBR BRbrB rrVBb BBrlr rBrBR LbrrBB","Cut the launches early so the inner landing can catch up."],
	["Tow in fog",1.65,.92,3.54,12,"hrrVBr HSrbBr bblRrB BbrBr LrbbRR hsbBR brRrB","Check which slip gets the loaded van first."],
	["Empty cradle",1.41,1.07,3.61,21,"bBBrB rbkBR BrbrB rBrRb kBRbb BRrbBr Rkbkb","Free a landing early to bring its gun across."],
	["Scupper run",1.94,.94,3.5,14,"zrbBBr bBRRbr HrVbrB bOzBR rRbrb lBrBB HSRrB","Keep Breakers from shoving the freight to the hose."],
	["Harbour master",2.11,.91,3.65,13,"VBRrlr RBbRrb lBbrV BrbBr hsbRr RBBrrr ZrLrB","A reinforced Line boat docks beside a shielded van."],
	["Watch change",1.86,1.05,3.72,20,"rbBRr bRRrr bbrBB BrkbR BrbRrb rBbrBb bbRBR","Refit for a heavy launch while the couriers cross."],
	["Red pennant",2.85,.9,3.53,11,"ozrRBR RlVrbB HrbrBB brRbB LbrRR rBblRr HsRBr","Hit the Road boss before its escort passes under the cranes."],
	["Dock strike",3.05,.86,3.51,14,"LbbrrB hRrSbB hsbRB BrbRRb lrVBr ZbBRr RbrbbR","The nearest cart might hold your guns off the passing riders."],
	["Two alongside",3.48,.84,3.47,11,"lLbbRR BrbRrR lBVLbr RbBrrr bBrRrr zBrVB LrbbRr","The ferry ramps empty at once. Cover the slower crew."],
	["Chain oil",2.92,.97,3.61,18,"RBBbr bkrBBR bbrRbR HSRbr rRbrB BrBrRR rBbbRR","Collect before the Picker. Give the rifle a clearer view."],
	["Yellow float",3.75,.81,3.49,11,"HRrVbb BrlBR hSrBr bbrRBb rrVLrB bRrBr RrzBr bRrbrB","Keep the second van inside the mooring crew’s reach."],
	["Locked winch",4.13,.82,3.47,9,"LrVrbB rbBrR hkBRbr brRbBR hsrBB LRBbr bZrBR VbrlRr","Guard the weak landing while a launch follows the van."],
	["Night deposit",4.48,.79,3.39,10,"HrSrBB VrrbR ozbrBR LlrrbB rbVBrB BrbRRr bBhrRs bBrRR","A pair of launches arrives behind the Road boss."],
	["Last tender",3.87,.91,3.23,16,"RbbRb brkBbB BkrrB brRBrB RbBRbR BBrrR BbRrrR","Catch the last Glider and bank scrap for the night shift."],
	["Twin hoses",4.83,.79,3.28,10,"lLrrBB ozRbRb VbrlBr RbrrBR hSrBrb RBbbLR VrBrBr lbRbRr","An inner cart and an outer tanker compete for the long gun."],
	["Board inspection",5.21,.78,3.29,8,"BrRBrr VBRbrb krlBRr ozrbBR rbRBr hSBrRr OZrrbb VBrbBL","Spend on fast cover before the last escort reaches the bend."],
	["Pay out",4.43,.92,3.31,11,"bRrBr RRrkBr bbRBrR LbbRrb rBbrBR bRhrBs RrBbBr","One last chance to split the guns. A cart will land on each side."],
	["Ballast king",5.76,.76,3.32,7,"rBzBrB VBrlBr rbrBRb wzRBr dBDRb RBrrVL hrSRbB BBrbRr LrbRBb","The tractor and both detached carts carry diesel. Cover both ramps."]]

static func rows()->Array:
	var shifts:=[]
	for d:Array in DAYS:
		var labels:=""
		for c in d[5]:labels+="1" if c!=c.to_lower() else "0"
		var order:={"name":d[0],"scale":d[1],"spacing":d[2],"gap":d[3],"bounty_cut":4,"clear_bonus":d[4],"grades":labels,"formation":d[5].to_lower(),"brief":d[6]}
		if shifts.size()==12:order.foreman="l"
		shifts.append(order)
	return shifts
