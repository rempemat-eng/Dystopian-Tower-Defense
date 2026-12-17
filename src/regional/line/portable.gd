extends RefCounted
const Flight=preload("res://src/flight.gd")
## Visiting crews bring their own tools. The host road keeps its traffic,
## footing tests, sight restrictions, signals and local work orders.
const Lock=preload("res://src/regional/canal/rules.gd")
const Mill=preload("res://src/regional/mill/shutters.gd")
const Quay=preload("res://src/regional/dock/rules.gd")
const Return=preload("res://src/regional/return/duty.gd")
const Relief=preload("res://src/regional/relief/duty.gd")
const Boiler=preload("res://src/regional/thaw/returns.gd")
const Siege=preload("res://src/regional/line/siege/duty.gd")
const Extra=preload("res://src/regional/line/extra_watch.gd")
const VISITORS:=["gang","bell","scale","condenser","block","sorter","decant","capstan","grit"]
const HELP:={
	"gang":"Snag a load. Cut a Picker tow or a Chain tractor cart.",
	"bell":"Call one stronger hit. Best against covered traffic.",
	"scale":"Brake a load. Open slings and stop workshop plates.",
	"condenser":"Cool nearby guns between shots. Steam doubles the boost.",
	"block":"Brake each cab once. Cancel a Pinch cab sprint.",
	"sorter":"Expose bare cabs to stronger hits. Strip felt first.",
	"decant":"Cut a load by one. Drain Skin carts down to one.",
	"capstan":"Hold passing riders. Pull down a Pontoon van’s floats.",
	"grit":"Brake fast traffic. Strip an Ice runner’s skis."}
var specs:={}
var paths:={}
var _cards:={}

static func apply(g,loadout:Array)->bool:
	if g.phase!="build" or g.wave!=1 or g.postings or g.ledger.spent or g.ledger.sales:return false
	if g.towers.size()!=1 or g.towers.front().level!=1:return false
	if loadout.size()==3:
		if g.map.id!="deadwater" or not loadout.all(func(k):return k in ["repeater","mortar","winch"]):return false
	elif loadout.size() not in [4,5,6]:return false
	var seen:={}
	for key in loadout:
		if not key is String or seen.has(key) or (not g.TYPES.has(key) and key not in VISITORS and key not in Extra.BASE and key not in Siege.BASE):return false
		seen[key]=true
	var crew=new()
	# Commissioned jobs stay private to a loadout that requested them.
	for key in Siege.BASE:
		if key not in loadout:continue
		crew.specs[key]=Siege.BASE[key].duplicate()
		crew.specs[key].description=Siege.HELP[key]
		crew.paths[key]=Siege.REFITS[key].duplicate(true)
	for key in Extra.BASE:
		crew.specs[key]=Extra.BASE[key].duplicate()
		crew.specs[key].description=Extra.HELP[key]
		crew.paths[key]=Extra.REFITS[key].duplicate(true)
	# One issue and one set of refit cards everywhere. The lock and lift
	# retain their own cart geometry and loading operations.
	for key in VISITORS:crew._issue(key)
	g.postings=crew
	if g.convoy.has("D") and g.convoy.D.get("trial","")=="train":
		g.convoy.D.damage=g.train_load(2)
		g.convoy.D.hint="Each trailer you detach cuts the load. The cab takes two."
	g.loadout=loadout.duplicate()
	return true

