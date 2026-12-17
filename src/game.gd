extends "res://src/combat.gd"
## Convoy simulation. Movement, transactions and combat all share a fixed 60 Hz clock.
const DryFreight=preload("res://src/dry_freight.gd")
var dry_orders:=false
# Session display preferences. Keep them out of saved crew orders.
var tag_mode:=0
var tag_hover:Dictionary={}
const Drawbar=preload("res://src/trial_drawbar.gd")
const TANK_HP:=145
const TANK_DRAW:=8
const CAB_DRAW:=4
# One moving collision body. Only the rear coupling can be attacked. It
# participates in combat scans, never in traffic, dispatch or arrival counts.
var tractor:Dictionary={}
var coupling:Dictionary={}
var drawbar:Drawbar
var intake_rails:={}
const BOGIE_PITCH:=2.724

const Overtime=preload("res://src/overtime.gd")
const Stock=preload("res://src/shift.gd")
const Map = preload("res://src/map.gd")
const FAN_HALF := Fan.HALF
const FAN_RANGE := Fan.RANGE
var final_leaks:=0
const START_SCRAP := 160
const CLEAR_BONUS := 27
const FOREMAN_SCALE := 1.8
const WRECK_BASE := 18
const WRECK_STEP := 6
const WRECK_CAP := 42
const TOWER_SPACING := 2.05
const SWEEP_SECONDS:=3.0
const APPROACH:=5.0
var sweep:=false
const REEL_SECONDS := 2.25
const HOOK_SECONDS := 2.0
const WARNING_SECONDS := 2.0
const DROUGHT_LINE := 19.5
const DROUGHT_PLATES := 36
const DROUGHT_RUSH := 8.0
const SPILL_SECONDS := 6.0
const SPILL_RADIUS := 4.5
const SHOULDER_SPEED := 1.40
const DELAY_LIMIT := 12.0
const HEAVIES := ["hauler", "crawler", "boss"]
# Public aliases keep the original replay fixtures pinned to the Pass.
const CONVOY=Map.Pass.CONVOY
const WAVES=Map.Pass.WAVES
var waves:Array
var convoy:Dictionary
const MODES=["Relief","Standard","Drought"]
var sightings:={}
var challenge:=false
var overtime:=false
var infinite_origin:=0
signal infinite_clear(held:int)
var _ticket:={}
var _ticket_wave:=0
var restriction:=""
var stop:=0
var mode:=1
const Spells=preload("res://src/spells.gd")
var free_spill:=false # Legacy save field, no longer grants a free cast.
var spell_count:=1
var spell_levels:Dictionary={}
var spell_timers:Dictionary={}
var spell_casts:Dictionary={}
var charge:Dictionary={}
var blockade:Dictionary={}
var fan:Dictionary={}
var hook_seconds:=HOOK_SECONDS
const LEAK_NAMES := {
	"bike": "Runner", "buggy": "Buggy", "hauler": "Bowser", "scrapper": "Picker",
	"kite": "Glider", "crawler": "Auger", "boss": "Toll collector","tipper":"Lime tipper"
}
var repairs:=0
const CREW_VAN:=6
const RELIEF_WAVE:=6
var relieved:=false
const REPAIR_WAVE:=5
const REPAIR_PRICES:=[80,125,180]
const RETURN_REPAIR:=240
var pickups := {"rebuilt":0, "saved": 0, "stolen": 0, "crushed": 0, "discarded": 0}
# Includes crane lifts, regional recovery equipment and clear receipts.
# Per-shift state travels with the same retry snapshot as the scrap ledger.
var _assisted_pickups:=0
var last_leak := ""
var sold_best := {}
var phase := "build"
var wave := 1
var scrap := START_SCRAP
var ledger := {"repairs":0, "bounty": 0, "tags": 0, "salvage": 0, "waves": 0, "sales": 0, "spent": 0}
# A return contract changes what one unit represents at the depot.
# Keep the original counter and all existing replay arithmetic.
var reserve_id:="water"
var water := 20
var wrecks: Array[Dictionary] = []
var charged := true
# The Union opens one service tank at dispatch. Leaks and paid releases
# share it, even when several arrivals resolve in the same physics tick.
var drawn_this_wave:=0

func limited()->bool:
	return postings!=null

func wave_limit()->int:
	return [4,6,5][mode] if limited() else starting_water()

func exposure()->int:
	if not limited():return water
	return maxi(0,wave_limit()-(0 if phase=="build" else drawn_this_wave))

func take_at_gate(load:int)->int:
	return mini(water,clampi(load,0,exposure()))

func train_load(tanks:int)->int:
	if not limited():return CAB_DRAW+tanks*TANK_DRAW
	# The cab and each trailer draw from the same finite day tank.
	return [[2,3,4],[2,4,6],[2,3,5]][mode][tanks]

func _debit(amount:int):
	water-=amount
	if limited():drawn_this_wave+=amount

var spill := {}
var remaining: int:
	get:
		var formation: String = dispatch().formation
		return enemies.size() + formation.substr(_cursor).replace(" ", "").length()

var _distances: Array[float] = [0.0]
var _next_id := 1
var _next_tower := 1
var _cursor := 0
var _elapsed := 0.0
var _spawn_in := 0.0


func _init(index:=0, difficulty:=1, kit:=0, custom:Dictionary={},trial:=false,overtime_run:bool=false) -> void:
	challenge=trial
	overtime=overtime_run and not challenge
	stop=index
	mode=difficulty
	fitting=kit
	map=Map.new(index,custom)
	spell_count=1 if map.id in ["deadwater","limekiln"] else (2 if map.id in ["salt","coast"] else 3)
	waves=map.waves
	convoy=map.convoy
	rules = map.rules
	loadout = Stock.defaults(stop)
	if challenge:restriction=map.equipment.get("restriction","")
	if mode==0:
		sweep=restriction!="manual"
		# On roads with a taper, retain the full allowance for the
		# opening lessons. Gradually remove it over the last four waves.
		var start:int=map.equipment.get("relief",53)
		var finish:int=map.equipment.get("relief_end",start)
		for i in waves.size():
			var ramp:=clampf((i+5-waves.size())/4.0,0.0,1.0)
			waves[i].scale*=lerpf(start,finish,ramp)/100.
		hook_seconds=3.
	elif mode==2:
		water=15
		# Local contracts give escorted trains a later protection step.
		# The route plate uses the same one-based start as the simulation.
		if map.equipment.has("late_hp"):
			for i in range(int(map.equipment.late_from)-1,waves.size()):
				waves[i].scale*=map.equipment.late_hp
		for row in waves:
			var at:int=row.formation.find("h")
			if at>=0:
				# A second Bowser follows the first before the trailer can be picked clean.
				map.traffic.reinforce(row, at)
	_distances=map.distances
	rules.setup(self)
	_place(map.start_site, "repeater")

func infinite_held()->int:
	return maxi(0,wave-1-infinite_origin) if overtime else 0

func keep_going()->bool:
	if line_contract not in [0,1] or phase!="won" or wave!=waves.size() or water<=0:return false
	# Carry the actual field into the first extra wave. Completed Campaign
	# or Challenge waves cannot pay out as newly survived Infinite waves.
	line_contract=2
	infinite_origin=wave
	if challenge:rules.lift_contract()
	challenge=false
	restriction=""
	overtime=true
	_between_waves()
	return true

func inspection()->bool:
	if line_contract==2 and wave>waves.size():return (wave-waves.size())%5==0
	return wave==waves.size() or (overtime and wave>waves.size() and wave%5==0)

func dispatch()->Dictionary:
	if wave<=waves.size():return waves[wave-1]
	if not overtime:return {}
	if wave!=_ticket_wave:
		_ticket=Overtime.next_ticket(self,wave-waves.size()) if line_contract==2 else Overtime.make(self,wave)
		_ticket_wave=wave
	return _ticket

