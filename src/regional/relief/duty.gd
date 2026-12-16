extends RefCounted
## Four short, opt-in Union relief books. Issued to a fresh trial only.
## Each keeps its road, transfer machinery, local crew and reserve ledger.
const EXTRA:={"decant":"bladder","grit":"sled","capstan":"raft"}
const LEGEND:={
	"canal":["decant","rack","Bleed 7 carts",357],
	"mill":["decant","comb","Bleed 7 carts",459],
	"dock":["capstan","watch","Moor 7 vans",469],
	"thaw":["grit","comb","Stop 7 Ice runners",426]}
const NEW:={
	# Body 1.52 m. Keep 14 cm of turning space at either end for
	# the slings where a close queue comes around a tight return.
	"decant":{"type":"bladder","name":"Skin cart","speed":3.71,"length":1.8,"reward":5,
		"hp":82,"damage":2,"purged":false,"unfolded":false},
	"grit":{"type":"sled","name":"Ice runner","speed":5.42,"length":1.22,"reward":6,
		"hp":78,"damage":2,"gritted":false},
	"capstan":{"type":"raft","name":"Pontoon van","speed":3.26,"length":1.67,"reward":8,
		"hp":127,"damage":3,"moored":false,"shielded":false}}
# n = local body. Capital N enters on the freight court at the mill,
# or rides the lift at the dock. The adjacent lane stays live in both.
const BOOK:={
	"canal":[
		["Folded skins",1.21,1.06,2.4,"tnn rn hn nr"],
		["Below the weir",1.89,.81,2.2,"htnn ntr hnn rtn"],
		["Waiting for rope",2.45,.78,2.4,"hnnt thn nnrr tnh"],
		["Pump before dawn",2.96,.76,2.3,"tnn hnr ntX nhn rtn"]],
	"mill":[
		["Unfold at the gate",1.,.97,2.6,"nDN Hnr Nd dn"],
		["Crease the seam",1.3,.79,2.5,"DnRH Nhv nND nbdr"],
		["Carry the rolls",1.49,.78,2.4,"hvnN RhN hnsn dNDn NR"],
		["Open the press",1.69,.74,2.3,"nhDN vnrD nFrV NrdN hbn"]],
	"dock":[
		["Sides up",1.05,1.14,2.9,"Nrb Nh Nrr Nb"],
		["Second cradle",1.73,1.04,2.5,"Nhr LsN Nrb hNb Nhhr"],
		["Behind a sling",2.31,.93,2.7,"LNb hrNs NNrb hhNL rbrN"],
		["Scrap the pontoons",2.54,.84,2.4,"Nhbr NLhs NWrb hrNN hLhr Nbh"]],
	"thaw":[
		["Cross the return",1.19,1.15,2.6,"nnr hnn vnr nrb"],
		["Pond ice",1.38,1.05,2.45,"rvnn hnr nhs nnn hn"],
		["Skating blind",1.84,.86,2.3,"nvh nnn bhns vrbn hnn"],
		["Last cold charge",1.96,.81,2.55,"nvbhn nrhn hBvn nnnrh hnvbr"]]}
const LESSONS:={
	"canal":["One jam unfolds the skins over the driver. Ratchets lose sight. Put a Stand scale before the lock.",
		"Slip the trolley off a tractor first. The scale can still drain carts after the crossing.",
		"Two skins together? Twin yoke catches a second in reach. A long queue gives it time.",
		"Save the wash for the Lock dredger. The Stand scale has no hold on it."],
	"mill":["A jam doubles a cart’s draw to 4 and blinds Ratchets. A Stand scale cuts it to 1.",
		"Both courts carry skins. Put the scale on their side of a blind or open it with F.",
		"Keep a Bowser close to the skins. A Cross feed can close one of its tanks.",
		"Expose the Felt press before it picks up armour. Your scale only catches carts."],
	"dock":["Incoming Pontoon vans raise side plates on the lift. Install a Mooring post at the cradle.",
		"Raised hulls screen direct fire until the last bend. Stovepipe can still reach it.",
		"Twin bitts holds a moored van on the lift. Keep your manual brake for the workshop.",
		"Brake the Floating workshop mid-descent. Keep a damage crew beyond the merge."],
	"thaw":["Ratchets lose Ice runners in snow spray beyond 4 m. Place a Gritter before the bend.",
		"Steam speeds up Ice runners. Switch the return with F or set a Gritter on the approach.",
		"Long sight sees through snow spray. Hot sand clears steam around an Ice runner.",
		"Save a wash for the boiler. The Gritter only catches Ice runners."]}