func _issue(key:String):
	if key in Relief.TERMS:
		var spec:Array=Relief.TERMS[key]
		specs[key]={"name":spec[0],"cost":spec[1],"range":spec[4],"damage":0,"rate":spec[5]}
		paths[key]=[]
		for row in spec.slice(8):
			paths[key].append({"name":row[0],"description":row[1],"cap_name":row[2],"cap_description":row[3]})
	else:
		var shop
		match key:
			"gang":shop=Lock.new()
			"scale":shop=Quay.new()
			"bell":shop=Mill.new()
			"condenser":shop=Boiler.new()
			"block":shop=Return.Buffers.new()
			"sorter":shop=Return.Sorting.new()
		shop.setup({"loadout":[]})
		_cards[key]=shop
		specs[key]=shop.tower_specs[key].duplicate()
		paths[key]=shop.paths[key].duplicate(true)
	specs[key].description=HELP[key]
	var q:Dictionary=paths[key][0]
	var e:Dictionary=paths[key][1]
	match key:
		"gang":
			q.description="Brake the truck after cutting the line."
			q.cap_description="Hold the truck still before it slows."
			e.description="Cut both carts or snag two cabs."
			e.cap_description="Bank a released tow when it lies within reach."
		"bell":
			q.description="Give the gunner longer to take the shot."
			q.cap_description="Call the next cab in the same queue too."
			e.description="Brake jammed vehicles first."
			e.cap_description="Stop repairs or cancel a heavy shove."
		"scale":
			q.description="Hold a heavy load longer."
			q.cap_description="Hold the lift or brake a following cab."
			e.description="Pay 3 extra on a sling or Bowser."
			e.cap_description="Pay 10 extra on recovery. Lost tanks pay nothing."
		"condenser":
			q.description="Rinse longer and brake harder."
			q.cap_description="Stop a valve or brake nearby cabs."
			e.cap_description="Collect a rinsed Bowser’s wreck for 6 extra scrap."
		"block":
			q.cap_description="Brake a second cab close behind."
			e.description="Earn 2 scrap per check, or 4 for a Pinch cab."
			e.cap_description="Close one cargo slot on each checked cab. Minimum one."
		"sorter":
			q.cap_description="Strip a second cab in reach."
			e.cap_description="Also close one cargo slot. Minimum one."
		"decant":
			q.cap_description="Reduce two loads in one stroke."
			e.description="Sell a drained skin or cap for 6 scrap."
			e.cap_description="Seal a nearby Bowser too. One seal per Bowser."
		"capstan":
			q.cap_description="Stop the cab before slowing it."
			e.description="Recover 7 scrap from each moored cab."
			e.cap_description="Remove one drum from the load. Minimum one."
		"grit":
			q.description="Brake and clear the cab for longer."
			q.cap_description="Briefly brake the queue behind the cab."
			e.description="Recover 5 scrap per set of runners or treads."
			e.cap_description="Clear dust and steam from nearby cabs."

func stats(key:String,level:int,branch:int)->Dictionary:
	if key in Siege.BASE:return Siege.terms(key,level,branch)
	if key in Extra.BASE:return Extra.terms(key,level,branch)
	if key in Relief.TERMS:return Relief.Extra.stats(key,level,branch)
	return _cards[key].tower_stats(key,level,branch)

static func _partner(g,t:Dictionary,e:Dictionary)->Dictionary:
	var best:={}
	var dist:=INF
	for post in g.towers:
		if not post.damage or post.type=="comb" or not g._in_range(t,post,t.range):continue
		if not g._valid(post,e):continue
		var d:float=g._point(post).distance_squared_to(g._point(t))
		if d<dist:
			dist=d
			best=post
	return best

func can_target(g,t:Dictionary,e:Dictionary)->bool:
	if t.type in Siege.BASE:return Siege.can_target(g,t,e)
	if t.type=="blade":return e.get("height",0.)<=.35 and not e.get("afloat",false)
	if t.type=="nest":return true
	if e.has("tank"):return false
	match t.type:
		"gang":
			if e.type=="chain":return g.rules.can_target(g,t,e)
			return not e.has("strap") and (g._has_cable(e) or (e.damage>1 and e.type!="scrapper"))
		"bell":return e.get("relay_until",0.)<=e.age and not _partner(g,t,e).is_empty()
		"scale":
			if e.type in ["shop","sling"]:return g.rules.can_target(g,t,e)
			return not e.has("slip") and e.delay<g.DELAY_LIMIT and (e.damage>1 or e.type in g.HEAVIES)
		"condenser":return e.get("mist_until",0.)<=e.age
		"block":
			if e.get("afloat",false) or e.get("checked",false) or e.delay>=g.DELAY_LIMIT:return false
			return g.map.id!="canal" or e.distance<g.map.traffic.near-3. or e.distance>g.map.traffic.far+3.
		"sorter":
			if e.has("stripped") or not Return.Tools.can_strip(t,e):return false
			return e.armor==0 or e.get("rolls",false) or e.get("cover",0.)>0. or e.type in ["dray","press"]
		"decant":return e.damage>1 and not e.get("purged",false) and not e.has("sealed")
		"capstan":
			return not e.get("moored",false) and (e.type in ["bike","raft","tender"] or absf(e.weave)>.55 or e.get("afloat",false))
		"grit":
			return not e.get("gritted",false) and not e.get("afloat",false) and (e.speed>=4. or absf(e.weave)>.55)
	return false