func stand_down()->bool:
	if not overtime or phase!="build" or wave<=1 or water<=0:return false
	pickups.discarded+=wrecks.size()
	wrecks.clear()
	phase="won"
	return true

func set_loadout(keys:Array,portable:=false)->bool:
	# The mounted watch at the gate comes with the road. A signed-out
	# Ratchet permits buying additional nests, including after a sale.
	if phase!="build" or wave!=1 or _next_tower!=2 or ledger.spent or ledger.sales or towers.size()!=1:return false
	if not Stock.valid(stop,keys,portable):return false
	loadout=keys.duplicate()
	return true


# The van swaps a purchase permission. A crew with a live post must
# finish its job or sell the post first, including the starter watch.
func can_release(slot:int)->bool:
	if line_contract==3:return false
	if fitting!=CREW_VAN or relieved or phase!="build" or wave<RELIEF_WAVE or water<=0:return false
	if slot<0 or slot>=loadout.size():return false
	for tower in towers:
		if tower.type==loadout[slot]:return false
	return true


func relief_ready()->bool:
	for slot in loadout.size():
		if can_release(slot):return true
	return false


func dispatch_relief(slot:int,key:String,pool:Array)->bool:
	if not can_release(slot) or key in loadout or key not in pool:return false
	# The profile supplies the clearance list, including transfers. Stock
	# independently checks the roster and rejects retired crew keys.
	var next:=loadout.duplicate()
	next[slot]=key
	if not Stock.valid(stop,next,true):return false
	loadout=next
	relieved=true
	return true


# Existing installations keep their original connections when a saved crew
# is read back. New work needs both a sound footing and a supply point.
func site_reason(pos:Vector2,key:String,installed:=false)->String:
	if not _active():return "Shift closed"
	if not pos.is_finite():return "Outside the site"
	var at:=rules.snap(map,pos)
	var blocked:=map.reason(at,installed)
	if blocked:return blocked
	for post in towers:
		var spacing:=TOWER_SPACING
		if post.type=="ferry_hand":spacing+=.46
		if key=="ferry_hand":spacing+=.46
		if at.distance_to(Vector2(post.x,post.z))<spacing-.000001:
			return "Pad occupied" if map.equipment.has("piled") else "Too close to another crew"
	if key=="ferry_hand" and not installed and not is_finite(Siege.alignment(map,at)):return "Needs room for both landings"
	if key in ["blade","ball"] and not installed and comb_site(at,tower_stats(key,1).range).is_empty():return "Needs a low road in reach"
	if key=="comb" and comb_site(at).is_empty():return "Needs a clear road verge"
	if key=="standpipe" and not installed and map.equipment.has("pressure"):
		if map.feed_at(at)==Vector2.INF:return "Too far from a pump or main"
	return ""

func legal_site(pos:Vector2,key:String)->bool:
	return site_reason(pos,key).is_empty()


func _place(pos: Vector2, type: String) -> void:
	var tower := {
		"id": _next_tower, "reel": false, "x": pos.x, "z": pos.y, "type": type,
		"dealt": 0, "kills": 0,
		"braking": 0.0, "marks": 0, "rescues": 0, "salvage": 0,
		"level": 1, "priority": "first" if type=="comb" else "smart", "branch": -1, "angle": PI, "cooldown": 0.0, "focus": 0, "lock": -1
	}
	tower.merge(field_stats(type,1) if line_contract>=0 else tower_stats(type,1))
	tower.idle=0.
	Crews.prepare(self,tower)
	if line_contract==3 and map.equipment.has("ultra_priority") and can_change_priority(tower):
		tower.priority=map.equipment.ultra_priority
		tower.fixed_dial=true
	if type in Siege.BASE:Siege.prepare(self,tower)
	towers.append(tower)
	sightings["t:"+type]=true
	_next_tower += 1


func _active() -> bool:
	return phase == "build" or phase == "wave"


func tower_at(id: int) -> Dictionary:
	for tower in towers:
		if tower.id == id:
			return tower
	return {}


func can_build(pos: Vector2) -> bool:
	return site_reason(pos,"").is_empty()

func _earn(category: String, amount: int) -> void:
	ledger[category] += amount
	scrap += amount


func _spend(amount: int) -> void:
	ledger.spent += amount
	scrap -= amount


func build(pos: Vector2, type: String) -> bool:
	var spec := tower_spec(type)
	if type not in tower_types() or spec.is_empty() or scrap < spec.cost or not legal_site(pos,type):
		return false
	_spend(spec.cost)
	_place(rules.snap(map,pos), type)
	return true


func upgrade(id: int, branch := -1) -> bool:
	var tower := tower_at(id)
	if not _active() or tower.is_empty() or not tower.upgrade_cost or scrap < tower.upgrade_cost:
		return false
	if branch not in [-1,0,1]:return false
	var old_rate:float=tower.rate
	var progress:float=tower.cooldown*old_rate
	var shots:int=tower.shots
	if tower.has("stage"):
		if tower.stage==3 and branch==-1:return false
		if tower.stage>3 and branch not in [-1,tower.branch]:return false
		var side:int=tower.branch if tower.stage>3 else maxi(branch,0)
		var next:=field_stats(tower.type,tower.stage+1,side)
		if not next or next.stage_cost!=tower.upgrade_cost:return false
		_spend(next.stage_cost)
		tower.merge(next,true)
		tower.shots=shots
	else:
		_spend(tower.upgrade_cost)
		if tower.level==1:tower.branch=maxi(branch,0)
		tower.level+=1
		tower.merge(tower_stats(tower.type,tower.level,tower.branch),true)
	if tower.branch>=0:sightings["b:%s:%d"%[tower.type,tower.branch]]=true
	if tower.type=="comb" and tower.strip:
		tower.strip.width=1.35 if tower.level==3 and tower.branch==0 else .75
		if phase=="build":tower.teeth=tower.level+2
		elif tower.has("stage"):tower.idle*=old_rate/tower.rate
	# The strip measures reset time in idle. Each gunner runs a separate
	# reload and recoil clock. Preserve their fractions like the main timer.
	if tower.type=="nest" and tower.rate!=old_rate:
		for hand in tower.get("chairs",[]):
			if hand.fired>0:
				hand.rest*=old_rate/tower.rate
				hand.pulse*=old_rate/tower.rate
	tower.cooldown = progress / tower.rate
	return true


func sell(id: int) -> bool:
	var tower := tower_at(id)
	if not _active() or tower.is_empty():
		return false
	if tower.type=="winch":Crews.release_line(self,tower)
	tower.sold = true
	sold_best = _leading_tower(sold_best, tower)
	_earn("sales", tower.refund)
	_cut_reels(tower.id)
	towers.erase(tower)
	return true


func starting_water()->int:
	return 15 if mode==2 else 20

func repair_limit()->int:
	if line_contract>=0:return 0
	if fitting==CREW_VAN:return 0
	if fitting==5:return 1
	# A seal comes back with the receipt for each completed inspection
	# after the authored ten. The portable repair kit has no depot crew.
	var end:=waves.size() if line_contract==2 else 10
	var spare:=floori(maxi(0,wave-end-1)/5.) if overtime else 0
	return REPAIR_PRICES.size()+spare

func repair_cost()->int:
	if repairs>=repair_limit():return 0
	if fitting==5:return 40
	return REPAIR_PRICES[repairs] if repairs<REPAIR_PRICES.size() else RETURN_REPAIR

func can_repair()->bool:
	return _active() and water>0 and wave>=REPAIR_WAVE and water<starting_water() and repair_cost()>0 and scrap>=repair_cost()

