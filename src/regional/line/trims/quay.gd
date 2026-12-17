extends RefCounted
## Regional Line dispatch edits only. Keep both local introductions, lifts,
## defrost lessons and distinct final machines. Keys are wave numbers.
## Rows give health scale, interval, rest between groups and optional train.
## A missing train keeps the original order and any attached escorts.
const DOCK:=[
	# Relief breaks the double Bowser run ahead of the Floating workshop.
	{
		5:[1.73,.94,3.40,"hLsrb Nbbr hLrs hozLrr"],
		6:[1.91,.86,3.28],7:[2.35,.88,3.15],
		10:[2.96,.92,3.68,"Lhbr Nrbs LWhs bLrhr sLbr hbLhr"]
	},
	# The second load in Double bottom arrives while the lift is busy.
	{
		4:[1.50,1.03,3.50,"Lhhrb Nbr hsbL rbR"],
		5:[1.81,.94,3.40,"hLsrb Nbbr hLrs hozLrr"],
		6:[2.31,.87,3.20]
	},
	# Send the Picker after a third load. Keep Last draw on the long road.
	{
		4:[1.55,1.03,3.50],
		5:[2.15,.88,3.00,"hhhLsrb Nbbr hLrs hozLrr"],
		6:[2.28,.86,3.35],7:[2.87,.87,2.92],
		8:[3.60,.77,2.96,"Lbhhrb rrbN hozrrs rbLrL hbsrbb"],
		9:[4.00,.76,3.00]
	}
]

const THAW:=[
	# Shorter groups leave a clean defrost window before the boiler.
	{
		6:[1.45,1.15,3.60,"bhsv rnbv hrbr vhs rbb"],
		7:[1.72,.96,3.80],8:[2.03,.96,3.80],
		9:[2.47,.97,3.60,"bnvrh hvhsb hsbvr vrb bhozs"],
		10:[2.90,.94,3.44,"vbhr vhhs vnBbr bbnvr hvhb rrb"]
	},
	# A late Picker contests the first sale. Separate the late escort
	# from the leading pair instead of stacking both in the icy bend.
	{
		5:[1.71,1.12,4.10,"vhh brnr hsvbb rshv"],
		6:[1.86,1.05,3.84],7:[2.20,1.02,3.55],8:[2.58,.91,3.26],
		9:[3.14,.93,3.41,"bnvrb hvhsb hbvhr vhbr bhozn"],
		10:[3.65,.88,3.25]
	},
	# Run the scouts first. Three consecutive Bowsers before a second
	# sentry is affordable used to decide the shift on Frost pocket.
	{
		5:[1.81,1.10,3.80,"rvb hhs brnr hsvbb rv"],
		6:[2.13,.96,3.29,"bhhsv nrnbv bhrb rvhs vhvb"],
		7:[2.37,.99,3.28,"rhnv bvrsb vhoz bbrv hhsr"],
		9:[3.44,.88,3.05],10:[3.91,.85,3.08]
	}
]

static func apply(g):
	var dock:bool=g.map.id=="dock"
	var tickets:Dictionary=DOCK[g.mode] if dock else THAW[g.mode]
	for number in tickets:
		var wave:Dictionary=g.waves[number-1]
		var row:Array=tickets[number]
		wave.scale=row[0]
		wave.spacing=row[1]
		wave.gap=row[2]
		if row.size()==3:continue
		if not dock:
			wave.formation=row[3]
			continue
		# Capitals take the lift. The articulated tanker is the exception.
		wave.formation=""
		wave.grades=""
		for code in row[3]:
			wave.formation+=code if code=="D" else code.to_lower()
			wave.grades+="1" if code=="D" or code==code.to_lower() else "0"
