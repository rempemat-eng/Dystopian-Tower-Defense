extends RefCounted
## Capitals B travel down the inspection flume. X is the collector, on
## the freight road with every other ground vehicle. Kites fly their own
## course, switching to the lower ridge at wave 15.
# Each line gives the name, strength, interval, rest, formation and watch.
# Pay for seven new escorts out of the old clear bonus.
const BOOK:=[
	["The flume riders",1.16,1.18,3.32,"bbrB rrbBb bbBr rBrbr rBbBr BbrrB",
		"Put one gun on the descent and cover the riders on the flume."],
	["Header test",1.26,.72,6.22,"bhrr rrBb Bbr rhr bBB brrb hrr",
		"Watch for the wash to hold the Bowser on the return bend."],
	["Second coupling",1.45,1.29,4.31,"trb BBbr brt rrb Bbb rrt brBr",
		"Cut a water cart loose or hit the tractor hard on both passes."],
	["Dry race",1.72,.94,4.45,"Brbr bbrr brbBB hrbs Bbbr bBbr brBB",
		"Cover the short eastern shelf against groups of riders."],
	["Seized brakes",1.9,1.03,4.38,"rzbB rrb rzbr tsrbr Bbb rzzrb brbB",
		"Break the rail rams before they can shove their way through the wash."],
	["Roof crew",2.28,1.17,4.23,"kbBr rbrk tbr rBk kbbr rrb krBB",
		"Catch the first Gliders as they cross the upper bend."],
	["Lunch carts",1.84,1.23,4.07,"tbb brBr bbB tbr bbbrb Bbb rtb",
		"Refit during this lull while the tractor escorts are thin."],
	["Two deep",2.59,1.19,4.14,"hhtb bBs trb rzbr Bbrs tsr zrbB",
		"Take the first Bowser wreck before the second load crushes it."],
	["Breaking ground",2.87,1.01,4.12,"cbBr crr ccbkb rBb bbrc zrcB brck",
		"Cover the far bend to catch Augers as they surface."],
	["The long drawbar",3.15,1.17,4.19,"btr rrBr ttrB rzrs tbbB rtzb Bbr",
		"Brake the leading tractor so the next train stacks up behind it."],
	["Twin streams",3.51,.98,4.24,"BBkb rzrb rkbB bbrr tcrsB bBkk brzB",
		"Catch riders on the shelf before the Gliders reach the same guns."],
	["Dry flags",3.91,1.04,3.94,"rozb rBB brbBrz cbcc rkBr ozrb rsBB",
		"Stop a Road boss before it flags the Breaker past the queue."],
	["Chief of the cut",5.27,.95,3.92,"rzcb tkB rrozt bBbbB trrs trBb bczrb",
		"Keep the Road boss under fire before it frees the Breaker."],
	["Sweepers",3.1,1.36,4.17,"brb Brr brrb bbrB trr bbBr bbB",
		"Refit a gun on the delivery road before the Gliders move south."],
	["Lower shelf",4.08,1.13,4.31,"kkrB tsbbr rkB rrbB rckrb kkbb bbrB",
		"Gliders now cross the return bend and fly along the delivery road."],
	["Three hitches",4.79,1.18,3.91,"rttB bcr ttB rrb rzbs trrB bbb",
		"Separate a cart from each tractor or defend the bend against heavy plate."],
	["The outside line",5.08,.88,3.96,"bBkrb rrzbb Bbrbb ozrB zcrbb kBrr Bbkrb",
		"Guard the shelf while the Road boss signals its western escort."],
	["Poachers",6.12,.94,3.9,"tbrsb rBb rccrs bbBrt hbrs Bkkb rzrt",
		"Watch the Pickers and claim the Bowser wreck before they do."],
	["Dusk patrol",4.58,1.16,4.09,"rBb brkbr bBr tbrz kbkB bbzrb rrBr",
		"Use the gap behind the Gliders to improve your guns at the merge."],
	["Three axle cut",5.87,.92,4.04,"ccbr Bbckr bttz rBBc rrtrb ckbbr brzt",
		"Shoot the Augers between the two tractor convoys."],
	["Ledge run",6.89,.88,3.75,"BBbrr brkbB bzrbk bbBBr trtb bkrBB bzck",
		"The shelf empties into the path of the late flight."],
	["Night signals",7.13,.78,4.6,"rozt Bbrb cztb kkbB ozrB tttbsr rrbzc",
		"Slow the three tractors together or cut their carts early."],
	["Water to spare",5.82,1.14,4.24,"hrB hrbr bBtr tbrs bzBb ttkb bbrB",
		"Take the loose carts to pay for one last refit."],
	["The last descent",9.77,.78,3.91,"rttczB ccbr krBrb rtrbs oztto cczk kBrBB brrt",
		"Set up a clear shot along the return for the collector behind this train."],
	["Pay at the bend",7.25,.84,3.77,"rrtbr cBrk hrrzB rttXbr kBkrb rtBrs brkkkkB bkBr",
		"Hit the Toll collector before it rams on the approach to the merge."]]

static func watch()->Array:
	var shifts:=[]
	for row:Array in BOOK:
		var grades:=""
		for c in row[4]:grades+="1" if c=="B" else "0"
		var wave:={"name":row[0],"scale":row[1],"spacing":row[2],"gap":row[3],"formation":row[4].replace("B","b"),
			"grades":grades,"brief":row[5],"bounty_cut":5,"clear_bonus":2 if shifts.is_empty() else 9}
		if shifts.size()==12:wave.foreman="o"
		shifts.append(wave)
	return shifts
