extends RefCounted
## One line, with receipt keys kept stable across changes in travel order.
## Neither the old survey nor the four-stop campaign is ever written.
# Keep the pre-expansion book readable by older installations. The first
# signed action commits a full copy to the expanded line's own file.
const FILE="user://main-06-v9.cfg"
const PRIOR="user://main-06-v8.cfg"
const TWELVE="user://main-06-v7.cfg"
const ORIGINAL="user://main-06.cfg"
const FIRST_EIGHT:=["deadwater","limekiln","salt","coast","canal","mill","dock","thaw"]
const LEGACY="user://line-eight.cfg"
const IDS:=["deadwater","limekiln","salt","coast","canal","mill","dock","thaw","siphon","draw","registry","ferry","beds","gallery","zero","taps"]
const NAMES:=["Deadwater Pass","Limekiln Cut","Salt Exchange","Low Tide Works","Ropewalk","Rag mill","Dry Dock 12","The thaw line","The long siphon","First draw","Wind registry","Chain ferry","Filter beds","Snow gallery","Kilometre zero","Tap street"]
const BASE:=[0,1,2,3,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1]
const STOCK:=["water","water","water","water","water","water","fuel","oil","water","medicine","water","fuel","water","oil","water","water"]
const UNITS:=["WATER","WATER","WATER","WATER","WATER","WATER","DIESEL","HEATING OIL","WATER","MEDICINE","WATER","DIESEL","WATER","HEATING OIL","WATER","WATER"]
const AREA:=["DRY COUNTRY","DRY COUNTRY","DRY COUNTRY","THE HARBOUR","DRY COUNTRY","DRY COUNTRY","THE HARBOUR","THE NORTH","DRY COUNTRY","THE CITY","DRY COUNTRY","THE HARBOUR","DRY COUNTRY","THE NORTH","DRY COUNTRY","DRY COUNTRY"]
const MODES:=["Relief","Standard","Drought"]
const TITLES:=["The first draw","Chalk on the glass","Last freight","Salt in the main","No road across","Paper money","A drum for the pumps","Boilers at first light","Pressure returns","A cold delivery","Reading the wind","The last ferry","The first clear water","Oil for the ploughs","At the spring","The public draw"]
const BEAT:=[
	"The Board sent its empty tankers back. The lower farms still need their morning water.",
	"Both quarry benches are emptying. The kilns need clean water to put the fires out.",
	"The next water train is due at dawn. Keep the exchange open until the last wagon loads.",
	"The sea gate is leaking. Salt in the main would spoil every inland delivery.",
	"The inland bypass runs through an old canal lock. The crew still hauls trucks across the cut.",
	"The mill makes paper for ration books. A covered load has slipped into the sorting yard.",
	"The pumps have one night of fuel. Keep the diesel here until the northbound ship clears.",
	"The railhead has gone quiet. One boiler charge will keep the infirmary warm until dawn.",
	"The siphon still reaches the clinic. Keep enough water in the cistern to cool its medicine.",
	"Two delivery roads lead to the same clinic. The Board wants its last medicine crates.",
	"The bore crew needs clean water to reopen the ferry. A salt storm is closing the lake road.",
	"Diesel for the filter beds waits at two pumps. The Board has sent its heaviest tug.",
	"Ferry diesel has restarted the filters. The gallery crews need this water for the climb.",
	"The bore road is under snow. Keep enough oil to run the ploughs to the spring.",
	"The original intake is open. Three gates stand between the Board and the spring house.",
	"The towns open their taps at dawn. Stop the Board from pumping out the main overnight."]
