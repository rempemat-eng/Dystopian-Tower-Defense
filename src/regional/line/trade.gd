extends RefCounted
## Regional Line training book. Three cumulative ranks and a single capstone.
## Changing a capstone never changes the permanent ranks or the two on-site refits.
const KEYS:=["repeater","comb","mortar","winch","sight","pitch","flak","rack","watch","standpipe",
	"gang","bell","scale","condenser","block","sorter","decant","capstan","grit","blade","nest","ball","ferry_hand","bore"]
const NAMES:={
	"repeater":"Ratchet","comb":"Road comb","mortar":"Stovepipe","winch":"Tow hook",
	"sight":"Long sight","pitch":"Pitch pot","flak":"Cloudburst","rack":"Bottle rack",
	"watch":"Night watch","standpipe":"Standpipe","gang":"Line gang","bell":"Shift bell",
	"scale":"Checkweigher","condenser":"Condenser","block":"Stop block","sorter":"Rag picker",
	"decant":"Stand scale","capstan":"Mooring post","grit":"Gritter","blade":"Blade crew","nest":"Gun nest",
	"ball":"Wrecking ball","ferry_hand":"Quay runner","bore":"Bore gun"}
# Six stamps per trained crew. KEYS includes archived jobs for replay
# fixtures. Only the active issues in the route book can be trained.
const STEP_PERCENT:=5
const COSTS:=[1,1,1,3,3]
const REACH:=["winch","watch","standpipe","gang","bell","scale","condenser","block","sorter","decant","capstan","grit","ferry_hand"]
const PERKS:={
	"repeater":[
		["Roof watch","Prioritise aircraft and fire 15% faster at them.",{"prefer":"kite","cadence":"kite","yes":1.15,"no":1.}],
		["Close company","Fire 15% faster into queues.",{"cadence":"jam","yes":1.15,"no":1.}]],
	"comb":[
		["Weigh rail","Brake heavy trucks for longer and light traffic for less.",{"weighted":true}],
		["Last crossing","Double the damage of the last hit on each strip.",{"last":true}]],
	"mortar":[
		["Blind corner","Keep the full blast radius when firing over cover.",{"open":true}],
		["Centre stake","Hit the main target 15% harder.",{"primary":1.15}]],
	"winch":[
		["Deep anchor","Hold the cab for an extra half second.",{"hold":.5}],
		["Dragging brake","Slow the cab by a further 12 percentage points.",{"drag":-.12}]],
	"sight":[
		["Cold start","Deal 20% more damage on the first hit.",{"focus":[1.2,1.,1.]}],
		["Axle tally","Deal 15% more damage to heavy trucks.",{"victim":"heavy","yes":1.15,"no":1.}]],
	"pitch":[
		["Hot bed","Keep targets burning for an extra half second.",{"burn":2.25}],
		["Cold edge","Leave loose wrecks worth their full scrap.",{"clean":true}]],
	"flak":[
		["Wing tip","Deal 20% more damage to secondary targets.",{"secondary":1.2,"primary":1.}],
		["Return flight","Fire 30% faster at lone aircraft, 20% slower at groups.",{"lone":true}]],
	"rack":[
		["Plate check","Strip one extra plate on each hit.",{"strip":5}],
		["Road patrol","Hit light traffic 20% harder.",{"victim":"heavy","yes":1.,"no":1.2}]],
	"watch":[
		["Sky signal","Marked aircraft take 45% extra damage instead of 30%.",{"mark":"kite","yes":.45,"no":.30}],
		["Brake lights","Marked cabs in queues take 45% extra damage instead of 30%.",{"mark":"jam","yes":.45,"no":.30}]],
	"standpipe":[
		["Full bore","Push light vehicles a quarter farther.",{"push":1.125}],
		["Back pressure","Hit vehicles in queues 20% harder.",{"victim":"jam","yes":1.2,"no":1.}]],
	"gang":[
		["Lock porter","Stop a truck briefly when the crew cuts its load.",{"brake":true}],
		["Late tally","Earn 3 more scrap per cart or strap.",{"cart":3}]],
	"bell":[
		["Long peal","Calls last half a second longer.",{"hold":.5}],
		["Yard marshal","Double calls on drays and Buggies, halve them on others.",{"prefer":"dispatch","duration":"dispatch"}]],
	"scale":[
		["Long weigh","Brake each load for an extra half second.",{"hold":.5}],
		["Priority freight","Weigh Sling carriers and Bowsers 25% faster.",{"cadence":"freight","yes":1.25,"no":1.}]],
	"condenser":[
		["Cold soak","Keep the spray off for an extra second.",{"hold":1.}],
		["Steam vent","Rinse vehicles in queues 25% faster.",{"cadence":"jam","yes":1.25,"no":1.}]],
	"block":[
		["Iron heel","Brake harder by cutting speed by 90% instead of 81%.",{"brake":.10}],
		["Running check","Reset 25% faster against free-moving traffic.",{"cadence":"jam","yes":1.,"no":1.25}]],
	"sorter":[
		["Bindery","Brake stripped vehicles for one second.",{"brake":true}],
		["Paper scales","Earn 3 more scrap per roll or cover.",{"cloth":3}]],
	"decant":[
		["Hold back","Brake for half a second longer after sealing a load.",{"hold":.5}],
		["Burst seam","Seal open skins and queued Bowsers 25% faster.",{"cadence":"unfold","yes":1.25,"no":1.}]],
	"capstan":[
		["Slip knot","Hold each vehicle for half a second longer.",{"hold":.5}],
		["Pilot tug","Haul floats and shoulder riders 25% faster.",{"cadence":"shield","yes":1.25,"no":1.}]],
	"grit":[
		["Heavy grit","Brake for half a second longer.",{"hold":.5}],
		["Steam shed","Clear spray for two seconds longer.",{"rinse":2.}]],
	"blade":[
		["Truck stand","Hit heavy trucks 12% harder.",{"victim":"heavy","yes":1.12,"no":1.}],
		["Stop line","Hit vehicles in queues 14% harder.",{"victim":"jam","yes":1.14,"no":1.}]],
	"nest":[
		["Rider watch","Hit Runners 18% harder.",{"victim":"bike","yes":1.18,"no":1.}],
		["Clear lane","Hit free-moving traffic 12% harder.",{"victim":"clear","yes":1.12,"no":1.}]],
	"ball":[
		["Heavy fall","Hit heavy trucks 15% harder.",{"victim":"heavy","yes":1.15,"no":1.}],
		["Street sweep","Hit light traffic 15% harder.",{"victim":"heavy","yes":1.,"no":1.15}]],
	"ferry_hand":[
		["First volley","Hit 20% harder on the first shot after crossing.",{"on_landing":1.2}],
		["Settle in","Hit 10% harder except on the first shot after crossing.",{"on_bank":1.1}]],
	"bore":[
		["Close order","Hit stopped queues 15% harder.",{"victim":"jam","yes":1.15,"no":1.}],
		["Open turnout","Hit free traffic 10% harder.",{"victim":"clear","yes":1.10,"no":1.}]]}

