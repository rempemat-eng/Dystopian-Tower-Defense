extends RefCounted
## Spacing is the headway at the first bend. A blank is a whole gap in
## deliveries. The lower turnout gets the plough on even shifts unless
## the Travelling boiler calls it back uphill for the halfway rush.
const BOOK:=[
	["First snow",1.16,1.22,3.65,"rhbrbb rbbbrr rrbbr bbrrbb brrrbb","Cover the turnout below the roof. Cabs are safe while they are inside."],
	["Lay the bank",1.26,1.15,3.28,"brrbbb qbbrrh brbrbb bbrbrb rrrbbb","The plough closes the lower shoulder. Aim along the waiting line."],
	["Outside track",1.39,1.14,3.4,"rrnrb zbrbrh nrbrrb bbrrbb rbnrrb","Strip the Ice runners’ skis before the bend."],
	["Second tank",1.26,1.11,3.36,"hbrbbh brbrbs rbbrrb rbrrhb srbrbb","Bank each wreck before the following Picker takes it."],
	["Chain up",1.44,1.08,3.14,"qbrbbb rbbrbn rhbbrr hbrbrs rbbrbn","Fire along the top turn as the blower drops snow."],
	["Boiler van",1.54,1.06,3.31,"vrbbnn bhrbbn rrbrbb vbbrnn rbrbrb","Take out the Service van to deny the skis their sprint."],
	["Rail guards",1.57,1.06,3.45,"zhrbbb rbrbbr rzhssb rrbbbr zbbnrb","Stop the Breaker before it shoves a Bowser through."],
	["In the clear",1.43,1.08,3.47,"brbnbr rrbrbb rbkbrb rbnbrb rbrbkb","Cover the ridge. Gliders fly straight over the roof."],
	["Western drift",1.73,1.03,3.38,"qrbrrbn bbvrnbn rbrrbh bbrobb nnrbrb","Break up the escorts before the Road boss calls them on."],
	["Gravel seam",1.78,1.01,3.26,"cbhrbb hrbrsc brhcbhb rbbrbh zrrbrb","Place a gun on the bend to catch Augers coming up."],
	["Across the ridge",1.85,1.01,3.22,"kbrrnbr brbkbn rbbrrb brrknbr rrkbrbb","Leave one quick gun free to hit the second flight."],
	["Drover convoy",1.96,.98,3.29,"rrnrbh qrbnbbr hrbsrbh rbbrbz rbhrbrb","Queue the trucks behind the train and catch the riders coming out."],
	["Snow poles",1.84,1.04,3.36,"rrbbrb rbbrbb rbrnbn rnbrbb rbrbrb","Refit below the gallery before the boiler comes through."],
	["Travelling fire",2.09,.96,3.21,"qrbbrbb nBrbbnn rrnbnr robrbb rrnbnrb","The reinforced boiler sends skiers racing behind the upper train."],
	["Cold coals",1.88,1.06,3.3,"rbrbbr brbrbb rrbbhb bbrbsb rbrrbb","Get salvage off the lower bend before the last Picker arrives."],
	["Sheet metal",2.25,.98,3.13,"zhrrbb hbsrhbr chbbrhs hrbrbz rbbrbrb","Strip the jackets from the Bowsers before they reach cover."],
	["Downwind cargo",2.38,.95,3.27,"qbbrrbn obrrhbb vrnnbb zbrbrnb hrbrrnb","Watch for the road train leading a rush of skiers out of the roof."],
	["Overhead lines",2.44,.94,3.17,"rkbbrrk brbnbrb rbrkbhr sbkrrbb rbbkrbr","The Gliders skip both turns. Cover the straight line to the tanks."],
	["Short loads",2.29,.98,3.24,"brbbrnb rrbrbb brrrhb rbsbrrr brrnbbr","A light convoy buys time to prepare for heavy oil trucks."],
	["Under the lee",2.53,.93,3.1,"qrbhrbb zbrbhrh rrbrscb hhbrbbs orrbrbn","Hold the second Bowser where the gallery opens."],
	["Three whistles",2.65,.92,3.18,"vvnrnbb nobbrbn hrbsrbb zrbrbrr nrnbnnr","Stop both vans before the skiers reach the shoulder."],
	["The last siding",2.58,.92,3.26,"brrbbrk bbrhrbs brnbnrb krrbkbb rbbrbbr","Catch the stragglers before the next plough."],
	["Quarry platoon",2.85,.9,3.13,"cqbrbhr hrbbhrc ccbbrbs hrbbzrn bbbnhbs","Use the exit as a second chance to break through the armour."],
	["Up the chute",3.01,.89,3.14,"qrbbnrn vnbnrbb rbhorsr rbbknbk rrbbhrn","Look for the skis in the first rush. Cover the last flight too."],
	["Hollow wind",2.74,.95,3.19,"brbrbrb bbrrbb rbrbhbs rbrnnb brrbkbr","Spend the break between flights on the final approach."],
	["All eight valves",3.18,.88,3.1,"qbbbrrh hbrbscr zbhrnnv onrbhbr rknbrrb","Thin the upper queue before the escort flies over it."],
	["Cornice",3.45,.86,3.08,"hrbbhrr rbbwnrb hqbnrhk rhrbbrs zrrbhbo","Three fences stop mortar shells. Keep direct fire on Cornice."]]

static func manifest()->Array:
	var shifts:=[]
	for i in BOOK.size():
		var row:Array=BOOK[i]
		var w:={"name":row[0],"scale":row[1],"spacing":row[2]*.88,"gap":row[3]*.864,"formation":row[4],
			"brief":row[5],"bounty_cut":3,"clear_bonus":16}
		if i==13:w.foreman="B"
		if i>=9:w.tank_jacket=true
		if i>=17:w.scale*=1.+.036*(i-16)
		shifts.append(w)
	return shifts