const MOVE:=[
	"Build beside the junction. The same tanker comes past twice.",
	"Cover both grades. The fan sweeps chalk off the merge.",
	"Build on firm ground. Lift a wreck before it turns into another truck.",
	"Read the tide board. Drain the bank where tenders can pass the queue.",
	"Cut the water cart. Cash it in or let it block the next crossing.",
	"Keep a Night watch on the shortcut or build close to both roads.",
	"Hold a sling on the way down or save the brake for the floating workshop.",
	"Watch the vents. Stop the Travelling boiler before it opens the shoulder.",
	"Cover the return bend and the short flume. The header washes the bend every 13 seconds.",
	"Guard both doors. A mortar can fire over a parked shutter.",
	"Crossfire breaks Bowser armour. Watch the north cut when the wind drops.",
	"Guard both slips. A moving gun takes time to cross the chain.",
	"Build on the banks. Take a wreck before the backwash or keep it on the bridge.",
	"Aim down the turnout. Finish the line of trucks before the snow roof hides it.",
	"Watch the gate outside the lamp beam. A close gun spots a Covered dray.",
	"Both avenues draw from one tank. Break the pump train at each coupling."]
const LEVELS:=["Crossing","Two grades","Salt banks","Rising tide","Queues","Sight lines","Lift timing","Steam & ice","Header wash","Two doors","Crosswind","Two slips","Backwash","Snow roof","Three gates","Two taps"]
const SLOTS:=[5,5,6,6,6,6,6,6,6,6,6,6,6,6,6,6]
const DEFAULTS:=[
	["repeater","comb","mortar","winch","pitch"],
	["repeater","pitch","mortar","winch","flak"],
	["repeater","comb","mortar","winch","flak","sight"],
	["repeater","standpipe","mortar","winch","flak","rack"],
	["repeater","gang","blade","decant","sight","mortar"],
	["repeater","nest","sorter","sight","mortar","watch"],
	["repeater","scale","capstan","sight","mortar","pitch"],
	["repeater","condenser","grit","sight","mortar","winch"],
	["repeater","gang","mortar","sight","nest","winch"],
	["repeater","mortar","sight","nest","ball","flak"],
	["repeater","mortar","nest","sight","comb","winch"],
	["repeater","nest","sight","ferry_hand","watch","capstan"],
	["repeater","nest","mortar","winch","watch","blade"],
	["repeater","bore","comb","grit","nest","rack"],
	["repeater","nest","watch","sorter","mortar","bore"],
	["repeater","nest","winch","bore","mortar","flak"]]

# Orders are issued on arrival. Replaying an earlier shift never relocks
# the crew or takes away a fitting.
const ISSUE:={
	"repeater":0,"comb":1,"mortar":0,"winch":0,
	"pitch":1,"flak":1,
	"sight":2,"rack":2,
	"watch":3,"standpipe":3,
	"gang":4,"decant":4,
	"sorter":5,
	"scale":6,"capstan":6,
	"condenser":7,"grit":7,"blade":4,"nest":1,
	"ball":9,"ferry_hand":11,"bore":13}
# Historical equipment and test fixtures retain both rigs. ISSUE alone
# drives the player's training list, orders and arrival notices.
const ARCHIVE_ISSUE:={"block":4,"bell":5}
const RELIEF_CREW:={"block":"blade","bell":"nest"}
const COST:=preload("res://src/regional/line/trade.gd").COSTS
const OLD_COST:=[1,2,2,1,2,2]
const CHALLENGE_BONUS:=2
const STAR_PAY:=2
const CAMPAIGN:="Campaign"
const INFINITE_STEP:=5
const INFINITE_LIMIT:=3
const MAX_HELD:=999998 # Same upper bound as the archived Overtime receipts.
const Shifts=preload("res://src/regional/line/shifts.gd")
const Fields=preload("res://src/regional/line/field_cards.gd")
const Store=preload("res://src/regional/line/book_file.gd")
const SpellBook=preload("res://src/spells.gd")
const SPELL_BITS:=[1,2,4]
var rosters:={}
var ultra_drafts:={}
var ultra_seals:={}
var ultra_runs:={}
var archive:={}
var imported:=false
var overtime_imported:=false
var results:={}
var challenges:={}
var infinite:={}
var met:={}
var lessons:={}
var ranks:={}
var active:={}
var spell_levels:={}
var warning:=""
var persist:=true
var _version:=""
var _source_version:=""
var _protected:=false

func _path()->String:
	return FILE

