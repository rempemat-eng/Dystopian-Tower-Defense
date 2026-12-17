extends RefCounted
## Lower case enters the market. Capitals leave the railhead. A dispatch
## names a defence to try rather than promising what a particular post kills.
# Open on both roads. Five extra cabs earn their share of the old clear bonus.
const DAYS:=[
	["Two keys",0.85,1.12,3.28,9,"brRBrb rBRbrB bRrRbb BrbrRB RrBRbr rbRrB", "Both doors serve the same medicine store. Guard the two bends."],
	["Night porter",0.8,1.24,3.57,14,"QrbrB BRrRbb bbRrR QBrRb RBbrB rQbR", "A Shutter lorry screens one side of the turn. Fire from the other."],
	["Ward round",0.98,1.16,3.52,16,"BhrRbb BrRrR qbrRb rBrrB HRRRR qrrRb", "Hold the market queue while a Bowser takes the freight road."],
	["Last orders",1.06,1.07,3.67,14,"RhbSrR hsrRb RBbrB qrrSbR bHrRb RBsbBr", "Collect the first wreck before its Picker arrives."],
	["Side entrance",0.96,1.22,3.79,11,"BbrRb rRrrB bBrRbR bBBRRb brRrbBr RBrbRr", "Use the break in heavy traffic to catch riders passing the queue."],
	["Pry bar",1.23,1.12,3.69,14,"cBrbrB qCRbR bRRrRb bhSbBr rCbRRr BQbrRb", "Use quick shots until the Auger brings its drill up."],
	["Clear the court",1.4,0.99,3.63,13,"HBrbR qrrBRb RBQrbBr hsrRr CQbRb BrbrBr BRrrB", "Swing the Wrecking ball as the first lorry parks."],
	["Roof patrol",1.35,1.02,3.65,9,"kbrRb BrkbBr BBkrRr RbRrRb krkBr RbrrB RbkrrRb", "Send a fast gun to cover the roofs above the market."],
	["Ironmongers",1.73,1.0,3.6,9,"zRRbbBr rQbRr HzbrRb bhSrBr qzrRrB RRbrRb BrZrBr", "Breakers shove the front of a queue. Keep them off the ramps."],
	["Open cases",1.98,0.95,3.51,12,"hsRRRr qBrRb HHrBr BbRrrB rSbrRb QrrrrBr bHrsbR", "Let one wreck slow the next truck and bank the other."],
	["Outpatient run",1.76,1.1,3.5,9,"krbRRb BbrrBr kRbrB qrRrrRb RBkrrBr bbRRbR kBrkBr", "Watch the market sky while the couriers divide your fire."],
	["Locksmiths",2.34,0.94,3.56,13,"cBRRBr ChsrrB rbzrRb QBrsrBr BcqRRbR bBHBr rQrzRB", "Hit the Augers from both sides of the shutters."],
	["Market captain",2.7,0.93,3.6,13,"RqrrrB ozbRrRb RZrBrBr hhsbR QBRrBr CozbRB RBrRb", "Stop the lead Road boss before the second escort takes the bend."],
	["Hand baskets",2.09,1.11,3.65,12,"BrRbrRb brRrrBr BbrRbR RRkBr kRBRB bRBrRb BRbrrB", "Refit ahead of the next heavy convoy while bikes and Gliders pass."],
	["Fire escape",2.87,0.89,3.57,12,"QhrbrBr kRQbbR hskrBr krrBRB RkzRRb RBrzrB brkrRB", "A shutter blocks shots from one side. Lob shells over the lorry."],
	["Freight stamps",3.2,0.89,3.43,11,"HRsrbR rZqBBr RQbrRB BHSrRb BRozrB qRRbRB bRrBRr", "Stop the Picker behind the second freight Bowser."],
	["Locked ward",3.69,0.85,3.56,10,"QqrrBr BrZbRB hbRsRb rQBrrB qRRbRB bBrrRr BQrzBr", "Watch both landings for lorries arriving together."],
	["Empty ambulance",3.02,0.99,3.32,12,"kBbrRB RbZrRb zbrRrB kBbRRB rRbkRr BBrbBr rRBkrBr", "Leave the lorry crews at rest and cover the shoulders."],
	["Broken seal",4.01,0.85,3.51,10,"CrbzRb RQbrrB qcrRRB BHSrRr RcbrBr BBqRBr ozrrrR RbrRb", "Break up the two drill crews before they reach the dark side."],
	["Clinic relief",4.51,0.86,3.43,9,"hhsBrB QBrrRB BhsrRr RrbkBr rHRsBr RQrbrR BrrkRb rQrbrB", "Check the second Bowser for a Picker before banking."],
	["Crossfire",4.88,0.81,3.44,8,"OZrbRB brQzRr qRBrBr rCbrBr BhrSrR ozBRRb kRBzbrB RzrkRbb", "The Road bosses divide their escorts between the two ramps."],
	["Clean linen",4.21,0.91,3.26,11,"BbrRRr krrbBr rBrRBr BzkrrR rkRBRb bRbrbrB RBrkRbb RBrbrR", "Take the last light convoy to refit before the loading doors fill."],
	["Both shutters",5.45,0.83,3.26,8,"qQrrBr brHRBr hsrBrR rQQzRb qrRBbrB BrCzRbb RRqbrR rBBRRb", "Save a swing for a packed queue at either landing."],
	["Civil defence",6.04,0.78,3.4,9,"ozBBBr BrQkrR QzrbRb HRqsbrB krRCRbb hsrRrR OZrqRb BbrrrB kkRbR", "Keep one gun on the Gliders after the last escort."],
	["Ward breaker",6.32,0.78,3.29,8,"QrRBrR brzkRb hSRBbrB qCRrRbb OWZrR hrskRb BRqbrB RRrhbR RBzRb", "A fast gun can drop both nets on the Ward breaker before a heavy shot."]]

static func rows()->Array:
	var shifts:=[]
	for d:Array in DAYS:
		var labels:=""
		for c in d[5]:labels+="1" if c!=c.to_lower() else "0"
		var order:={"name":d[0],"scale":d[1],"spacing":d[2],"gap":d[3],"bounty_cut":3,"clear_bonus":d[4],"grades":labels,"formation":d[5].to_lower(),"brief":d[6]}
		if shifts.size()==12:order.foreman="o"
		shifts.append(order)
	return shifts