func repair()->bool:
	if not can_repair():return false
	var bill:=repair_cost()
	scrap-=bill
	ledger.repairs+=bill
	repairs+=1
	water+=1
	_signal("repair",{"x":map.DEPOT.x,"z":map.DEPOT.y},bill)
	return true

func start_wave() -> bool:
	if phase != "build":
		return false
	# Road crews clear anything still unclaimed when the new train departs.
	pickups.discarded += wrecks.size()
	for w in wrecks: _signal("discard",w,w.value)
	wrecks.clear()
	phase = "wave"
	drawn_this_wave=0
	_spawn_in = 0
	for tower in towers:
		tower.cooldown = 0.0
		tower.shots = 0
		tower.lock = -1
		tower.focus = 0
		tower.idle = 0.
		tower.erase("plot")
		if tower.type=="nest":tower.erase("chairs")
		if tower.type=="blade":tower.drop=0.
		Crews.prepare(self,tower)
		if tower.type in Siege.BASE:Siege.prepare(self,tower)
	return true


func can_change_priority(t:Dictionary)->bool:
	if t.get("fixed_dial",false):return false
	return not t.is_empty() and not t.get("detector",false) and not (line_contract>=0 and t.type=="winch")

func set_priority(id: int, choice: String) -> bool:
	var t := tower_at(id)
	if not _active() or not can_change_priority(t) or choice not in PRIORITIES:
		return false
	if choice != t.priority:
		t.priority = choice
		t.focus = 0
		t.lock = -1
	return true


func preview_train() -> String:
	if mode!=0 or (not overtime and wave>waves.size()):return ""
	return dispatch().formation.substr(_cursor).strip_edges().get_slice(" ",0)

func spill_radius() -> float:
	return SPILL_RADIUS*(1.5 if fitting==1 else 1.)*(1.12 if Spells.fitted(self,"spill",2) else 1.)

func spill_seconds() -> float:
	var duration:=SPILL_SECONDS*(1.12 if Spells.fitted(self,"spill",4) else 1.)
	if fitting==1:return duration*.5
	return duration*2. if fitting==3 else duration

func spill_cost()->int:
	return spell_cost("spill")

func spell_cost(id:String)->int:
	var price:int=Spells.COSTS[Spells.IDS.find(id)]
	if id=="spill" and fitting==3:price*=2
	return roundi(price*.88) if Spells.fitted(self,id,1) else price

func spell_cooldown(id:String)->float:
	return spell_timers.get(id,0.)

func spell_seconds(id:String)->float:
	if id=="spill":return spill_seconds()
	if id=="charge":return Spells.FUSE
	return Spells.SECONDS[2]*(1.12 if Spells.fitted(self,id,4) else 1.)

func spell_radius(id:String)->float:
	if id=="spill":return spill_radius()
	if id=="charge":return Spells.RADII[1]*(1.12 if Spells.fitted(self,id,2) else 1.)
	return Spells.RADII[2]

func spell_damage()->int:
	return roundi(Spells.DAMAGE*(1.12 if Spells.fitted(self,"charge",4) else 1.))

func spell_reason(id:String)->String:
	var i:=Spells.IDS.find(id)
	if i<0:return "Unknown spell"
	if i>=spell_count:return "Unlocks at stop %d"%Spells.STOPS[i]
	if phase!="wave":return "Available during a wave"
	if spell_cooldown(id)>0.:return "Ready in %d s"%ceili(spell_cooldown(id))
	if id=="spill" and (not charged or restriction=="dry_shift"):return "No Spillway on this shift"
	if scrap<spell_cost(id):return "Need %d more scrap"%(spell_cost(id)-scrap)
	return ""

func spell_ready(id:String)->bool:
	return spell_reason(id).is_empty()

func cast_spell(id:String,point:Vector2)->bool:
	if id=="spill":return use_spill(point)
	if not spell_ready(id) or not map.spill_site(point):return false
	var h:=spill_height(point)
	var at:=Spells.site(self,point,h)
	if not at:return false
	if id=="blockade":
		at.maximum=Spells.STRENGTH*(1.12 if Spells.fitted(self,id,2) else 1.)
		at.strength=at.maximum
		blockade=at
	else:
		at.x=point.x
		at.z=point.y
		charge=at
	Spells.spend(self,id,at)
	return true

func charging_ram()->Dictionary:
	for e in enemies:
		if e.has("toll_line") and e.warning>0:return e
	return {}

# The crew dock and actual release use the same readiness test.
func spill_ready() -> bool:
	return spell_ready("spill")

# A raised road is picked where it is drawn. The lower approach
# remains available on either side of the crossing.
func spill_height(at:Vector2)->float:
	if map.id=="coast" and absf(at.y-.4)<=1.18:
		return preload("res://src/bank_span.gd").height(at.x)
	if map.id=="dock" and absf(at.y-2.15)<=1.18 and at.x<=-2.5:
		return rules.RISE if at.x<-7.5 else rules.RISE*(1.-rules.fraction)
	return 0.

func spill_aim(foot:Vector2)->Vector2:
	if map.id not in ["coast","dock"]:return foot
	var row:=.4 if map.id=="coast" else 2.15
	var h:=spill_height(Vector2(foot.x,row))
	var point:=foot-Map.projected_foot(Vector3.UP*h)
	return point if absf(point.y-row)<=1.18 else foot

func use_spill(point: Vector2, height:float=-1.) -> bool:
	if not spill_ready() or not map.spill_site(point):
		return false
	charged = false
	if height<0.:height=spill_height(point)
	spill={"x":point.x,"z":point.y,"height":height}
	Spells.spend(self,"spill",spill)
	for e in enemies:
		if _wet(e): _wash(e)
	return true


func can_surge(id:int)->bool:
	if phase!="wave" or water<=1 or exposure()<1:return false
	var t:=tower_at(id)
	if not t or t.type!="standpipe" or t.valve>0:return false
	return not Crews.protected_load(self,t).is_empty() or not _target(t).is_empty()

func use_surge(id:int)->bool:
	if not can_surge(id):return false
	var t:=tower_at(id)
	if not Crews.surge(self,t):return false
	_debit(1)
	t.valve=4.
	return true

func spill_level(e:Dictionary)->bool:
	# Follow the ramp rather than painting a pool through the flyover.
	var h:float=e.get("height",0.)
	if map.id=="coast" and (h>.35 or spill.get("height",0.)>.35):
		return absf(e.z-.4)<=1.18 and absf(spill.z-.4)<=1.18 and absf(h-spill_height(_point(e)))<.35 and absf(spill.get("height",0.)-spill_height(_point(spill)))<.35
	return absf(h-spill.get("height",0.))<=.35

func _wet(e: Dictionary) -> bool:
	# Pitch pot also asks about loose wrecks. Those are road objects
	# with a position and deck height, but no vehicle classification.
	if spill.is_empty() or e.get("burrowed",false):return false
	if e.has("type") and airborne(e):return false
	return spill_level(e) and _in_range(e,spill,spill.get("radius",SPILL_RADIUS))


func _wash(e: Dictionary) -> void:
	if e.get("screen",false):e.screen_open=true
	if e.has("burn"):e.burn=0.
	if e.hook >= 0 or e.tow >= 0: _release(e)
	if e.type == "boss":
		# B can interrupt a telegraphed charge. Once the cab has
		# committed, a manually aimed spill cannot undo that same rush.
		if e.has("toll_line") and e.rush>0:return
		if e.warning > 0:
			e.erase("drought_line")
			e.erase("claim")
		e.rush = 0.0
		e.warning = 0.0
		e.rest = maxf(e.rest,3.0)