func _original_path()->String:
	if _path()!=FILE:return ""
	return PRIOR if Store.exists(PRIOR) else TWELVE if Store.exists(TWELVE) else ORIGINAL

func _legacy_path()->String:
	return LEGACY if _path()==FILE else ""

func _init(save_records:=true):
	persist=save_records
	if not persist:return
	var path:=_path()
	if not _writable_edition(path):return
	_version=Store.version(path)
	if _load(path):return
	if not FileAccess.file_exists(path) and _load(path+".new"):
		if not warning:warning="Recovered the interrupted route stamp"
	elif _load(path+".old"):
		if not warning:warning="Recovered the previous route book"
	elif FileAccess.file_exists(path) or FileAccess.file_exists(path+".new") or FileAccess.file_exists(path+".old"):
		imported=true
		overtime_imported=true
		warning="Unreadable route book. Starting at the Pass."
	else:
		var previous:=_original_path()
		if not previous.is_empty():
			if not _writable_edition(previous):return
			_source_version=Store.version(previous)
			for suffix in ["",".new",".old"]:
				if suffix==".new" and FileAccess.file_exists(previous):continue
				if not _load(previous+suffix):continue
				if suffix and not warning:warning="Recovered the previous route book"
				return
			if Store.exists(previous):
				_protected=true
				warning="Earlier route book unreadable. Saving is paused."
				return
		var old:=_legacy_path()
		if old.is_empty() or not Store.safe(old):return
		for suffix in ["",".new",".old"]:
			if suffix==".new" and FileAccess.file_exists(old):continue
			var prior:=_read(old+suffix,true)
			if prior.is_empty():continue
			_apply(prior)
			warning="Recovered the earlier route survey." if suffix else ""
			break

# Never replace a newer primary with an older backup, even on reset.
func _writable_edition(path:String)->bool:
	if not Store.safe(path):
		warning="Cannot open the route book safely."
	elif Store.newer_edition(path):
		warning="This route book needs a newer Dustline. Saving is paused."
	else:return true
	_protected=true
	return false

func _snapshot()->Dictionary:
	return {"imported":imported,"overtime_imported":overtime_imported,"infinite":infinite,
		"rosters":rosters,"results":results,"challenges":challenges,"met":met,"lessons":lessons,
		"ranks":ranks,"active":active,"spell_levels":spell_levels,"archive":archive,
		"ultra_runs":ultra_runs,"ultra_seals":ultra_seals}.duplicate(true)

func _apply(state:Dictionary):
	imported=state.imported
	overtime_imported=state.overtime_imported
	infinite=state.infinite
	rosters=state.rosters
	archive=state.archive
	ultra_runs=state.ultra_runs
	ultra_seals=state.ultra_seals
	results=state.results
	challenges=state.challenges
	met=state.met
	lessons=state.lessons
	ranks=state.ranks
	active=state.active
	spell_levels=state.spell_levels

func _load(path:String)->bool:
	var state:=_read(path)
	if state.is_empty():return false
	_apply(state)
	if state.has("benched"):
		warning="Stop block and Shift bell benched."
		if state.get("refund",0)>0:
			warning+=" Returned %d crew stamp%s."%[state.refund,"" if state.refund==1 else "s"]
	elif state.has("refund"):
		warning="Training changed. Returned %d crew stamp%s. Spell upgrades kept."%[state.refund,"" if state.refund==1 else "s"]
	return true

func _read(path:String,legacy:=false)->Dictionary:
	var state:=Store.read(path,IDS,legacy)
	if state.is_empty():return {}
	var sheets=get_script().new(false)
	sheets._apply(state)
	var old:bool=state.erase("old_training")
	var previous:bool=state.erase("old_issue")
	# Validate the signed order and its full spend BEFORE making any
	# substitutions. A bad receipt must not turn into a valid refund.
	if not sheets._valid(old,previous):return {}
	if previous:
		var available:int=sheets.balance(old)
		sheets._bench(old)
		if state.archive:state.benched=true
		if old:
			# The older six-node practices have no one-to-one equivalent.
			state.ranks.clear()
			state.active.clear()
		if not sheets._valid():return {}
		var amount:int=sheets.balance()-available
		if amount:state.refund=amount
	return state

