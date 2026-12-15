extends "res://src/game.gd"
## Dry Road is a separate, in-memory Pass shift. No authored map or campaign
## ticket is mutated. The receiving gate, crews, equipment and ledger are shared.
const TrialTraffic=preload("res://src/rules/trial_traffic.gd")
const DEFAULT_CREWS:=["repeater","mortar","winch","sight","standpipe"]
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
	return e

func _kill(enemy:Dictionary)->void:
	super._kill(enemy)
	if enemy.type=="hauler":wrecks.back().trial="bowser"

func _finish_wave()->void:
	if water and wave==waves.size():
		# Return unclaimed detached tanks to the yard, including a pair
		# released when the final target is the tractor itself.
		for w in wrecks.duplicate():
			if w.has("tank") and w.owner<0:collect(w.id)
	super._finish_wave()

func run_summary()->Dictionary:
	var receipt:=super.run_summary()
	receipt.stars=0
	return receipt