# Capture the contact point once. Dust stays where the two ends met.
func _bumper_contact(front:Dictionary,rear:Dictionary):
	var point:Vector2=Map.anchor(front)-Vector2.from_angle(front.angle)*front.length*.5
	var nose:Vector2=Map.anchor(rear)+Vector2.from_angle(rear.angle)*rear.length*.5
	var joint:Vector2=point.lerp(nose,.5)
	events.append({"kind":"shunt","x":joint.x,"z":joint.y,"height":front.get("height",0.),
		"angle":front.angle,"front":front.id,"rear":rear.id,"value":0})

func _signal(kind: String, item: Dictionary, value := 0) -> void:
	if kind=="warning":item.warning_seconds=item.warning
	events.append({"kind":kind,"height":item.get("height",0.),"x":item.x,"z":item.z,"value":value})


func _wreck(id: int) -> Dictionary:
	for w in wrecks:
		if w.id == id: return w
	return {}


func _start_hook(e: Dictionary, w: Dictionary) -> void:
	e.hook_seconds=hook_seconds
	if fitting==2:
		for t in towers:
			if t.type=="winch" and t.level==3 and t.branch==0 and _in_range(t,w,t.range):
				e.hook_seconds+=1.5
				break
	e.hook = w.id
	e.hook_time = 0.0
	e.attempted = true
	w.reeling=-1
	w.erase("drag_offset")
	w.wound=0.
	w.owner = e.id
	_signal("hook",w,w.value)


func _release(e: Dictionary) -> void:
	var w := _wreck(maxi(e.hook,e.tow))
	if w:
		w.owner = -1
		w.hooked = false
		w.weave = 0.0
		_position(w)
		_signal("drop",w,w.value)
	e.hook = -1
	e.tow = -1
	e.hook_time = 0.0


func reel_seconds() -> float:
	return 1.0 if fitting==4 else REEL_SECONDS

func toggle_reel(id:int) -> bool:
	if line_contract>=0 or restriction=="manual":return false
	var tower:=tower_at(id)
	if not _active() or not tower or tower.type!="winch":return false
	tower.reel=not tower.reel
	if not tower.reel:_cut_reels(id)
	return true

func _cut_reels(id:int):
	for w in wrecks:
		if w.get("reeling",-1)==id:
			w.reeling=-1
			w.erase("drag_offset")
			w.wound=0.

func _reel():
	# Newest eligible wreck gets one line. Cables never stack or displace
	# a Picker, and a new operator must wind from scratch.
	var busy:={}
	for i in range(wrecks.size()-1,-1,-1):
		var w:=wrecks[i]
		if w.owner >= 0 or w.hooked: continue
		if not rules.can_collect(self, w):
			w.reeling = -1
			w.erase("drag_offset")
			w.wound = 0.0
			continue
		var operator:Dictionary={}
		for t in towers:
			if not t.get("reel",false) or busy.has(t.id):continue
			if t.latch>=0 and not (t.branch==1 and t.level==3):continue
			if _in_range(t,w,t.range) and map.line_clear(Vector2(t.x,t.z),Vector2(w.x,w.z)):
				operator=t
				break
		if not operator:
			w.reeling=-1
			w.erase("drag_offset")
			w.wound=0.
			continue
		busy[operator.id]=true
		operator.winding=true
		if w.get("reeling",-1)!=operator.id:
			w.reeling=operator.id
			w.wound=0.
		w.wound+=TICK
		# Pull across the verge only after taking up slack. The drag is
		# shorter than half a lane. Clicks and the rolling hull move together.
		var pull:=smoothstep(.46,1.,w.wound/reel_seconds())
		var arm:=Vector2(operator.x-w.x,operator.z-w.z)
		w.drag_offset=arm.limit_length(minf(.613,maxf(0.,arm.length()-1.68)))*pull
		if w.wound+.000001>=reel_seconds():
			_collect(w.id,operator)

# The crew never wins a contested pickup. A local reel goes first.
func toggle_sweep() -> bool:
	if line_contract>=0 or restriction=="manual":return false
	if not _active():return false
	sweep=not sweep
	for w in wrecks:w.erase("safe_time")
	return true

# Same approach test for the sweep and the pointer. A crossing can put a
# vehicle on the other arm much closer than its route distance suggests.
func load_approach(e:Dictionary, w:Dictionary) -> float:
	if (e.type!="scrapper" and e.type not in HEAVIES and not (e.get("claims_load",false) and not e.attempted)) or e.get("afloat",false):return INF
	var at := map.traffic.wreck_distance(e,w)
	if e.distance<at and e.distance>=at-APPROACH and not e.get("burrowed",false) and _shares_road(e,w):
		return at-e.distance
	return INF

func contested(w:Dictionary)->bool:
	if w.owner>=0 or w.hooked or not rules.can_collect(self,w):return true
	if rules.crew_hold(self,w):return true
	for e in enemies:
		if load_approach(e,w)<INF:return true
	return false

# Only unsecured loads left between waves qualify. The individual pickups
# still own the price, receipt and checkpoint state. No reel or crane bonus.
func yard_ready() -> bool:
	if line_contract>=0 or phase!="build" or restriction=="manual" or not water or enemies or not wrecks:return false
	for w in wrecks:
		if w.owner>=0 or w.hooked or not rules.can_collect(self,w):return false
	return true

func clear_yard() -> int:
	if not yard_ready():return 0
	var before:int=ledger.salvage
	for w in wrecks.duplicate():
		collect(w.id)
	return ledger.salvage-before

func _sweep():
	for w in wrecks.duplicate():
		if w.get("reeling",-1)>=0 or contested(w):
			w.erase("safe_time")
			continue
		w.safe_time=w.get("safe_time",0.)+TICK
		if w.safe_time+.000001>=SWEEP_SECONDS and collect(w.id):
			events.back().sweep=true

func hand_salvage()->int:
	return pickups.saved-_assisted_pickups

func collect(id:int,by_hand:=true)->bool:
	if not _collect(id,{}):return false
	if line_contract>=0 and not by_hand:_assisted_pickups+=1
	return true


func _collect(id: int, reel: Dictionary) -> bool:
	if line_contract>=0 and (phase!="wave" or reel.get("type","")=="winch"):return false
	if not _active(): return false
	var wreck := _wreck(id)
	if not wreck or wreck.hooked or not rules.can_collect(self, wreck): return false
	if wreck.owner != -1:
		for e in enemies:
			if e.id == wreck.owner:
				_release(e)
				break
	wrecks.erase(wreck)
	rules.collect(self, wreck)
	if postings:postings.collect(self,wreck)
	pickups.saved += 1
	# A manual pickup may interrupt a winding line for the full price.
	# Price only a completed automatic pull, after local collection rules.
	var paid: int = mini(wreck.value, WRECK_BASE) if reel and fitting==4 else wreck.value
	_earn("salvage",paid)
	_signal("salvage",wreck,paid)
	if reel:
		if line_contract>=0:_assisted_pickups+=1
		_credit_salvage(reel,paid)
		events.back().reel=reel.id
	return true