const DESERT:={
	"Skin cart":"A jam unfolds skins over the driver. Takes 4 instead of 2. Ratchets lose sight.",
	"Stand scale":"Cuts a cart to 1 water for good. Twin yoke takes a second cart in reach.",
	"Cross feed":"Drains a Bowser within 4 m of the cart. Each Bowser loses one capacity at most."}
const CARDS:={
	"canal":DESERT,"mill":DESERT,
	"dock":{
		"Pontoon van":"Takes 3 diesel. Sides block direct targeting from the lift to the last bend.",
		"Mooring post":"Fold a hull down and brake the van. Twin bitts holds it on the lift.",
		"Barrel sling":"Sell each set of floats for 7 scrap and cut the van’s draw to 2."},
	"thaw":{
		"Ice runner":"Takes 2 oil. Snow cuts Ratchet reach to 4 m until grit, braking or a wash.",
		"Gritter":"Strips the skis through steam. Stops snow spray and sprints for good.",
		"Hot sand":"Pays 5 scrap and lifts steam from neighbours within 3 m for 2 s."}}

const TERMS:={
	"decant":["Stand scale",73,55,86,4.9,.61,6,"Bleed Skin carts to one water. Cannot stop a tractor.",
		["Fast drum","Quicker reset. Brake the cart for 2 s.","Twin yoke","Bleed a second Skin cart in reach with one stroke."],
		["Hide rack","Sell each empty skin for 6 scrap.","Cross feed","Close one tank on a Bowser within 4 m of a cart. Once per Bowser."]],
	"grit":["Gritter",79,62,88,5.54,.72,5,"Stop an Ice runner’s spray and sprint. Ignores vans.",
		["Feed screw","Faster. Brake an Ice runner and clear spray for 3 s.","Split chute","Brake traffic up to 4 m behind the Ice runner for 1.5 s."],
		["Scrap runners","Sell each Ice runner’s skis for 5 scrap.","Hot sand","Also clear steam on cabs within 3 m of the rider for 2 s."]],
	"capstan":["Mooring post",87,58,91,5.32,.52,7,"Fold down a Pontoon van’s shields. Ignores sling loads and the workshop.",
		["Snub line","Rewind faster. Hold for 2.6 s.","Twin bitts","Hold a moored van on the lift for 1.6 s. A longer brake takes priority."],
		["Float salvage","Each set of floats pays 7 scrap.","Barrel sling","Take one drum off each moored van. It now takes 2 diesel."]]}

static func commission(g):
	var site:String=g.map.id
	var slip:Array=LEGEND[site]
	var key:String=slip[0]
	match site:
		"canal":g.rules=Lock.new()
		"mill":g.rules=Paper.new()
		"dock":g.rules=Harbour.new()
		"thaw":g.rules=Winter.new()
	g.map.rules=g.rules
	g.rules.setup(g)
	g.loadout.erase(slip[1])
	var spec:Array=TERMS[key]
	g.rules.tower_specs[key]={"name":spec[0],"cost":spec[1],"range":spec[4],"damage":0,"rate":spec[5],"description":spec[7]}
	g.rules.paths[key]=[]
	for path:Array in spec.slice(8):
		g.rules.paths[key].append({"name":path[0],"description":path[1],"cap_name":path[2],"cap_description":path[3]})
	g.convoy.n=NEW[key].duplicate()
	g.scrap=slip[3]
	g.map.star_water=12
	g.map.goal=7
	g.map.objective=slip[2]
	g.waves.clear()
	# Unlike the single-approach books, both mill courts carry skins
	# at once. Raising their health by the full amount doubled the
	# penalty of a missed shutter before the press could arrive.
	var drought:=1.055 if site=="mill" else 1.115
	for row:Array in BOOK[site]:
		var form:String=row[4]
		var slip_wave:={"name":row[0],"scale":row[1]*[.79,1.,drought][g.mode],"spacing":row[2],"gap":row[3],"formation":form}
		if site in ["mill","dock"]:
			var grades:=""
			for c in form:grades+=str(int((c!=c.to_lower())==(site=="mill")))
			slip_wave.grades=grades
			slip_wave.formation=form.to_lower()
		g.waves.append(slip_wave)

