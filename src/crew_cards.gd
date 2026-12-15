extends RefCounted
## Stable catalogue order for the model sheet, field guide and route register.
## The five or six cards on the dock may be a different subset or order.
const TYPES := {
	"repeater": {
		"name":"Ratchet", "cost":70, "range":4.0, "damage":9, "rate":3.75,
		"description":"Sustained bursts. Loses cadence switching cabs. Can track Gliders."
	},
	"comb": {
		"name":"Road comb", "cost":75, "range":3.6, "damage":22, "rate":1.,
		"description":"Three crossings before a gap to reset. Slows passing traffic by 55%."
	},
	"mortar": {
		"name":"Stovepipe", "cost":130, "range":5.6, "damage":55, "rate":.72,
		"description":"Delayed ground hit beyond 1.65 m. Cover halves radius and adds 0.32 s."
	},
	"winch": {
		"name":"Tow hook", "cost":100, "range":4.1, "damage":15, "rate":1.5,
		"description":"Hold a cab or reel a wreck. Kill marks pay +1 on heavies."
	},
	"sight": {
		"name":"Long sight", "cost":115, "range":7.6, "damage":38, "rate":.92,
		"description":"Ground only. Two more hits in a clear line bring damage to 2×."
	},
	"pitch": {
		"name":"Pitch pot", "cost":95, "range":3.45, "damage":14, "rate":1.6,
		"description":"Short cone with one lingering burn. Loose salvage loses a quarter."
	},
	"flak": {
		"name":"Cloudburst", "cost":90, "range":5.25, "damage":38, "rate":1.5,
		"through":true, "description":"Catches up to two Gliders per burst. Ignores the road."
	},
	"rack": {
		"name":"Bottle rack", "cost":175, "range":5.9, "damage":82, "rate":.39,
		"description":"Two hits per burst. Prefers heavy traffic. Each hit takes up to four plates."
	},
	"watch": {
		"name":"Night watch", "cost":80, "range":6.45, "damage":0, "rate":2.,
		"description":"Shares a sighting through dust. Marked traffic takes 30% more damage."
	},
	"standpipe": {
		"name":"Standpipe", "cost":125, "range":4.05, "damage":36, "rate":1.,
		"description":"Clears a gap. Surge spends one water to push back a group."
	}
}
const PRICES := {
	"repeater":[65,105], "comb":[64,96], "mortar":[115,165], "winch":[95,125],
	"sight":[87,155], "pitch":[84,140], "flak":[76,125], "rack":[150,190],
	"watch":[70,110], "standpipe":[105,150]
}
# Damage per hit, cycles per second, radius of coverage at levels two and three.
const REFITS := {
	"repeater":[[14,4.4,4.5],[21,5.35,5.1]],
	"comb":[[37,1.25,3.6],[65,1.55,3.6]],
	"mortar":[[86,.8,5.95],[128,.89,6.35]],
	"winch":[[24,1.65,4.5],[34,2.,5.1]],
	"sight":[[61,1.05,8.15],[99,1.25,8.65]],
	"pitch":[[21,1.9,3.75],[31,2.1,4.2]],
	"flak":[[54,1.78,5.65],[87,2.15,6.1]],
	"rack":[[130,.45,6.3],[187,.52,6.65]],
	"watch":[[0,2.5,7.],[0,3.,7.6]],
	"standpipe":[[58,1.2,4.4],[89,1.35,4.8]]
}
const BRANCHES := {
	"repeater":[
		{"name":"Feed drum","description":"Longer bursts between pauses",
		 "cap_name":"Double clutch","cap_description":"Carry full cadence to the next cab in the same queue."},
		{"name":"Side deck","description":"Shorter pauses tracking Gliders",
		 "cap_name":"Split shift","cap_description":"Full second hit on another target. Gliders first."}
	],
	"comb":[
		{"name":"Roll up","description":"Top up a worn strip in a gap",
		 "cap_name":"Both verges","cap_description":"Catch passing riders too. Force them to queue beyond the strip."},
		{"name":"Gate chain","description":"Signal the next crossing",
		 "cap_name":"Axle stop","cap_description":"Hold for a heavy and spend the whole strip to cancel its next shunt."}
	],
	"mortar":[
		{"name":"Second pit","description":"Quick correction at the same spot",
		 "cap_name":"Aftershock","cap_description":"A second blast follows the tail of a stopped queue."},
		{"name":"Listening set","description":"Mark an occupied inspection cut",
		 "cap_name":"Sounding line","cap_description":"Expose a buried Auger at an open cut in place of a blast."}
	],
	"winch":[
		{"name":"High line","description":"Longer hold and an extra kill mark",
		 "cap_name":"Run back","cap_description":"Pull a light vehicle into open road. Hold it if blocked."},
		{"name":"Second drum","description":"Change to salvage sooner",
		 "cap_name":"Right of way","cap_description":"With reel on, hold and recover together. Bank a load mid-hook."}
	],
	"sight":[
		{"name":"High stool","description":"Keep some focus through brief dust",
		 "cap_name":"Still hand","cap_description":"Full focus pins a heavy or strips an extra boss plate."},
		{"name":"Low rest","description":"Prefer a straight file of vehicles",
		 "cap_name":"Through ticket","cap_description":"At full focus also hit the next vehicle on the sight line."}
	],
	"pitch":[
		{"name":"Twin heads","description":"Wider cone, slower first burn",
		 "cap_name":"Backdraught","cap_description":"Alternate sweeps. A burn spreads once on contact in a jam."},
		{"name":"Shutoff","description":"Narrow jet cuts short near salvage",
		 "cap_name":"Clean break","cap_description":"Stop at the first wreck. A Bowser dying in the jet leaves clean cargo."}
	],
	"flak":[
		{"name":"Upper pair","description":"Catch a third wing in each burst",
		 "cap_name":"Second ceiling","cap_description":"Leave a burst for the next Glider through the same patch of sky."},
		{"name":"Tracking dish","description":"Longer air coverage",
		 "cap_name":"Low pass","cap_description":"Track shoulder riders when the sky is empty. Wings take priority."}
	],
	"rack":[
		{"name":"Upper bank","description":"Store an extra charge in a lull",
		 "cap_name":"Freight order","cap_description":"Reserve the top row for a second heavy in reach."},
		{"name":"Call box","description":"Save the second hit for a warning",
		 "cap_name":"Last notice","cap_description":"Cancel one boss warning per wave, shared by all racks."}
	],
	"watch":[
		{"name":"Two lamps","description":"Keep the last mark on handoff",
		 "cap_name":"Cross light","cap_description":"Track air and road together. Reveal Augers at inspection cuts."},
		{"name":"Radio shack","description":"Keep the sighting after it leaves",
		 "cap_name":"Roll call","cap_description":"Pass the mark to the next crew. A hit on a marked Picker frees its load."}
	],
	"standpipe":[
		{"name":"Accumulator","description":"Save a second pulse in a lull",
		 "cap_name":"Return main","cap_description":"A surge sends a second pulse back through the same stretch."},
		{"name":"Branch valve","description":"Wash away a burn",
		 "cap_name":"Washdown","cap_description":"Clear dust and cool wrecks. A surge shields a loose load from one crush."}
	]
}