func _position(enemy: Dictionary) -> void:
	if enemy.get("type","")=="kite":
		var d:float=enemy.distance/map.glide_ratio(wave)
		var distances:=map.ridge_distances if wave>=map.high_from else map.sky_distances
		var path:=map.ridge if wave>=map.high_from else map.sky
		var i:=clampi(distances.bsearch(d)-1,0,path.size()-2)
		# Cruise above the highest gantry and bridge. Arc length remains
		# the ground projection so no camera change alters a leak time.
		var from_strip:=minf(d,distances.back()-d)
		var ascent:=smoothstep(0.,3.71,maxf(0.,from_strip))
		var apron:float=map.airfield.get("high",.06) if d<distances.back()*.5 else .06
		enemy.flight=ascent
		# The elevated catch deck is a presentation offset. Keep the combat
		# altitude unchanged for splash, visibility and replay compatibility.
		enemy.deck_rise=(1.-ascent)*map.airfield.get("landing_rise",0.) if d>distances.back()*.5 else 0.
		enemy.height=lerpf(apron,2.55,ascent)
		var p:=path[i].lerp(path[i+1],inverse_lerp(distances[i],distances[i+1],d))
		enemy.x=p.x
		enemy.z=p.y
		enemy.angle=path[i].angle_to_point(path[i+1])
		return
	var grade: int = enemy.get("grade", 0)
	var lengths := map.lengths(grade)
	# Recovery can move a load onto an earlier span, including
	# the first arm of a two-visit junction. Never extrapolate a
	# later tangent back through the inside of a bend.
	if enemy.segment>=lengths.size()-1 or enemy.distance<lengths[enemy.segment]:
		enemy.segment=clampi(lengths.bsearch(enemy.distance)-1,0,lengths.size()-2)
	while enemy.segment+1<lengths.size()-1 and lengths[enemy.segment+1] < enemy.distance:
		enemy.segment += 1
	var road := map.route(grade)
	var i: int = enemy.segment
	var t: float = (enemy.distance - lengths[i]) / (lengths[i + 1] - lengths[i])
	var point: Vector2 = road[i].lerp(road[i + 1], t)
	var bearing := map.traffic.heading(map, enemy, road, lengths)
	if enemy.get("weave", 0.0) != 0.0:
		point += map.traffic.tangent(enemy, road, bearing).orthogonal() * enemy.weave
	enemy.x = point.x
	enemy.z = point.y
	enemy.angle = bearing
	enemy.height = rules.elevation(map,enemy.distance)
	if enemy.get("machine","")=="mainhead":_intake(enemy)
	if enemy.get("windborne",false):
		# Same steady crosswind on both rows, independent of render time.
		# The wind track stays on the mill side of the northern bluffs.
		# A long line reaches the court across the low drying blinds.
		var drift:float=.39+.206*sin(enemy.distance*.49)
		var lee:float=enemy.get("lee",enemy.z)
		# Hold the basket downwind and behind the Bowser so the envelope
		# leaves the cab and the descending fitter visible against the road.
		enemy.x-=2.09*smoothstep(0.,3.,lee-enemy.z)
		enemy.z+=drift+maxf(0.,lee-enemy.z)
		enemy.flight=.436
		enemy.height=3.16+.104*sin(enemy.distance*.683)
		enemy.angle=-.176


# Use the same four hinge stations for combat and rendering. Keep the
# dispatch centre for traffic and gate tests. The target moves along the
# consist as the reservoir and pump break free, then onto the intake.
func _sever(e:Dictionary)->void:
	e.length-=BOGIE_PITCH
	e.distance+=BOGIE_PITCH*.5
	_position(e)

func _intake(e:Dictionary):
	var grade:int=e.grade
	if not intake_rails.has(grade):
		intake_rails[grade]=Drawbar.new(map.route(grade),Drawbar.BOUNDS,Drawbar.LENGTH,map.lengths(grade)[0])
	var trace:Drawbar=intake_rails[grade]
	var count:int=3-e.stage
	var front:float=e.distance+count*BOGIE_PITCH*.5
	var pin:=trace._sample(front)
	if not e.has("pins"):e.pins=PackedVector2Array([pin,pin,pin,pin])
	e.pins[0]=pin
	for n in count:
		front=trace._preceding(pin,front,BOGIE_PITCH)
		pin=trace._sample(front)
		e.pins[n+1]=pin
	var eye:Vector2=e.pins[count-1] if count>1 else e.pins[0].lerp(e.pins[1],.5)
	e.x=eye.x
	e.z=eye.y

# Dispatch lengths also govern gate and tow timings. Include the actual
# bumper/rack envelope at Play when it projects past the nominal body.
const PLAY_LENGTH:={"bike":1.25,"buggy":1.65,"hauler":2.01,"tipper":2.16,"breaker":1.65,
	"flatbed":2.18,"chief":1.81,"raft":1.7,"pinch":1.51,"dray":1.78,"carrier":2.51,
	"flush":1.97,"sled":1.38,"boiler":2.6,"boss":2.62}
static func _span(e:Dictionary)->float:
	return maxf(e.length,PLAY_LENGTH.get(e.get("type",""),0.))

static func _gap(a: Dictionary, b: Dictionary) -> float:
	if b.has("tail"):return _span(a)*.5+.19+b.distance-b.tail
	var clearance:=.185
	if a.get("type")=="bike" and b.get("type")=="bike":
		# An inside shoulder describes a shorter arc than the centreline.
		# Reserve space before the first rider pulls out.
		# Keep this space even on the straight. A bend must never grow
		# a vehicle’s minimum footprint inside an existing queue.
		clearance=.63
	return (_span(a) + _span(b)) * .5 + clearance


func _spawn() -> void:
	if overtime and wave>waves.size() and enemies.size()>=Overtime.LIMIT:return
	var config: Dictionary = dispatch()
	var formation: String = config.formation
	if _cursor == formation.length():
		return
	_spawn_in -= TICK
	if _spawn_in > 0:
		return
	var unit: Dictionary = convoy[formation[_cursor]]
	var grade := map.traffic.grade(config, _cursor)
	var origin:float=map.lengths(grade)[0]
	# A trailer may still be across the entry after its cab has passed
	# the short backward scan. A separate approach remains open.
	if tractor and tractor.grade==grade and not airborne(unit) and tractor.tail-origin<maxf(1.25,unit.length*.5+.12):return
	# An articulated consist needs a longer entry apron. Keep the normal
	# approach for shorter trains and their independently timed queues.
	var entrance:float=map.equipment.get("entry_scan",5.)
	# The newest arrival may have overtaken a larger, slower unit at the gate.
	for i in range(enemies.size()-1,-1,-1):
		var rear := enemies[i]
		if rear.distance-origin > entrance: break
		if rear.grade!=grade:continue
		if airborne(unit) != airborne(rear): continue
		if unit.type=="kite" and rear.distance<_gap(rear,unit)*map.glide_ratio(wave): return
		if rear.distance-origin < map.traffic.entry_gap(self, unit, rear): return
	var hp := maxi(1,roundi(unit.hp * config.scale))
	# The halfway convoy has one reinforced lead vehicle. Keep the
	# original load, behaviour and gate cost. Only the first matching
	# vehicle gets the extra hull, including when the wave is retried.
	var foreman:=config.has("foreman") and _cursor==formation.find(config.foreman)
	if foreman:hp=roundi(hp*FOREMAN_SCALE)
	var arrived:=_make_enemy(unit,hp,grade)
	if foreman:
		arrived.foreman=true
		arrived.armor+=int(config.get("foreman_plates",0))
	if (arrived.type=="hauler" and config.get("tank_jacket",false)) or (arrived.type=="bike" and config.get("outriders",false)):
		arrived.screen=true
	if config.has("bounty_cut") and arrived.reward>1:
		arrived.reward=maxi(1,arrived.reward-config.bounty_cut)
	_cursor += 1
	_spawn_in = config.spacing
	if config.get("paired",false) and (_cursor==1 or formation[_cursor-2]==" "):
		_spawn_in=0.
	if _cursor < formation.length() and formation[_cursor] == " ":
		_cursor += 1
		_spawn_in += config.gap