class Extra:
	static func stats(key:String,level:int,branch:int)->Dictionary:
		var terms:Array=TERMS[key]
		var spent:int=terms[1]+(terms[2] if level>=2 else 0)+(terms[3] if level>=3 else 0)
		return {"range":terms[4]+[0.,.41,.96][level-1],"damage":0,"base_damage":0,"min_damage":0,"max_damage":0,
			"rate":terms[5]*(1.56 if level>=2 and branch==0 else 1.),"shots":0,"radius":0.,
			"upgrade_cost":[terms[2],terms[3],0][level-1],"refund":floori(.65*spent)}

	static func rinse(t:Dictionary,fast:bool)->float:
		var adjustment:float=t.practice.get("rinse",0.) if t.has("practice") else 0.
		return (3. if fast else 2.)+adjustment

	static func treat(g,t:Dictionary,e:Dictionary):
		# Clear the eligibility flag before checking the second recipient.
		# Even two separate crews on the same bend can bill a cab only once.
		var fast:bool=t.branch==0
		var paid:bool=t.branch==1
		var top:bool=t.level==3
		match t.type:
			"decant":
				e.purged=true
				e.unfolded=false
				e.damage=1
				g._slow(e,g.Practice.brake(t,.49),g.Practice.duration(t,e,2. if fast else .93),t)
				if top and paid:
					for cab in g.enemies:
						if cab.type!="hauler" or cab.has("sealed") or not g._in_range(e,cab,4.):continue
						if not g._shares_road(e,cab):continue
						cab.sealed=true
						cab.damage=maxi(1,cab.damage-1)
						g._signal("strip",cab)
						break
			"grit":
				e.gritted=true
				e.speed=3.63
				g._slow(e,g.Practice.brake(t,.42),g.Practice.duration(t,e,3. if fast else 1.73),t)
				e.rinse=maxf(e.get("rinse",0.),rinse(t,fast))
				if top and fast:
					for cab in g.enemies:
						if cab.distance<e.distance and e.distance-cab.distance<=4.:g._slow(cab,.54,1.5,t)
				if top and paid:
					for cab in g.enemies:
						if cab.id!=e.id and g._in_range(e,cab,3.):cab.rinse=maxf(cab.get("rinse",0.),2.)
			"capstan":
				e.moored=true
				e.shielded=false
				e.tied=fast and top
				g._slow(e,g.Practice.brake(t,.21),g.Practice.duration(t,e,2.6 if fast else 1.3),t)
				if top and paid:e.damage=2
		t.marks+=1
		g.rules.served+=1
		g._signal("strip",e)
		if paid:
			var amount:int=TERMS[t.type][6]
			g._earn("salvage",amount)
			t.salvage+=amount
			g._signal("salvage",e,amount)

	static func stroke(g,t:Dictionary,e:Dictionary):
		if not g._valid(t,e):return
		treat(g,t,e)
		if t.type=="decant" and t.level==3 and t.branch==0:
			for cab in g.enemies:
				if g._valid(t,cab):
					treat(g,t,cab)
					break

	static func unroll(g):
		# A stopped driver can untie the reserve skins. No accumulation
		# during an extended queue, and no new capacity after a purge.
		for e in g.enemies:
			if e.type=="bladder" and e.jammed and not e.purged and not e.unfolded:
				e.unfolded=true
				e.damage=4
				g._signal("rush",e)

class Lock extends "res://src/regional/canal/rules.gd":
	var served:=0
	func tower_stats(key:String,level:int,branch:int)->Dictionary:
		return Extra.stats(key,level,branch) if key=="decant" else super.tower_stats(key,level,branch)
	func can_target(g,t:Dictionary,e:Dictionary)->bool:
		if t.type=="repeater" and e.get("unfolded",false):return false
		if t.type=="decant":return e.type=="bladder" and not e.purged
		return super.can_target(g,t,e)
	func fire(g,t:Dictionary,e:Dictionary)->void:
		if t.type=="decant":Extra.stroke(g,t,e)
		else:super.fire(g,t,e)
	func step(g)->void:
		super.step(g)
		Extra.unroll(g)
	func challenge_met(g)->bool:return served>=g.map.goal