func _bench(old:bool):
	# Keep inactive training, active choice, cards and original slot numbers
	# for the archive. Nothing in this page can be spent or put on duty.
	for job in ARCHIVE_ISSUE:
		var page:={}
		if met.erase("t:"+job):page.met=true
		if ranks.has(job):
			page.ranks=ranks[job]
			ranks.erase(job)
			if old:page.legacy=true
		if active.has(job):
			page.active=active[job]
			active.erase(job)
		var slots:={}
		for id in rosters:
			var order:Array=rosters[id]
			var slot:=order.find(job)
			if slot<0:continue
			slots[id]=slot
			for replacement in [RELIEF_CREW[job]]+DEFAULTS[IDS.find(id)]+unlocked_jobs():
				if replacement not in order and unlocked(replacement):
					order[slot]=replacement
					break
		if slots:page.slots=slots
		if page:archive[job]=page

func _valid_archive()->bool:
	for job in archive:
		var page=archive[job]
		if job not in ARCHIVE_ISSUE or not page is Dictionary or not page:return false
		for key in page:
			if key not in ["ranks","legacy","active","slots","met"]:return false
		if page.has("met") and not _tick(page.met):return false
		if page.has("legacy") and (not _tick(page.legacy) or not page.has("ranks")):return false
		if page.has("ranks"):
			if not _issued(job,true) or not _valid_training(page.ranks,page.has("legacy")):return false
		if page.has("active"):
			if not page.active is int or page.active not in page.get("ranks",[]):return false
			if not page.has("legacy") and page.active!=page.ranks.back():return false
		if page.has("slots"):
			if not page.slots is Dictionary or not page.slots or not _issued(job,true):return false
			for id in page.slots:
				var slot=page.slots[id]
				if not slot is int or not rosters.has(id) or slot<0 or slot>=SLOTS[IDS.find(id)]:return false
	return true

static func _valid_training(nodes,old:bool)->bool:
	if not nodes is Array or nodes.is_empty() or nodes.size()>(6 if old else 4):return false
	var bought:=[]
	for node in nodes:
		if not node is int:return false
		if old:
			if node<0 or node>=OLD_COST.size() or node in bought or (node%3 and node-1 not in bought):return false
		elif not _next(bought,node):return false
		bought.append(node)
	return true

func _valid(old:=false,previous:=false)->bool:
	for id in results:
		if id not in IDS or results[id].is_empty():return false
		for key in results[id]:
			var slip=results[id][key]
			if not slip is Vector2i:return false
			if key==CAMPAIGN:
				if slip.x!=campaign_stars(slip.y) or slip.x<1:return false
			elif id not in FIRST_EIGHT or stamp_value(MODES.find(key),slip.x,slip.y)==0:return false
	for id in challenges:
		if not results.has(id) or not _tick(challenges[id]):return false
	for id in infinite:
		if not results.has(id) or not infinite[id] is int or infinite[id]<1 or infinite[id]>MAX_HELD:return false
	for id in lessons:
		if not id is String or not available(IDS.find(id)) or not _tick(lessons[id]):return false
	for key in met:
		if not key is String or not _known_card(key,previous) or not _tick(met[key]):return false
	for id in rosters:
		if not id is String or not rosters[id] is Array or not _valid_team(IDS.find(id),rosters[id],true,previous):return false
	for job in ranks:
		if not job is String or not _issued(job,previous) or not _valid_training(ranks[job],old):return false
	for job in active:
		if not job is String or not active[job] is int or not active[job] in ranks.get(job,[]):return false
		if not old and active[job]!=ranks[job].back():return false
	for id in spell_levels:
		if not id is String or not spell_available(id):return false
		var bits=spell_levels[id]
		if not bits is int or bits<1 or bits>7:return false
	return balance(old)>=0 and _valid_archive() and _valid_ultra()

static func _tick(value:Variant)->bool:
	return value is bool and value