func _make_enemy(unit: Dictionary,hp:int,grade:=0) -> Dictionary:
	var enemy := unit.duplicate()
	enemy.merge({
		"id": _next_id, "hp": hp, "max_hp": hp, "segment": 0, "grade": grade, "distance": map.lengths(grade)[0],
		"slow": 0.0, "drag": 1.0, "slows": {}, "marked": 0,
		"burrowed": false, "age": 0.0, "exposed":0.0,
		"jammed":false, "was_jammed":false, "weave":0.0, "hook":-1, "hook_time":0.0, "tow":-1,
		"chute":0.0,"chute_used":false,"attempted":false, "armor":0, "warning":0.0, "rush":0.0, "rest":0.0,
		"velocity":unit.speed,"delay":0.0,"pushing":false,"horn":0.0
	}, true)
	if enemy.get("machine","")=="mainhead":
		enemy.stage=0
		enemy.armor=unit.get("armor",3)
	if mode == 2 and enemy.type == "boss":
		# Approaches may start at different distances from the junction.
		enemy.drought_line = enemy.distance + map.equipment.get("drought_line", DROUGHT_LINE)
	_next_id += 1
	_position(enemy)
	enemies.append(enemy)
	if enemy.get("trial","")=="train":
		drawbar=Drawbar.new(map.route(grade),Drawbar.BOUNDS,Drawbar.LENGTH,map.lengths(grade)[0])
		enemy.erase("drought_line")
		enemy.doors_spent=true
		tractor=enemy
		enemy.tanks=2
		enemy.damage=train_load(enemy.tanks)
		var scale:float=dispatch().scale
		if roundi(scale*unit.hp)!=hp:scale=float(hp)/unit.hp
		enemy.tank_max=maxi(1,roundi(TANK_HP*scale))
		_next_tank()
	sightings["v:"+enemy.get("machine",enemy.type)]=true
	map.traffic.spawned(self)
	return enemy


static func _ahead(a:Dictionary,b:Dictionary) -> bool:
	return a.distance>b.distance or (a.distance==b.distance and a.id<b.id)

func _shares_road(e:Dictionary,w:Dictionary) -> bool:
	return map.traffic.shares_road(map, e, w)

func _boss(e: Dictionary) -> void:
	if e.has("tanks"):return
	# Never spend the telegraph off screen, even behind a gate queue.
	if absf(e.x) > -VISIBLE_FROM: return
	# Replace only the first Drought windup. Water still covering the
	# approach counts, but a wash that dried up earlier cannot cancel it.
	if e.has("drought_line") and not e.warning:
		if e.distance < e.drought_line: return
		e.rest = 0.0
		if e.has("toll_line"):e.presented=true
		e.warning = e.get("ram_seconds",WARNING_SECONDS)
		_signal("warning", e)
		return
	# Drought already has a compulsory first charge. Do not start another
	# if the player has just spent their one release to cancel it.
	if mode!=2 and e.has("toll_line") and not e.get("presented",false) and e.distance>=e.toll_line:
		e.presented=true
		if not _wet(e):
			e.rush=0.
			e.rest=0.
			e.warning=e.get("ram_seconds",3.5)
			_signal("warning",e)
			return
	if e.rest > 0:
		e.rest = maxf(0.0,e.rest-TICK)
	elif e.warning > 0:
		e.warning -= TICK
		if e.warning < 0.000001:
			e.warning = 0.0
			var local:bool=not e.has("drought_line") and rules.resolve(self,e)
			if e.erase("drought_line"):
				e.armor += DROUGHT_PLATES
				e.rush = DROUGHT_RUSH
			elif local:
				e.rest=6.
			else:
				e.rush = 3.0
			_signal("rush",e)
	elif e.rush > 0:
		e.rush = maxf(0.0,e.rush-TICK)
		if not e.rush: e.rest = 8.0
	elif e.has("machine"):
		if rules.windup(self,e):
			e.warning=2.5
			_signal("warning",e)
	else:
		for w in wrecks:
			var at := map.traffic.wreck_distance(e,w)
			if _shares_road(e,w) and w.owner == -1 and at > e.distance and at <= e.distance+7.0:
				e.warning = e.get("ram_seconds",WARNING_SECONDS)
				break
		if not e.warning:
			for lead in enemies:
				if _shares_road(e,lead) and lead.jammed and lead.distance > e.distance and lead.distance <= e.distance+7.0:
					e.warning = e.get("ram_seconds",WARNING_SECONDS)
					break
		if e.warning: _signal("warning",e)


func _drive(e: Dictionary) -> float:
	e.erase("brake_owner")
	if e.get("working",false):return 0.
	if airborne(e): return e.speed
	if e.type=="crawler":
		Drill.start(self,e)
		if e.burrowed:return Drill.RUN/Drill.SECONDS
	var wet := _wet(e)
	if wet: _wash(e)
	if e.type == "boss":
		if not e.warning:e.erase("call_spent")
		_boss(e)
		if e.has("claim") or e.get("fold_time",0.)>0:
			e.fold_time=maxf(0.,e.get("fold_time",0.)-TICK)
			return 0.
	if e.hook != -1:
		e.hook_time += TICK
		if e.hook_time + 0.000001 < e.get("hook_seconds",hook_seconds): return 0.0
		var load := _wreck(e.hook)
		load.hooked = true
		e.tow = e.hook
		e.hook = -1
		_signal("tow",e,load.value)
	if e.get("presented",false) and e.warning>0. and e.distance<e.toll_line+1.:return 0.
	if e.rush > 0: return 5.8
	# Control effects have a finite budget per chassis. Queue spacing remains
	# physical, but an exhausted front vehicle cannot be slowed again.
	var pace:float=e.water_speed if e.get("afloat",false) else e.speed
	if wave>=map.shoulder_run and e.type=="bike" and absf(e.weave)>.6 and e.distance>=e.get("lane_lock",-INF) and rules.shoulder_clear(self, e): pace*=SHOULDER_SPEED
	if e.delay >= DELAY_LIMIT and e.type != "scrapper":
		return pace
	var factor:float = 0.30 if wet else 1.0
	if e.warning > 0: factor = minf(factor,0.2)
	if e.tow >= 0: factor = minf(factor,0.45)
	for w in wrecks:
		if e.get("afloat",false) or w.hooked or not _shares_road(e,w): continue
		var gap:float = map.traffic.wreck_distance(e,w)-e.distance
		if gap > 0 and gap <= 1.7 and e.type == "scrapper" and not wet and not e.attempted and w.owner == -1:
			_start_hook(e,w)
			return 0.0
		if absf(gap) <= 2.1 and e.delay<DELAY_LIMIT and e.type != "bike" and e.type not in HEAVIES:
			factor = minf(0.48,factor)
	if e.delay >= DELAY_LIMIT:
		return 2.2 if e.tow >= 0 else e.speed
	# Store the pace without tower interference, including the Buggy's
	# own brake sail. Queue constraints are only known after shunting.
	var free_factor := minf(factor, 0.55) if e.chute > 0 else factor
	if e.drag < free_factor and e.has("brakes") and e.brakes.get(e.drag):
		e.brake_owner = e.brakes[e.drag]
		e.brake_pace = pace
		e.free_speed = pace * free_factor
	return pace * minf(factor, e.drag)


static func crossing_gain(value:int)->int:
	return mini(WRECK_CAP-value,WRECK_STEP if value<WRECK_BASE+2*WRECK_STEP else 3)

func _cross(e: Dictionary, next: float) -> void:
	# A crossing, never mere proximity, changes the payout. A hook reserves
	# its wreck and a second Picker cannot claim it until released.
	for i in range(wrecks.size()-1,-1,-1):
		var w := wrecks[i]
		var at := map.traffic.wreck_distance(e,w)
		if e.burrowed or not _shares_road(e,w) or w.owner != -1 or e.distance >= at or next < at: continue
		if e.type in HEAVIES:
			if w.erase("protected"):continue
			wrecks.remove_at(i)
			pickups.crushed += 1
			_signal("crush",w,w.value)
			if e.type=="boss" and not e.has("machine") and not e.get("doors_spent",false):
				e.armor+=4
				e.doors_spent=true
		elif w.get("gross",w.value)<WRECK_CAP and not w.passed.has(e.id):
			w.passed[e.id] = true
			var old:int=w.value
			var gross:int=w.get("gross",old)
			gross+=crossing_gain(gross)
			if w.get("scorched",false):
				w.gross=gross
				w.value=scorched_price(gross)
			else:w.value=gross
			var gain:int=w.value-old
			_signal("strip",w,w.value)
			events.back().gain=gain