class Paper extends "res://src/regional/mill/shutters.gd":
	var served:=0
	func tower_stats(key:String,level:int,branch:int)->Dictionary:
		return Extra.stats(key,level,branch) if key=="decant" else super.tower_stats(key,level,branch)
	func can_target(g,t:Dictionary,e:Dictionary)->bool:
		if t.type=="repeater" and e.get("unfolded",false):return false
		if t.type=="decant" and (e.type!="bladder" or e.purged):return false
		return super.can_target(g,t,e)
	func fire(g,t:Dictionary,e:Dictionary):
		if t.type=="decant":Extra.stroke(g,t,e)
		else:super.fire(g,t,e)
	func step(g):
		super.step(g)
		Extra.unroll(g)
	func challenge_met(g)->bool:return served>=g.map.goal

class Winter extends "res://src/regional/thaw/returns.gd":
	const SPRAY_RANGE:=4.
	var served:=0

	# The same predicate drives the visible plume and the Ratchet's sight.
	# Read actual travel after towing, spills, wreck braking and shunts.
	# Braking stops the spray briefly. Dropping the skis stops it for good.
	func throwing_snow(g,e:Dictionary)->bool:
		return snow(g,e)
	static func snow(g,e:Dictionary)->bool:
		return not e.gritted and not e.jammed and e.velocity>=NEW.grit.speed and not g._wet(e)

	func tower_stats(key:String,level:int,branch:int)->Dictionary:
		return Extra.stats(key,level,branch) if key=="grit" else super.tower_stats(key,level,branch)
	func obscured(g,t:Dictionary,e:Dictionary)->bool:
		return false if t.type=="grit" else super.obscured(g,t,e)
	func can_target(g,t:Dictionary,e:Dictionary)->bool:
		if t.type=="grit":return e.type=="sled" and not e.gritted
		if t.type=="repeater" and e.type=="sled" and throwing_snow(g,e):
			return g._in_range(t,e,SPRAY_RANGE)
		return super.can_target(g,t,e)
	func fire(g,t:Dictionary,e:Dictionary):
		if t.type=="grit":Extra.stroke(g,t,e)
		else:super.fire(g,t,e)
	func step(g):
		super.step(g)
		skate(g)
	static func skate(g):
		for e in g.enemies:
			if e.type!="sled":continue
			var sprint:bool=not e.gritted and g.rules.fogged(e) and not g._wet(e)
			e.speed=7.2 if sprint else (3.63 if e.gritted else NEW.grit.speed)
	func challenge_met(g)->bool:return served>=g.map.goal

class Harbour extends "res://src/regional/dock/rules.gd":
	const LAST_BEND:=7.7
	# Both side panels must fold before the 90-degree turn at the end
	# of the basin. Leave the last road open to a defence near the tank.
	var served:=0
	func tower_stats(key:String,level:int,branch:int)->Dictionary:
		return Extra.stats(key,level,branch) if key=="capstan" else super.tower_stats(key,level,branch)
	func can_target(g,t:Dictionary,e:Dictionary)->bool:
		if t.type=="capstan":return e.type=="raft" and not e.moored
		if e.get("shielded",false) and t.type!="mortar":return false
		return super.can_target(g,t,e)
	func fire(g,t:Dictionary,e:Dictionary):
		if t.type=="capstan":Extra.stroke(g,t,e)
		else:super.fire(g,t,e)
	func step(g):
		var van:=passenger(g)
		if van.get("tied",false) and fraction<1.:
			van.tied=false
			held=maxf(held,1.6)
		super.step(g)
	func after_move(g):
		set_hulls(g)
	static func set_hulls(g):
		for e in g.enemies:
			if e.type=="raft":e.shielded=not e.moored and e.grade==0 and e.distance>=MID and e.distance<g.map.merge+LAST_BEND
	func challenge_met(g)->bool:return served>=g.map.goal
