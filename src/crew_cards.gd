extends RefCounted
## Stable catalogue order for the model sheet, field guide and route register.
## The five or six cards on the dock may be a different subset or order.
# The encounter card, forecast and both field guides use the same dig rule.
const AUGER_THRESHOLD:="67% and 33% health" if preload("res://src/auger.gd").TWICE else "half health"
const AUGER_DIG:="Digs at "+AUGER_THRESHOLD+"."
const AUGER_ROLE:=AUGER_DIG+" Its drill bypasses wrecks and strips. The shield halves hits."
const AUGER_COUNTER:="A Stovepipe with the Listening set ignores the drill shield."
const TYPES := {
	"repeater": {
		"name":"Ratchet", "cost":70, "range":4.0, "damage":9, "rate":3.75,
		"description":"Tracks Runners and aircraft. Switching targets slows its fire."
	},
	"comb": {
		"name":"Road comb", "cost":75, "range":3.6, "damage":22, "rate":1.,
		"description":"Slows a lane by 55%. After three vehicles it needs a gap to reset."
	},
	"mortar": {
		"name":"Stovepipe", "cost":130, "range":5.6, "damage":55, "rate":.72,
		"description":"Hits crowds beyond the inner ring. Cover delays and halves the blast."
	},
	"winch": {
		"name":"Tow hook", "cost":100, "range":4.1, "damage":15, "rate":1.5,
		"description":"Slows the biggest load. Equal loads favour the cab nearest the depot."
	},
	"sight": {
		"name":"Long sight", "cost":115, "range":7.6, "damage":38, "rate":.92,
		"description":"Hits a Bowser twice as hard from shot three. Cannot hit aircraft."
	},
	"pitch": {
		"name":"Pitch pot", "cost":95, "range":3.45, "damage":14, "rate":1.6,
		"description":"Burns packed riders at close range. Scorched wrecks pay less."
	},
	"flak": {
		"name":"Cloudburst", "cost":90, "range":5.25, "damage":38, "rate":1.5,
		"through":true, "description":"Hits up to two nearby aircraft per burst. Ignores road traffic."
	},
	"rack": {
		"name":"Bottle rack", "cost":175, "range":5.9, "damage":82, "rate":.39,
		"description":"Fires a pair. Each hit strips up to four plates. Slow to reload."
	},
	"watch": {
		"name":"Night watch", "cost":80, "range":6.45, "damage":0, "rate":2.,
		"description":"Reveals Covered drays. Allies hit marks 30% harder. No direct damage."
	},
	"standpipe": {
		"name":"Standpipe", "cost":125, "range":4.05, "damage":36, "rate":1.,
		"description":"Pushes riders back. Plates resist the push. Surge costs one water."
	}
}
# The campaign carried two jobs over to existing crews. Old saves and
# the stand-alone training yards retain their original tool cards.
const LINE_HELP := {
	"watch":"Reveals drays. Marks add 30% damage, or 40% against drays and felt.",
	"standpipe":"Pushes one cab and slows up to 2 light followers. Plates resist water."}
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
		{"name":"Feed drum","description":"Fires longer bursts on one target",
		 "cap_name":"Double clutch","cap_description":"Switch between nearby jammed vehicles without slowing fire."},
		{"name":"Side deck","description":"Switches to aircraft faster",
		 "cap_name":"Split shift","cap_description":"A second shot hits another target. It picks aircraft first."}
	],
	"comb":[
		{"name":"Roll up","description":"Refill a part-used strip in a gap",
		 "cap_name":"Both verges","cap_description":"Catch shoulder riders and keep them in line past the strip."},
		{"name":"Gate chain","description":"Signal approaching traffic",
		 "cap_name":"Axle stop","cap_description":"Use the strip on one heavy to stop it pushing the queue forward."}
	],
	"mortar":[
		{"name":"Second pit","description":"Bigger blast, faster repeat shots",
		 "cap_name":"Aftershock","cap_description":"Hit a jam to send a second blast to the back of the queue."},
		{"name":"Listening set","description":"Bypass the Auger drill shield",
		 "cap_name":"Sounding line","cap_description":"Deal 25% more damage to a digging Auger."}
	],
	"winch":[
		{"name":"High line","description":"Hold longer for 1 extra scrap",
		 "cap_name":"Run back","cap_description":"Pull a light vehicle back. Hold it in place if blocked."},
		{"name":"Second drum","description":"Shoot faster with a shorter hold",
		 "cap_name":"Right of way","cap_description":"Hit a Picker to break its hook or tow. The wreck stays on the road."}
	],
	"sight":[
		{"name":"High stool","description":"Shoot through chalk at full speed",
		 "cap_name":"Still hand","cap_description":"Full focus pins a heavy or strips an extra boss plate."},
		{"name":"Low rest","description":"Prefer vehicles lined up in a row",
		 "cap_name":"Through ticket","cap_description":"From hit three, also hit the vehicle in line behind the target."}
	],
	"pitch":[
		{"name":"Twin heads","description":"Wider cone, later first burn",
		 "cap_name":"Backdraught","cap_description":"Sweep side to side. Fire can jump once between touching vehicles in a jam."},
		{"name":"Shutoff","description":"Narrow jet stops before wrecks",
		 "cap_name":"Clean break","cap_description":"Fire closer to wrecks without scorching fresh Bowser loads."}
	],
	"flak":[
		{"name":"Upper pair","description":"Hit a third nearby aircraft",
		 "cap_name":"Second ceiling","cap_description":"A second burst waits for the next aircraft through the same spot."},
		{"name":"Tracking dish","description":"Covers more of the flight path",
		 "cap_name":"Low pass","cap_description":"Hit shoulder riders when no aircraft is in reach."}
	],
	"rack":[
		{"name":"Upper bank","description":"Extra hit after a lull",
		 "cap_name":"Freight order","cap_description":"Save the extra shot for a second heavy in range."},
		{"name":"Call box","description":"Save second hit for boss alerts",
		 "cap_name":"Last notice","cap_description":"Cancel one boss warning per wave, shared by all racks."}
	],
	"watch":[
		{"name":"Two lamps","description":"Marks last longer after a switch",
		 "cap_name":"Cross light","cap_description":"Mark one vehicle on the road and one aircraft at the same time."},
		{"name":"Radio shack","description":"Keep marks after vehicles leave",
		 "cap_name":"Roll call","cap_description":"Hit a marked Picker to free a wreck, even in tow."}
	],
	"standpipe":[
		{"name":"Accumulator","description":"Fire twice after a lull",
		 "cap_name":"Return main","cap_description":"A surge pushes twice on the same stretch."},
		{"name":"Branch valve","description":"Extinguish fires near the hit",
		 "cap_name":"Washdown","cap_description":"Clear dust and cool wrecks. Surge protects a loose wreck from one crush."}
	]
}
