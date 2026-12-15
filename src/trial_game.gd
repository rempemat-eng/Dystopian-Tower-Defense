extends "res://src/game.gd"
## Dry Road is a separate, in-memory Pass shift. No authored map or campaign
## ticket is mutated. The receiving gate, crews, equipment and ledger are shared.
const TrialTraffic=preload("res://src/rules/trial_traffic.gd")
const Drawbar=preload("res://src/trial_drawbar.gd")
const DEFAULT_CREWS:=["repeater","mortar","winch","sight","standpipe"]
const TANK_HP:=145
const TANK_DRAW:=8
const CAB_DRAW:=4
const DISPATCHES:=[
	{"name":"Water runners","scale":.75,"spacing":1.02,"gap":3.9,
		"formation":"bbb bbb rrbb brrbb rbbbr rbbrb"},
	{"name":"The long hook","scale":.93,"spacing":.93,"gap":4.05,
		"formation":"hrbb hsbb rbrbbb brbrb rrbbr hrbbsb"},
	{"name":"Buffer stop","scale":1.21,"spacing":.82,"gap":4.1,
		"formation":"hsrbb hsrrbb rrbrsb hbsrbb brbrsb rsrbrbb"},
	{"name":"Lookouts","scale":1.63,"spacing":.77,"gap":4.0,
		"formation":"rkkbb hrrbb rkkbb rrssbb hrkkrr bkkbrs hrbbkkb"},
	{"name":"Lower gallery","scale":2.14,"spacing":.74,"gap":3.9,
		"formation":"crrbb hsrckk hbbbrc ccrbbbr rrscbbr kkrccbb hcrbbrs"},
	{"name":"One car through","scale":2.86,"spacing":.69,"gap":3.95,
		"formation":"horrb rkkbbbb rrrbsbc hrcbbbb kkbbbbb brbrbsc ccrbbbb horbhbb"},
	{"name":"Rail pressure","scale":5.78,"spacing":.66,"gap":3.85,
		"formation":"hsrrbb corrrhb brrbssb rrccrkk hsrbrbb crrhssr rkkcrrb hrbbrrc"},
	{"name":"Black escort","scale":8.45,"spacing":.62,"gap":3.8,
		"formation":"horrbb ccrkbrkkb rrrcrrhs bbrrc rrsrrcc horsbr ckrhbbk rrccrrsb"},
	{"name":"Cut the line","scale":11.55,"spacing":.61,"gap":3.75,
		"formation":"bbbbhrr bkkcbbk rsccrrrc hhorbbr rkkbkrb crrbrbb kkrbbb hsrrrhbrc"},
	{"name":"The long siphon","scale":9.92,"spacing":.59,"gap":3.6,
		"formation":"hhscrrb ckkcbcr corrscc rrhckkcb hsrrsb X srrh ccckksr rhrrbbkkrrkh"}
]

# One moving collision body. Only the rear coupling can be attacked. It
# participates in combat scans, never in traffic, dispatch or arrival counts.
var tractor:Dictionary={}
var coupling:Dictionary={}
var drawbar:Drawbar

func _init(difficulty:=1,kit:=0):
	var data:=Map.Pass.definition()
	data.traffic=TrialTraffic
	data.waves=DISPATCHES
	data.equipment=data.equipment.duplicate(true)
	data.equipment.relief=67
	data.equipment.relief_end=78
	var jobs:=CONVOY.duplicate(true)
	for key in ["b","s","c","h"]:
		jobs[key].name=LEAK_NAMES[jobs[key].type]
		jobs[key].trial=jobs[key].name.to_lower()
	jobs.r.merge({"name":"Breaker","type":"breaker","trial":"breaker","length":1.59},true)
	jobs.s.length=1.47
	jobs.c.length=2.05
	jobs.h.length=2.05
	jobs.k.name="Glider"
	jobs.o={"type":"chief","name":"Road boss","trial":"chief","speed":3.45,"length":1.8,
		"hp":128,"damage":4,"reward":4}
	jobs.X={"type":"boss","name":"Last Draw","trial":"train","speed":2.05,"length":2.42,
		"hp":340,"damage":CAB_DRAW+2*TANK_DRAW,"reward":50}
	data.convoy=jobs
	super(0,difficulty,kit,data)
	loadout=DEFAULT_CREWS.duplicate()
	drawbar=Drawbar.new(map.road)