func _save(reset:=false)->bool:
	var path:=_path()
	if _protected or not Store.safe(path) or not _writable_edition(path) or (persist and _version!=Store.version(path)):return false
	# A still-running older client may have written a newer result
	# since we imported its book. Ask for a reopen before taking a copy.
	if _version.is_empty() and not _original_path().is_empty() and _source_version!=Store.version(_original_path()):return false
	var state:=_snapshot()
	if not Store.stage(path,state) or _read(path+".pending")!=state:return false
	var rotate:bool=not reset and not _read(path).is_empty()
	if not Store.install(path,rotate,reset):return false
	_version=Store.version(path)
	warning=""
	return true

# A purchase or erase is only final once the new sheet has been checked.
# A win can still advance the line for this session on a read-only disk.
func _commit(before:Dictionary,reset:=false,keep_result:=false)->bool:
	if not persist or _save(reset):return true
	if keep_result:
		if not _protected:warning="Route held in memory. Could not write the route book."
		return true
	_apply(before)
	if not _protected:warning="Route book unchanged. Could not save."
	return false

func cleared(index:int)->bool:
	return index>=0 and index<IDS.size() and results.has(IDS[index])

func available(index:int)->bool:
	return index>=0 and index<IDS.size() and (index==0 or cleared(index-1) or cleared(index))

func first_open()->int:
	for index in IDS.size():
		if not cleared(index):return index
	return IDS.size()-1

func best(index:int,mode:int)->Vector2i:
	if not cleared(index) or mode<0 or mode>=MODES.size():return Vector2i.ZERO
	return results[IDS[index]].get(MODES[mode],Vector2i.ZERO)

static func campaign_stars(stock:int)->int:
	if stock<1 or stock>20:return 0
	return 1+int(stock>=12)+int(stock>=18)

func best_campaign(index:int)->Vector2i:
	if not cleared(index):return Vector2i.ZERO
	var record:=Vector2i.ZERO
	for slip:Vector2i in results[IDS[index]].values():
		if slip.x>record.x or (slip.x==record.x and slip.y>record.y):record=slip
	return record

func stars(index:int)->int:
	return best_campaign(index).x

func total()->int:
	var count:=challenges.size()
	for i in IDS.size():count+=stars(i)
	return count

func best_infinite(index:int)->int:
	return infinite.get(IDS[index],0) if cleared(index) else 0

func infinite_points(index:int)->int:
	return mini(INFINITE_LIMIT,floori(float(best_infinite(index))/INFINITE_STEP))

# Bank completed waves, never the current wave. Deriving the award from
# this one receipt makes retrying or losing after a milestone harmless.
func bank_infinite(index:int,held:int)->bool:
	if not cleared(index) or held<=best_infinite(index) or held>MAX_HELD:return false
	var before:=_snapshot()
	infinite[IDS[index]]=held
	return _commit(before)

# Preserve the value of old, independently paid difficulty receipts.
# New Campaign stars only pay the difference above the best old rating.
static func stamp_value(mode:int,rating:int,stock:int)->int:
	var full:=15 if mode==2 else 20
	if mode<0 or mode>=MODES.size() or rating<1 or rating>3 or stock<1 or stock>full:return 0
	return 2*rating+mode+int(2*stock>=full)

func earned()->int:
	var amount:=challenges.size()*CHALLENGE_BONUS
	var legacy_stars:=0
	for stop in IDS.size():
		var previous:=0
		for mode in MODES.size():
			var slip:=best(stop,mode)
			amount+=stamp_value(mode,slip.x,slip.y)
			previous=maxi(previous,slip.x)
		if IDS[stop] in FIRST_EIGHT:legacy_stars+=previous
		amount+=STAR_PAY*(stars(stop)-previous)+infinite_points(stop)
	if legacy_stars==FIRST_EIGHT.size()*3:amount+=2 # Paid in older editions.
	return amount

func balance(old:=false)->int:
	var amount:=earned()
	for job in ranks:
		for node in ranks[job]:amount-=OLD_COST[node] if old else cost(node)
	for bits in spell_levels.values():
		for bit in SPELL_BITS:
			if bits & bit:amount-=1
	return amount