# Archived route tapes use mist as an occluder. Live contracts use
# Combat.concealed and grant these jobs no special vision.
func clear_sight(t:Dictionary,e:Dictionary)->bool:
	return e.get("mist_until",0.)>e.get("age",0.) or (t.type in ["condenser","grit"] and t.type in specs)

func priority(t:Dictionary,e:Dictionary)->int:
	match t.type:
		"gang":return int(giving_tow(e))
		"blade":return 2 if e.armor>0 else int(e.type in ["chain","boss","hauler","press","boiler","shop"])
		"bell":return int(t.branch==1 and e.jammed)
		"scale":return int(e.type=="hauler")
		"sorter":return int(e.type in ["carrier","dray","press"] or e.get("cover",0.)>0.)
		"decant":return int(e.type=="bladder")
		"capstan":return int(e.type=="raft")
		"grit":return int(e.type=="sled")
	return 0

static func giving_tow(e:Dictionary)->bool:
	return e.type=="scrapper" and (e.hook>=0 or e.tow>=0)

func advance(g):
	for t in g.towers:
		if not specs.has(t.type):continue
		if g.rules.tower_specs.has(t.type):continue # the local animation already advances
		if t.has("sounded"):t.sounded=maxf(0.,t.sounded-g.TICK)
		if t.has("stroke"):t.stroke=maxf(0.,t.stroke-g.TICK)

static func _pay(g,t:Dictionary,e:Dictionary,amount:int):
	g._earn("salvage",amount)
	if t:g._credit_salvage(t,amount)
	g._signal("salvage",e,amount)

func kill(_g,e:Dictionary,w:Dictionary):
	if not w:return
	if e.get("stamp_value",0)>0:
		w.stamp_value=e.stamp_value
		w.stamp_id=e.slip
		# Goods received straps down the load. Consume the same single
		# protection flag as Washdown, never stack several crush saves.
		if w.stamp_value==10:w.protected=true
	if e.get("drip_id",-1)>0 and e.get("mist_until",0.)>e.get("age",0.):
		w.drip_id=e.drip_id

func collect(g,w:Dictionary):
	if w.has("stamp_value"):_pay(g,g.tower_at(w.stamp_id),w,w.stamp_value)
	if w.has("drip_id"):_pay(g,g.tower_at(w.drip_id),w,6)

static func _call(g,t:Dictionary,e:Dictionary):
	var other:=_partner(g,t,e)
	if not other:return
	e.relay=other.id
	e.relay_until=e.age+g.Practice.duration(t,e,2.72 if t.branch==0 else .84)
	e.relay_id=t.id
	t.sounded=.43
	if t.branch==1:
		if e.jammed:g._slow(e,.55,1.3,t)
		if t.level==3 and e.type in g.HEAVIES:e.no_shunt=true

func assist(g,t:Dictionary,e:Dictionary,damage:int):
	if not e.has("relay") or e.relay!=t.id or e.relay_until<=e.age:return
	var bell:Dictionary=g.tower_at(e.relay_id)
	if not bell:return
	# A call pays for exactly one landed hit. The partner cannot
	# multiply a whole magazine by being the fastest nearby gun.
	e.erase("relay")
	var strong:bool=e.type=="dray" or e.get("cover",0.)>0.
	var gain:=mini(maxi(0,e.hp-damage),roundi((.4 if strong else .25)*damage))
	bell.dealt+=gain
	e.hp-=gain
	return

