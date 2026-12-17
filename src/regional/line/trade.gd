extends RefCounted
## Regional Line training book. A stamp opens a choice of practices.
## Train two paths independently. All paid tiers of one path travel together.
const KEYS:=["repeater","comb","mortar","winch","sight","pitch","flak","rack","watch","standpipe",
	"gang","bell","scale","condenser","block","sorter","decant","capstan","grit","blade","nest"]
const NAMES:={
	"repeater":"Ratchet","comb":"Road comb","mortar":"Stovepipe","winch":"Tow hook",
	"sight":"Long sight","pitch":"Pitch pot","flak":"Cloudburst","rack":"Bottle rack",
	"watch":"Night watch","standpipe":"Standpipe","gang":"Line gang","bell":"Shift bell",
	"scale":"Checkweigher","condenser":"Condenser","block":"Stop block","sorter":"Rag picker",
	"decant":"Stand scale","capstan":"Mooring post","grit":"Gritter","blade":"Blade crew","nest":"Gun nest"}
const COSTS:=[1,2,2,1,2,2]
const JOBS:={
	"repeater":[
		["Change hands","Half the pause on a switch. Rest after 2 fewer shots."],
		["Pair watch","Halve the remaining switch pause. Lose 0.25 m of reach."],
		["Roof watch","Prefer aircraft. Cycle 15% faster in air, 10% slower on road."],
		["Steady hands","Hold for 4 more shots. Switching adds 0.08 s."],
		["Gate detail","Hit 15% harder from shot 3. First hit does 15% less."],
		["Close company","Cycle 15% faster against jams, 10% slower otherwise."]],
	"comb":[
		["Quick lift","Reset 25% faster. Brake for 1.4 s instead of 1.8 s."],
		["Late pull","Slow by 62% instead of 55%. Lose 0.35 m of reach."],
		["Weigh rail","Brake heavies for 2.1 s, light traffic for 1 s. Hit 10% less."],
		["Hard tread","Hit 20% harder. Brake by 40% instead of 55%."],
		["Trap mat","Brake for 2.1 s. Lose 0.4 m of reach."],
		["Last crossing","Double the last hit on a strip. Reset 30% slower."]],
	"mortar":[
		["Scatter plot","Add 0.5 m of blast radius. Hit 15% less."],
		["Back row","Splash hits 30% harder. Primary hit does 25% less."],
		["Blind corner","Keep full radius behind cover. Lose 1 m of reach."],
		["Centre stake","Primary hit does 25% more. Lose 0.5 m of blast radius."],
		["First mark","Gain 1 m of reach. Add 0.4 m to the blind spot."],
		["Short count","Cycle 25% faster on clear roads, 20% slower on jams."]],
	"winch":[
		["Deep anchor","Hold 0.4 s longer. Lose 0.55 m of reach."],
		["Dragging brake","Slow 12 points more. Hit 20% less."],
		["Truck stop","Hold heavies twice as long, light traffic half as long."],
		["Quay line","Gain 0.65 m of reach. Hold for half as long."],
		["Free drum","Cycle 20% faster. Slow 15 points less."],
		["Tow patrol","Prefer Pickers. Double hits on them, hit other cabs 20% less."]],
	"sight":[
		["Cold start","First hit does 45% more. Fully focused hit does 25% less."],
		["Turn signal","Cycle 25% faster on first contact, 15% slower on repeats."],
		["Light freight","Hit light traffic 30% harder, heavies 20% less."],
		["Distant post","Gain 1.25 m of reach. First hit does 30% less."],
		["Long wait","Double focus bonus on hit 2. Cycle 12% slower."],
		["Axle tally","Hit heavies 25% harder, light traffic 30% less."]],
	"pitch":[
		["Wide pass","Widen sweep 35%. Lose 0.55 m of reach."],
		["Ditch fire","Sweep 15% wider at jams. Cycle 15% slower everywhere."],
		["Hot bed","Burn for 2.6 s. Direct hits do 25% less."],
		["Narrow pass","Gain 0.6 m of reach. Narrow sweep 30%."],
		["Short flare","Direct hits do 30% more. Burn for 1 s."],
		["Cold edge","Spare loose wrecks. Lose 0.7 m of reach."]],
	"flak":[
		["Wide net","Catch wings up to 3.25 m apart. Hit 15% less."],
		["Chain flight","Hit one extra aircraft per burst. Cycle 20% slower."],
		["Wing tip","Secondary hits do 50% more. First hit does 25% less."],
		["Cloud gap","Gain 1 m of reach. Catch wings only 1.5 m apart."],
		["Single file","Skip one secondary wing. Primary hit does 40% more."],
		["Return flight","Cycle 30% faster on a lone wing, 20% slower on groups."]],
	"rack":[
		["Plate check","Strip 5 plates per hit instead of 4. Hit 12% less."],
		["Freight depot","Cycle 20% faster on heavies, 25% slower on light traffic."],
		["Inspection","Prefer plated cabs. Strip 1 more plate. Lose 1 m of reach."],
		["Bare steel","Hit 20% harder. Strip 2 plates per hit instead of 4."],
		["Outer gate","Gain 1 m of reach. Hit 10% less."],
		["Road patrol","Hit light traffic 20% harder, heavies 20% less."]],
	"watch":[
		["Long call","Marks last 0.5 s longer. Lose 0.75 m of reach."],
		["Whistle code","Marks last another 0.35 s. Cycle 20% slower."],
		["Sky signal","Air marks add 55% damage. Road marks add 20%."],
		["Close beacon","Marks add 40% damage. Lose 1 m of reach."],
		["Hill lamp","Marks last 0.3 s longer. Cycle 15% slower."],
		["Brake lights","Add 10 points to marks in jams. Lose 15 points otherwise."]],
	"standpipe":[
		["Full bore","Push 1.25 m per pulse. Cycle 15% slower."],
		["Cross flow","Push Runners 20% farther, other traffic 20% less."],
		["Fire break","Add 0.15 m to each push. Lose 0.8 m of reach."],
		["Short stroke","Cycle 25% faster. Push only 0.55 m per pulse."],
		["Long throw","Gain 0.7 m of reach. Reduce each push by 0.1 m."],
		["Back pressure","Reduce each push by 0.15 m. Hit jammed cabs 35% harder."]],
	"gang":[
		["Fast release","Cycle 25% faster. Earn 3 less per cart or strap."],
		["Early catch","Cycle 45% faster after a 2 s lull. Lose 0.6 m of reach."],
		["Lock porter","Stop a cut truck for 0.6 s. Cycle 20% slower."],
		["Soft landing","Earn 4 more per cart or strap. Cycle 20% slower."],
		["Outer bollard","Gain 0.9 m of reach. Earn 3 less per cart or strap."],
		["Late tally","Earn 3 more per cart or strap. Lose 1.2 m of reach."]],
	"bell":[
		["Long peal","Calls last 0.5 s longer. Cycle 20% slower."],
		["In earshot","Calls last another 0.25 s. Lose 1 m of reach."],
		["Courier","Double call time on a jam. Halve it on clear roads."],
		["Second bell","Cycle 30% faster. Calls end 0.25 s sooner."],
		["Far court","Gain 1 m of reach. Calls end 0.3 s sooner."],
		["Yard marshal","Prefer drays and Buggies. Double their call, halve others."]],
	"scale":[
		["Long weigh","Brake for 0.6 s longer. Cycle 20% slower."],
		["Brake plate","Slow by 90% instead of 77%. Lose 0.75 m of reach."],
		["Lift detail","Double braking time for slings and Bowsers, halve for others."],
		["Quick check","Cycle 25% faster. Brake for 0.4 s less."],
		["Pier head","Gain 0.85 m of reach. Brake for 0.1 s less."],
		["Priority freight","Prefer slings and Bowsers. Cycle +30% on them, −25% on others."]],
	"condenser":[
		["Flask","Rinses last 0.75 s longer. Cycle 20% slower."],
		["Cold soak","Rinses last another 0.4 s. Lose 1 m of reach."],
		["Slow return","Double rinse time for jammed targets, halve it for others."],
		["Flush fitting","Cycle 25% faster. Rinses end 0.5 s sooner."],
		["Pond pump","Gain 0.95 m of reach. Rinses end 0.6 s sooner."],
		["Hot rinse","Double rinse time on a clear road, halve it in jams."]],
	"block":[
		["Long shoe","Brake 0.5 s longer. Cycle 20% slower."],
		["Iron heel","Slow by 94% instead of 81%. Lose 0.65 m of reach."],
		["Cab stop","Double brake time for Pinch cabs and Runners, halve on others."],
		["Spring return","Cycle 30% faster. Brake for 0.45 s less."],
		["Far stop","Gain 1 m of reach. Slow by 65% instead of 81%."],
		["Running check","Cycle 35% faster on clear roads, 25% slower in jams."]],
	"sorter":[
		["Wide comb","Gain 0.75 m of reach. Cycle 15% slower."],
		["Roll watch","Prefer carriers and Bowsers. Cycle +25% on them, −20% on others."],
		["Loading bay","Only strip moving cabs outside jams. Cycle 40% faster."],
		["Spare hand","Cycle 20% faster. Lose 0.5 m of reach."],
		["Bindery","Brake stripped cabs for 1 s. Cycle 20% slower."],
		["Paper scales","Each roll or cover pays 3 extra scrap. Lose 0.8 m of reach."]],
	"decant":[
		["Hold back","Brake for 0.5 s longer. Cycle 18% slower."],
		["Hanging straps","Slow by 70% instead of 51%. Lose 0.7 m of reach."],
		["Night court","Brake jammed carts twice as long, others half as long."],
		["Through valve","Cycle 25% faster. Brake for 0.35 s less."],
		["Yard scale","Gain 0.95 m of reach. Slow by 35% instead of 51%."],
		["Burst seam","Cycle +40% on open skins or jammed Bowsers, −15% otherwise."]],
	"capstan":[
		["Slip knot","Hold 0.6 s longer. Cycle 20% slower."],
		["Bollard hitch","Slow by 92% instead of 79%. Lose 0.75 m of reach."],
		["Dry berth","Double hold on clear roads, halve it in jams."],
		["Running line","Cycle 30% faster. Hold 0.45 s less."],
		["Long warp","Gain 0.9 m of reach. Slow by 60% instead of 79%."],
		["Pilot tug","Cycle +40% on floats and shoulder riders, −20% otherwise."]],
	"grit":[
		["Heavy grit","Brake 0.6 s longer. Clear spray for 0.5 s less."],
		["Crushed clinker","Slow by 75% instead of 58%. Lose 0.7 m of reach."],
		["Steam shed","Clear spray on the cab for 2 s longer. Halve brake time."],
		["Fine sand","Cycle 25% faster. Brake for 0.5 s less."],
		["Long chute","Gain 0.9 m of reach. Clear spray for 1 s less."],
		["Spray watch","Cycle +35% at full road speed, −20% on slower cabs."]],
	"blade":[
		["Short jib","Cycle 9% faster. Give up 0.19 m of reach."],
		["Stone wheel","Deal 12% more damage. Cycle 10% slower."],
		["Truck stand","Hit heavy trucks 12% harder, other vehicles 10% less."],
		["Long shoe","Gain 0.26 m of reach. Hit 9% less hard."],
		["Return spring","Cycle 9% faster. Give up 0.1 m of reach."],
		["Stop line","Deal 14% more in a jam, 10% less outside one."]],
	"nest":[
		["Short turns","Cycle 10% faster. Give up 0.35 m of reach."],
		["Deep boxes","Gain 0.16 m of reach. Cycle 5% slower."],
		["Rider watch","Hit Runners 18% harder, other vehicles 9% less."],
		["High seats","Gain 0.45 m of reach. Cycle 10% slower."],
		["Long belts","Hit 15% harder. Cycle 12% slower."],
		["Clear lane","Hit moving traffic 12% harder, jammed vehicles 14% less."]]}