func _jam(e: Dictionary) -> void:
	if not e.was_jammed and not e.jammed and e.horn <= 0 and absf(e.x) <= -VISIBLE_FROM:
		_signal("jam",e)
		e.horn = 2.5
	# A striped tailboard rises on first contact. Momentum from a
	# heavy can still push the Buggy, and immunity suppresses braking.
	if wave>=3 and e.type=="buggy" and not e.chute_used and e.delay<DELAY_LIMIT and absf(e.x)<=-VISIBLE_FROM:
		e.chute=1.5
		e.chute_used=true
		_slow(e,.55,1.5)
	e.jammed = true


func _move() -> void:
	rules.step(self)
	if freight:freight.step(self)
	# Plan engine speeds first. Resolve the force from a following heavy
	# upstream through touching vehicles, then enforce spacing front to back.
	for e in enemies:
		e.age += TICK
		if e.get("spot",0.)>0.:e.spot=maxf(0.,e.spot-TICK)
		if e.get("roll_call",0.)>0.:e.roll_call=maxf(0.,e.roll_call-TICK)
		e.velocity = _drive(e)
		if e.slow > 0: _decay_slows(e)
		if e.chute>0: e.chute=maxf(0.,e.chute-TICK)
		if e.get("drill_echo",0.)>0.:e.drill_echo=maxf(0.,e.drill_echo-TICK)
		if e.exposed > 0: e.exposed = maxf(0,e.exposed-TICK)
		if e.horn > 0: e.horn = maxf(0,e.horn-TICK)
	if dry_orders:DryFreight.tick(self)
	map.traffic.advance(self)
	rules.after_move(self)
	if freight:freight.after_move(self)
	preload("res://src/queue_pose.gd").step(self)
	for t in towers:
		match t.type:
			"comb":Crews.strip(self,t)
			"winch":Crews.line(self,t)
			"standpipe":t.valve=maxf(0.,t.valve-TICK)
	_departures()


func _advance_vehicle(e:Dictionary,next:float):
	e.prior=e.distance
	if blockade:next=Spells.arrest(self,e,next)
	rules.before_advance(self, e, next)
	if not airborne(e):
		# Strip contact is resolved after movement. An Auger can surface
		# this tick but still cross the teeth below the road.
		if e.type=="crawler":e.dug_step=e.burrowed
		if e.burrowed:next=minf(next,e.dig_end)
		if wrecks and not e.get("afloat",false): _cross(e,next)
		e.delay = minf(DELAY_LIMIT,e.delay+maxf(0.0,TICK-(next-e.distance)/e.speed))
	e.distance = next
	if next < _distances.back():
		_position(e)
		if e.burrowed:
			Drill.advance(e,TICK)
			if not e.burrowed:_signal("drill_out",e)
		if e.tow >= 0:
			var w := _wreck(e.tow)
			# Reel the wreck past one side of the Picker and keep its badge
			# behind the truck even when towing starts at the entrance.
			var origin := map.lengths(e.grade)[0]
			var trailing := maxf(origin,next - map.traffic.TRAILER)
			w.distance = move_toward(w.distance,trailing,TICK*4.0)
			w.weave = maxf(0.0,1.0-absf(w.distance-next)/1.72)*0.9
			map.traffic.align_tow(e, w)
			var path := map.lengths(w.get("grade", 0))
			w.segment = maxi(0,path.bsearch(w.distance)-1)
			_position(w)

	if e.has("tanks"):_align_train()

func _departures():
	if tractor and tractor.distance>=_distances.back():
		if coupling:coupling.departed=true
		coupling={}
		tractor={}
	while enemies and enemies.front().distance >= _distances.back():
		var escaped:Dictionary = enemies.pop_front()
		escaped.departed=true
		var stolen:=0
		if escaped.tow >= 0:
			var w := _wreck(escaped.tow)
			wrecks.erase(w)
			pickups.stolen += 1
			stolen=w.value
			_signal("theft",w,w.value)
		if not overtime and wave == waves.size():
			final_leaks += 1
		rules.leak(self, escaped)
		rules.remove(self, escaped)
		# Escape still counts for objectives. A closed valve cannot create
		# another loss receipt, steal the last leak credit or sound a siren.
		var debit:=take_at_gate(escaped.damage)
		var end:Vector2=map.route(escaped.grade).back()
		if limited() and debit==0:
			_signal("cutoff",{"x":end.x,"z":end.y},0)
			events.back().type=escaped.type
			events.back().forfeit=stolen
			continue
		last_leak = escaped.get("name", LEAK_NAMES.get(escaped.type, escaped.type))
		var before:=water
		_debit(debit)
		_signal("leak",{"x":end.x,"z":end.y},escaped.damage)
		events.back().type = escaped.type
		# Keep nominal damage for the replay. The gate receipt shows
		# the actual debit, even for several arrivals in the same tick.
		events.back().lost=before-water
		events.back().unit=last_leak
		events.back().forfeit=stolen


func _kill(enemy: Dictionary) -> void:
	if enemy.has("tank"):
		if coupling and coupling.id==enemy.id:_drop_tank()
		return
	if enemy.has("tanks"):
		while coupling:_drop_tank()
		tractor={}
	if enemy.hook >= 0 or enemy.tow >= 0: _release(enemy)
	enemies.erase(enemy)
	_earn("bounty",enemy.reward)
	_earn("tags",enemy.marked)
	for source in enemy.get("markers", []):
		source.marks = source.get("marks", 0) + 1
		_update_sold(source)
	var visible:=Map.anchor(enemy)
	events.append({"kind":"kill","leave_wreck":enemy.type=="hauler","tag_bonus":enemy.marked,"flying":airborne(enemy),"flight":enemy.get("flight",1.),
		"x":visible.x,"z":visible.y,"height":enemy.get("height",0.)+enemy.get("deck_rise",0.),"value":enemy.reward+enemy.marked})
	var wreck := {}
	if enemy.type == "hauler":
		var payout:=WRECK_BASE
		wreck = {"id":enemy.id,"x":enemy.x,"z":enemy.z,"height":enemy.get("height",0.),"distance":enemy.distance,
			"segment":enemy.segment,"grade":enemy.grade,"angle":enemy.angle,"value":payout,"owner":-1,"hooked":false,"passed":{}}
		wrecks.append(wreck)
	rules.kill(self, enemy, wreck)
	if postings:postings.kill(self,enemy,wreck)
	rules.remove(self, enemy)


func _align_train():
	tractor.tail=drawbar.tail(tractor.distance,tractor.tanks)
	if coupling:
		coupling.distance=drawbar.train_axles(tractor.distance)[tractor.tanks]
		coupling.jammed=tractor.jammed
		_position(coupling)
		tractor.tank_hp=coupling.hp

func _next_tank():
	coupling={}
	if tractor.tanks:
		# Fresh combat state for a new tank. No cab fire, locks or marks
		# may carry over to it, and its own impacts never pay a kill bounty.
		coupling={"type":"boss","id":_next_id,"tank":tractor.tanks,"hp":tractor.tank_max,
			"max_hp":tractor.tank_max,"length":2.15,"speed":tractor.speed,"grade":tractor.grade,"segment":0,
			"hook":-1,"tow":-1,"warning":0.,"armor":0,"marked":0,"delay":0.,"drag":1.,"slow":0.,
			"slows":{},"burrowed":false,"weave":0.,"damage":0,"reward":0}
		_next_id+=1
	else:tractor.tank_hp=0
	_align_train()