# A shot number, rather than a global time window, makes the recovery
# cap independent of frame rate, weapon speed and the number of fans.
static func cool(g,t:Dictionary,steam:bool):
	for gun in g.towers:
		if gun.damage<=0 or gun.cooldown<=0. or not g._in_range(t,gun,t.range):continue
		if gun.get("cooled_shot",-1)==gun.shots:continue
		gun.cooled_shot=gun.shots
		var saving:float=(.16 if steam else .08)/gun.rate
		gun.cooldown=maxf(0.,gun.cooldown-saving)
		# Each chair owns a firing clock. Adjust the actual hands as well
		# as the progress indicator, never the initial stagger before firing.
		if gun.type=="nest":
			for hand in gun.get("chairs",[]):
				if hand.fired>0:hand.rest=maxf(0.,hand.rest-saving)

func fire(g,t:Dictionary,e:Dictionary):
	if (t.type=="gang" and e.type=="chain") or (t.type=="scale" and e.type in ["sling","shop"]):
		g.rules.fire(g,t,e)
		return
	# The action and both lines share one release cue. Strokes can append
	# rescue and payout events, so retain this cue before working.
	var release:Dictionary=g.events.back() if t.type=="gang" and g.events else {}
	_stroke(g,t,e)
	if t.level!=3 and not (t.type=="gang" and t.branch==1):return
	if (t.type=="gang" and t.branch==1) or (t.type in ["decant","sorter","block","bell"] and t.branch==0):
		for other in g.enemies:
			if e.id==other.id:continue
			if t.type in ["bell","block"]:
				if not g._shares_road(e,other) or e.distance<=other.distance or e.distance-other.distance>3.:continue
			if t.type=="gang" and other.type=="chain":continue # the cart must detach on its own coupling
			if g._can_assign(t,other):
				if release.get("kind","")=="act" and release.tower_id==t.id:release.second_id=other.id
				_stroke(g,t,other)
				return