# As with crews, a returning player keeps the furthest issue even on
# an imported route with gaps. No separate unlock flag to desynchronise.
func spell_count()->int:
	for stop in range(IDS.size()-1,-1,-1):
		if available(stop):return SpellBook.STOPS.bsearch(stop+1,false)
	return 0

func spell_available(id:String)->bool:
	var i:=SpellBook.IDS.find(id)
	return i>=0 and i<spell_count()

# All three fittings are independent, one stamp apiece. Accept a desired
# state so a second activation of the same order can never double-charge.
func train_spell(id:String,bit:int,fit_upgrade:bool)->bool:
	if bit not in SPELL_BITS or not spell_available(id):return false
	var bits:int=spell_levels.get(id,0)
	if bool(bits & bit)==fit_upgrade or (fit_upgrade and balance()<1):return false
	var before:=_snapshot()
	bits=bits|bit if fit_upgrade else bits&~bit
	if bits:spell_levels[id]=bits
	else:spell_levels.erase(id)
	return _commit(before)

func stamp(index:int,g)->bool:
	if not available(index) or g.map.id!=IDS[index] or g.reserve_id!=STOCK[index]:return false
	if g.mode not in range(3) or g.phase!="won" or g.overtime:return false
	var contract:int=g.line_contract if "line_contract" in g else -1
	if contract==-1 and g.map.id not in FIRST_EIGHT:return false
	if contract not in [-1,0,1] or (contract>=0 and g.challenge!=(contract==1)):return false
	var length:=10 if contract==-1 else Shifts.count(index,contract)
	if g.waves.size()!=length or g.wave!=length:return false
	if g.water<1 or g.water>(15 if g.mode==2 else 20):return false
	if g.challenge:
		if not cleared(index) or challenges.has(g.map.id):return false
		var ticket:=_snapshot()
		challenges[g.map.id]=true
		return _commit(ticket,false,true)
	var slip:=Vector2i(campaign_stars(g.water) if contract==0 else g.run_summary().stars,g.water)
	var old:=best_campaign(index) if contract==0 else best(index,g.mode)
	if slip.x<1 or slip.x>3 or slip.x<old.x or (slip.x==old.x and slip.y<=old.y):return false
	var before:=_snapshot()
	if not results.has(g.map.id):results[g.map.id]={}
	results[g.map.id][CAMPAIGN if contract==0 else MODES[g.mode]]=slip
	return _commit(before,false,true)

func unlocked(job:String)->bool:
	return _issued(job,false)

func _issued(job:String,previous:bool)->bool:
	var issue:int=ISSUE.get(job,-1)
	if previous and issue<0:issue=ARCHIVE_ISSUE.get(job,-1)
	if issue<0:return false
	# A pre-1.4.6 Pass may be unfinished. Keep an issued card or
	# signed roster usable on that save, including after reopening.
	if job=="comb" and (met.has("t:comb") or "comb" in rosters.get("deadwater",[])):return true
	# A survey clear retains access to earlier crew issues even if the
	# restored line has a gap after the ordering change.
	for index in range(issue,IDS.size()):
		if available(index):return true
	return false

func unlocked_jobs()->Array:
	return ISSUE.keys().filter(unlocked)

func cost(index:int)->int:
	return COST[index] if index>=0 and index<COST.size() else -1

static func _next(nodes:Array,index:int)->bool:
	return index>=0 and index<COST.size() and nodes.size()==mini(index,3)

func can_buy(job:String,index:int)->bool:
	return unlocked(job) and _next(ranks.get(job,[]),index) and balance()>=cost(index)

func buy(job:String,index:int)->bool:
	if not can_buy(job,index):return false
	var before:=_snapshot()
	if not ranks.has(job):ranks[job]=[]
	ranks[job].append(index)
	active[job]=index
	return _commit(before)

func branch_tip(job:String,index:int)->int:
	var bought:Array=ranks.get(job,[])
	if index<0 or bought.is_empty():return -1
	if index in [3,4] and bought.size()==4:return index
	return bought.back() if index in bought else -1