# Fixed factors multiply rates, lengths in metres and hold times in seconds
# are offsets, and brake is the fraction of road speed left. Each row is an
# increment to its own branch. The rows never mutate at runtime.
const SETS:={
	"repeater":[{"change":.5,"burst":-2},{"change":.5,"reach":-.25},
		{"prefer":"kite","cadence":"kite","yes":1.15,"no":.9},
		{"burst":4,"pause":.08},{"opening":.85,"steady":1.15},{"cadence":"jam","yes":1.15,"no":.9}],
	"comb":[{"cycle":1.25,"hold":1.4},{"brake":.38,"reach":-.35},{"weighted":true,"hit":.90},
		{"hit":1.2,"brake":.6},{"hold":2.1,"reach":-.4},{"last":true,"cycle":.70}],
	"mortar":[{"spread":.5,"hit":.85},{"secondary":1.30,"primary":.75},{"open":true,"reach":-1.},
		{"primary":1.25,"spread":-.5},{"reach":1.,"blind":.4},{"cadence":"jam","yes":.8,"no":1.25}],
	"winch":[{"hold":.4,"reach":-.55},{"drag":-.12,"hit":.8},{"duration":"heavy"},
		{"reach":.65,"short":true},{"cycle":1.2,"drag":.15},{"prefer":"scrapper","victim":"scrapper","yes":2.,"no":.8}],
	"sight":[{"focus":[1.45,1.,.75]},{"fresh":true},{"victim":"heavy","yes":.8,"no":1.3},
		{"reach":1.25,"focus":[.7,1.,1.]},{"focus":[1.,4./3.,1.],"cycle":.88},{"victim":"heavy","yes":1.25,"no":.7}],
	"pitch":[{"sweep":1.35,"reach":-.55},{"packed":true,"cycle":.85},{"burn":2.6,"direct":.75},
		{"reach":.6,"sweep":.7},{"direct":1.3,"burn":1.},{"clean":true,"reach":-.7}],
	"flak":[{"flock":3.25,"hit":.85},{"slots":1,"cycle":.8},{"secondary":1.5,"primary":.75},
		{"reach":1.,"flock":1.5},{"single":true,"primary":1.4},{"lone":true}],
	"rack":[{"strip":5,"hit":.88},{"cadence":"heavy","yes":1.2,"no":.75},
		{"prefer":"plate","strip":1,"reach":-1.},{"hit":1.2,"strip":2},{"reach":1.,"hit":.9},
		{"victim":"heavy","yes":.8,"no":1.2}],
	"watch":[{"linger":.5,"reach":-.75},{"linger":.35,"cycle":.8},{"mark":"kite","yes":.55,"no":.2},
		{"bonus":.4,"reach":-1.},{"linger":.3,"cycle":.85},{"mark":"jam","yes":.10,"no":-.15}],
	"standpipe":[{"push":1.25,"cycle":.85},{"riders":true},{"push":.15,"reach":-.8},
		{"cycle":1.25,"push":.55},{"reach":.7,"push":-.1},{"push":-.15,"victim":"jam","yes":1.35,"no":1.}],
	"gang":[{"cycle":1.25,"cart":-3},{"after_lull":true,"reach":-.6},{"brake":true,"cycle":.8},
		{"cart":4,"cycle":.8},{"reach":.9,"cart":-3},{"cart":3,"reach":-1.2}],
	"bell":[{"hold":.5,"cycle":.8},{"hold":.25,"reach":-1.},{"duration":"jam"},
		{"cycle":1.3,"hold":-.25},{"reach":1.,"hold":-.3},{"prefer":"dispatch","duration":"dispatch"}],
	"scale":[{"hold":.6,"cycle":.8},{"brake":.1,"reach":-.75},{"duration":"freight"},
		{"cycle":1.25,"hold":-.4},{"reach":.85,"hold":-.1},{"prefer":"freight","cadence":"freight","yes":1.3,"no":.75}],
	"condenser":[{"hold":.75,"cycle":.8},{"hold":.4,"reach":-1.},{"duration":"jam"},
		{"cycle":1.25,"hold":-.5},{"reach":.95,"hold":-.6},{"duration":"clear"}],
	"block":[{"hold":.5,"cycle":.8},{"brake":.06,"reach":-.65},{"duration":"axles"},
		{"cycle":1.3,"hold":-.45},{"reach":1.,"brake":.35},{"cadence":"jam","yes":.75,"no":1.35}],
	"sorter":[{"reach":.75,"cycle":.85},{"prefer":"roll","cadence":"roll","yes":1.25,"no":.8},
		{"inside":true,"cycle":1.4},{"cycle":1.2,"reach":-.5},{"brake":true,"cycle":.8},{"cloth":3,"reach":-.8}],
	"decant":[{"hold":.5,"cycle":.82},{"brake":.30,"reach":-.7},{"duration":"jam"},
		{"cycle":1.25,"hold":-.35},{"reach":.95,"brake":.65},{"cadence":"unfold","yes":1.4,"no":.85}],
	"capstan":[{"hold":.6,"cycle":.8},{"brake":.08,"reach":-.75},{"duration":"clear"},
		{"cycle":1.3,"hold":-.45},{"reach":.9,"brake":.4},{"cadence":"shield","yes":1.4,"no":.8}],
	"grit":[{"hold":.6,"rinse":-.5},{"brake":.25,"reach":-.7},{"short":true,"rinse":2.},
		{"cycle":1.25,"hold":-.5},{"reach":.9,"rinse":-1.},{"cadence":"full","yes":1.35,"no":.8}],
	"blade":[{"cycle":1.09,"reach":-.19},{"hit":1.12,"cycle":.9},{"victim":"heavy","yes":1.12,"no":.9},
		{"reach":.26,"hit":.91},{"cycle":1.09,"reach":-.10},{"victim":"jam","yes":1.14,"no":.90}],
	"nest":[{"cycle":1.1,"reach":-.35},{"reach":.16,"cycle":.95},{"victim":"bike","yes":1.18,"no":.91},
		{"reach":.45,"cycle":.9},{"hit":1.15,"cycle":.88},{"victim":"clear","yes":1.12,"no":.86}]}