func _stroke(g,t:Dictionary,e:Dictionary):
	var q:bool=t.branch==0
	var invoice:bool=t.branch==1
	var cap:bool=t.level==3
	match t.type:
		"gang":
			e.strap=true
			if giving_tow(e):
				var id:int=maxi(e.tow,e.hook)
				g._credit_rescue(t,e)
				g._release(e)
				var w:Dictionary=g._wreck(id)
				if cap and invoice and w and g.restriction!="manual" and g._in_range(t,w,t.range) and g.map.line_clear(g._point(t),g._point(w)):
					g._collect(id,t)
			else:
				g._slow(e,.65,1.15,t)
				if t.get("practice",{}).has("cart"):_pay(g,t,e,t.practice.cart)
			var pin:=.6 if t.has("practice") and t.practice.has("brake") else 0.
			if q and cap:pin+=.7
			if pin>0.:g._slow(e,0.,pin,t)
			if q:g._slow(e,.29,1.8,t)
		"bell":_call(g,t,e)
		"scale":
			e.slip=t.id
			if e.type in g.HEAVIES:e.no_shunt=true
			t.stroke=.42
			if invoice and e.type=="hauler":e.stamp_value=10 if cap else 3
			g._slow(e,g.Practice.brake(t,.23),g.Practice.duration(t,e,2.2 if q else 1.16),t)
			if q and cap:
				for cab in g.enemies:
					if not cab.has("tank") and not Flight.airborne(cab) and g._shares_road(e,cab) and e.distance>cab.distance and e.distance-cab.distance<=3. and g._valid_side(t,cab):
						g._slow(cab,.23,1.,t)
						break
		"condenser":
			t.stroke=.45
			var pond:bool=g.rules.has_method("fogged")
			cool(g,t,pond and g.rules.fogged(e))
			t.water=minf(1.,t.get("water",0.)+1./3.)
			_rinse(g,e,g.Practice.duration(t,e,3.25 if q else 1.95))
			if invoice and cap:e.drip_id=t.id
			g._slow(e,.58 if q else .8,1.32 if q else .75,t)
			var flush:bool=q and cap and not pond and t.water>=.999
			if t.water>=.999 and not pond:t.water=0.
			if flush or (invoice and e.jammed):
				for cab in g.enemies:
					if cab.has("tank") or Flight.airborne(cab) or not g._shares_road(e,cab) or not g._in_range(cab,e,4.4):continue
					if not flush and cab.distance>e.distance:continue
					if not g._valid_side(t,cab):continue
					g._slow(cab,.53,1.35,t)
					_rinse(g,cab,g.Practice.duration(t,cab,1.95))
		"block":
			e.checked=true
			if e.type in g.HEAVIES:e.no_shunt=true
			if e.type=="pinch":
				e.speed=4.56
				e.bolt=0.
			g._slow(e,g.Practice.brake(t,.19),g.Practice.duration(t,e,2.33 if q else 1.29),t)
			if invoice:
				_pay(g,t,e,4 if e.type=="pinch" else 2)
				if cap:e.damage=maxi(1,e.damage-1)
		"sorter":
			Return.Tools.cloth(g,t,e)
			e.stripped=true
			e.rolls=false
			e.cover=0.
			e.wrapped=false
			if e.type=="press":e.armor=maxi(0,e.armor-1)
			if e.get("spot",0.)<=0.:
				e.spot=2.
				e.observer=t
			if invoice:Return.Tools.payment(g,t,e)
		"decant":
			if e.type=="bladder":
				e.purged=true
				e.unfolded=false
				e.damage=1
			else:_seal(e)
			g._slow(e,g.Practice.brake(t,.49),g.Practice.duration(t,e,2. if q else .93),t)
			if cap and invoice:
				for cab in g.enemies:
					if cab.type!="hauler" or cab.has("sealed") or cab.damage<=1 or not g._shares_road(cab,e) or not g._in_range(e,cab,4.):continue
					if g._valid_side(t,cab):
						_seal(cab)
						break
		"capstan":
			e.moored=true
			e.shielded=false
			e.tied=q and cap
			e.lane_lock=maxf(e.get("lane_lock",0.),e.distance+4.)
			g._slow(e,g.Practice.brake(t,.21),g.Practice.duration(t,e,2.6 if q else 1.3),t)
			if cap and q:g._slow(e,0.,1.6,t)
			if cap and invoice:e.damage=maxi(1,e.damage-1)
		"grit":
			e.gritted=true
			if e.type=="sled":e.speed=3.63
			if e.type=="bike":e.lane_lock=maxf(e.get("lane_lock",0.),e.distance+3.2)
			g._slow(e,g.Practice.brake(t,.42),g.Practice.duration(t,e,3. if q else 1.73),t)
			_rinse(g,e,Relief.Extra.rinse(t,q))
			if cap:
				for cab in g.enemies:
					if cab.has("tank") or Flight.airborne(cab) or not g._shares_road(e,cab) or not g._valid_side(t,cab):continue
					if q and e.distance>cab.distance and e.distance-cab.distance<=4.:g._slow(cab,.54,1.5,t)
					if invoice and cab.id!=e.id and g._in_range(e,cab,3.):
						_rinse(g,cab,2.)
						if cab.type=="bike":cab.lane_lock=maxf(cab.get("lane_lock",0.),cab.distance+3.2)
	if invoice and t.type in Relief.TERMS:_pay(g,t,e,Relief.TERMS[t.type][6])
	t.marks+=1
	g._signal("strip",e)

static func _seal(e:Dictionary):
	e.sealed=true
	e.damage=maxi(1,e.damage-1)

static func _rinse(_g,e:Dictionary,seconds:float):
	e.rinse=maxf(e.get("rinse",0.),seconds)
	e.mist_until=maxf(e.get("mist_until",0.),e.age+seconds)