static var JOBS:=_cards()

static func _cards()->Dictionary:
	var cards:={}
	for job in KEYS:
		var row:=[]
		for rank in range(1,4):
			var name_:="Range" if job in REACH else "Reset speed" if job=="comb" else "Fire rate"
			var bonus:="+%d%%"%(rank*STEP_PERCENT)
			row.append(["Rank %d"%rank,"%s   %s total"%[name_,bonus]])
		for perk in PERKS[job]:row.append(perk.slice(0,2))
		cards[job]=row
	return cards

static func effects(job:String,tip:int)->Dictionary:
	var rank:=mini(tip+1,3)
	var total:=1.+STEP_PERCENT*.01*rank
	var result:Dictionary={"range_factor":total} if job in REACH else {"cycle":total}
	if tip>=3:result.merge(PERKS[job][tip-3][2])
	return result

static func path_label(tip:int)->String:
	if tip<0:return "No training"
	return "Rank %d / 3"%(tip+1) if tip<3 else "Rank 3 + perk "+("A" if tip==3 else "B")

static func apply(game,active:Dictionary)->bool:
	# Only a fresh dispatch can be fitted. Include the starter whether
	# or not another Ratchet can be bought from the current crew book.
	if game.wave!=1 or game.phase!="build" or game.ledger.spent or game.ledger.sales:return false
	if game.towers.size()!=1 or game.towers[0].level!=1:return false
	var chosen:={}
	var notes:={}
	var marks:={}
	for job in active:
		var choice=active[job]
		if not job is String or not job in JOBS or not choice is int or choice<0 or choice>=COSTS.size():return false
		if job in game.tower_types() or job==game.towers[0].type:
			chosen[job]=effects(job,choice)
			notes[job]=JOBS[job][choice][1]
			marks[job]=mini(choice,2) # Three stripes, even with a capstone.
	return game.train_crews(chosen,notes,marks)