# Accumulate flat offsets, multiply independent rate or hit factors.
# Boolean switches and absolute settings are unique within a path.
static func effects(job:String,tip:int)->Dictionary:
	var m:={}
	for i in range(tip-tip%3,tip+1):
		var tier:Dictionary=SETS[job][i]
		for key in tier:
			if not m.has(key):m[key]=tier[key]
			elif key in ["cycle","hit","change"]:m[key]*=tier[key]
			elif key=="focus":
				m.focus=m.focus.duplicate()
				for k in 3:m.focus[k]*=tier.focus[k]
			else:
				assert(key in ["hold","reach","linger","strip","cart","push","rinse"])
				m[key]+=tier[key]
	return m

static func path_label(tip:int)->String:
	return "No training" if tip<0 else "Branch %s   %d/3"%["A" if tip<3 else "B",tip%3+1]

static func apply(game,active:Dictionary)->bool:
	# Only a fresh dispatch can be fitted. Include the starter whether
	# or not another Ratchet can be bought from the current crew book.
	if game.wave!=1 or game.phase!="build" or game.ledger.spent or game.ledger.sales:return false
	if game.towers.size()!=1 or game.towers[0].level!=1:return false
	var chosen:={}
	var notes:={}
	for job in active:
		var choice=active[job]
		if not job is String or not job in JOBS or not choice is int or choice<0 or choice>=6:return false
		if job in game.tower_types() or job==game.towers[0].type:
			chosen[job]=effects(job,choice)
			notes[job]=JOBS[job][choice][1]
	return game.train_crews(chosen,notes,active)