func fit(job:String,index:int)->bool:
	if not unlocked(job):return false
	var tip:=branch_tip(job,index)
	if tip<0 and index!=-1:return false
	if active.get(job,-1)==tip:return true
	var before:=_snapshot()
	if tip==-1:active.erase(job)
	else:
		# Only one capstone is ever owned. A swap replaces the signed
		# choice in place, including when saving a previously idle crew.
		if tip>=3:ranks[job][3]=tip
		active[job]=tip
	return _commit(before)

func reset_skills()->bool:
	var before:=_snapshot()
	active.clear()
	ranks.clear()
	spell_levels.clear()
	return _commit(before)

func reset_line()->bool:
	var before:=_snapshot()
	imported=true
	overtime_imported=true
	for sheet in [results,lessons,met,challenges,infinite,ranks,active,rosters,spell_levels,archive,ultra_seals,ultra_runs]:sheet.clear()
	if not _commit(before,true):return false
	ultra_drafts.clear()
	return true

static func _known_card(key:String,previous:=false)->bool:
	if key.begins_with("t:") and ARCHIVE_ISSUE.has(key.substr(2)):return previous
	return Fields.CARDS.has(key) or Fields.SPELLS.has(key)

func learn(ids:Array)->bool:
	var fresh:=[]
	for key in ids:
		if not key is String or not _known_card(key):return false
		if not met.has(key):fresh.append(key)
	if fresh.is_empty():return false
	var before:=_snapshot()
	for key in fresh:met[key]=true
	return _commit(before)

func taught(id:String)->bool:
	return lessons.has(id)

func teach(id:String)->bool:
	if taught(id) or not available(IDS.find(id)):return false
	var before:=_snapshot()
	lessons[id]=true
	return _commit(before)

func ultra_open()->bool:
	return cleared(IDS.size()-1)

func ultra_best(index:int)->int:
	return ultra_seals.get(IDS[index],0) if index>=0 and index<IDS.size() else 0

func ultra_leg(index:int)->int:
	return ultra_runs.get(IDS[index],{}).get("leg",0) if index>=0 and index<IDS.size() else 0

func ultra_loadout(index:int)->Array:
	if not ultra_open() or not available(index):return []
	var id:String=IDS[index]
	var row:Array=ultra_runs.get(id,{}).get("kit",ultra_drafts.get(id,loadout(index))).duplicate()
	for job in unlocked_jobs():
		if row.size()>=6:break
		if job not in row:row.append(job)
	return row

func ultra_reserve(index:int)->int:
	return ultra_runs.get(IDS[index],{}).get("reserve",0) if index>=0 and index<IDS.size() else 0

func _ultra_kit(kit:Array)->bool:
	if kit.size()!=6:return false
	var seen:={}
	for job in kit:
		if not job is String or not unlocked(job) or seen.has(job):return false
		seen[job]=true
	return true

func _valid_ultra()->bool:
	if ultra_seals.is_empty() and ultra_runs.is_empty():return true
	if not ultra_open():return false
	for id in ultra_seals:
		var best_score=ultra_seals[id]
		if id not in IDS or not cleared(IDS.find(id)) or not best_score is int or best_score<3 or best_score>60:return false
	for id in ultra_runs:
		var slip=ultra_runs[id]
		if id not in IDS or not cleared(IDS.find(id)) or not slip is Dictionary or slip.size()!=3:return false
		var leg=slip.get("leg")
		var carried=slip.get("reserve")
		if not leg is int or leg not in [1,2] or not carried is int or carried<leg or carried>20*leg:return false
		if not slip.get("kit") is Array or not _ultra_kit(slip.kit):return false
	return true

func ultra_assign(index:int,keys:Array)->bool:
	if not ultra_open() or not cleared(index) or ultra_leg(index)!=0 or not _ultra_kit(keys):return false
	ultra_drafts[IDS[index]]=keys.duplicate()
	return true

