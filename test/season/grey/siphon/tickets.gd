extends RefCounted
## Capitals B travel down the inspection flume. X is the collector, on
## the freight road with every other ground vehicle. Kites fly their own
## course, switching to the lower ridge once the first officer has gone.
# Each line gives the name, strength, interval, rest, formation and watch.
const BOOK:=[
	["The flume riders",.96,1.29,4.77,"bbb Bbb brb brr BbB brb bBr",
		"Put one gun on the descent and leave the Ratchet watching the riders."],
	["Header test",1.21,.82,5.8,"bzrb rrBb Bbr rhr bBB brrb hzzz",
		"Watch for the wash to hold the Bowser on the return bend."],
	["Second coupling",1.45,1.29,4.31,"trb BBbr brt rrb Bbb rrt brBr",
		"Cut a water cart loose or hit the tractor hard on both passes."],
	["Dry race",1.63,.74,5.25,"Brbr bbrr hrzszBB Bbbr zzrzbb bBbr brBB",
		"Cover the short eastern shelf against groups of riders."],
	["Seized brakes",1.9,1.03,4.38,"rzbB rrb rzbr hsrbr Bbb rzzrb brbB",
		"Break the rail rams before they can shove their way through the wash."],
	["Roof crew",2.28,1.17,4.23,"kbBr rbrk hbr rBk kbbr rrb krBB",
		"The first Gliders pass high over the header."],
	["Lunch carts",1.84,1.23,4.07,"tbb brBr bbB tbr bbbrb Bbb rtb",
		"Use the lighter escorts to improve your return guns."],
	["Two deep",2.59,1.19,4.14,"hhtb bBs trb rzbr Bbrs hsr zrbB",
		"Take the first Bowser wreck before the second load crushes it."],
	["Breaking ground",2.87,1.01,4.12,"cbBr crr ccbkb rBb bbrc zrcB brck",
		"Keep a second gun ready for the Augers that tunnel under the wash."],
	["The long drawbar",3.15,1.17,4.19,"btr rrBr ttrB rzrs hbbB rtzb Bbr",
		"Brake the leading tractor so the next train stacks up behind it."],
	["Twin streams",3.51,.98,4.24,"BBkb rzrb rkbB bbrr hcrsB bBkk brzB",
		"Keep riders and gliders apart by covering the shelf before the bend."],
	["Dry flags",3.91,1.04,3.94,"rozb rBB brbBrz cbcc rkBr ozrb rsBB",
		"Stop a Road boss before it flags the Breaker past the queue."],
	["Chief of the cut",4.68,.89,4.11,"rzcb tkB rozzzt bBbbB hrrs trBb bczrb",
		"The armoured Road boss leads the tractor through the wash."],
	["Sweepers",3.1,1.36,4.17,"brb Brr brrb bbrB trr bbBr bbB",
		"Refit a gun on the shared delivery road before the wings move south."],
	["Lower shelf",4.08,1.13,4.31,"kkrB hsbbr rkB rrbB rckrb kkbb bbrB",
		"Gliders now cross the return bend and fly along the delivery road."],
	["Three hitches",4.79,1.18,3.91,"rthB bcr ttB rrb rzbs trrB bbb",
		"Separate a cart from each tractor or defend the bend against heavy plate."],
	["The outside line",5.08,.88,3.96,"bBkrb rrzbb Bbrbb ozrB zcrbb kBrr Bbkrb",
		"Guard the shelf while the Road boss signals its western escort."],
	["Poachers",5.29,.94,3.9,"hbrsb rBb rccrs bbBrt hbrs Bkkb rzrh",
		"A Picker reaches the first wreck before the wash starts again."],
	["Dusk patrol",4.58,1.16,4.09,"rBb brkbr bBr tbrz kbkB bbzrb rrBr",
		"Use the gap behind the Gliders to improve your guns at the merge."],
	["Three axle cut",5.87,.92,4.04,"ccbr Bbckr bttz rBBc rzhzz ckbbz brzt",
		"Catch the Auger as it surfaces in front of the tractor."],
	["Ledge run",6.89,.88,3.75,"BBbrr brkbB bzrbk bbBBr trtb bkrBB bzck",
		"The shelf empties into the path of the late flight."],
	["Night signals",7.47,.68,4.97,"rozt Bbrb czzzz kkbB ozrrzB tthbsr rrbzc",
		"Hold the second Breaker while its officer tries to wave it on."],
	["Water to spare",5.82,1.14,4.24,"hrB hrbr bBtr tbrs bzBb ttkb bbrB",
		"Bank loose loads before the last two crossings."],
	["The last descent",8.72,.66,4.69,"rttczB ccbb krBrb zhzbs ozzzrb cczk kBrBB zrrt",
		"Set up a clear shot along the return for the collector behind this train."],
	["Pay at the bend",7.25,.84,3.77,"rrtbr cBrk hrrzB rttXbr kBkrb rtBrs brkkkkB bkBr",
		"The Toll collector stops to ram before the two roads meet. Put it under fire there."]]

static func watch()->Array:
	var shifts:=[]
	for row:Array in BOOK:
		var grades:=""
		for c in row[4]:grades+="1" if c=="B" else "0"
		var wave:={"name":row[0],"scale":row[1],"spacing":row[2],"gap":row[3],"formation":row[4].replace("B","b"),
			"grades":grades,"brief":row[5],"bounty_cut":5,"clear_bonus":9}
		if shifts.size()==12:wave.foreman="o"
		shifts.append(wave)
	return shifts