func _drop_tank():
	var part:=coupling
	part.hp=0
	enemies.erase(part)
	var w:={"id":part.id,"trial":"train","release_station":tractor.distance,"tank":part.tank,"x":part.x,"z":part.z,
		"distance":part.distance,"height":part.height,"segment":part.segment,"grade":tractor.grade,"angle":part.angle,
		"value":WRECK_BASE,"owner":-1,"hooked":false,"passed":{}}
	wrecks.append(w)
	_signal("drop",w,w.value)
	tractor.tanks-=1
	tractor.damage=maxi(1,tractor.damage-train_load(tractor.tanks+1)+train_load(tractor.tanks))
	_next_tank()

func _specialty(t:Dictionary,e:Dictionary)->int:
	if e.has("tank") and t.priority!="strongest" and t.type not in ["sight","rack"]:
		return 1
	return super._specialty(t,e)

# Insert the single vulnerable coupling at its actual axle distance for
# the duration of a combat query. Keep the persistent queue cab-only.
func _expose():
	var i:=enemies.size()
	while i and enemies[i-1].distance<coupling.distance:i-=1
	enemies.insert(i,coupling)

func _stow():
	if coupling:
		tractor.tank_hp=coupling.hp
		enemies.erase(coupling)

func _shoot(t:Dictionary)->void:
	if not coupling or (t.cooldown>TICK and t.type not in ["rack","sight","nest","blade","ball","ferry_hand","bore"]):
		super._shoot(t)
		return
	_expose()
	super._shoot(t)
	_stow()

func _effects_step():
	if not coupling or (not pending and not _burning):
		super._effects_step()
		return
	_expose()
	super._effects_step()
	_stow()

# Settle only loose loads. Driver deaths and escapes have already released
# or removed their cargo. A stale owner is never permission to sell it.
func _bank_clear():
	if water>0 and enemies.is_empty():
		for w in wrecks.duplicate():
			if w.owner<0 and not w.hooked and collect(w.id,false):
				events.back().banked=true
	pickups.discarded+=wrecks.size()
	wrecks.clear()

func _finish_wave() -> void:
	if line_contract>=0:
		_bank_clear()
	elif not water or (not overtime and wave == waves.size()):
		pickups.discarded += wrecks.size()
		wrecks.clear()
	else:
		# Release any orphaned link in one bounded pass. No payout
		# callbacks and no dependence on an array shrinking.
		for w in wrecks:
			w.reeling=-1
			w.erase("drag_offset")
			w.wound=0.
			w.owner=-1
			w.hooked=false
	spill.clear()
	charge.clear()
	blockade.clear()
	spell_timers.clear()
	_clear_effects()
	rules.finish_wave(self)
	_elapsed = 0.0
	if not water:
		phase = "lost"
	elif not overtime and wave == waves.size():
		phase = "lost" if restriction=="manual" and hand_salvage()<map.equipment.quota else "won"
	else:
		_between_waves()
		if line_contract==2:infinite_clear.emit(infinite_held())

func clear_bonus(number:int)->int:
	if number<1 or number>waves.size():return CLEAR_BONUS
	return waves[number-1].get("clear_bonus",CLEAR_BONUS)

func _between_waves():
	phase = "build"
	charged = restriction!="dry_shift"
	wave += 1
	_cursor = 0
	_earn("waves",clear_bonus(wave-1))


func step(dt: float) -> void:
	if phase != "wave" or not is_finite(dt) or dt <= 0: return
	_elapsed += dt
	while _elapsed+0.00000001 >= TICK and phase == "wave":
		_elapsed -= TICK
		_spawn()
		_move()
		if spell_timers:Spells.step(self)
		if spill:
			spill.time -= TICK
			if spill.time <= 0.000001: spill.clear()
		if not water:
			_finish_wave()
			break
		_effects_step()
		for tower in towers: _shoot(tower)
		if wrecks and line_contract<0:
			_reel()
			if sweep and wrecks:_sweep()
		if enemies.is_empty() and _cursor == dispatch().formation.length():
			_finish_wave()


func _credit_braking(e: Dictionary, leader: Dictionary) -> void:
	# Compare travel in this tick with and without the strongest active
	# tower slow. A jam, spill or shunt may leave that difference at zero.
	var room: float = _distances.back() - e.distance
	if leader:
		room = minf(room, leader.distance - _gap(e, leader) - e.distance - (map.traffic.TRAILER if leader.get("tow",-1)>=0 else 0.))
	var held: float = minf(room, e.free_speed * TICK) - minf(room, e.velocity * TICK)
	var used: float = e.get("credited_delay", 0.0)
	var seconds := minf(BRAKING_CAP - used, held / float(e.brake_pace))
	if seconds > 0:
		e.credited_delay = used + seconds
		e.brake_owner.braking = e.brake_owner.get("braking", 0.0) + seconds
		_update_sold(e.brake_owner)


func _credit_rescue(tower: Dictionary, enemy: Dictionary) -> void:
	var w := _wreck(maxi(enemy.hook, enemy.tow))
	if w and w.owner == enemy.id and not w.get("rescued", false):
		w.rescued = true
		tower.rescues = tower.get("rescues", 0) + 1


func _credit_salvage(tower: Dictionary, value: int) -> void:
	# Called once following a successful automatic collection.
	tower.salvage += clampi(value, 0, WRECK_CAP)


func _update_sold(tower: Dictionary) -> void:
	# Marks and slows may pay out after the tower itself has been sold.
	if tower.get("sold", false):
		sold_best = _leading_tower(sold_best, tower)


static func award_score(t: Dictionary) -> int:
	return (int(t.get("dealt", t.get("damage", 0))) + roundi(t.braking * POINTS_PER_SECOND)
		+ t.marks * POINTS_PER_MARK + t.rescues * POINTS_PER_RESCUE + t.salvage * POINTS_PER_SCRAP)


static func _leading_tower(best: Dictionary, tower: Dictionary) -> Dictionary:
	var score := award_score(tower)
	if score <= 0 or (best and best.score > score):
		return best
	if best and best.score == score:
		if best.damage > tower.dealt or (best.damage == tower.dealt and best.kills >= tower.kills):
			return best
	var lead:={"type": tower.type, "level": tower.level, "branch": tower.branch, "score": score,
		"kills": tower.kills, "damage": tower.dealt, "braking": tower.braking,
		"marks": tower.marks, "rescues": tower.rescues, "salvage": tower.salvage}
	if tower.has("stage"):lead.stage=tower.stage
	return lead


func run_summary() -> Dictionary:
	var best := sold_best.duplicate()
	for tower in towers:
		best = _leading_tower(best, tower)
	var stars := 0
	if phase == "won" and not challenge and not overtime and line_contract != 3:
		if line_contract==0:stars=1+int(water>=12)+int(water>=18)
		else:stars=1+int(water>=map.star_water)+int(challenge_met())
	return {
		"stars": stars, "rebuilt":pickups.rebuilt, "saved": pickups.saved, "stolen": pickups.stolen, "crushed": pickups.crushed,
		"lost": pickups.rebuilt + pickups.stolen + pickups.crushed + pickups.discarded, "last_leak": last_leak, "best": best
	}


func challenge_met() -> bool:
	return not overtime and rules.challenge_met(self)


# Compatibility API for the existing fan controls, guide and test harness.
func aim_fan(angle: float) -> bool:
	return restriction!="fixed" and Fan.aim(self, angle)


func fan_covers(p: Vector2, angle: float) -> bool:
	return Fan.covers(fan, p, angle)


func _dust_step() -> void:
	Fan.step(self)