# A seal has no stamp value. Only the most recent completed leg can advance
# the run. A failed or repeated settlement cannot claim a second reward.
func ultra_bank(index:int,leg:int,keys:Array,reserve:int)->bool:
	if not ultra_open() or not cleared(index) or leg!=ultra_leg(index) or reserve<1 or reserve>20:return false
	if not _ultra_kit(keys) or keys!=ultra_loadout(index):return false
	var id:String=IDS[index]
	var combined:=ultra_reserve(index)+reserve
	var before:=_snapshot()
	if leg==2:
		ultra_seals[id]=maxi(combined,ultra_best(index))
		ultra_runs.erase(id)
	else:
		var selected:=[]
		selected.append_array(keys)
		ultra_runs[id]={"leg":leg+1,"kit":selected,"reserve":combined}
	return _commit(before,false,true)

func ultra_forfeit(index:int)->bool:
	if not ultra_open() or not cleared(index):return false
	if not ultra_leg(index):return true
	var before:=_snapshot()
	ultra_drafts[IDS[index]]=ultra_loadout(index)
	ultra_runs.erase(IDS[index])
	return _commit(before,false,true)

func capacity(index:int)->int:
	if not available(index):return 0
	return mini(SLOTS[index],unlocked_jobs().size())

func _valid_team(index:int,keys:Array,legacy:=false,previous:=false)->bool:
	if not available(index):return false
	if keys.size()!=capacity(index) and not (legacy and index==0 and keys.size() in [3,4]):return false
	var seen:={}
	for job in keys:
		if not job is String or seen.has(job) or not _issued(job,previous):return false
		seen[job]=true
	return true

func defaults(index:int)->Array:
	return DEFAULTS[index].filter(unlocked).slice(0,capacity(index)) if available(index) else []

func loadout(index:int)->Array:
	if not available(index):return []
	var team:Array=rosters.get(IDS[index],[]).duplicate()
	var size:=capacity(index)
	for job in DEFAULTS[index]:
		if team.size()>=size:break
		if job not in team and unlocked(job):team.append(job)
	return team

func assign(index:int,keys:Array)->bool:
	if not _valid_team(index,keys):return false
	if rosters.get(IDS[index])==keys:return true
	var before:=_snapshot()
	# Do not persist Array[String] constructors. The decoder accepts
	# only bare data and the original Vector2i receipts.
	var order:=[]
	order.append_array(keys)
	rosters[IDS[index]]=order
	return _commit(before)

func import_profile(profile)->bool:
	# Import through the previous profile's bounded accessors. A duty
	# present in both books pays once. Neither profile file is rewritten.
	if not profile or (imported and overtime_imported):return false
	var before:=_snapshot()
	if not imported:_import_campaign(profile)
	if not overtime_imported:
		for index in BASE.size():
			var route:int=BASE[index]
			if route<0 or not cleared(index):continue
			var held:int=profile.best_held(route)
			if held>best_infinite(index) and held<=MAX_HELD:infinite[IDS[index]]=held
		overtime_imported=true
	# Automatic profile import runs before either the route or training
	# screen has had the chance to display the migration receipt.
	var receipt:=warning
	var saved:=_commit(before,false,true)
	if not warning:warning=receipt
	return saved

func _import_campaign(profile):
	for index in BASE.size():
		var route:int=BASE[index]
		if route<0:continue
		var id:String=IDS[index]
		for mode in MODES.size():
			var row:Dictionary=profile.record_for(route,mode)
			if row.wins<=0 or stamp_value(mode,row.stars,row.best_water)==0:continue
			var old:=best(index,mode)
			if old.x>row.stars or (old.x==row.stars and old.y>=row.best_water):continue
			if not results.has(id):results[id]={}
			results[id][MODES[mode]]=Vector2i(row.stars,row.best_water)
		if cleared(index) and profile.challenge_wins(route)>0:challenges[id]=true
	for key in Fields.CARDS:
		if _known_card(key) and profile.knows(key):met[key]=true
	for key in Fields.SPELLS:
		if profile.knows(key):met[key]=true
	for index in BASE.size():
		var route:int=BASE[index]
		if route<0 or not available(index):continue
		if profile.lesson_complete(route):lessons[IDS[index]]=true
	imported=true
