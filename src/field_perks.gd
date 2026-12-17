extends RefCounted
## Regional Line field refits. Each row gives Q then E, with the first
## decision above the last fitting. Installed crew levels remain 1, 2, 3.
const COPY:={
	"bore":[
		["Pierces four cabs in a longer line.","Two rails hit up to two cabs each."],
		["A shaft hits up to five cabs.","Both rails reach three cabs each."]],
	"ball":[
		["Hits harder but shoves less.","Shoves up to 3 cabs at once."],
		["Strips 2 plates from the lead cab.","Shoves 4 cabs. Followers take half damage."]],
	"ferry_hand":[
		["Crosses in under a second.","Trades speed for damage."],
		["First hit after crossing deals double damage.","A second cab on that bank takes half damage."]],
	"repeater":[
		["Fires bursts of 14 shots.","Aims at aircraft 3 times faster."],
		["Switches targets in a jam without losing speed.","Hits a second target, favouring aircraft."]],
	"comb":[
		["Stops Pinch cabs sprinting.","Flags the next cab in line."],
		["Catches shoulder riders and keeps them in lane.","Catches 1 heavy to stop its next shove."]],
	"mortar":[
		["Widens blasts by about 13%.","Bypasses the drill shield."],
		["Hits a jam twice, ending at the back of the queue.","Exposes digging Augers to allied fire for 1.25 s."]],
	"winch":[
		["Holds cabs for 1.4 seconds.","Fires fast with 0.43 s holds."],
		["Pulls light cabs back or pins them if blocked.","Breaks a Picker’s hook or tow on a hit."]],
	"sight":[
		["Fires at full speed in dust.","Seeks 2 cabs lined up in a row."],
		["Shot 3 pins heavies or strips an extra boss plate.","From shot 3, also hits a cab in line behind."]],
	"pitch":[
		["Burns a 50% wider arc.","Stops the flame short of wrecks."],
		["Sweeps the queue and spreads fire to the next cab.","Fires closer to wrecks without burning scrap."]],
	"flak":[
		["Hits up to 3 aircraft at once.","Covers a longer flight path."],
		["Leaves a burst for the next aircraft to fly by.","Fires at shoulder riders when the sky is clear."]],
	"rack":[
		["Fires 3 shots after a lull.","Saves shot 2 for a boss warning."],
		["Saves a third shot for a second heavy.","Cancels one boss warning per wave across all racks."]],
	"watch":[
		["Marks for about 1 second.","Keeps marks for 1.5 seconds."],
		["Marks a cab and an aircraft at once.","Any hit on a marked Picker frees the wreck."]],
	"standpipe":[
		["Fires twice after a lull.","Puts out fires near the hit."],
		["A surge pushes twice along the same stretch.","Clears dust and lets a surge save 1 loose wreck."]],
	"gang":[
		["Brakes trucks after the cut.","Cuts 2 carts or snags 2 cabs."],
		["Stops the truck for 0.7 seconds before braking.","Collects a freed wreck if it’s in reach."]],
	"bell":[
		["Calls last 2.7 seconds.","Seeks jams and slows them 45%."],
		["Calls a second cab close behind the first.","Stops a balloon repair or blocks a heavy shove."]],
	"scale":[
		["Brakes loads for 2.2 seconds.","Pays 3 extra scrap per recovery."],
		["Brakes 1 follower or holds the lift for 2 seconds.","Pays 10 extra and saves a wreck from one crush."]],
	"condenser":[
		["Brakes harder and rinses longer.","Slows cabs behind a jam by 47%."],
		["After 3 rinses, stops a valve or slows nearby cabs.","Rinsed Bowser wrecks pay 6 more when collected."]],
	"block":[
		["Brakes cabs for 2.3 seconds.","Pays 2 scrap or 4 per Pinch cab."],
		["Brakes a second cab close behind the first.","Cuts each load by 1, down to a minimum of 1."]],
	"sorter":[
		["Strips felt faster.","Pays 7 scrap per cab stripped."],
		["Strips 2 cabs in a single pull.","Cuts each load by 1, down to a minimum of 1."]],
	"decant":[
		["Brakes loads for 2 seconds.","Pays 6 scrap per load cut."],
		["Cuts 2 loads in a single stroke.","Also seals one tank on a nearby Bowser."]],
	"capstan":[
		["Brakes cabs for 2.6 seconds.","Pays 7 scrap per cab moored."],
		["Stops a cab for 1.6 seconds before slowing it.","Cuts each load by 1, down to a minimum of 1."]],
	"grit":[
		["Slows cabs for 3 seconds.","Pays 5 scrap per cab slowed."],
		["Slows the queue behind the target.","Clears dust and steam and keeps riders in lane."]],
	"blade":[
		["Cuts up to 5 plates at once.","Drops the blade in 0.34 seconds."],
		["Deals full damage when the last plate comes off.","Hits a nearby cab for half damage on the return."]],
	"nest":[
		["Adds a fourth gunner.","Keeps 3 guns that hit harder."],
		["Adds a fifth gunner and covers aircraft.","Each gun strips a plate on every third shot."]]}

static func describe(job:String,branch:int,cap:bool)->String:
	if not COPY.has(job) or branch not in [0,1]:return ""
	return COPY[job][int(cap)][branch]

# Base figures at the installed rank. A gunner's rate is per gun and
# support tools get no invented hit. Conditional bonuses stay in the hint.
static func figures(s:Dictionary)->String:
	var power:=""
	if s.damage>0:
		if s.has("hands"):power="%d×"%s.hands
		power+="%d hit   "%s.damage
	return "%s%s/s   %s m"%[power,String.num(s.rate,3),String.num(s.range,4)]