func is_field_trial()->bool:
	return true

func _make_enemy(unit:Dictionary,hp:int,grade:=0)->Dictionary:
	var e:=super._make_enemy(unit,hp,grade)
	match e.type:
		"breaker":
			e.compression=0.
			e.passing=false
		"chief":
			e.flag=0.
			e.flag_used=false
		"boss":
			e.erase("drought_line")
			e.doors_spent=true # No Toll collector plate for crushing a load.
			tractor=e
			e.tanks=2
			var scale:float=dispatch().scale
			if roundi(scale*unit.hp)!=hp:scale=float(hp)/unit.hp
			e.tank_max=maxi(1,roundi(TANK_HP*scale))
			_next_tank()
	return e

func _boss(_e:Dictionary)->void:
	# No Toll collector rush or warning on the two-pivot train.
	pass

func _spawn()->void:
	# The live gate's short backward scan ends at 5 m. A train can
	# still have a rear ladder over the line after its cab clears it.
	if tractor and tractor.tail<1.25 and _cursor<dispatch().formation.length() and dispatch().formation[_cursor]!="k":
		_spawn_in=maxf(0.,_spawn_in-TICK)
		return
	super._spawn()

func _align_train():
	tractor.tail=drawbar.tail(tractor.distance,tractor.tanks)
	if coupling:
		coupling.distance=drawbar.train_axles(tractor.distance)[tractor.tanks]
		coupling.jammed=tractor.jammed
		_position(coupling)
		tractor.tank_hp=coupling.hp

func _advance_vehicle(e:Dictionary,next:float):
	super._advance_vehicle(e,next)
	if e.type=="boss":_align_train()

func _next_tank():
	coupling={}
	if tractor.tanks:
		# Fresh combat state for a new tank. No cab fire, locks or marks
		# may carry over to it, and its own impacts never pay a kill bounty.
		coupling={"type":"boss","id":_next_id,"tank":tractor.tanks,"hp":tractor.tank_max,
			"max_hp":tractor.tank_max,"length":2.15,"speed":tractor.speed,"grade":0,"segment":0,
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
		"distance":part.distance,"height":part.height,"segment":part.segment,"grade":0,"angle":part.angle,
		"value":WRECK_BASE,"owner":-1,"hooked":false,"passed":{}}
	wrecks.append(w)
	_signal("drop",w,w.value)
	tractor.tanks-=1
	tractor.damage=CAB_DRAW+tractor.tanks*TANK_DRAW
	_next_tank()

func _kill(enemy:Dictionary)->void:
	if enemy.has("tank"):
		if coupling and coupling.id==enemy.id:_drop_tank()
		return
	if enemy.type=="boss":
		while coupling:_drop_tank()
		tractor={}
	super._kill(enemy)
	if enemy.type=="hauler":wrecks.back().trial="bowser"

func _departures():
	if tractor and tractor.distance>=_distances.back():
		if coupling:coupling.departed=true
		coupling={}
		tractor={}
	super._departures()

func _finish_wave()->void:
	if water and wave==waves.size():
		# Return unclaimed detached tanks to the yard, including a pair
		# released when the final target is the tractor itself.
		for w in wrecks.duplicate():
			if w.has("tank") and w.owner<0:collect(w.id)
	super._finish_wave()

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
	if not coupling or (t.cooldown>TICK and t.type not in ["rack","sight"]):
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

func run_summary()->Dictionary:
	var receipt:=super.run_summary()
	receipt.stars=0
	return receipt