# Quote one useful physical result at each step. Read the priced, trained
# offer itself so e.g. Deep anchor changes both cards, not only the left.
static func effect(job:String,s:Dictionary)->String:
	var m:Dictionary=s.get("practice",{})
	var left:bool=s.branch==0
	var right:bool=s.branch==1
	var cap:bool=s.level==3
	var hold:float=m.get("hold",0.)
	match job:
		"repeater":return "%d rounds per burst"%((14 if left else 7)+m.get("burst",0))
		"comb":
			var hold_text:="2.5 s heavy, 1.4 s light" if m.has("weighted") else "1.8 s brake"
			if right and cap:return "1 heavy   ·   "+("2.5 s brake" if m.has("weighted") else hold_text)
			return "%d×  %s"%[s.crossings,hold_text] if m.has("weighted") else "%d passes   ·   %s"%[s.crossings,hold_text]
		"mortar":
			var direct:="   ·   %d direct"%roundi(s.damage*m.primary) if m.has("primary") else ""
			return "%s m blast%s"%[String.num(s.radius,2),direct]
		"winch":
			var seconds:=hold+(1.4 if left else (.43 if right else .7))
			var brake:=roundi(100.*((.56 if left else .42)-m.get("drag",0.)))
			return "%d%% slower for %s s"%[brake,String.num(seconds,2)]
		"sight":
			var focus:Array=m.get("focus",[1.,1.,1.])
			return "Hits   %d → %d → %d"%[roundi(s.damage*focus[0]),roundi(s.damage*1.5*focus[1]),roundi(s.damage*2.*focus[2])]
		"pitch":
			var angle:=roundi(rad_to_deg(2.*(.62 if left else (.235 if right else .41))))
			return "%d° spray   ·   %s s burn"%[angle,String.num(m.get("burn",1.75),2)]
		"flak":return "Up to %d aircraft   ·   2.25 m"%(3 if left else 2)
		"rack":return "Strips %d plates per hit"%m.get("strip",4)
		"watch":
			var seconds:=.97 if left else ((2.5 if cap else 1.5) if right else .58)
			return "+30%%   ·   %s s mark"%String.num(seconds,2)
		"standpipe":return "%s m push   ·   1 s spray"%String.num(m.get("push",.9),3)
		"gang":
			var pin:=(.7 if left and cap else 0.)+(.6 if m.has("brake") else 0.)
			var slow:="71% brake   ·   1.8 s" if left else "35% brake   ·   1.15 s"
			return slow+("   ·   %s s stop"%String.num(pin,1) if pin else "")
		"scale":return "77%% slower for %s s"%String.num(hold+(2.2 if left else 1.16),2)
		"condenser":return "%s s rinse   ·   %s"%[String.num(hold+(3.25 if left else 1.95),2),"1.32 s brake" if left else "0.75 s brake"]
		"sorter":return "2 s mark"+("   ·   1 s brake" if m.has("brake") else "")
		"decant":return "51%% slower for %s s"%String.num(hold+(2. if left else .93),2)
		"capstan":return "79%% slower for %s s"%String.num(hold+(2.6 if left else 1.3),2)
		"grit":return "58%% slower for %s s"%String.num(hold+(3. if left else 1.73),2)
		"blade":return "%d plates   ·   %s s wind-up"%[s.teeth,String.num(s.wind,2)]
		"ball":return "%d cabs   ·   %s m shove"%[s.cabs,String.num(s.force,2)]
		"bore":return "%d × %d cabs"%[s.lines,s.pierce]
		"ferry_hand":return "%s s crossing"%String.num(s.cross,2)
		"nest":return "%d gunners   ·   per gun"%s.hands
	return ""

# Conditional effects describe the scope of the base numbers without
# promising a bonus against every vehicle.
static func conditions(job:String,s:Dictionary)->String:
	var m:Dictionary=s.get("practice",{})
	match job:
		"mortar":return "Full blast over cover." if m.has("open") else "Half radius over cover."
		"watch":
			var bonus:=" +45% on "+("aircraft." if m.mark=="kite" else "queues.") if m.has("mark") else ""
			return "+40% on felt or drays."+bonus
		"standpipe":return "Spray slows up to 2 light followers by 45%."
		"repeater":
			if m.has("cadence"):return "+15% rate against "+("aircraft." if m.cadence=="kite" else "queues.")
		"flak":
			if m.has("lone"):return "+30% rate on lone aircraft, −20% on groups."
			if m.has("secondary"):return "+20% on secondary hits."
		"ferry_hand":
			if m.has("on_landing"):return "+20% on the first hit after crossing."
			if m.has("on_bank"):return "+10% except on the first hit after crossing."
		"comb":
			if m.has("last"):return "Double damage on the last pass."
	if m.has("victim"):
		var group:String={"bike":"Runners","clear":"free traffic","heavy":"heavies","jam":"queues"}[m.victim]
		if m.yes>1.:return "+%d%% against %s."%[roundi(100.*(m.yes-1.)),group]
		return "+%d%% against light traffic."%roundi(100.*(m.no-1.))
	return ""

static func benefit(job:String,s:Dictionary)->String:
	if s.stage<4:return "Choose left or right after III." if s.stage==2 else "Opens both refit choices."
	if s.stage==5:return "One upgrade left on this path."
	if s.stage==4 and s.branch==0:
		if job in ["scale","decant","capstan","grit","winch"]:return "Brakes vehicles for longer."
		if job=="watch":return "Marks last longer."
	if job=="gang" and s.stage==6 and s.branch==0 and s.get("practice",{}).has("brake"):
		return "Stops for 1.3 seconds before braking."
	return describe(job,s.branch,s.stage==6)
